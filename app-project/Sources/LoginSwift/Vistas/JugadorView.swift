import SwiftUI

/// Perfil público de otro jugador: su carta, sus números, su reputación y sus logros.
struct JugadorView: View {
    let jugadorId: String
    var nombreConocido: String = ""
    @Environment(Tienda.self) var tienda

    var body: some View {
        let jugador = tienda.jugador(jugadorId)
        let nombre = jugador?.nombre ?? (nombreConocido.isEmpty ? "Jugador" : nombreConocido)
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    Avatar(uid: jugadorId, nombre: nombre, tamano: 64.0)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(nombre).font(Tema.titular(32))
                        if let jugador, !jugador.usuario.isEmpty { Text("@" + jugador.usuario).font(.subheadline).foregroundStyle(Tema.lima) }
                        if jugador?.tester == true { InsigniaTester() }
                        if let jugador, !jugador.zona.isEmpty { Text(jugador.zona).foregroundStyle(Tema.tenue) }
                    }
                    Spacer()
                }
                MenuModeracion(usuarioId: jugadorId, nombre: nombre, contexto: "perfil:\(jugadorId)", etiqueta: "Agregar de amigo, reportar o bloquear", conVerPerfil: false)
                if let jugador, !jugador.presentacion.isEmpty { Text(jugador.presentacion) }
                if let reputacion = tienda.reputacion(jugadorId) { FichaReputacion(reputacion: reputacion) }
                NotasView(jugadorId: jugadorId)
                if let e = tienda.estadisticasDe(jugadorId) {
                    contenido(e, nombre: nombre, jugador: jugador)
                } else {
                    HStack { Spacer(); ProgressView(); Spacer() }.padding(.vertical, 30)
                }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Perfil")
        .tituloChico()
        .task {
            await tienda.cargarFichaJugador(jugadorId)
            await tienda.cargarNotas(jugadorId)
        }
    }

    @ViewBuilder private func contenido(_ e: Estadisticas, nombre: String, jugador: Jugador?) -> some View {
        let puntos = tienda.reputacion(jugadorId)?.puntos ?? 0
        let puesto = e.puestoFavorito ?? jugador?.puesto(.cinco)
        HStack {
            Spacer()
            TarjetaJugador(
                nombre: nombre,
                puesto: String((puesto?.nombre ?? "One").prefix(3)).uppercased(),
                jugados: e.jugados,
                organizados: e.organizados,
                figura: e.votosFigura,
                carta: Carta.calcular(e, puntosFaltas: puntos),
                tester: jugador?.tester == true,
                uid: jugadorId,
                nota: tienda.notasPorJugador[jugadorId]?.textoCarta ?? ""
            )
            Spacer()
        }
        HStack(spacing: 8) {
            dato("\(e.jugados)", "jugados")
            dato("\(e.organizados)", "organizados")
            dato("\(e.votosFigura)", "veces figura")
        }
        if let favorito = e.puestoFavorito {
            Text("Donde más jugó: \(favorito.nombre.lowercased())").font(.footnote).foregroundStyle(Tema.tenue)
        }
        // Sus amigos son privados: ese logro no se muestra.
        let logros = Logros.calcular(e, amigos: 0, puntosFaltas: puntos).filter { $0.id != "barra" && $0.id != "embajador" }
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Logros").font(.headline)
                Spacer()
                Text("\(logros.filter { $0.completo }.count)/\(logros.count) · \(Logros.puntaje(logros)) pts")
                    .font(.footnote).fontWeight(.bold).foregroundStyle(Tema.lima)
            }
            let filas = Logros.enFilas(logros, de: 4)
            ForEach(0..<filas.count, id: \.self) { i in
                HStack(alignment: .top, spacing: 8) {
                    ForEach(filas[i]) { logro in
                        VStack(spacing: 4) {
                            AnilloLogro(logro: logro, tamano: 54.0)
                            Text(logro.nombre).font(.caption2).foregroundStyle(logro.completo ? Color.white : Tema.tenue)
                                .multilineTextAlignment(.center).lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .top)
                    }
                    ForEach(0..<(4 - filas[i].count), id: \.self) { _ in Color.clear.frame(height: 1.0).frame(maxWidth: .infinity) }
                }
            }
        }
        .padding(14)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        // Sus puestos en cada formato.
        if let jugador {
            VStack(alignment: .leading, spacing: 8) {
                Text("Juega de").font(.headline)
                ForEach(Formato.allCases) { formato in
                    HStack {
                        Text(formato.nombre).foregroundStyle(Tema.tenue)
                        Spacer()
                        Text(jugador.puesto(formato)?.nombre ?? "No marcó").fontWeight(.semibold)
                    }
                }
            }
        }
    }

    private func dato(_ numero: String, _ texto: String) -> some View {
        VStack(spacing: 2) {
            Text(numero).font(Tema.titular(26)).foregroundStyle(Tema.lima)
            Text(texto).font(.caption).foregroundStyle(Tema.tenue)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
