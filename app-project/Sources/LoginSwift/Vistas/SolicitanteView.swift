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
                HStack(spacing: 14) {
                    Avatar(uid: solicitud.jugadorId, nombre: solicitud.jugadorNombre, tamano: 64.0)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(solicitud.jugadorNombre).font(Tema.titular(36))
                        if jugador?.tester == true { InsigniaTester() }
                        if let jugador {
                            Text(jugador.zona).foregroundStyle(Tema.tenue)
                        }
                    }
                }
                MenuModeracion(usuarioId: solicitud.jugadorId, nombre: solicitud.jugadorNombre, contexto: "partido:\(solicitud.partidoId)", etiqueta: "Agregar de amigo, reportar o bloquear")
            }
            // Alquiler: si lo acepto, le debo lo que ofrecí.
            if solicitud.alquilado, let partido = tienda.partido(solicitud.partidoId), partido.pagoJugador > 0 {
                Text("Viene como alquilado: si lo aceptás, le pagás $\(partido.pagoJugador) por alias después del partido.")
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundStyle(Tema.barra)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AlquilerView.naranja)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            // Si cumple: bajas tarde y veces que no fue.
            if let reputacion = tienda.reputacion(solicitud.jugadorId) {
                FichaReputacion(reputacion: reputacion)
            }
            // Lo que pide, marcado en la cancha del formato del partido.
            let partido = tienda.partido(solicitud.partidoId)
            VStack(alignment: .leading, spacing: 8) {
                Text("Pide jugar de \(solicitud.posicion.nombre.lowercased())").font(.headline)
                if let partido {
                    Text("\(partido.formato.nombre) · \(partido.direccion), \(Fechas.dia(partido.fecha)) \(Fechas.hora(partido.fecha))")
                        .foregroundStyle(Tema.tenue)
                    CanchaView(formato: partido.formato, elegida: solicitud.posicion, soloLectura: true)
                }
            }
            if let jugador {
                if !jugador.presentacion.isEmpty { Text(jugador.presentacion) }
                VStack(alignment: .leading, spacing: 8) {
                    Text("En su perfil").font(.headline)
                    // Puesto preferido en cada formato; el del partido, resaltado.
                    ForEach(Formato.allCases) { formato in
                        let esEste = formato == partido?.formato
                        HStack {
                            Text(formato.nombre).foregroundStyle(esEste ? Color.white : Tema.tenue)
                            Spacer()
                            // ?? muestra ese texto si no eligió puesto.
                            Text(jugador.puesto(formato)?.nombre ?? "No marcó")
                                .fontWeight(.semibold)
                                .foregroundStyle(esEste ? Tema.lima : Color.white)
                        }
                    }
                    // Avisa si pide un puesto distinto al que suele jugar.
                    if let partido, let suyo = jugador.puesto(partido.formato), suyo != solicitud.posicion {
                        Text("En \(partido.formato.nombre) suele jugar de \(suyo.nombre.lowercased()), pero para este partido pide \(solicitud.posicion.nombre.lowercased()).")
                            .font(.footnote)
                            .foregroundStyle(Tema.tenue)
                    }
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
