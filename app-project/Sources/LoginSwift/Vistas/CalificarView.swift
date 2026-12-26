import SwiftUI

/// En el detalle de un partido jugado: la lista de compañeros para calificar, hasta 48 horas después.
struct CalificarCompanerosView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @State private var elegido: Persona? = nil

    var body: some View {
        if tienda.puedoCalificar(partido) {
            let faltan = tienda.porCalificar(partido)
            VStack(alignment: .leading, spacing: 8) {
                Text("¿Cómo jugaron tus compañeros?").font(.headline)
                if faltan.isEmpty {
                    Text("Ya calificaste a todos. ¡Gracias!").font(.footnote).foregroundStyle(Tema.tenue)
                } else {
                    Text("Calificá ataque, defensa, pase, físico y actitud del 1 al 10. Es anónimo: cada uno ve solo su promedio.")
                        .font(.footnote).foregroundStyle(Tema.tenue)
                    ForEach(faltan, id: \.id) { persona in
                        Button { elegido = persona } label: {
                            HStack {
                                Text(persona.nombre).foregroundStyle(Color.white)
                                Spacer()
                                Text("Calificar").font(.subheadline).fontWeight(.semibold).foregroundStyle(Tema.lima)
                            }
                            .frame(minHeight: 40)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .task { await tienda.cargarMisCalificaciones(partido.id) }
            .sheet(item: $elegido) { persona in
                CalificarView(partido: partido, persona: persona)
            }
        }
    }
}

/// Las cinco notas de un compañero, de 1 a 10 de a 0,5, y hasta 3 etiquetas.
struct CalificarView: View {
    let partido: Partido
    let persona: Persona
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var cerrar
    @State private var ataque: Double = 6.0
    @State private var defensa: Double = 6.0
    @State private var pase: Double = 6.0
    @State private var fisico: Double = 6.0
    @State private var actitud: Double = 6.0
    @State private var etiquetas: [String] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(persona.nombre).font(Tema.titular(32))
                Text("Del 1 al 10. Sé justo: los promedios ayudan a armar equipos parejos.").font(.footnote).foregroundStyle(Tema.tenue)
                barra(.ataque, $ataque)
                barra(.defensa, $defensa)
                barra(.pase, $pase)
                barra(.fisico, $fisico)
                barra(.actitud, $actitud)
                Text("¿Algo más? (hasta 3)").font(.headline)
                ForEach(Calificacion.etiquetasPosibles, id: \.self) { etiqueta in
                    let marcada = etiquetas.contains(etiqueta)
                    Button {
                        if marcada { etiquetas.removeAll { $0 == etiqueta } } else if etiquetas.count < 3 { etiquetas.append(etiqueta) }
                    } label: {
                        HStack {
                            Text(etiqueta).foregroundStyle(Color.white)
                            Spacer()
                            Image(systemName: marcada ? "checkmark.circle.fill" : "circle").foregroundStyle(Tema.lima)
                        }
                        .frame(minHeight: 36)
                    }
                    .buttonStyle(.plain)
                }
                BotonPrincipal(texto: "Enviar") {
                    var medios: [String: Int] = [:]
                    medios[Aspecto.ataque.rawValue] = Int((ataque * 2.0).rounded())
                    medios[Aspecto.defensa.rawValue] = Int((defensa * 2.0).rounded())
                    medios[Aspecto.pase.rawValue] = Int((pase * 2.0).rounded())
                    medios[Aspecto.fisico.rawValue] = Int((fisico * 2.0).rounded())
                    medios[Aspecto.actitud.rawValue] = Int((actitud * 2.0).rounded())
                    tienda.calificar(partido.id, persona.id, medios: medios, etiquetas: etiquetas)
                    cerrar()
                }
                Text("Se califica una sola vez por compañero y partido.").font(.caption).foregroundStyle(Tema.tenue)
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo)
    }

    private func barra(_ aspecto: Aspecto, _ valor: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(aspecto.nombre).font(.headline)
                Spacer()
                Text(Notas.texto(valor.wrappedValue)).font(.headline).foregroundStyle(Tema.lima)
            }
            Text(aspecto.ayuda).font(.caption).foregroundStyle(Tema.tenue)
            Slider(value: valor, in: 1.0...10.0, step: 0.5).tint(Tema.lima)
        }
    }
}

/// Lo que dicen sus compañeros: los cinco promedios y las etiquetas más puestas.
struct NotasView: View {
    let jugadorId: String
    @Environment(Tienda.self) var tienda

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Lo que dicen sus compañeros").font(.headline)
            if let notas = tienda.notasPorJugador[jugadorId], notas.visible {
                HStack {
                    Text("General").fontWeight(.semibold)
                    Spacer()
                    Text(Notas.texto(notas.general)).font(Tema.titular(28)).foregroundStyle(Tema.lima)
                }
                ForEach(Aspecto.allCases) { aspecto in
                    let nota = notas.promedios[aspecto.rawValue] ?? 0.0
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(aspecto.nombre).font(.subheadline)
                            Spacer()
                            Text(Notas.texto(nota)).font(.subheadline).fontWeight(.bold)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Tema.linea)
                                Capsule().fill(Tema.lima).frame(width: geo.size.width * CGFloat(max(0.0, min(1.0, nota / 10.0))))
                            }
                        }
                        .frame(height: 6)
                    }
                }
                if !notas.mejoresEtiquetas.isEmpty {
                    Text(notas.mejoresEtiquetas.map { "\($0) ×\(notas.etiquetas[$0] ?? 0)" }.joined(separator: " · "))
                        .font(.footnote).foregroundStyle(Tema.tenue)
                }
                Text("Promedio de \(notas.cantidad) calificaciones.").font(.caption).foregroundStyle(Tema.tenue)
            } else {
                Text("Aparece cuando lo califiquen \(Calificacion.minimoParaMostrar) veces sus compañeros.").font(.footnote).foregroundStyle(Tema.tenue)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .task { await tienda.cargarNotas(jugadorId) }
    }
}
