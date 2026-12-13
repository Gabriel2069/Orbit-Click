import SwiftUI

// Orbit Midnight · native SwiftUI, macOS 14+. Glass is confined to the visible settings window.
struct OrbitWindowBackdrop: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        ZStack {
            OrbitPalette.canvas(scheme)
            RadialGradient(colors: [OrbitPalette.accent(scheme).opacity(scheme == .dark ? 0.18 : 0.13), .clear],
                           center: .topTrailing, startRadius: 10, endRadius: 520)
            RadialGradient(colors: [Color(red: 0.22, green: 0.27, blue: 0.51).opacity(scheme == .dark ? 0.24 : 0.07), .clear],
                           center: .bottomLeading, startRadius: 0, endRadius: 480)
            LinearGradient(colors: [.clear, OrbitPalette.sidebar(scheme).opacity(0.38)],
                           startPoint: .top, endPoint: .bottomLeading)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

struct OrbitGlassSurface: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    var radius: CGFloat = 18
    var material = false
    var selected = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        ZStack {
            if material && !reduceTransparency {
                shape.fill(.regularMaterial)
            } else {
                shape.fill(OrbitPalette.panel(scheme))
            }
            shape.fill(LinearGradient(colors: [
                OrbitPalette.accent(scheme).opacity(selected ? 0.21 : (material ? 0.10 : 0.035)),
                OrbitPalette.canvas(scheme).opacity(material ? 0.58 : 0.13)
            ], startPoint: .topLeading, endPoint: .bottomTrailing))
            if material || selected {
                shape.fill(RadialGradient(colors: [
                    Color.white.opacity(scheme == .dark ? 0.095 : 0.32), .clear
                ], center: .topLeading, startRadius: 0, endRadius: 220))
                shape.inset(by: 1).strokeBorder(
                    LinearGradient(colors: [Color.white.opacity(scheme == .dark ? 0.12 : 0.65), .clear, Color.black.opacity(0.07)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            }
            shape.strokeBorder(LinearGradient(stops: [
                .init(color: selected ? OrbitPalette.accent(scheme).opacity(0.88) : OrbitPalette.edge(scheme).opacity(0.95), location: 0),
                .init(color: OrbitPalette.edge(scheme).opacity(0.42), location: 0.46),
                .init(color: OrbitPalette.edge(scheme).opacity(0.22), location: 0.70),
                .init(color: OrbitPalette.accent(scheme).opacity(selected ? 0.38 : 0.19), location: 1)
            ], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(material && scheme == .dark ? 0.20 : 0), radius: material ? 9 : 0, x: 0, y: 4)
        .accessibilityHidden(true)
    }
}

struct OrbitPanel<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let symbol: String
    let content: Content

    init(_ title: String, symbol: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.symbol = symbol
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                OrbitModuleIcon(symbol: symbol, size: 33)
                Text(title).font(.headline)
                Spacer()
            }
            Rectangle()
                .fill(LinearGradient(colors: [OrbitPalette.edge(scheme), OrbitPalette.edge(scheme).opacity(0.14)],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 17) { content }
                .font(.system(size: 13))
                .toggleStyle(.switch)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(17)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(OrbitGlassSurface(radius: 19))
    }
}

struct OrbitModuleIcon: View {
    @Environment(\.colorScheme) private var scheme
    let symbol: String
    let size: CGFloat
    var body: some View {
        ZStack {
            OrbitGlassSurface(radius: size * 0.29, selected: size >= 34)
            if size >= 44 {
                RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                    .fill(LinearGradient(colors: [Color.white.opacity(0.12), .clear, Color.black.opacity(0.10)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .padding(2)
            }
            Image(systemName: symbol)
                .font(.system(size: size * 0.47, weight: .medium))
                .foregroundStyle(LinearGradient(colors: [OrbitPalette.accent(scheme), OrbitPalette.accent(scheme).opacity(0.72)],
                                                startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: Color.black.opacity(size >= 44 && scheme == .dark ? 0.35 : 0), radius: 1, x: 0, y: 1)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct OrbitActionStyle: ButtonStyle {
    @Environment(\.colorScheme) private var scheme
    let prominent: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(prominent ? (scheme == .dark ? Color(red: 0.045, green: 0.08, blue: 0.14) : .white) : Color.primary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background {
                if prominent {
                    Capsule().fill(LinearGradient(colors: [OrbitPalette.accent(scheme), OrbitPalette.accent(scheme).opacity(0.77)], startPoint: .top, endPoint: .bottom))
                } else {
                    Capsule().fill(OrbitPalette.panel(scheme))
                }
            }
            .overlay(Capsule().strokeBorder(OrbitPalette.edge(scheme), lineWidth: 1))
            .modifier(OrbitHoverFeedback(radius: 30, pressed: configuration.isPressed, strong: prominent))
    }
}

// Finite, interaction-driven feedback; no repeating animation or polling.
enum OrbitMotion {
    static let hover = Animation.easeOut(duration: 0.16)
    static let press = Animation.easeOut(duration: 0.10)
    static let page = Animation.timingCurve(0.22, 0.72, 0.24, 1.0, duration: 0.26)
    static let selection = Animation.spring(response: 0.29, dampingFraction: 0.88)
}

struct OrbitHoverFeedback: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var enabled
    @State private var hovered = false
    let radius: CGFloat
    let pressed: Bool
    var strong = false

    func body(content: Content) -> some View {
        let active = hovered && enabled
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .overlay {
                shape.fill(LinearGradient(colors: [
                    Color.white.opacity(active ? (strong ? 0.17 : 0.09) : 0),
                    OrbitPalette.accent(scheme).opacity(active ? 0.035 : 0)
                ], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .overlay {
                shape.strokeBorder(OrbitPalette.accent(scheme).opacity(active ? (strong ? 0.75 : 0.46) : 0), lineWidth: 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .scaleEffect(reduceMotion ? 1 : (pressed ? 0.985 : 1))
            .opacity(pressed && enabled ? 0.86 : 1)
            .contentShape(shape)
            .onHover { inside in hovered = inside }
            .animation(reduceMotion ? nil : OrbitMotion.hover, value: active)
            .animation(reduceMotion ? nil : OrbitMotion.press, value: pressed)
    }
}

struct OrbitCardButtonStyle: ButtonStyle {
    let radius: CGFloat
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.modifier(OrbitHoverFeedback(radius: radius, pressed: configuration.isPressed))
    }
}

struct OrbitDeviceHalo: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        ZStack {
            Ellipse().fill(RadialGradient(colors: [OrbitPalette.accent(scheme).opacity(0.26), .clear], center: .center, startRadius: 8, endRadius: 112))
            Ellipse().fill(Color.black.opacity(scheme == .dark ? 0.25 : 0.09))
                .frame(width: 88, height: 22)
                .blur(radius: 8)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 8)
            Ellipse().strokeBorder(OrbitPalette.accent(scheme).opacity(0.24), lineWidth: 1)
                .rotationEffect(.degrees(-23))
            Ellipse().strokeBorder(OrbitPalette.accent(scheme).opacity(0.13), lineWidth: 1)
                .padding(8).rotationEffect(.degrees(25))
        }
        .accessibilityHidden(true)
    }
}

struct OrbitCursorIllustration: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let ring: Bool
    var ringColor: Color = .yellow
    var dimColor: Color = .black
    var dim: Double = 0.6
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15).fill(LinearGradient(colors: [OrbitPalette.sidebar(scheme), OrbitPalette.canvas(scheme)],
                                                                   startPoint: .topLeading, endPoint: .bottomTrailing))
            RoundedRectangle(cornerRadius: 11).strokeBorder(OrbitPalette.edge(scheme), lineWidth: 1).padding(7)
            VStack(alignment: .leading, spacing: 7) {
                ForEach(0..<4) { index in
                    Capsule().fill(OrbitPalette.accent(scheme).opacity(0.22))
                        .frame(width: index == 2 ? 56 : 82, height: 5)
                }
            }
            Canvas { context, size in
                guard !ring else { return }
                var mask = Path(CGRect(origin: .zero, size: size))
                mask.addEllipse(in: CGRect(x: size.width / 2 - 28, y: size.height / 2 - 28, width: 56, height: 56))
                context.fill(mask, with: .color(dimColor.opacity(dim)), style: FillStyle(eoFill: true))
            }
            .clipShape(RoundedRectangle(cornerRadius: 15))
            Circle().strokeBorder(ring ? ringColor : OrbitPalette.accent(scheme).opacity(0.65), lineWidth: ring ? 3 : 1)
                .frame(width: 56, height: 56)
            Image(systemName: "cursorarrow").font(.system(size: 23, weight: .semibold))
                .foregroundStyle(LinearGradient(colors: [Color.white, OrbitPalette.accent(scheme)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: Color.black.opacity(0.45), radius: 2, x: 1, y: 2)
                .offset(x: 3, y: 5)
        }
        .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(OrbitPalette.edge(scheme), lineWidth: 1))
        .animation(reduceMotion ? nil : OrbitMotion.hover, value: ring)
    }
}


// Native controls retain their bindings and accessibility; this wrapper only styles the readout.
struct OrbitValueBadge: View {
    @Environment(\.colorScheme) private var scheme
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .foregroundStyle(OrbitPalette.accent(scheme))
            .padding(.horizontal, 8).padding(.vertical, 5)
            .frame(minWidth: 60)
            .background(OrbitGlassSurface(radius: 8))
    }
}

struct OrbitShortcutButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var scheme
    let recording: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(recording ? OrbitPalette.accent(scheme) : Color.primary)
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(OrbitGlassSurface(radius: 9, selected: recording))
            .modifier(OrbitHoverFeedback(radius: 9, pressed: configuration.isPressed))
    }
}
