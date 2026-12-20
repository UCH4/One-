import SwiftUI

/// Perfil de quien pide sumarse a un partido propio.
struct SolicitanteView: View {
    let solicitudId: String
    @Environment(Tienda.self) var tienda

    var body: some View {
        ScrollView {
            if let solicitud = tienda.solicitud(solicitudId) {
                contenido(solicitud, jugador: tienda.jugador(solicitud.jugadorId))
            } else {
                Vacio(titulo: "Este pedido ya no existe", detalle: "El jugador lo retiró.")
            }
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Solicitud")
        .tituloChico()
    }

    private func contenido(_ solicitud: Solicitud, jugador: Jugador?) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(solicitud.jugadorNombre).font(Tema.titular(36))
                if let jugador {
                    Text(jugador.zona).foregroundStyle(Tema.tenue)
                }
            }
            if let jugador {
                if !jugador.presentacion.isEmpty { Text(jugador.presentacion) }
                VStack(alignment: .leading, spacing: 8) {
                    Text("De qué juega").font(.headline)
                    ForEach(Formato.allCases) { formato in
                        HStack {
                            Text(formato.nombre).foregroundStyle(Tema.tenue)
                            Spacer()
                            Text(jugador.puesto(formato)?.nombre ?? "No marcó").fontWeight(.semibold)
                        }
                    }
                    if let formato = tienda.partido(solicitud.partidoId)?.formato, let puesto = jugador.puesto(formato) {
                        CanchaView(formato: formato, elegida: puesto, soloLectura: true)
                    }
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Pide jugar de \(solicitud.posicion.nombre.lowercased())").font(.headline)
                if let partido = tienda.partido(solicitud.partidoId) {
                    Text("\(partido.direccion), \(Fechas.dia(partido.fecha)) \(Fechas.hora(partido.fecha))")
                        .foregroundStyle(Tema.tenue)
                }
            }
            switch solicitud.estado {
            case .pendiente: RespuestaView(solicitud: solicitud)
            case .aceptada: Text("Ya está en el partido").font(.headline).foregroundStyle(Tema.lima)
            case .rechazada: Text("Rechazaste este pedido").font(.headline).foregroundStyle(Tema.aviso)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(Color.white)
        .padding(20)
    }
}
