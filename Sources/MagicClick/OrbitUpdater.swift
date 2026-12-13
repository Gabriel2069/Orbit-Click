import AppKit
import Foundation
import CryptoKit

@MainActor
final class OrbitUpdater {
    static let shared = OrbitUpdater()
    private let endpoint = URL(string: "https://api.github.com/repos/Gabriel2069/Orbit-Click/releases/latest")!
    private let preference = "orbitAutomaticUpdateChecks"
    private var busy = false
    private var timer: Timer?

    private struct Release: Decodable {
        let tag_name: String
        let draft: Bool
        let prerelease: Bool
        let assets: [Asset]
    }
    private struct Asset: Decodable {
        let name: String
        let browser_download_url: URL
        let digest: String?
        let size: Int
    }
    private enum Failure: LocalizedError {
        case invalidRelease, badDownload, badSignature, notWritable, commandFailed
        var errorDescription: String? {
            switch self {
            case .invalidRelease: return "A versão publicada não contém um pacote verificável."
            case .badDownload: return "A integridade do pacote não pôde ser confirmada."
            case .badSignature: return "O aplicativo recebido não passou na verificação de identidade e assinatura."
            case .notWritable: return "A pasta não permite atualização. Mova o app para Aplicativos do seu usuário."
            case .commandFailed: return "Não foi possível preparar a atualização."
            }
        }
    }

    func start() {
        UserDefaults.standard.register(defaults: [preference: true])
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 6 * 3600, repeats: true) { _ in
            Task { @MainActor in OrbitUpdater.shared.check(manual: false) }
        }
        timer?.tolerance = 600
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            check(manual: false)
        }
    }

    func check(manual: Bool) {
        guard !busy else { return }
        if !manual {
            guard UserDefaults.standard.bool(forKey: preference) else { return }
            let previous = UserDefaults.standard.double(forKey: "orbitLastUpdateCheck")
            guard Date().timeIntervalSince1970 - previous >= 86400 else { return }
        }
        busy = true
        Task {
            defer { busy = false }
            do {
                var request = URLRequest(url: endpoint, timeoutInterval: 20)
                request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
                let (data, response) = try await URLSession.shared.data(for: request)
                guard let http = response as? HTTPURLResponse else { throw Failure.invalidRelease }
                if http.statusCode == 404 {
                    if manual { inform("Nenhuma atualização publicada", "Ainda não há versão disponível no canal estável.") }
                    return
                }
                guard http.statusCode == 200 else { throw Failure.invalidRelease }
                let release = try JSONDecoder().decode(Release.self, from: data)
                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "orbitLastUpdateCheck")
                let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
                let next = String(release.tag_name.dropFirst())
                guard !release.draft, !release.prerelease, release.tag_name.hasPrefix("v"),
                      next.range(of: #"^[0-9]+\.[0-9]+\.[0-9]+$"#, options: .regularExpression) != nil else {
                    throw Failure.invalidRelease
                }
                guard next.compare(current, options: .numeric) == .orderedDescending else {
                    if manual { inform("Orbit Click está atualizado", "Versão \(current).") }
                    return
                }
                let expected = "OrbitClick-\(next).zip"
                guard let asset = release.assets.first(where: { $0.name == expected }),
                      asset.browser_download_url.absoluteString == "https://github.com/Gabriel2069/Orbit-Click/releases/download/v\(next)/\(expected)",
                      let digest = asset.digest, digest.hasPrefix("sha256:"), digest.count == 71,
                      asset.size > 0, asset.size <= 150_000_000 else { throw Failure.invalidRelease }

                let alert = NSAlert()
                alert.messageText = "Orbit Click \(next) disponível"
                alert.informativeText = "Atualize sem reinstalar pelo DMG. Seus ajustes serão preservados. O macOS pode solicitar novamente a permissão de Acessibilidade."
                alert.addButton(withTitle: "Atualizar e reiniciar")
                alert.addButton(withTitle: "Agora não")
                NSApp.activate(ignoringOtherApps: true)
                guard alert.runModal() == .alertFirstButtonReturn else { return }
                do {
                    try await install(asset, version: next, digest: String(digest.dropFirst(7)))
                } catch {
                    inform("Não foi possível instalar", error.localizedDescription)
                }
            } catch {
                if manual { inform("Não foi possível atualizar", error.localizedDescription) }
                else { NSLog("Orbit Click: update check failed: %@", error.localizedDescription) }
            }
        }
    }

    private func install(_ asset: Asset, version: String, digest: String) async throws {
        let fm = FileManager.default
        let target = Bundle.main.bundleURL.standardizedFileURL
        let parent = target.deletingLastPathComponent()
        guard target.pathExtension == "app", Bundle.main.bundleIdentifier == "io.github.gabriel2069.OrbitClick",
              fm.isWritableFile(atPath: parent.path), fm.isWritableFile(atPath: target.path),
              target.resolvingSymlinksInPath().path == target.path else { throw Failure.notWritable }
        let staging = parent.appendingPathComponent(".orbit-update-" + UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: staging, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        var handedOff = false
        defer { if !handedOff { try? fm.removeItem(at: staging) } }
        let (temporary, response) = try await URLSession.shared.download(from: asset.browser_download_url)
        defer { try? fm.removeItem(at: temporary) }
        guard let http = response as? HTTPURLResponse, http.statusCode == 200,
              let length = try fm.attributesOfItem(atPath: temporary.path)[.size] as? NSNumber,
              length.intValue == asset.size else { throw Failure.badDownload }
        let package = staging.appendingPathComponent("update.zip")
        try fm.moveItem(at: temporary, to: package)
        let staged = staging.appendingPathComponent("MagicClick.app")
        try await Task.detached(priority: .utility) {
            let handle = try FileHandle(forReadingFrom: package)
            defer { try? handle.close() }
            var hasher = SHA256()
            while let chunk = try handle.read(upToCount: 1024 * 1024), !chunk.isEmpty { hasher.update(data: chunk) }
            let actual = hasher.finalize().map { String(format: "%02x", $0) }.joined()
            guard actual == digest.lowercased() else { throw Failure.badDownload }
            try Self.run("/usr/bin/ditto", ["-x", "-k", package.path, staging.path])
            guard let candidate = Bundle(url: staged), candidate.bundleIdentifier == "io.github.gabriel2069.OrbitClick",
                  candidate.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String == version,
                  candidate.executableURL != nil else { throw Failure.badSignature }
            try Self.run("/usr/bin/codesign", ["--verify", "--deep", "--strict", staged.path])
        }.value
        guard let helper = Bundle.main.url(forResource: "orbit-update", withExtension: "sh") else { throw Failure.commandFailed }
        let localHelper = staging.appendingPathComponent("install.sh")
        try fm.copyItem(at: helper, to: localHelper)
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/bash")
        process.arguments = [localHelper.path, String(ProcessInfo.processInfo.processIdentifier), target.path, staging.path]
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        handedOff = true
        NSApp.terminate(nil)
    }

    nonisolated private static func run(_ executable: String, _ arguments: [String]) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { throw Failure.commandFailed }
    }

    private func inform(_ title: String, _ detail: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = detail
        alert.addButton(withTitle: "OK")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}
