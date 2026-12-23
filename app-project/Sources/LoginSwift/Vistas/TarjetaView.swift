import SwiftUI
#if !SKIP && canImport(UIKit)
import UIKit
#endif

/// Tarjeta de jugador, estilo carta de fútbol: partidos, puesto, veces figura y reputación. Para compartir en historias.
struct TarjetaJugador: View {
    let nombre: String
    let puesto: String
    let jugados: Int
    let organizados: Int
    let figura: Int
    let reputacion: String
    var tester: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(jugados)").font(Tema.titular(72)).foregroundStyle(Tema.lima)
                    Text("PARTIDOS").font(.caption).fontWeight(.bold).foregroundStyle(Tema.tenue)
                }
                Spacer()
                Text(puesto).font(Tema.titular(38)).foregroundStyle(Color.white)
            }
            Text(iniciales)
                .font(Tema.titular(50))
                .foregroundStyle(Color.white)
                .frame(width: 126, height: 126)
                .background(Tema.panel)
                .clipShape(Circle())
                .overlay(Circle().stroke(Tema.lima, lineWidth: 3))
                .padding(.top, 16)
            Text(nombre.uppercased()).font(Tema.titular(32)).foregroundStyle(Color.white).lineLimit(1).padding(.top, 18)
            if tester { InsigniaTester().padding(.top, 6) }
            Rectangle().fill(Tema.linea).frame(height: 1).padding(.horizontal, 30).padding(.vertical, 14)
            HStack {
                dato("\(organizados)", "ORGANIZÓ")
                dato("\(figura)", "FIGURA")
            }
            if !reputacion.isEmpty {
                Text(reputacion).font(.footnote).foregroundStyle(Color.white).padding(.top, 10)
            }
            Spacer(minLength: 8)
            Text("One · @uchalabs").font(.caption2).foregroundStyle(Tema.tenue)
        }
        .padding(24)
        .frame(width: 320, height: 450)
        .background(Tema.fondo)
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .overlay(RoundedRectangle(cornerRadius: 26).stroke(Tema.lima, lineWidth: 3))
    }

    private var iniciales: String {
        nombre.split(separator: " ").prefix(2).map { String($0.prefix(1)) }.joined().uppercased()
    }

    private func dato(_ n: String, _ t: String) -> some View {
        VStack(spacing: 0) {
            Text(n).font(Tema.titular(36)).foregroundStyle(Tema.lima)
            Text(t).font(.caption2).fontWeight(.bold).foregroundStyle(Tema.tenue)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Pantalla de "Mi tarjeta": la muestra y la comparte como imagen.
struct MiTarjetaView: View {
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var cerrar
    #if !SKIP && canImport(UIKit)
    @State private var imagen: URL? = nil
    #endif

    var body: some View {
        let tarjeta = armar()
        NavigationStack {
            VStack(spacing: 22) {
                Spacer()
                tarjeta
                Text("Compartila en tus historias y etiquetá a @uchalabs.").font(.footnote).foregroundStyle(Tema.tenue)
                botonCompartir(tarjeta)
                Spacer()
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(Tema.barra, ignoresSafeAreaEdges: .all)
            .navigationTitle("Mi tarjeta")
            .tituloChico()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { cerrar() } }
            }
        }
        .task { await tienda.cargarEstadisticas() }
    }

    private func armar() -> TarjetaJugador {
        let e = tienda.estadisticas
        let puesto = e.puestoFavorito ?? tienda.perfil.puesto(.cinco)
        return TarjetaJugador(
            nombre: tienda.perfil.nombre,
            puesto: String((puesto?.nombre ?? "One").prefix(3)).uppercased(),
            jugados: e.jugados,
            organizados: e.organizados,
            figura: e.votosFigura,
            reputacion: tienda.reputacion(tienda.perfil.id)?.titulo ?? "",
            tester: tienda.perfil.tester == true
        )
    }

    @ViewBuilder private func botonCompartir(_ tarjeta: TarjetaJugador) -> some View {
        #if SKIP
        BotonPrincipal(texto: "Compartir") {
            compartirTarjetaAndroid(nombre: tarjeta.nombre, puesto: tarjeta.puesto, jugados: tarjeta.jugados, organizados: tarjeta.organizados, figura: tarjeta.figura, reputacion: tarjeta.reputacion, tester: tarjeta.tester)
        }
        #elseif canImport(UIKit)
        if let imagen {
            ShareLink(item: imagen) {
                Text("Compartir").fontWeight(.semibold).foregroundStyle(Tema.barra)
                    .frame(maxWidth: .infinity).frame(height: Tema.altoCampo)
                    .background(Tema.lima).clipShape(RoundedRectangle(cornerRadius: 12))
            }
        } else {
            ProgressView().onAppear { imagen = MiTarjetaView.guardar(tarjeta) }
        }
        #endif
    }

    #if !SKIP && canImport(UIKit)
    /// Pasa la tarjeta a una imagen PNG en un archivo temporal, para compartirla.
    @MainActor static func guardar(_ tarjeta: TarjetaJugador) -> URL? {
        let renderer = ImageRenderer(content: tarjeta.padding(30).background(Tema.barra))
        renderer.scale = 3.0
        guard let datos = renderer.uiImage?.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("tarjeta-one.png")
        try? datos.write(to: url)
        return url
    }
    #endif
}
