import SwiftUI
import AppKit

enum OrbitPage: CaseIterable {
    case overview, gestures, pointer, general, all
    var title: String {
        switch self {
        case .overview: return "Visão geral"
        case .gestures: return "Gestos"
        case .pointer: return "Cursor"
        case .general: return "Ajustes"
        case .all: return "Todos"
        }
    }
    var symbol: String {
        switch self {
        case .overview: return "circle.grid.2x2"
        case .gestures: return "hand.tap"
        case .pointer: return "cursorarrow.rays"
        case .general: return "gearshape"
        case .all: return "list.bullet"
        }
    }
}

enum OrbitPreset: CaseIterable {
    case daily, precision, games
    var title: String {
        switch self {
        case .daily: return "Cotidiano"
        case .precision: return "Precisão"
        case .games: return "Jogos"
        }
    }
    var symbol: String {
        switch self {
        case .daily: return "circle.dotted"
        case .precision: return "scope"
        case .games: return "gamecontroller"
        }
    }
    var detail: String {
        switch self {
        case .daily: return "3 dedos, zoom, rotação e cliques combinados."
        case .precision: return "4 dedos, zoom e rotação, menos ativações acidentais."
        case .games: return "3 dedos e cliques combinados, sem zoom ou rotação."
        }
    }
    var fingers: Int { self == .precision ? 4 : 3 }
    var tap: Bool { false }
    var chord: Bool { self != .precision }
    var zoom: Bool { self != .games }
    var rotate: Bool { self != .games }
}

// A continuous orbital outline and an inner touch stroke, related to the Deck monogram.
struct OrbitMark: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let ox = rect.midX - side / 2, oy = rect.midY - side / 2
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: ox + x * side, y: oy + y * side)
        }
        var p = Path()
        p.move(to: point(0.18, 0.76))
        p.addCurve(to: point(0.16, 0.48), control1: point(0.14, 0.67), control2: point(0.16, 0.56))
        p.addCurve(to: point(0.50, 0.10), control1: point(0.16, 0.25), control2: point(0.30, 0.10))
        p.addCurve(to: point(0.84, 0.48), control1: point(0.70, 0.10), control2: point(0.84, 0.25))
        p.addCurve(to: point(0.50, 0.90), control1: point(0.84, 0.72), control2: point(0.70, 0.90))
        p.addLine(to: point(0.25, 0.90))
        p.move(to: point(0.50, 0.90))
        p.addLine(to: point(0.50, 0.43))
        p.move(to: point(0.50, 0.24))
        p.addLine(to: point(0.50, 0.27))
        return p
    }

    static func menuImage() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { rect in
            let shape = OrbitMark().path(in: rect.insetBy(dx: 1, dy: 1))
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.addPath(shape.cgPath)
            context.setStrokeColor(NSColor.black.cgColor)
            context.setLineWidth(2.0)
            context.setLineCap(.round)
            context.setLineJoin(.round)
            context.strokePath()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "Orbit Click"
        return image
    }
}

struct OrbitBackdrop: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        ZStack {
            LinearGradient(colors: scheme == .dark
                ? [Color(red: 0.047, green: 0.063, blue: 0.106), Color(red: 0.137, green: 0.208, blue: 0.302)]
                : [Color(red: 0.92, green: 0.95, blue: 0.99), Color(red: 0.79, green: 0.86, blue: 0.94)],
                startPoint: .topLeading, endPoint: .bottomTrailing)
            GeometryReader { geo in
                ForEach(0..<3) { i in
                    Ellipse().stroke(Color(red: 0.54, green: 0.69, blue: 0.87).opacity(0.12), lineWidth: 1)
                        .frame(width: geo.size.width * (1.15 + Double(i) * 0.18), height: geo.size.height * (0.7 + Double(i) * 0.13))
                        .rotationEffect(.degrees(-28))
                        .position(x: geo.size.width * 0.85, y: geo.size.height * 0.95)
                }
            }.clipped()
        }.allowsHitTesting(false).accessibilityHidden(true)
    }
}
