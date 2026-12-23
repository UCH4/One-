import SwiftUI

/// Perfil de quien pide sumarse a un partido propio.
struct SolicitanteView: View {
    // Qué pedido mostrar.
    let solicitudId: String
    @Environment(Tienda.self) var tienda

    var body: some View {
        ScrollView {
            // El jugador pudo retirar el pedido.
            if let solicitud = tienda.solicitud(solicitudId) {
                contenido(solicitud, jugador: tienda.jugador(solicitud.jugadorId))
            } else {
                Vacio(titulo: "Este pedido ya no existe", detalle: "El jugador lo retiró.")
            }
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Solicitud")
        .tituloChico()
        .task {
            if let solicitud = tienda.solicitud(solicitudId) { await tienda.cargarReputacion(solicitud.jugadorId) }
        }
    }

    // Jugador? porque el perfil puede tardar en llegar.
    private func contenido(_ solicitud: Solicitud, jugador: Jugador?) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(solicitud.jugadorNombre).font(Tema.titular(36))
                if let jugador {
                    Text(jugador.zona).foregroundStyle(Tema.tenue)
                }
                MenuModeracion(usuarioId: solicitud.jugadorId, nombre: solicitud.jugadorNombre, contexto: "partido:\(solicitud.partidoId)", etiqueta: "Agregar de amigo, reportar o bloquear")
            }
            // Si cumple: bajas tarde y veces que no fue.
            if let reputacion = tienda.reputacion(solicitud.jugadorId) {
                FichaReputacion(reputacion: reputacion)
            }
            if let jugador {
                if !jugador.presentacion.isEmpty { Text(jugador.presentacion) }
                VStack(alignment: .leading, spacing: 8) {
                    Text("De qué juega").font(.headline)
                    // Puesto en cada formato.
                    ForEach(Formato.allCases) { formato in
                        HStack {
                            Text(formato.nombre).foregroundStyle(Tema.tenue)
                            Spacer()
                            // ?? muestra ese texto si no eligió puesto.
                            Text(jugador.puesto(formato)?.nombre ?? "No marcó").fontWeight(.semibold)
                        }
                    }
                    // Dibuja su puesto en el formato de este partido.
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
            // Según el estado, muestra los botones o la respuesta que ya se dio.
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
