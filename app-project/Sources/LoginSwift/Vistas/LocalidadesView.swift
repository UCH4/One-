import SwiftUI

/// Recorrer partidos y localidades sin escribir.
struct LocalidadesView: View {
    // Función que recibe el lugar elegido.
    let elegir: (Lugar) -> Void
    // dismiss cierra esta ventana.
    @Environment(\.dismiss) var dismiss
    // Partido abierto. Vacío: muestra la lista de partidos.
    @State private var partido: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                // La misma ventana sirve para los dos pasos: elegir partido y elegir localidad.
                Text(partido.isEmpty ? "Elegí el partido" : partido).font(Tema.titular(28))
                Spacer()
                Button {
                    // En el primer paso cierra, y en el segundo vuelve al anterior.
                    if partido.isEmpty { dismiss() } else { partido = "" }
                } label: {
                    Text(partido.isEmpty ? "Cerrar" : "Volver").fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            ScrollView {
                // LazyVStack crea las filas a medida que se ven: conviene en listas largas.
                LazyVStack(spacing: 0) {
                    if partido.isEmpty {
                        // Primer paso: partidos. Tocar uno muestra sus localidades.
                        ForEach(Localidades.partidos, id: \.self) { nombre in
                            fila(nombre, flecha: true) { partido = nombre }
                        }
                    } else {
                        // Segundo paso: localidades. Tocar una la elige y cierra.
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

    // Una fila de la lista. La flecha indica que hay otro paso.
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
