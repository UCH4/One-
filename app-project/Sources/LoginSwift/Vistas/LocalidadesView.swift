import SwiftUI

/// Elegir una localidad: escribiendo su nombre o recorriendo la lista por partido.
struct LocalidadesView: View {
    // Función que recibe el lugar elegido.
    let elegir: (Lugar) -> Void
    // dismiss cierra esta ventana.
    @Environment(\.dismiss) var dismiss
    // Partido abierto. Vacío: muestra la lista de partidos.
    @State private var partido: String = ""
    // Lo que se escribe para achicar la lista.
    @State private var texto: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                // La misma ventana sirve para los dos pasos: elegir partido y elegir localidad.
                Text(partido.isEmpty ? "Elegí el partido" : partido).font(Tema.titular(28))
                Spacer()
                Button {
                    // En el primer paso cierra, y en el segundo vuelve al anterior.
                    if partido.isEmpty { dismiss() } else { abrir("") }
                } label: {
                    Text(partido.isEmpty ? "Cerrar" : "Volver").fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            CampoFiltro(sugerencia: partido.isEmpty ? "Escribí un partido o localidad" : "Escribí una localidad", texto: $texto)
            ScrollView {
                // LazyVStack crea las filas a medida que se ven: conviene en listas largas.
                LazyVStack(spacing: 0) {
                    if partido.isEmpty {
                        // Primer paso: partidos. Tocar uno muestra sus localidades.
                        ForEach(Localidades.partidos(con: texto), id: \.self) { nombre in
                            FilaLista(titulo: nombre, detalle: texto.isEmpty ? "" : "Ver sus localidades", icono: "chevron.right") { abrir(nombre) }
                        }
                        // Si escribió, también muestra las localidades de toda la provincia que coinciden.
                        ForEach(Localidades.buscar(texto, maximo: 40)) { localidad in
                            FilaLista(titulo: localidad.nombre, detalle: localidad.partido) { terminar(localidad) }
                        }
                    } else {
                        // Segundo paso: localidades. Tocar una la elige y cierra.
                        ForEach(Localidades.de(partido, con: texto)) { localidad in
                            FilaLista(titulo: localidad.nombre) { terminar(localidad) }
                        }
                    }
                    if sinResultados {
                        Vacio(titulo: "No hay ninguna con ese nombre", detalle: "Revisá cómo está escrito o probá con una más cercana.")
                    }
                }
            }
            // Cada lista arranca desde arriba.
            .id("\(partido)|\(texto)")
        }
        .foregroundStyle(Color.white)
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }

    // No coincide ningún partido ni localidad con lo escrito.
    private var sinResultados: Bool {
        if !partido.isEmpty { return Localidades.de(partido, con: texto).isEmpty }
        return Localidades.partidos(con: texto).isEmpty && Localidades.buscar(texto).isEmpty
    }

    // Entra a un partido, o vuelve a la lista si está vacío. Empieza sin texto.
    private func abrir(_ nombre: String) {
        cerrarTeclado()
        texto = ""
        partido = nombre
    }

    // Avisa la localidad elegida y cierra la ventana.
    private func terminar(_ localidad: Localidad) {
        cerrarTeclado()
        elegir(localidad.lugar)
        dismiss()
    }
}
