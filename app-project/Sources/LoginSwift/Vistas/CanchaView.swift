import SwiftUI

/// Elegir de qué jugás en cada formato.
struct PuestosView: View {
    // Puestos elegidos hasta ahora.
    let puestos: [String: String]
    // Qué hacer al tocar uno.
    let tocar: (Formato, Posicion) -> Void
    // Formato que se está mirando.
    @State private var formato: Formato = .cinco

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("¿De qué jugás?").font(.headline)
            HStack(spacing: 8) {
                // Una solapa por formato.
                ForEach(Formato.allCases) { opcion in
                    solapa(opcion)
                }
            }
            CanchaView(formato: formato, elegida: Puestos.leer(puestos, formato)) { tocar(formato, $0) }
            Text(ayuda).font(.footnote).foregroundStyle(Tema.tenue)
        }
    }

    // Texto de ayuda, según haya elegido o no.
    private var ayuda: String {
        if let puesto = Puestos.leer(puestos, formato) {
            return "En \(formato.nombre) jugás de \(puesto.nombre.lowercased()). Tocalo de nuevo para sacarlo."
        }
        return "Tocá tu puesto. Si no jugás \(formato.nombre), dejalo vacío."
    }

    // Botón de un formato, con el puesto elegido abajo.
    private func solapa(_ opcion: Formato) -> some View {
        Button {
            formato = opcion
        } label: {
            VStack(spacing: 1) {
                Text(opcion.nombre).font(.subheadline).fontWeight(.semibold)
                Text(Puestos.leer(puestos, opcion)?.corto ?? "Sin elegir").font(.caption)
            }
            .lineLimit(1)
            .foregroundStyle(formato == opcion ? Tema.barra : Color.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(formato == opcion ? Tema.lima : Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .seleccionado(formato == opcion)
    }
}

/// Cancha vista desde arriba, con los puestos del formato. Se ataca hacia arriba.
struct CanchaView: View {
    let formato: Formato
    // Puesto marcado, si hay.
    let elegida: Posicion?
    // true solo lo muestra, sin dejar cambiarlo.
    var soloLectura: Bool = false
    var elegir: (Posicion) -> Void = { _ in }

    var body: some View {
        // GeometryReader dice cuánto mide el espacio disponible.
        GeometryReader { geo in
            ZStack {
                VStack(spacing: 0) {
                    // Seis franjas de pasto. franja % 2 alterna los dos verdes.
                    ForEach(0..<6, id: \.self) { franja in
                        Rectangle().fill(franja % 2 == 0 ? Tema.cesped : Tema.cespedClaro)
                    }
                }
                // Líneas blancas encima del pasto.
                LineasCancha().stroke(Color.white.opacity(0.6), lineWidth: 2)
                // Ubica cada puesto según el tamaño de la cancha.
                ForEach(visibles) { posicion in
                    boton(posicion)
                        .position(x: geo.size.width * lugarX(posicion), y: geo.size.height * lugarY(posicion))
                }
            }
        }
        .frame(height: 320)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        // Si es de solo lectura, ignora los toques.
        .allowsHitTesting(!soloLectura)
    }

    // En solo lectura muestra un único puesto.
    private var visibles: [Posicion] {
        if soloLectura { return elegida == nil ? [] : [elegida!] }
        return formato.posiciones
    }

    // Botón de un puesto.
    private func boton(_ posicion: Posicion) -> some View {
        let activa = posicion == elegida
        return Button {
            elegir(posicion)
        } label: {
            Text(posicion.corto)
                .font(.footnote)
                .fontWeight(.semibold)
                .lineLimit(1)
                .foregroundStyle(activa ? Tema.barra : Color.white)
                .frame(width: 94, height: 44)
                .background(activa ? Tema.lima : Tema.fondo)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(activa ? Tema.lima : Color.white.opacity(0.85), lineWidth: 2))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(posicion.nombre)
        .seleccionado(activa)
    }

    // Posición a lo ancho: 0 es la izquierda y 1 la derecha.
    private func lugarX(_ posicion: Posicion) -> CGFloat {
        switch posicion {
        case .lateralIzquierdo, .volanteIzquierdo, .extremoIzquierdo: return 0.18
        case .lateralDerecho, .volanteDerecho, .extremoDerecho: return 0.82
        case .lateral, .volante, .ala: return 0.76
        case .central, .mediocampista: return formato == .siete ? 0.36 : 0.5
        default: return 0.5
        }
    }

    // Posición a lo alto: 0 es arriba (ataque) y 1 abajo (arco).
    private func lugarY(_ posicion: Posicion) -> CGFloat {
        switch posicion {
        case .arquero: return 0.90
        case .cierre, .defensor, .central, .lateral, .lateralDerecho, .lateralIzquierdo: return 0.71
        case .ala, .mediocampista, .volante, .volanteCentral, .volanteDerecho, .volanteIzquierdo: return formato == .once ? 0.52 : 0.46
        case .enganche: return 0.33
        case .pivot, .delantero, .extremoDerecho, .extremoIzquierdo: return 0.14
        }
    }
}

// Shape es un dibujo propio. rect es el espacio que tiene.
struct LineasCancha: Shape {
    func path(in rect: CGRect) -> Path {
        // Deja un margen de 10 alrededor.
        let borde = rect.insetBy(dx: 10.0, dy: 10.0)
        // Medidas de las áreas y del círculo central.
        let anchoArea = borde.width * 0.5
        let areaX = borde.midX - anchoArea / 2.0
        let radio = borde.height * 0.13
        var path = Path()
        // Borde de la cancha.
        path.addRect(borde)
        // Línea del medio.
        path.move(to: CGPoint(x: borde.minX, y: borde.midY))
        path.addLine(to: CGPoint(x: borde.maxX, y: borde.midY))
        // Las dos áreas.
        path.addRect(CGRect(x: areaX, y: borde.minY, width: anchoArea, height: 46.0))
        path.addRect(CGRect(x: areaX, y: borde.maxY - 46.0, width: anchoArea, height: 46.0))
        // Círculo central.
        path.addEllipse(in: CGRect(x: borde.midX - radio, y: borde.midY - radio, width: radio * 2.0, height: radio * 2.0))
        return path
    }
}
