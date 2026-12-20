import SwiftUI

/// Elegir por qué puesto filtrar el mapa. Muestra solo los que existen en el formato elegido.
struct PosicionesView: View {
    // Formato del filtro. nil: todos los formatos.
    let formato: Formato?
    // Puesto que ya está elegido, si hay.
    let elegida: Posicion?
    // Función que recibe el puesto elegido, o nil para sacar el filtro.
    let elegir: (Posicion?) -> Void
    @Environment(\.dismiss) var dismiss
    // Lo que se va escribiendo.
    @State private var texto: String = ""

    var body: some View {
        // Se calcula de nuevo con cada letra.
        let posiciones = Posicion.buscar(texto, en: formato)
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(formato == nil ? "Posición" : "Posición en \(formato?.nombre ?? "")").font(Tema.titular(28))
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Text("Cerrar").fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            CampoFiltro(sugerencia: "Escribí una posición", texto: $texto)
            ScrollView {
                VStack(spacing: 0) {
                    // "Todas" aparece solo con el campo vacío.
                    if texto.isEmpty {
                        FilaLista(titulo: "Todas las posiciones", icono: elegida == nil ? "checkmark" : "") { terminar(nil) }
                    }
                    ForEach(posiciones) { posicion in
                        FilaLista(titulo: posicion.nombre, detalle: formato == nil ? posicion.formatos : "", icono: posicion == elegida ? "checkmark" : "") {
                            terminar(posicion)
                        }
                    }
                    if posiciones.isEmpty {
                        Vacio(titulo: "No hay ninguna posición así", detalle: "Probá con otra palabra.")
                    }
                }
            }
        }
        .foregroundStyle(Color.white)
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }

    // Avisa lo elegido y cierra la ventana.
    private func terminar(_ posicion: Posicion?) {
        cerrarTeclado()
        elegir(posicion)
        dismiss()
    }
}
