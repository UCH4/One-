import SwiftUI
#if !SKIP && canImport(UIKit)
import UIKit
#endif

/// Equipo de la semana del barrio: los 5 que más jugaron en los últimos 7 días en mi municipio. Se comparte como imagen.
struct EquipoSemanaView: View {
    @Environment(Tienda.self) var tienda
    #if !SKIP && canImport(UIKit)
    @State private var imagen: URL? = nil
    #endif

    var body: some View {
        let equipo = tienda.equipoSemana
        let barrio = Ranking.municipio(tienda.perfil.zona)
        if !equipo.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Icono(nombre: Icono.trofeo, tamano: 18.0, color: Tema.lima)
                    Text("Equipo de la semana").font(.headline)
                    Spacer()
                    Text(barrio).font(.footnote).foregroundStyle(Tema.tenue)
                }
                ForEach(Array(equipo.enumerated()), id: \.element.id) { indice, fila in
                    HStack(spacing: 10) {
                        Text("\(indice + 1)").font(Tema.titular(20)).foregroundStyle(indice == 0 ? Tema.lima : Tema.tenue).frame(width: 22)
                        Avatar(uid: fila.id, nombre: fila.nombre, tamano: 36.0, version: fila.id == tienda.perfil.id ? tienda.versionFoto : 0.0, borde: indice == 0 ? Tema.lima : Tema.linea)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(fila.id == tienda.perfil.id ? "\(fila.nombre) (vos)" : fila.nombre).fontWeight(.semibold)
                            Text(fila.posicion?.nombre ?? "Organizador").font(.caption).foregroundStyle(Tema.tenue)
                        }
                        Spacer()
                        Text(fila.partidos == 1 ? "1 PJ" : "\(fila.partidos) PJ").font(.footnote).fontWeight(.bold).foregroundStyle(Tema.lima)
                    }
                    .onTapGesture { if fila.id != tienda.perfil.id { tienda.verJugador(fila.id, nombre: fila.nombre) } }
                }
                botonCompartir(equipo, barrio: barrio)
            }
            .padding(14)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    @ViewBuilder private func botonCompartir(_ equipo: [Puntaje], barrio: String) -> some View {
        #if SKIP
        BotonSecundario(texto: "Compartir el equipo") {
            compartirEquipoAndroid(barrio: barrio, nombres: equipo.map { $0.nombre }.joined(separator: "|"), detalles: equipo.map { EquipoSemanaView.detalle($0) }.joined(separator: "|"))
        }
        #elseif canImport(UIKit)
        if let imagen {
            ShareLink(item: imagen) {
                Text("Compartir el equipo").fontWeight(.semibold).foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity).frame(height: Tema.altoCampo)
                    .background(Tema.barra).clipShape(RoundedRectangle(cornerRadius: 12))
            }
        } else {
            ProgressView().onAppear { imagen = EquipoSemanaView.guardar(equipo, barrio: barrio) }
        }
        #endif
    }

    /// "Arquero · 3 PJ".
    static func detalle(_ fila: Puntaje) -> String {
        "\(fila.posicion?.nombre ?? "Organizador") · \(fila.partidos) PJ"
    }

    #if !SKIP && canImport(UIKit)
    @MainActor static func guardar(_ equipo: [Puntaje], barrio: String) -> URL? {
        let renderer = ImageRenderer(content: ImagenEquipo(equipo: equipo, barrio: barrio))
        renderer.scale = 3.0
        guard let datos = renderer.uiImage?.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("equipo-semana-one.png")
        try? datos.write(to: url)
        return url
    }
    #endif
}

#if !SKIP && canImport(UIKit)
/// La imagen que se comparte en iPhone (en Android la dibuja EquipoAndroid.kt).
private struct ImagenEquipo: View {
    let equipo: [Puntaje]
    let barrio: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("EQUIPO DE LA SEMANA").font(Tema.titular(30)).foregroundStyle(Tema.lima)
            Text(barrio.uppercased()).font(Tema.titular(22)).foregroundStyle(Color.white)
            Rectangle().fill(Tema.lima.opacity(0.5)).frame(height: 1)
            ForEach(Array(equipo.enumerated()), id: \.element.id) { indice, fila in
                HStack(spacing: 12) {
                    Text("\(indice + 1)").font(Tema.titular(28)).foregroundStyle(indice == 0 ? Tema.lima : Tema.tenue).frame(width: 30)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(fila.nombre).font(Tema.titular(22)).foregroundStyle(Color.white)
                        Text(EquipoSemanaView.detalle(fila)).font(.caption).foregroundStyle(Tema.tenue)
                    }
                }
            }
            Spacer(minLength: 6)
            Text("One · @ucha.lab").font(.caption2).foregroundStyle(Tema.tenue)
        }
        .padding(26)
        .frame(width: 320, height: 470, alignment: .topLeading)
        .background(LinearGradient(colors: [Tema.panel, Tema.fondo, Tema.barra], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .overlay(RoundedRectangle(cornerRadius: 26).stroke(Tema.lima, lineWidth: 3))
        .padding(30)
        .background(Tema.barra)
    }
}
#endif
