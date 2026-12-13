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
    var shortDetail: String {
        switch self {
        case .daily: return "3 dedos · zoom e rotação"
        case .precision: return "4 dedos · controle fino"
        case .games: return "3 dedos · sem zoom ou giro"
        }
    }
    var fingers: Int { self == .precision ? 4 : 3 }
    var tap: Bool { false }
    var chord: Bool { self != .precision }
    var zoom: Bool { self != .games }
    var rotate: Bool { self != .games }
}

// Closed Magic Mouse silhouette with an orbital touch seam and central stroke.
struct OrbitMark: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let ox = rect.midX - side / 2, oy = rect.midY - side / 2
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: ox + x * side, y: oy + y * side)
        }
        var p = Path()
        p.move(to: point(0.50, 0.09))
        p.addCurve(to: point(0.80, 0.39), control1: point(0.69, 0.09), control2: point(0.80, 0.20))
        p.addLine(to: point(0.80, 0.60))
        p.addCurve(to: point(0.50, 0.91), control1: point(0.80, 0.80), control2: point(0.68, 0.91))
        p.addCurve(to: point(0.20, 0.60), control1: point(0.32, 0.91), control2: point(0.20, 0.80))
        p.addLine(to: point(0.20, 0.39))
        p.addCurve(to: point(0.50, 0.09), control1: point(0.20, 0.20), control2: point(0.31, 0.09))
        p.closeSubpath()
        p.move(to: point(0.23, 0.43))
        p.addCurve(to: point(0.77, 0.39), control1: point(0.41, 0.48), control2: point(0.63, 0.46))
        p.move(to: point(0.50, 0.19))
        p.addLine(to: point(0.50, 0.36))
        return p
    }

    static func menuImage() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { rect in
            let shape = OrbitMark().path(in: rect.insetBy(dx: 1, dy: 1))
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.addPath(shape.cgPath)
            context.setStrokeColor(NSColor.black.cgColor)
            context.setLineWidth(1.7)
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

enum OrbitPalette {
    static func canvas(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.047, green: 0.063, blue: 0.106) : Color(red: 0.94, green: 0.96, blue: 0.98)
    }
    static func sidebar(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.063, green: 0.094, blue: 0.149) : Color(red: 0.89, green: 0.92, blue: 0.96)
    }
    static func accent(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.655, green: 0.788, blue: 0.965) : Color(red: 0.18, green: 0.35, blue: 0.57)
    }
    static func panel(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.09, green: 0.13, blue: 0.19) : Color(red: 0.98, green: 0.985, blue: 0.995)
    }
    static func edge(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.65, green: 0.79, blue: 0.96).opacity(0.27) : Color(red: 0.24, green: 0.39, blue: 0.57).opacity(0.25)
    }

}
