import SwiftUI

/// Lo que hicieron mis amigos en las últimas 2 semanas, con reacciones. Se puede apagar en Configurar.
struct FeedView: View {
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !tienda.verFeed {
                Vacio(titulo: "Apagaste el feed", detalle: "Lo podés prender en Configurar → Feed de amigos.")
            } else if tienda.cargandoFeed {
                Esqueleto(filas: 4)
            } else if tienda.feed.isEmpty {
                Vacio(titulo: "Nada nuevo de tus amigos", detalle: "Acá vas a ver cuando arman un partido, se suman a uno o consiguen un logro.")
                BotonSecundario(texto: "Invitar amigos") { abrir(.amigos) }
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(tienda.feed) { actividad in
                        fila(actividad)
                    }
                }
            }
        }
        .task { await tienda.cargarFeed() }
    }

    private func fila(_ a: Actividad) -> some View {
        let mia: String = a.reacciones[tienda.perfil.id] ?? ""
        return VStack(alignment: .leading, spacing: 10) {
            Button {
                if a.partidoId.isEmpty {
                    abrir(.jugador(a.autorId, a.autorNombre))
                } else {
                    Task { @MainActor in if await tienda.traerParaAbrir(a.partidoId) { abrir(.detalle(a.partidoId)) } }
                }
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    Avatar(uid: a.autorId, nombre: a.autorNombre, tamano: 42.0)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(a.autorNombre).fontWeight(.bold).foregroundStyle(Color.white)
                        Text(a.texto).foregroundStyle(Color.white).multilineTextAlignment(.leading)
                        Text(Actividad.hace(a.fecha)).font(.caption).foregroundStyle(Tema.tenue)
                    }
                    Spacer()
                }
                .tocableEntero()
            }
            .buttonStyle(.plain)
            // Reacciones: tocás uno para ponerlo; de nuevo, para sacarlo.
            HStack(spacing: 6) {
                ForEach(Mensaje.emojis, id: \.self) { emoji in
                    let cuantos = a.reacciones.values.filter { $0 == emoji }.count
                    Button { tienda.reaccionar(emoji, a: a) } label: {
                        Text(cuantos > 0 ? "\(emoji) \(cuantos)" : emoji)
                            .font(.footnote)
                            .padding(.horizontal, 8)
                            .frame(height: 30)
                            .background(mia == emoji ? Tema.lima.opacity(0.35) : Tema.fondo)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .animation(.easeInOut(duration: 0.15), value: a.reacciones)
        }
        .padding(12)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
