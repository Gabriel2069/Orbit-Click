import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel

    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var navigationSelection
    @AppStorage("orbitAppearance") private var appearance = "system"
    @AppStorage("orbitAutomaticUpdateChecks") private var automaticUpdates = true
    @State private var page: OrbitPage = .overview

    private var currentProfile: String {
        OrbitPreset.allCases.first(where: { model.matches($0) })?.title ?? "Personalizado"
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .padding(12)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    pageHeading
                    if !model.trusted { OrbitPanel("Permissões", symbol: "lock.shield") { PermissionCard() } }
                    if page == .overview || page == .all {
                        overview
                    }
                    if page == .gestures || page == .all {
                        if page == .gestures {
                            moduleHero("Gestos", detail: "Controle cada toque do Magic Mouse.", symbol: "hand.tap")
                        }
                        gesturePanels
                    }
                    if page == .pointer || page == .all {
                        if page == .pointer { cursorHero }
                        SpotlightSection()
                    }
                    if page == .general || page == .all { generalPanels }
                }
                .padding(.horizontal, 26)
                .padding(.top, 24)
                .padding(.bottom, 28)
                .frame(maxWidth: 860)
                .frame(maxWidth: .infinity, alignment: .top)
            }
            .id(page)
            .transition(reduceMotion ? .opacity : .asymmetric(
                insertion: .opacity.combined(with: .offset(x: 0, y: 7)),
                removal: .opacity))
        }
        .animation(reduceMotion ? nil : OrbitMotion.page, value: page)
        .background(OrbitWindowBackdrop())
        .tint(OrbitPalette.accent(scheme))
        .preferredColorScheme(appearance == "midnight" ? .dark : (appearance == "light" ? .light : nil))
        .frame(minWidth: 760, idealWidth: 900, minHeight: 560, idealHeight: 710)
        .onAppear { model.setPreviewRequested(page == .overview || page == .all) }
        .onChange(of: page) { _, next in model.setPreviewRequested(next == .overview || next == .all) }
        .onDisappear { model.setPreviewRequested(false) }
    }

    private func navigate(_ destination: OrbitPage) {
        guard page != destination else { return }
        model.cancelRecording()
        page = destination
    }

    private var pageHeading: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(page.title)
                    .font(.system(size: 30, weight: .semibold, design: .default))
                Text(pageSubtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            HStack(spacing: 7) {
                Circle().fill(model.enabled && model.trusted ? Color(red: 0.35, green: 0.79, blue: 0.70) : Color.orange)
                    .frame(width: 7, height: 7)
                Text(!model.trusted ? "Requer acesso" : (model.enabled ? "Ativo" : "Pausado"))
                    .font(.caption.weight(.medium))
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(Capsule().fill(OrbitPalette.panel(scheme)))
            .overlay(Capsule().strokeBorder(OrbitPalette.edge(scheme), lineWidth: 1))
        }
    }

    private var pageSubtitle: String {
        switch page {
        case .overview: return "Seu Magic Mouse, com mais possibilidades."
        case .gestures: return "Cliques, toques e movimentos."
        case .pointer: return "Destaque, anel e captura de tela."
        case .general: return "Preferências e atualizações."
        case .all: return "Todas as ferramentas e preferências."
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Magic Mouse").font(.system(size: 26, weight: .semibold))
                        Label(model.mouseConnected ? "Conectado" : "Aguardando dispositivo",
                              systemImage: model.mouseConnected ? "checkmark.circle" : "circle.dashed")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        withAnimation(reduceMotion ? nil : OrbitMotion.hover) { model.enabled.toggle() }
                    } label: {
                        Label(model.enabled ? "Pausar" : "Ativar",
                              systemImage: model.enabled ? "pause.fill" : "power")
                            .frame(minWidth: 72)
                    }
                    .buttonStyle(OrbitActionStyle(prominent: true))
                }
                LivePreview()
                HStack {
                    Label("Perfil: \(currentProfile)", systemImage: "slider.horizontal.3").font(.caption.weight(.medium))
                    Spacer()
                    Button("Configurar gestos") { navigate(.gestures) }
                        .buttonStyle(OrbitActionStyle(prominent: false))
                }
            }
            .padding(22)
            .background(OrbitGlassSurface(radius: 25, material: true))

            Text("Perfis rápidos").font(.title3.weight(.semibold))
            HStack(alignment: .top, spacing: 10) {
                ForEach(OrbitPreset.allCases, id: \.self) { preset in
                    Button {
                        withAnimation(reduceMotion ? nil : OrbitMotion.selection) { model.applyPreset(preset) }
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                OrbitModuleIcon(symbol: preset.symbol, size: 38)
                                Spacer(minLength: 0)
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(OrbitPalette.accent(scheme))
                                    .opacity(model.matches(preset) ? 1 : 0)
                                    .scaleEffect(reduceMotion || model.matches(preset) ? 1 : 0.8)
                            }
                            Text(preset.title).font(.headline)
                            Text(preset.shortDetail).font(.caption).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
                        .padding(13)
                        .background(OrbitGlassSurface(radius: 15, selected: model.matches(preset)))
                    }
                    .buttonStyle(OrbitCardButtonStyle(radius: 15))
                    .help(preset.detail)
                    .accessibilityAddTraits(model.matches(preset) ? .isSelected : [])
                }
            }
            HStack(alignment: .top, spacing: 12) {
                quickLink("Cursor", detail: model.spotlightOn ? "Destaque ativo" : "Destaque desativado", symbol: "cursorarrow.rays", destination: .pointer)
                quickLink("Ajustes", detail: "Aparência e atualizações", symbol: "gearshape", destination: .general)
            }
        }
    }

    private func quickLink(_ title: String, detail: String, symbol: String, destination: OrbitPage) -> some View {
        Button { navigate(destination) } label: {
            HStack(spacing: 12) {
                OrbitModuleIcon(symbol: symbol, size: 34)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.headline)
                    Text(detail).font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            }
            .padding(13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(OrbitGlassSurface(radius: 16))
        }
        .buttonStyle(OrbitCardButtonStyle(radius: 16))
    }

    private func moduleHero(_ title: String, detail: String, symbol: String) -> some View {
        HStack(spacing: 18) {
            OrbitModuleIcon(symbol: symbol, size: 68)
            VStack(alignment: .leading, spacing: 7) {
                Text(title).font(.system(size: 23, weight: .semibold))
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
                Text("Perfil atual: \(currentProfile)").font(.caption.weight(.medium))
            }
            Spacer()
            Button("Perfis") { navigate(.overview) }.buttonStyle(OrbitActionStyle(prominent: true))
        }
        .padding(20)
        .background(OrbitGlassSurface(radius: 24, material: true))
    }

    private var cursorHero: some View {
        HStack(spacing: 20) {
            OrbitCursorIllustration(ring: model.spotlightStyle == .ring,
                                    ringColor: Color(nsColor: model.ringColor),
                                    dimColor: Color(nsColor: model.spotlightColor),
                                    dim: model.spotlightDim)
                .frame(width: 128, height: 100)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text("Seu cursor em foco").font(.system(size: 22, weight: .semibold))
                Text("Conduza a atenção em aulas e apresentações.").font(.subheadline).foregroundStyle(.secondary)
                Button(model.spotlightOn ? "Desativar destaque" : "Ativar destaque") {
                    model.spotlightOn.toggle()
                }.buttonStyle(OrbitActionStyle(prominent: true))
            }
            Spacer(minLength: 0)
        }
        .padding(20)
        .background(OrbitGlassSurface(radius: 24, material: true))
    }

    private var gesturePanels: some View {
        VStack(spacing: 14) {
            OrbitPanel("Clique central", symbol: "hand.raised.fingers.spread") {
                Toggle(isOn: $model.fingerClick) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Clique com os dedos")
                        Text("Pressione o mouse com \(model.fingerCount) dedos ou mais.").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Toggle(isOn: $model.fingerTap) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Toque sem pressionar")
                        Text("Toque rapidamente com \(model.fingerCount) dedos e retire-os juntos.").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Picker(selection: $model.fingerCount) {
                    Text("2").tag(2)
                    Text("3").tag(3)
                    Text("4").tag(4)
                } label: {
                    Text("Número de dedos")
                    
                }
                .pickerStyle(.segmented)
                .disabled(!model.fingerClick && !model.fingerTap)
                if model.fingerCount == 2 {
                    Label("Com 2 dedos, um clique esquerdo pode virar um clique central.", systemImage: "exclamationmark.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Toggle(isOn: $model.includeTrackpad) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Usar também no trackpad")
                        Text("Aplique os mesmos gestos ao trackpad.").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .disabled(!model.fingerClick && !model.fingerTap)
            }

            OrbitPanel("Atalhos do clique central", symbol: "keyboard") {
                KeyRecorderRow(role: .middle, title: "Atalho de teclado",
                               detail: "Segure a tecla para manter o botão central pressionado. Use uma tecla ou até três em conjunto, como ⌃⌥M.")
                Picker(selection: $model.extraButton) {
                    Text("Desativado").tag(0)
                    Text("Botão 4 (voltar)").tag(3)
                    Text("Botão 5 (avançar)").tag(4)
                } label: {
                    Text("Botão adicional")
                    Text("Para mouses com botões laterais.")
                }
            }

            OrbitPanel("Cliques combinados", symbol: "rectangle.split.2x1") {
                Toggle(isOn: $model.chord) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Clique esquerdo simultâneo")
                        Text("Mantenha o clique direito pressionado e toque o lado esquerdo com outro dedo. Solte o dedo para liberar o clique esquerdo.").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

            OrbitPanel("Zoom e rotação", symbol: "arrow.up.left.and.arrow.down.right") {
                Toggle(isOn: $model.pinchZoom) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Zoom com pinça")
                        Text("Aproxime ou afaste dois dedos para ampliar ou reduzir sob o cursor.").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Toggle(isOn: $model.rotate) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Rotação")
                        Text("Gire dois dedos, como um seletor circular. Funciona em Mapas, Fotos e Pré-Visualização.").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private var generalPanels: some View {
        VStack(spacing: 14) {
            OrbitPanel("Geral", symbol: "gearshape") {
                Picker("Aparência", selection: $appearance) {
                    Text("Sistema").tag("system")
                    Text("Midnight").tag("midnight")
                    Text("Claro").tag("light")
                }
                .pickerStyle(.segmented)
                Toggle("Ativado", isOn: $model.enabled)
                Toggle("Abrir ao iniciar sessão", isOn: $model.launchAtLogin)
            }
            OrbitPanel("Atualizações", symbol: "arrow.triangle.2.circlepath") {
                Toggle("Buscar atualizações automaticamente", isOn: $automaticUpdates)
                Button("Buscar atualizações agora…") {
                    Task { @MainActor in OrbitUpdater.shared.check(manual: true) }
                }
                .buttonStyle(OrbitActionStyle(prominent: true))
            }

            OrbitPanel("Sobre", symbol: "info.circle") {
                HStack {
                    Link(destination: URL(string: "https://github.com/Gabriel2069/Orbit-Click")!) {
                        Label("Código-fonte", systemImage: "chevron.left.forwardslash.chevron.right")
                    }
                    Spacer()
                    Text("Versão \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev")")
                        .foregroundStyle(.secondary)
                    Button("Encerrar") { NSApp.terminate(nil) }
                }
            }
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 11) {
                AppIconTile(size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text("ORBIT").font(.system(size: 10, weight: .semibold)).tracking(2.4)
                    Text("Click").font(.system(size: 23, weight: .semibold))
                }
            }.padding(.bottom, 22).padding(.leading, 4)
            Text("PRINCIPAL").font(.system(size: 10, weight: .semibold)).tracking(1.2)
                .foregroundStyle(.secondary).padding(.leading, 9)
            ForEach([OrbitPage.overview, .gestures, .pointer], id: \.self) { item in
                sidebarItem(item)
            }
            Text("SISTEMA").font(.system(size: 10, weight: .semibold)).tracking(1.2)
                .foregroundStyle(.secondary).padding(.leading, 9).padding(.top, 17)
            ForEach([OrbitPage.general, .all], id: \.self) { item in sidebarItem(item) }
            Spacer(minLength: 12)
            VStack(alignment: .leading, spacing: 6) {
                Label(model.mouseConnected ? "Magic Mouse" : "Sem dispositivo", systemImage: model.mouseConnected ? "checkmark.circle" : "circle.dashed")
                    .font(.caption.weight(.semibold))
                Text("Orbit Midnight").font(.caption).foregroundStyle(.secondary)
                Text("v\(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev")")
                    .font(.caption2.monospacedDigit()).foregroundStyle(.tertiary)
            }.padding(10)
        }
        .padding(14)
        .frame(width: 190)
        .frame(maxHeight: .infinity)
        .background(OrbitGlassSurface(radius: 22, material: true))
    }

    private func sidebarItem(_ item: OrbitPage) -> some View {
        Button { navigate(item) } label: {
            HStack(spacing: 9) {
                OrbitModuleIcon(symbol: item.symbol, size: 27)
                Text(item.title).font(.system(size: 13, weight: page == item ? .semibold : .regular))
                Spacer(minLength: 0)
                Capsule().fill(OrbitPalette.accent(scheme)).frame(width: 3, height: 17)
                    .opacity(page == item ? 1 : 0)
            }
            .padding(7)
            .background {
                if page == item {
                    OrbitGlassSurface(radius: 12, selected: true)
                        .matchedGeometryEffect(id: "orbit-navigation", in: navigationSelection)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(OrbitCardButtonStyle(radius: 12))
        .accessibilityAddTraits(page == item ? .isSelected : [])
    }
}

private struct SectionTitle: View {
    let title: String
    let symbol: String

    init(_ title: String, symbol: String) {
        self.title = title
        self.symbol = symbol
    }

    var body: some View {
        Label(title, systemImage: symbol)
    }
}

// MARK: Header

private struct HeaderView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                AppIconTile(size: 46)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Orbit Click")
                        .font(.system(size: 25, weight: .semibold))
                    Text("Controle do Magic Mouse")
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Toggle("Ativado", isOn: $model.enabled)
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .controlSize(.large)
            }
            HStack(spacing: 8) {
                StatusPill(ok: model.trusted, text: model.trusted ? "Acesso autorizado" : "Requer acesso")
                StatusPill(ok: model.mouseConnected, text: model.mouseConnected ? "Mouse conectado" : "Sem Magic Mouse")
                StatusPill(ok: model.enabled, text: model.enabled ? "Ativo" : "Pausado")
            }
        }
        .padding(12)
    }
}

struct AppIconTile: View {
    let size: CGFloat
    var body: some View {
        OrbitMark()
            .stroke(Color(red: 0.72, green: 0.84, blue: 0.98), style: StrokeStyle(lineWidth: size * 0.085, lineCap: .round, lineJoin: .round))
            .padding(size * 0.12)
            .frame(width: size, height: size)
            .background(OrbitGlassSurface(radius: size * 0.26, selected: true))
    }
}

private struct StatusPill: View {
    let ok: Bool
    let text: String

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(ok ? Color.green : Color.orange)
                .frame(width: 7, height: 7)
            Text(text)
                .font(.caption.weight(.medium))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Capsule().fill(.quaternary))
    }
}

private struct PermissionCard: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 28))
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 8) {
                Text("Autorize a Acessibilidade")
                    .font(.headline)
                Text("O Orbit Click precisa dessa permissão para modificar cliques e ler os atalhos configurados. Abra Ajustes do Sistema > Privacidade e Segurança > Acessibilidade e autorize o app.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Abrir ajustes de Acessibilidade") { model.requestAccessibility() }
                    .buttonStyle(OrbitActionStyle(prominent: true))
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: Live view

private struct LivePreview: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(alignment: .center, spacing: 28) {
            MouseDiagram(live: model.live, middleCount: model.fingerCount)
                .frame(width: 120, height: 202)
                .padding(18)
                .background(OrbitDeviceHalo())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Monitor do Magic Mouse")
                .accessibilityValue(liveDescription)
                .accessibilityAddTraits(.updatesFrequently)
            VStack(alignment: .leading, spacing: 10) {
                LegendRow(color: .blue, title: "Lado esquerdo", detail: "Clique esquerdo, inclusive com o direito pressionado.")
                LegendRow(color: .orange, title: "Lado direito", detail: "Clique direito.")
                LegendRow(color: .purple, title: "\(model.fingerCount)+ dedos", detail: "Clique central.")
                Text("Apoie os dedos no mouse para acompanhar os gestos.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Divider()
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .foregroundStyle(OrbitPalette.accent(scheme))
                    Text(model.lastAction ?? "Nenhum gesto registrado")
                        .font(.callout.weight(.semibold))
                        .id(model.lastActionID)
                        .transition(.opacity)
                }
                .animation(reduceMotion ? nil : OrbitMotion.press, value: model.lastActionID)
                .clipped()
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
    }

    /// What VoiceOver reads for the mouse drawing.
    private var liveDescription: String {
        let touches = model.live.touches
        var parts = [touches.isEmpty ? "Sem toque" : "\(touches.count) dedo\(touches.count == 1 ? "" : "s") sobre o mouse"]
        if model.live.rightHeld { parts.append("botão direito pressionado") }
        if model.live.chordActive { parts.append("botão esquerdo pressionado") }
        if model.live.gestures.contains(.zoom) { parts.append("aplicando zoom") }
        if model.live.gestures.contains(.rotate) { parts.append("girando") }
        if !model.live.rightHeld, touches.count >= model.fingerCount { parts.append("próximo clique central") }
        return parts.joined(separator: ", ")
    }
}

private struct LegendRow: View {
    let color: Color
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 9, height: 9)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.callout.weight(.medium))
                Text(detail).font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// A top-down Magic Mouse with the fingers drawn where they touch.
struct MouseDiagram: View {
    let live: LiveSnapshot
    let middleCount: Int

    var body: some View {
        Canvas { context, size in
            let body = Path(roundedRect: CGRect(origin: .zero, size: size).insetBy(dx: 1, dy: 1),
                            cornerRadius: size.width / 2 - 1, style: .circular)
            // A layered optical shell: metal rim, luminous glass face and restrained specular reflections.
            let w = size.width
            let h = size.height
            let rim = Gradient(stops: [
                .init(color: Color(red: 0.92, green: 0.96, blue: 1), location: 0),
                .init(color: Color(red: 0.48, green: 0.60, blue: 0.76), location: 0.27),
                .init(color: Color(red: 0.18, green: 0.25, blue: 0.38), location: 0.55),
                .init(color: Color(red: 0.60, green: 0.73, blue: 0.88), location: 0.82),
                .init(color: Color(red: 0.27, green: 0.35, blue: 0.49), location: 1)
            ])
            context.fill(body, with: .linearGradient(rim, startPoint: .zero, endPoint: CGPoint(x: w, y: h)))
            let face = Path(roundedRect: CGRect(origin: .zero, size: size).insetBy(dx: 4, dy: 4),
                            cornerRadius: w / 2 - 4, style: .circular)
            let faceGradient = Gradient(stops: [
                .init(color: Color(red: 0.89, green: 0.94, blue: 0.99), location: 0),
                .init(color: Color(red: 0.67, green: 0.76, blue: 0.88), location: 0.34),
                .init(color: Color(red: 0.47, green: 0.58, blue: 0.73), location: 0.73),
                .init(color: Color(red: 0.33, green: 0.42, blue: 0.57), location: 1)
            ])
            context.fill(face, with: .linearGradient(faceGradient, startPoint: CGPoint(x: w * 0.18, y: 0),
                                                     endPoint: CGPoint(x: w * 0.8, y: h)))
            context.fill(face, with: .radialGradient(Gradient(colors: [Color.white.opacity(0.44), .clear]),
                                                     center: CGPoint(x: w * 0.27, y: h * 0.18),
                                                     startRadius: 0, endRadius: w * 0.94))

            // Tint the halves; brighter while that side is pressed.
            var halves = context
            halves.clip(to: face)
            let half = size.width / 2
            if let gestureColor {
                halves.fill(body, with: .color(gestureColor.opacity(0.3)))
            } else if isMiddle {
                halves.fill(body, with: .color(.purple.opacity(0.35)))
            } else {
                halves.fill(Path(CGRect(x: 0, y: 0, width: half, height: size.height)),
                            with: .color(.blue.opacity(live.chordActive ? 0.45 : 0.1)))
                halves.fill(Path(CGRect(x: half, y: 0, width: half, height: size.height)),
                            with: .color(.orange.opacity(live.rightHeld ? 0.45 : 0.08)))
            }

            var divider = Path()
            divider.move(to: CGPoint(x: half, y: 12))
            divider.addLine(to: CGPoint(x: half, y: size.height * 0.42))
            context.stroke(divider, with: .color(Color.black.opacity(0.17)), style: StrokeStyle(lineWidth: 1, lineCap: .round))
            context.stroke(face, with: .color(.white.opacity(0.34)), lineWidth: 1)
            context.stroke(body, with: .color(.white.opacity(0.48)), lineWidth: 1)
            var reflection = Path()
            reflection.move(to: CGPoint(x: w * 0.13, y: h * 0.44))
            reflection.addQuadCurve(to: CGPoint(x: w * 0.43, y: h * 0.052), control: CGPoint(x: w * 0.06, y: h * 0.10))
            context.stroke(reflection, with: .linearGradient(Gradient(colors: [.clear, .white.opacity(0.7)]),
                                                              startPoint: CGPoint(x: 0, y: h * 0.45), endPoint: CGPoint(x: w * 0.4, y: 0)),
                           style: StrokeStyle(lineWidth: 1.6, lineCap: .round))

            // Join the two fingers, so the zoom or the turn is easy to see.
            if !live.gestures.isEmpty, live.touches.count == 2 {
                var link = Path()
                link.move(to: point(for: live.touches[0], in: size))
                link.addLine(to: point(for: live.touches[1], in: size))
                context.stroke(link, with: .color(.white.opacity(0.7)), style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
            }

            for touch in live.touches {
                let center = point(for: touch, in: size)
                let color = color(for: touch)
                let ring = Path(ellipseIn: CGRect(x: center.x - 13, y: center.y - 13, width: 26, height: 26))
                let dot = Path(ellipseIn: CGRect(x: center.x - 9, y: center.y - 9, width: 18, height: 18))
                context.fill(ring, with: .color(color.opacity(0.24)))
                context.stroke(ring, with: .color(color.opacity(0.9)), lineWidth: 1)
                context.fill(dot, with: .radialGradient(Gradient(colors: [.white.opacity(0.9), color]),
                                                        center: CGPoint(x: center.x - 3, y: center.y - 4), startRadius: 0, endRadius: 13))
                context.stroke(dot, with: .color(.white.opacity(0.72)), lineWidth: 1)
            }

            // Say which buttons are down right now.
            let badgeY = size.height * 0.62
            if let gestureColor {
                let names = [live.gestures.contains(.zoom) ? "ZOOM" : nil, live.gestures.contains(.rotate) ? "GIRO" : nil]
                drawBadge(names.compactMap { $0 }.joined(separator: " + "), color: gestureColor,
                          at: CGPoint(x: half, y: badgeY), in: context)
            } else if isMiddle {
                drawBadge("CENTRAL", color: .purple, at: CGPoint(x: half, y: badgeY), in: context)
            } else {
                if live.chordActive {
                    drawBadge("ESQ.", color: .blue, at: CGPoint(x: half / 2 + 2, y: badgeY), in: context)
                }
                if live.rightHeld {
                    drawBadge("DIR.", color: .orange, at: CGPoint(x: half * 1.5 - 2, y: badgeY), in: context)
                }
            }

            let label = live.touches.isEmpty ? "Sem toque" : "\(live.touches.count) dedo\(live.touches.count == 1 ? "" : "s")"
            context.draw(Text(label).font(.caption2.weight(.semibold)).foregroundStyle(Color.white.opacity(0.94)),
                         at: CGPoint(x: half, y: size.height * 0.88))
        }
    }

    private var isMiddle: Bool {
        !live.rightHeld && live.touches.count >= middleCount
    }

    private var gestureColor: Color? {
        live.gestures.isEmpty ? nil : .teal
    }

    private func point(for touch: Touch, in size: CGSize) -> CGPoint {
        CGPoint(x: CGFloat(touch.x) * size.width, y: (1 - CGFloat(touch.y)) * size.height)
    }

    private func color(for touch: Touch) -> Color {
        if let gestureColor { return gestureColor }
        if isMiddle { return .purple }
        return touch.x < 0.5 ? .blue : .orange
    }

    private func drawBadge(_ text: String, color: Color, at center: CGPoint, in context: GraphicsContext) {
        let label = context.resolve(Text(text).font(.system(size: 9, weight: .heavy)).foregroundStyle(.white))
        let textSize = label.measure(in: CGSize(width: 200, height: 50))
        let rect = CGRect(x: center.x - textSize.width / 2 - 5, y: center.y - textSize.height / 2 - 2.5,
                          width: textSize.width + 10, height: textSize.height + 5)
        let badge = Path(roundedRect: rect, cornerRadius: rect.height / 2)
        context.fill(badge, with: .linearGradient(Gradient(colors: [color.opacity(0.94), color.opacity(0.72)]),
                                                  startPoint: rect.origin, endPoint: CGPoint(x: rect.maxX, y: rect.maxY)))
        context.stroke(badge, with: .color(.white.opacity(0.28)), lineWidth: 1)
        context.draw(label, at: center)
    }
}

// MARK: Spotlight

private struct SpotlightSection: View {
    @EnvironmentObject private var model: AppModel
    @State private var screens = NSScreen.screens

    var body: some View {
        VStack(spacing: 14) {
        OrbitPanel("Destaque", symbol: "light.max") {
            Toggle(isOn: $model.spotlightOn) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Mostrar destaque")
                    Text("Escureça a tela ao redor do cursor ou desenhe um anel para apresentações e gravações.").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
            Picker("Estilo", selection: $model.spotlightStyle) {
                Text("Destaque").tag(SpotlightStyle.spotlight)
                Text("Anel").tag(SpotlightStyle.ring)
            }
            .pickerStyle(.segmented)
            ValueSlider(title: "Tamanho", value: $model.spotlightSize, range: 80...600, text: "\(Int(model.spotlightSize)) pt")
            if model.spotlightStyle == .spotlight {
                ValueSlider(title: "Opacidade", value: $model.spotlightDim, range: 0.1...0.95,
                            text: "\(Int((model.spotlightDim * 100).rounded())) %")
                ValueSlider(title: "Borda suave", value: $model.spotlightSoftness, range: 0...150,
                            text: "\(Int(model.spotlightSoftness)) pt")
                ColorPicker("Cor da sombra", selection: color(\.spotlightColor), supportsOpacity: false)
            } else {
                ColorPicker("Cor do anel", selection: color(\.ringColor), supportsOpacity: false)
            }
            Toggle(isOn: $model.spotlightPulse) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Pulso ao clicar")
                    Text("Um anel se expande a cada clique: azul para o esquerdo, laranja para o direito e roxo para o central.").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        OrbitPanel("Atalhos e captura", symbol: "keyboard") {
            KeyRecorderRow(role: .spotlightToggle, title: "Atalho de ativação",
                           detail: "Alterne o destaque com uma tecla ou até três, como ⌃⌥S.")
            KeyRecorderRow(role: .spotlightHold, title: "Atalho temporário",
                           detail: "Mostre o destaque apenas enquanto mantiver o atalho pressionado.")
            KeyRecorderRow(role: .windowShot, title: "Atalho de captura",
                           detail: "Capture a janela sob o cursor com o destaque. Na primeira vez, autorize a gravação de tela.")
        }
        OrbitPanel("Monitores", symbol: "display") {
            ForEach(screens, id: \.self) { screen in
                Toggle(isOn: shows(screen)) {
                    VStack(alignment: .leading, spacing: 3) {
                        Label(screen.localizedName, systemImage: "display")
                        Text("\(Int(screen.frame.width)) × \(Int(screen.frame.height)) pt")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            Divider().opacity(0.35)
            Text("Capturas e compartilhamentos de tela inteira incluem o destaque. O compartilhamento de uma janela isolada não o inclui.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)) { _ in
            screens = NSScreen.screens
        }
    }

    private func color(_ keyPath: ReferenceWritableKeyPath<AppModel, NSColor>) -> Binding<Color> {
        Binding { Color(nsColor: model[keyPath: keyPath]) } set: { model[keyPath: keyPath] = NSColor($0) }
    }

    private func shows(_ screen: NSScreen) -> Binding<Bool> {
        let id = Spotlight.displayID(of: screen)
        return Binding { !model.spotlightHiddenDisplays.contains(id) } set: { on in
            if on { model.spotlightHiddenDisplays.remove(id) } else { model.spotlightHiddenDisplays.insert(id) }
        }
    }
}

private struct ValueSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let text: String

    var body: some View {
        LabeledContent {
            HStack(spacing: 10) {
                Slider(value: $value, in: range)
                OrbitValueBadge(text: text)
            }
        } label: {
            Text(title)
        }
    }
}

// MARK: Key recorder

private struct KeyRecorderRow: View {
    @EnvironmentObject private var model: AppModel
    let role: KeyRole
    let title: String
    let detail: String

    private var isRecording: Bool { model.recording == role }
    private var key: KeyTrigger? { model[keyPath: role.keyPath] }

    var body: some View {
        LabeledContent {
            HStack(spacing: 6) {
                Button {
                    isRecording ? model.cancelRecording() : model.startRecording(role)
                } label: {
                    Text(isRecording ? "Pressione uma tecla…" : (key?.name ?? "Definir atalho"))
                        .font(.system(size: 12, weight: .medium))
                        .frame(minWidth: 112)
                }
                .buttonStyle(OrbitShortcutButtonStyle(recording: isRecording))
                if key != nil, !isRecording {
                    Button {
                        model[keyPath: role.keyPath] = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(OrbitCardButtonStyle(radius: 7))
                    .foregroundStyle(.secondary)
                    .help("Remover atalho")
                }
            }
            .disabled(!model.tapRunning)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 13, weight: .medium))
                Text(isRecording
                     ? "Pressione uma tecla ou até três em conjunto. Para modificadoras, pressione e solte. Esc cancela."
                     : detail)
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
