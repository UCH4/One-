import SwiftUI

/// Recorrer partidos y localidades sin escribir.
struct LocalidadesView: View {
    let elegir: (Lugar) -> Void
    @Environment(\.dismiss) var dismiss
    @State private var partido: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(partido.isEmpty ? "Elegí el partido" : partido).font(Tema.titular(28))
                Spacer()
                Button {
                    if partido.isEmpty { dismiss() } else { partido = "" }
                } label: {
                    Text(partido.isEmpty ? "Cerrar" : "Volver").fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            ScrollView {
                LazyVStack(spacing: 0) {
                    if partido.isEmpty {
                        ForEach(Localidades.partidos, id: \.self) { nombre in
                            fila(nombre, flecha: true) { partido = nombre }
                        }
                    } else {
                        ForEach(Localidades.de(partido)) { localidad in
                            fila(localidad.nombre, flecha: false) {
                                elegir(localidad.lugar)
                                dismiss()
                            }
                        }
                    }
                }
            }
            // Cada lista arranca desde arriba.
            .id(partido)
        }
        .foregroundStyle(Color.white)
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }

    private func fila(_ nombre: String, flecha: Bool, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            VStack(spacing: 0) {
                HStack {
                    Text(nombre)
                    Spacer()
                    if flecha { Image(systemName: "chevron.right").foregroundStyle(Tema.tenue) }
                }
                .frame(minHeight: 50)
                Rectangle().fill(Tema.linea).frame(height: 1)
            }
            .tocableEntero()
        }
        .buttonStyle(.plain)
    }
}
