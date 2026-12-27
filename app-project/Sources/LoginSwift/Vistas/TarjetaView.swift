import SwiftUI
#if !SKIP && canImport(UIKit)
import UIKit
#endif

/// Tarjeta de jugador, estilo carta de videojuego de fútbol: media, puesto, nivel y cuatro números.
/// Para compartir en historias. En Android la imagen se dibuja igual en TarjetaAndroid.kt.
struct TarjetaJugador: View {
    let nombre: String
    let puesto: String
    let jugados: Int
    let organizados: Int
    let figura: Int
    let carta: Carta
    var tester: Bool = false
    /// Para mostrar su foto en el círculo. Sin cuenta, van las iniciales.
    var uid: String = ""
    var version: Double = 0.0
    /// La foto ya bajada: hace falta para la imagen que se comparte en iPhone (ImageRenderer no espera a AsyncImage).
    var foto: Data? = nil
    /// Lo que le pusieron sus compañeros: "NOTA 7,5 · Crack". Vacío si todavía no tiene.
    var nota: String = ""
    /// Premio por traer 3 amigos (logro Embajador): la carta pasa a dorada.
    var dorada: Bool = false

    /// Color del nivel: más brillante cuanto más alto. Dorada le gana a todo.
    private var acento: Color {
        if dorada { return Tema.dorado }
        switch carta.nivel {
        case .debut: return Tema.tenue
        case .titular: return Color.white
        case .crack: return Tema.lima
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(carta.media)").font(Tema.titular(72)).foregroundStyle(acento)
                    Text(puesto).font(Tema.titular(28)).foregroundStyle(Color.white)
                    Text("MEDIA").font(.caption2).fontWeight(.bold).foregroundStyle(Tema.tenue).padding(.top, 4)
                }
                Spacer()
                circulo
                    .frame(width: 128, height: 128)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(acento, lineWidth: 3))
            }
            Text(nombre.uppercased())
                .font(Tema.titular(32))
                .foregroundStyle(Color.white)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.top, 18)
            HStack(spacing: 8) {
                Text(carta.nivel.rawValue.uppercased())
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(Tema.barra)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(acento)
                    .clipShape(Capsule())
                if tester { InsigniaTester() }
            }
            .padding(.top, 8)
            Rectangle().fill(acento.opacity(0.5)).frame(height: 1).padding(.vertical, 16)
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    dato("\(jugados)", "PJ")
                    dato("\(figura)", "FIG")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: 10) {
                    dato("\(organizados)", "ORG")
                    dato("\(carta.rep)", "REP")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !nota.isEmpty {
                Text(nota)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(acento)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.top, 12)
            }
            Spacer(minLength: 8)
            Text("One · @ucha.lab").font(.caption2).foregroundStyle(Tema.tenue)
        }
        .padding(24)
        .frame(width: 320, height: 470)
        .background(LinearGradient(colors: [Tema.panel, Tema.fondo, Tema.barra], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .overlay(RoundedRectangle(cornerRadius: 26).stroke(acento, lineWidth: 3))
    }

    private var iniciales: String {
        nombre.split(separator: " ").prefix(2).map { String($0.prefix(1)) }.joined().uppercased()
    }

    /// Foto ya bajada, foto por internet o iniciales.
    @ViewBuilder private var circulo: some View {
        #if !SKIP && canImport(UIKit)
        if let foto, let imagen = UIImage(data: foto) {
            Image(uiImage: imagen).resizable().scaledToFill()
        } else {
            fotoOIniciales
        }
        #else
        fotoOIniciales
        #endif
    }

    @ViewBuilder private var fotoOIniciales: some View {
        if Fotos.tieneCuenta(uid) {
            AsyncImage(url: Fotos.direccion(uid, version: version)) { imagen in
                imagen.resizable().scaledToFill()
            } placeholder: {
                letras
            }
        } else {
            letras
        }
    }

    private var letras: some View {
        Text(iniciales)
            .font(Tema.titular(48))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Tema.panel)
    }

    private func dato(_ n: String, _ t: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(n).font(Tema.titular(34)).foregroundStyle(acento)
            Text(t).font(.caption).fontWeight(.bold).foregroundStyle(Tema.tenue)
        }
    }
}

/// Pantalla de "Mi tarjeta": la muestra y la comparte como imagen.
struct MiTarjetaView: View {
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var cerrar
    #if !SKIP && canImport(UIKit)
    @State private var imagen: URL? = nil
    #endif
    /// Mi foto bajada, para la imagen que se comparte.
    @State private var foto: Data? = nil
    @State private var fotoLista: Bool = false

    var body: some View {
        let tarjeta = armar()
        NavigationStack {
            VStack(spacing: 22) {
                Spacer()
                tarjeta
                Text("Compartila en tus historias y etiquetá a @ucha.lab.").font(.footnote).foregroundStyle(Tema.tenue)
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
        .task {
            await tienda.cargarEstadisticas()
            await tienda.cargarNotas(tienda.perfil.id)
            foto = await Fotos.bajar(tienda.perfil.id, version: tienda.versionFoto)
            fotoLista = true
            #if !SKIP && canImport(UIKit)
            imagen = MiTarjetaView.guardar(armar())
            #endif
        }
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
            carta: Carta.calcular(e, puntosFaltas: tienda.reputacion(tienda.perfil.id)?.puntos ?? 0),
            tester: tienda.perfil.tester == true,
            uid: tienda.perfil.id,
            version: tienda.versionFoto,
            foto: foto,
            nota: tienda.notasPorJugador[tienda.perfil.id]?.textoCarta ?? "",
            dorada: tienda.cartaDorada
        )
    }

    @ViewBuilder private func botonCompartir(_ tarjeta: TarjetaJugador) -> some View {
        #if SKIP
        BotonPrincipal(texto: fotoLista ? "Compartir" : "Preparando…", activo: fotoLista) {
            compartirTarjetaAndroid(nombre: tarjeta.nombre, puesto: tarjeta.puesto, jugados: tarjeta.jugados, organizados: tarjeta.organizados, figura: tarjeta.figura, media: tarjeta.carta.media, nivel: tarjeta.carta.nivel.rawValue, rep: tarjeta.carta.rep, tester: tarjeta.tester, foto: Fotos.archivoTemporal(foto), nota: tarjeta.nota, dorada: tarjeta.dorada)
        }
        #elseif canImport(UIKit)
        if let imagen {
            ShareLink(item: imagen) {
                Text("Compartir").fontWeight(.semibold).foregroundStyle(Tema.barra)
                    .frame(maxWidth: .infinity).frame(height: Tema.altoCampo)
                    .background(Tema.lima).clipShape(RoundedRectangle(cornerRadius: 12))
            }
        } else {
            // Se arma cuando termina de bajar la foto (ver .task).
            ProgressView()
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
