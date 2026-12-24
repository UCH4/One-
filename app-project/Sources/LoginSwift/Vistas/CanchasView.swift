import SwiftUI

/// Directorio de canchas de la zona que se mira en el mapa.
struct CanchasView: View {
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) private var cerrar
    @Environment(\.openURL) private var abrirEnlace

    var body: some View {
        let lista = tienda.canchas
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Canchas donde se juega cerca de \(tienda.filtros.lugar?.zona ?? tienda.perfil.zona), según los partidos que se arman en One.")
                        .font(.footnote).foregroundStyle(Tema.tenue)
                    if lista.isEmpty {
                        Vacio(titulo: "Todavía no hay canchas", detalle: "Cuando se armen partidos en la zona, sus canchas aparecen acá.")
                    }
                    ForEach(lista) { cancha in fila(cancha) }
                }
                .foregroundStyle(Color.white)
                .padding(16)
            }
            .background(Tema.fondo)
            .navigationTitle("Canchas")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Listo") { cerrar() } }
            }
        }
    }

    private func fila(_ cancha: Cancha) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if cancha.patrocinio != nil {
                Text("PATROCINADO").font(.caption2).fontWeight(.bold).foregroundStyle(Tema.barra)
                    .padding(.horizontal, 8).padding(.vertical, 3).background(Tema.lima).clipShape(Capsule())
            }
            Text(cancha.nombre).font(.headline)
            Text("\(cancha.zona.isEmpty ? "" : cancha.zona + " · ")a \(distancia(cancha))").font(.footnote).foregroundStyle(Tema.tenue)
            if let patrocinio = cancha.patrocinio, !patrocinio.texto.isEmpty {
                Text(patrocinio.texto).font(.footnote)
            }
            Text(resumen(cancha)).font(.footnote).fontWeight(.semibold).foregroundStyle(cancha.proximos > 0 ? Tema.lima : Tema.tenue)
            HStack(spacing: 10) {
                if cancha.proximos > 0 {
                    Button("Ver en el mapa") {
                        tienda.mirarEn(Lugar(nombre: cancha.nombre, detalle: "", zona: cancha.zona, punto: cancha.lugar))
                        cerrar()
                    }
                    .font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                }
                Spacer()
                if let patrocinio = cancha.patrocinio, let url = URL(string: patrocinio.enlace) {
                    Button("Reservar") {
                        tienda.tocoPatrocinio(patrocinio)
                        abrirEnlace(url)
                    }
                    .font(.footnote).fontWeight(.bold).foregroundStyle(Tema.barra)
                    .padding(.horizontal, 14).padding(.vertical, 8).background(Tema.lima).clipShape(Capsule())
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onAppear { if let patrocinio = cancha.patrocinio { tienda.vioPatrocinio(patrocinio) } }
    }

    private func distancia(_ cancha: Cancha) -> String {
        let km = tienda.centro.distancia(a: cancha.lugar)
        return km < 1.0 ? "\(Int(km * 1000.0)) m" : "\(Int(km.rounded())) km"
    }

    private func resumen(_ cancha: Cancha) -> String {
        if cancha.proximos > 0 { return cancha.proximos == 1 ? "1 partido próximo" : "\(cancha.proximos) partidos próximos" }
        if cancha.jugados > 0 { return cancha.jugados == 1 ? "Se jugó 1 partido" : "Se jugaron \(cancha.jugados) partidos" }
        return "Todavía sin partidos en One"
    }
}
