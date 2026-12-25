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
/// En Android, Skip solo trae unos 50 símbolos: los que faltan se cambian por uno parecido o se dibujan a mano,
/// porque si no aparece un triángulo de advertencia.
struct Icono: View {
    let nombre: String
    let tamano: Double
    let color: Color

    var body: some View {
        if nombre == Icono.trofeo {
            Trofeo().fill(color).frame(width: tamano * 1.15, height: tamano * 1.15)
        } else if let tipo = Icono.dibujo(nombre) {
            Dibujo(tipo: tipo).fill(color).frame(width: tamano * 1.15, height: tamano * 1.15)
        } else {
            Image(systemName: Icono.paraEsteSistema(nombre)).font(.system(size: tamano)).foregroundStyle(color)
        }
    }

    /// En Android, los que no existen en Skip se dibujan a mano (ver Dibujo). En iPhone, nil: se usa el símbolo.
    static func dibujo(_ nombre: String) -> String? {
        #if SKIP
        let propios: Set<String> = ["sun.max.fill", "moon.stars.fill", "cloud.sun.fill", "cloud.moon.fill", "cloud.rain.fill", "lightbulb.fill", "ladybug.fill", "map.fill"]
        return propios.contains(nombre) ? nombre : nil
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
        case "dollarsign.circle.fill": return "star.fill"
        default: return nombre
        }
        #else
        return nombre
        #endif
    }

    /// Nombre que se usa en vez de "trophy.fill".
    static let trofeo = "trofeo"
}

/// Íconos dibujados a mano para Android, con el mismo estilo del trofeo: una sola tinta, en una grilla de 24 × 24.
struct Dibujo: Shape {
    let tipo: String

    func path(in rect: CGRect) -> Path {
        let lado = min(rect.width, rect.height)
        let escala = lado / 24.0
        let x0 = rect.midX - lado / 2.0
        let y0 = rect.midY - lado / 2.0
        var path = Path()
        // Pasa un punto de la grilla al espacio real.
        func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x0 + x * escala, y: y0 + y * escala) }
        func circulo(_ x: Double, _ y: Double, _ r: Double) {
            path.addEllipse(in: CGRect(x: x0 + (x - r) * escala, y: y0 + (y - r) * escala, width: r * 2.0 * escala, height: r * 2.0 * escala))
        }
        func caja(_ x: Double, _ y: Double, _ ancho: Double, _ alto: Double) {
            path.addRect(CGRect(x: x0 + x * escala, y: y0 + y * escala, width: ancho * escala, height: alto * escala))
        }
        func poligono(_ puntos: [CGPoint]) {
            guard let primero = puntos.first else { return }
            path.move(to: primero)
            for punto in puntos.dropFirst() { path.addLine(to: punto) }
            path.closeSubpath()
        }
        // Sol: círculo y ocho rayos.
        func sol(_ cx: Double, _ cy: Double, _ r: Double) {
            circulo(cx, cy, r)
            for k in 0..<8 {
                let a = Double(k) * Double.pi / 4.0
                let (c, s) = (cos(a), sin(a))
                let r1 = r * 1.5
                let r2 = r * 2.15
                let g = r * 0.22
                poligono([p(cx + c * r1 - s * g, cy + s * r1 + c * g), p(cx + c * r2 - s * g, cy + s * r2 + c * g),
                          p(cx + c * r2 + s * g, cy + s * r2 - c * g), p(cx + c * r1 + s * g, cy + s * r1 - c * g)])
            }
        }
        // Medialuna: borde de afuera redondo y borde de adentro más chato.
        func luna(_ cx: Double, _ cy: Double, _ r: Double) {
            let k = r * 0.5523
            path.move(to: p(cx, cy - r))
            path.addCurve(to: p(cx - r, cy), control1: p(cx - k, cy - r), control2: p(cx - r, cy - k))
            path.addCurve(to: p(cx, cy + r), control1: p(cx - r, cy + k), control2: p(cx - k, cy + r))
            path.addCurve(to: p(cx, cy - r), control1: p(cx - r * 0.35, cy + r * 0.55), control2: p(cx - r * 0.35, cy - r * 0.55))
            path.closeSubpath()
        }
        // Nube: tres círculos y una base plana. (dx, dy) la corre y e la agranda o achica.
        func nube(_ dx: Double, _ dy: Double, _ e: Double) {
            circulo(dx + 6.5 * e, dy + 15.5 * e, 3.5 * e)
            circulo(dx + 12.0 * e, dy + 12.0 * e, 5.0 * e)
            circulo(dx + 17.5 * e, dy + 15.0 * e, 4.0 * e)
            caja(dx + 6.5 * e, dy + 14.0 * e, 11.0 * e, 5.0 * e)
        }
        switch tipo {
        case "sun.max.fill":
            sol(12.0, 12.0, 4.6)
        case "moon.stars.fill":
            luna(13.0, 12.0, 9.0)
        case "cloud.sun.fill":
            sol(8.0, 8.0, 3.0)
            nube(2.5, 3.5, 0.85)
        case "cloud.moon.fill":
            luna(16.5, 7.0, 6.0)
        case "cloud.rain.fill":
            nube(0.0, -4.0, 1.0)
            for x in [7.5, 12.0, 16.5] {
                poligono([p(x, 17.0), p(x + 1.6, 17.0), p(x - 0.4, 22.0), p(x - 2.0, 22.0)])
            }
        case "lightbulb.fill":
            circulo(12.0, 9.0, 6.2)
            poligono([p(8.6, 12.5), p(15.4, 12.5), p(14.6, 17.0), p(9.4, 17.0)])
            caja(9.4, 17.8, 5.2, 1.6)
            caja(10.3, 20.0, 3.4, 1.6)
        case "ladybug.fill":
            path.addEllipse(in: CGRect(x: x0 + 6.0 * escala, y: y0 + 8.0 * escala, width: 12.0 * escala, height: 14.0 * escala))
            path.addEllipse(in: CGRect(x: x0 + 9.0 * escala, y: y0 + 3.5 * escala, width: 6.0 * escala, height: 5.5 * escala))
            for y in [10.5, 14.5, 18.5] {
                caja(2.5, y, 5.0, 1.4)
                caja(16.5, y, 5.0, 1.4)
            }
        case "map.fill":
            poligono([p(3.0, 5.0), p(9.0, 3.0), p(9.0, 19.0), p(3.0, 21.0)])
            poligono([p(10.0, 3.0), p(14.0, 5.0), p(14.0, 21.0), p(10.0, 19.0)])
            poligono([p(15.0, 5.0), p(21.0, 3.0), p(21.0, 19.0), p(15.0, 21.0)])
        default:
            circulo(12.0, 12.0, 8.0)
        }
        // La nube de noche lleva la luna atrás.
        if tipo == "cloud.moon.fill" { nube(-1.0, 4.0, 0.85) }
        return path
    }
}

/// Estrella de cinco puntas, dibujada (la misma en iPhone y Android).
struct Estrella: Shape {
    func path(in rect: CGRect) -> Path {
        var camino = Path()
        let centro = CGPoint(x: rect.midX, y: rect.midY)
        let afuera = min(rect.width, rect.height) / 2.0
        let adentro = afuera * 0.45
        for i in 0..<10 {
            let radio = i % 2 == 0 ? afuera : adentro
            let angulo = Double(i) * Double.pi / 5.0 - Double.pi / 2.0
            let punto = CGPoint(x: centro.x + radio * cos(angulo), y: centro.y + radio * sin(angulo))
            if i == 0 { camino.move(to: punto) } else { camino.addLine(to: punto) }
        }
        camino.closeSubpath()
        return camino
    }
}

/// "Tester fundador": la llevan los que se sumaron durante la beta.
struct InsigniaTester: View {
    var body: some View {
        HStack(spacing: 6) {
            Estrella().fill(Tema.barra).frame(width: 12, height: 12)
            Text("Tester fundador").font(.caption).fontWeight(.bold).foregroundStyle(Tema.barra)
        }
        .padding(.horizontal, 10)
        .frame(height: 24)
        .background(Tema.lima)
        .clipShape(Capsule())
        .accessibilityLabel("Tester fundador")
    }
}
