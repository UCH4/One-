import SwiftUI

/// El trofeo de Torneos, dibujado a mano para que se vea igual en iPhone y Android
/// (el símbolo del sistema no existe en Android). Está pensado en una grilla de 24 × 24.
struct Trofeo: Shape {
    func path(in rect: CGRect) -> Path {
        let lado = min(rect.width, rect.height)
        let escala = lado / 24.0
        let x0 = rect.midX - lado / 2.0
        let y0 = rect.midY - lado / 2.0
        // Pasa un punto de la grilla al espacio real.
        func p(_ x: Double, _ y: Double) -> CGPoint {
            CGPoint(x: x0 + x * escala, y: y0 + y * escala)
        }
        var path = Path()
        // La copa: borde recto arriba y fondo redondeado.
        path.move(to: p(5.5, 2.5))
        path.addLine(to: p(18.5, 2.5))
        path.addLine(to: p(18.5, 8.5))
        path.addQuadCurve(to: p(12.0, 15.0), control: p(18.5, 15.0))
        path.addQuadCurve(to: p(5.5, 8.5), control: p(5.5, 15.0))
        path.closeSubpath()
        // Las dos asas, una a cada lado.
        for lado in [1.0, -1.0] {
            // x espejado para el asa derecha.
            func q(_ x: Double, _ y: Double) -> CGPoint { lado > 0.0 ? p(x, y) : p(24.0 - x, y) }
            path.move(to: q(6.0, 4.0))
            path.addCurve(to: q(9.0, 12.6), control1: q(0.5, 4.0), control2: q(1.0, 11.5))
            path.addLine(to: q(9.5, 11.0))
            path.addCurve(to: q(6.0, 6.0), control1: q(3.4, 10.2), control2: q(3.0, 6.0))
            path.closeSubpath()
        }
        // El pie y la base.
        path.addRect(CGRect(origin: p(10.6, 14.0), size: CGSize(width: 2.8 * escala, height: 4.0 * escala)))
        path.addRect(CGRect(origin: p(8.0, 17.5), size: CGSize(width: 8.0 * escala, height: 2.0 * escala)))
        path.addRect(CGRect(origin: p(6.5, 19.5), size: CGSize(width: 11.0 * escala, height: 2.5 * escala)))
        return path
    }
}

/// Un ícono de la app: el trofeo propio o un símbolo del sistema.
/// En Android, Skip solo trae unos 50 símbolos: los que faltan se cambian por uno parecido o por un emoji,
/// porque si no aparece un triángulo de advertencia.
struct Icono: View {
    let nombre: String
    let tamano: Double
    let color: Color

    var body: some View {
        if nombre == Icono.trofeo {
            Trofeo().fill(color).frame(width: tamano * 1.15, height: tamano * 1.15)
        } else if let emoji = Icono.emoji(nombre) {
            Text(emoji).font(.system(size: tamano))
        } else {
            Image(systemName: Icono.paraEsteSistema(nombre)).font(.system(size: tamano)).foregroundStyle(color)
        }
    }

    /// En Android, los del clima van como emoji. En iPhone, nil: se usa el símbolo.
    static func emoji(_ nombre: String) -> String? {
        #if SKIP
        switch nombre {
        case "sun.max.fill": return "☀️"
        case "moon.stars.fill": return "🌙"
        case "cloud.sun.fill": return "⛅"
        case "cloud.moon.fill": return "☁️"
        case "cloud.rain.fill": return "🌧️"
        case "lightbulb.fill": return "💡"
        case "ladybug.fill": return "🐞"
        case "map.fill": return "🗺️"
        default: return nil
        }
        #else
        return nil
        #endif
    }

    /// En Android, el símbolo parecido que sí existe.
    static func paraEsteSistema(_ nombre: String) -> String {
        #if SKIP
        switch nombre {
        case "person.2.fill": return "person.crop.circle.fill"
        case "bubble.left.fill": return "message"
        case "checkmark.seal.fill": return "checkmark.circle.fill"
        case "exclamationmark.bubble.fill": return "exclamationmark.bubble"
        default: return nombre
        }
        #else
        return nombre
        #endif
    }

    /// Nombre que se usa en vez de "trophy.fill".
    static let trofeo = "trofeo"
}
