import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel

    @AppStorage("orbitAppearance") private var appearance = "system"
    @State private var page: OrbitPage = .overview

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider().opacity(0.25)
            Form {
            Section {
                HeaderView()
            }

            if !model.trusted {
                Section {
                    PermissionCard()
                }
            }

            if page == .overview || page == .all {
                Section {
                    LivePreview()
                } header: {
                    SectionTitle("Monitor de gestos", symbol: "dot.radiowaves.left.and.right")
                }
                Section {
                    ForEach(OrbitPreset.allCases, id: \.self) { preset in
                        Button {
                            model.applyPreset(preset)
                        } label: {
                            HStack {
                                Label(preset.title, systemImage: preset.symbol)
                                Spacer()
                                if model.matches(preset) {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        Text(preset.detail).font(.caption).foregroundStyle(.secondary)
                    }
                } header: {
                    SectionTitle("Perfis rápidos", symbol: "slider.horizontal.3")
                } footer: {
                    Text("Os perfis alteram apenas os gestos, sem apagar os atalhos configurados.")
                }
            }

            if page == .gestures || page == .all {
            Section {
                Toggle(isOn: $model.fingerClick) {
                    Text("Clique com os dedos")
                    Text("Pressione o mouse com \(model.fingerCount) dedos ou mais.")
                }
                Toggle(isOn: $model.fingerTap) {
                    Text("Toque sem pressionar")
                    Text("Toque rapidamente com \(model.fingerCount) dedos e retire-os juntos.")
                }
                Picker(selection: $model.fingerCount) {
                    Text("2").tag(2)
                    Text("3").tag(3)
                    Text("4").tag(4)
                } label: {
                    Text("Número de dedos")
                    if model.fingerCount == 2 {
                        Text("Com 2 dedos, um clique esquerdo pode virar um clique central.")
                    }
                }
                .pickerStyle(.segmented)
                .disabled(!model.fingerClick && !model.fingerTap)
                Toggle(isOn: $model.includeTrackpad) {
                    Text("Usar também no trackpad")
                    Text("Aplique os mesmos gestos ao trackpad.")
                }
                .disabled(!model.fingerClick && !model.fingerTap)
            } header: {
                SectionTitle("Clique central", symbol: "hand.raised.fingers.spread")
            }

            Section {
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
            } header: {
                SectionTitle("Atalhos do clique central", symbol: "keyboard")
            }

            Section {
                Toggle(isOn: $model.chord) {
                    Text("Clique esquerdo simultâneo")
                    Text("Mantenha o clique direito pressionado e toque o lado esquerdo com outro dedo. Solte o dedo para liberar o clique esquerdo.")
                }
            } header: {
                SectionTitle("Cliques combinados", symbol: "rectangle.split.2x1")
            }

            Section {
                Toggle(isOn: $model.pinchZoom) {
                    Text("Zoom com pinça")
                    Text("Aproxime ou afaste dois dedos para ampliar ou reduzir sob o cursor.")
                }
                Toggle(isOn: $model.rotate) {
                    Text("Rotação")
                    Text("Gire dois dedos, como um seletor circular. Funciona em Mapas, Fotos e Pré-Visualização.")
                }
            } header: {
                SectionTitle("Zoom e rotação", symbol: "arrow.up.left.and.arrow.down.right")
            }

            }
            if page == .pointer || page == .all {
                SpotlightSection()
            }
            if page == .general || page == .all {
            Section {
                Picker("Aparência", selection: $appearance) {
                    Text("Sistema").tag("system")
                    Text("Midnight").tag("midnight")
                    Text("Claro").tag("light")
                }
                Toggle("Ativado", isOn: $model.enabled)
                Toggle("Abrir ao iniciar sessão", isOn: $model.launchAtLogin)
            } header: {
                SectionTitle("Geral", symbol: "gearshape")
            }

            Section {
                HStack {
                    Link(destination: URL(string: "https://github.com/Gabriel2069/MagicClick")!) {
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
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            .id(page)
            .background(.ultraThinMaterial)
        }
        .background(OrbitBackdrop())
        .tint(Color(red: 0.46, green: 0.65, blue: 0.9))
        .preferredColorScheme(appearance == "midnight" ? .dark : (appearance == "light" ? .light : nil))
        .frame(minWidth: 760, idealWidth: 840, minHeight: 600, idealHeight: 740)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 9) {
                AppIconTile(size: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text("ORBIT").font(.system(size: 11, weight: .semibold)).tracking(2)
                    Text("Click").font(.title3.weight(.semibold))
                }
            }
            .padding(.bottom, 14)
            ForEach(OrbitPage.allCases, id: \.self) { item in
                Button {
                    model.cancelRecording()
                    page = item
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: item.symbol).frame(width: 20)
                        Text(item.title).font(.system(size: 13, weight: page == item ? .semibold : .regular))
                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 11).fill(page == item ? Color.accentColor.opacity(0.19) : Color.clear))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(page == item ? .isSelected : [])
            }
            Spacer()
            Label(model.mouseConnected ? "Conectado" : "Sem dispositivo", systemImage: model.mouseConnected ? "checkmark.circle" : "circle.dashed")
                .font(.caption).foregroundStyle(.secondary)
            Text("FAMÍLIA ORBIT").font(.system(size: 9, weight: .medium)).tracking(2).foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(width: 188)
        .background(.regularMaterial)
    }
}

/// Fades the content out under the transparent title bar, so it does not run into the window buttons.
private struct TitlebarFade: View {
    var body: some View {
        let background = Color(nsColor: .windowBackgroundColor)
        LinearGradient(stops: [.init(color: background, location: 0), .init(color: background, location: 0.5),
                               .init(color: background.opacity(0), location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .frame(height: 56)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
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
                AppIconTile(size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Orbit Click")
                        .font(.system(size: 28, weight: .semibold, design: .rounded))
                    Text("Gestos precisos. Controle natural.")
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
            .stroke(LinearGradient(colors: [Color(red: 0.67, green: 0.81, blue: 1), Color(red: 0.31, green: 0.46, blue: 0.67)], startPoint: .topLeading, endPoint: .bottomTrailing), style: StrokeStyle(lineWidth: size * 0.092, lineCap: .round, lineJoin: .round))
            .padding(size * 0.16)
            .frame(width: size, height: size)
            .background(RoundedRectangle(cornerRadius: size * 0.26).fill(Color(red: 0.07, green: 0.10, blue: 0.16)))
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
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: Live view

private struct LivePreview: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        HStack(alignment: .center, spacing: 28) {
            MouseDiagram(live: model.live, middleCount: model.fingerCount)
                .frame(width: 112, height: 196)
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
                    .foregroundStyle(.tertiary)
                Divider()
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .foregroundStyle(.yellow)
                    Text(model.lastAction ?? "Nenhum gesto registrado")
                        .font(.callout.weight(.semibold))
                        .id(model.lastActionID)
                        .transition(.push(from: .bottom))
                }
                .animation(.snappy, value: model.lastActionID)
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
            context.fill(body, with: .linearGradient(Gradient(colors: [Color(nsColor: .controlBackgroundColor), Color(red: 0.34, green: 0.45, blue: 0.61).opacity(0.55)]), startPoint: .zero, endPoint: CGPoint(x: size.width, y: size.height)))

            // Tint the halves; brighter while that side is pressed.
            var halves = context
            halves.clip(to: body)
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
            divider.move(to: CGPoint(x: half, y: 6))
            divider.addLine(to: CGPoint(x: half, y: size.height * 0.45))
            context.stroke(divider, with: .color(.secondary.opacity(0.4)), lineWidth: 1)
            context.stroke(body, with: .color(.secondary.opacity(0.5)), lineWidth: 1.5)

            // Join the two fingers, so the zoom or the turn is easy to see.
            if !live.gestures.isEmpty, live.touches.count == 2 {
                var link = Path()
                link.move(to: point(for: live.touches[0], in: size))
                link.addLine(to: point(for: live.touches[1], in: size))
                context.stroke(link, with: .color(.white.opacity(0.7)), style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
            }

            for touch in live.touches {
                let center = point(for: touch, in: size)
                let dot = Path(ellipseIn: CGRect(x: center.x - 12, y: center.y - 12, width: 24, height: 24))
                let color = color(for: touch)
                var glow = context
                glow.addFilter(.shadow(color: color.opacity(0.6), radius: 5))
                glow.fill(dot, with: .color(color))
                context.stroke(dot, with: .color(.white.opacity(0.85)), lineWidth: 2)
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
            context.draw(Text(label).font(.caption2.weight(.medium)).foregroundStyle(.secondary),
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
        context.fill(Path(roundedRect: rect, cornerRadius: rect.height / 2), with: .color(color))
        context.draw(label, at: center)
    }
}

// MARK: Spotlight

private struct SpotlightSection: View {
    @EnvironmentObject private var model: AppModel
    @State private var screens = NSScreen.screens

    var body: some View {
        Section {
            Toggle(isOn: $model.spotlightOn) {
                Text("Mostrar destaque")
                Text("Escureça a tela ao redor do cursor ou desenhe um anel para apresentações e gravações.")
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
                Text("Pulso ao clicar")
                Text("Um anel se expande a cada clique: azul para o esquerdo, laranja para o direito e roxo para o central.")
            }
            KeyRecorderRow(role: .spotlightToggle, title: "Atalho de ativação",
                           detail: "Alterne o destaque com uma tecla ou até três, como ⌃⌥S.")
            KeyRecorderRow(role: .spotlightHold, title: "Atalho temporário",
                           detail: "Mostre o destaque apenas enquanto mantiver o atalho pressionado.")
            KeyRecorderRow(role: .windowShot, title: "Atalho de captura",
                           detail: "Capture a janela sob o cursor com o destaque. Na primeira vez, autorize a gravação de tela.")
            ForEach(screens, id: \.self) { screen in
                Toggle(isOn: shows(screen)) {
                    Label(screen.localizedName, systemImage: "display")
                    Text("\(Int(screen.frame.width)) × \(Int(screen.frame.height)) pt")
                }
            }
        } header: {
            SectionTitle("Destaque", symbol: "light.max")
        } footer: {
            Text("Capturas e compartilhamentos de tela inteira incluem o destaque. O compartilhamento de uma janela isolada não o inclui.")
                .font(.caption)
                .foregroundStyle(.secondary)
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
                Text(text)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 52, alignment: .trailing)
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
                        .font(.body.weight(.medium))
                        .frame(minWidth: 140)
                }
                .buttonStyle(.bordered)
                .tint(isRecording ? .accentColor : nil)
                if key != nil, !isRecording {
                    Button {
                        model[keyPath: role.keyPath] = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(.secondary)
                    .help("Remover atalho")
                }
            }
            .disabled(!model.tapRunning)
        } label: {
            Text(title)
            Text(isRecording
                 ? "Pressione uma tecla ou até três em conjunto. Para modificadoras, pressione e solte. Esc cancela."
                 : detail)
        }
    }
}
