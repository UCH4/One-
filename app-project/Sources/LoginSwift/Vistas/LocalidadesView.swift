import SwiftUI

/// Elegir una localidad de cualquier lugar del país: escribiendo su nombre o recorriendo provincia → partido → localidad.
struct LocalidadesView: View {
    // Función que recibe el lugar elegido.
    let elegir: (Lugar) -> Void
    // dismiss cierra esta ventana.
    @Environment(\.dismiss) var dismiss
    // Provincia y partido abiertos. Vacíos: muestra el paso anterior.
    @State private var provincia: String = ""
    @State private var partido: String = ""
    // Lo que se escribe para achicar la lista.
    @State private var texto: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(titulo).font(Tema.titular(28)).lineLimit(1).minimumScaleFactor(0.6)
                Spacer()
                Button {
                    // En el primer paso cierra; si no, vuelve al anterior.
                    if provincia.isEmpty { dismiss() } else if partido.isEmpty { abrir("", "") } else { abrir(provincia, "") }
                } label: {
                    Text(provincia.isEmpty ? "Cerrar" : "Volver").fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            CampoFiltro(sugerencia: provincia.isEmpty ? "Escribí tu localidad o provincia" : partido.isEmpty ? "Escribí un partido o localidad" : "Escribí una localidad", texto: $texto)
            ScrollView {
                // LazyVStack crea las filas a medida que se ven: conviene en listas largas.
                LazyVStack(spacing: 0) {
                    if provincia.isEmpty {
                        ForEach(Localidades.provincias(con: texto), id: \.self) { nombre in
                            FilaLista(titulo: nombre, icono: "chevron.right") { abrir(nombre, "") }
                        }
                        // Si escribió, también muestra las localidades de todo el país que coinciden.
                        ForEach(Localidades.buscar(texto, maximo: 40)) { localidad in
                            FilaLista(titulo: localidad.nombre, detalle: "\(localidad.partido), \(localidad.provincia)") { terminar(localidad) }
                        }
                    } else if partido.isEmpty {
                        ForEach(Localidades.partidos(de: provincia, con: texto), id: \.self) { nombre in
                            FilaLista(titulo: nombre, detalle: texto.isEmpty ? "" : "Ver sus localidades", icono: "chevron.right") { abrir(provincia, nombre) }
                        }
                        if !texto.isEmpty {
                            ForEach(Localidades.buscar(texto, maximo: 200).filter { $0.provincia == provincia }.prefix(40)) { localidad in
                                FilaLista(titulo: localidad.nombre, detalle: localidad.partido) { terminar(localidad) }
                            }
                        }
                    } else {
                        ForEach(Localidades.de(partido, en: provincia, con: texto)) { localidad in
                            FilaLista(titulo: localidad.nombre) { terminar(localidad) }
                        }
                    }
                    if sinResultados {
                        Vacio(titulo: "No hay ninguna con ese nombre", detalle: "Revisá cómo está escrito o probá con una más cercana.")
                    }
                }
            }
            // Cada lista arranca desde arriba.
            .id("\(provincia)|\(partido)|\(texto)")
        }
        .foregroundStyle(Color.white)
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }

    private var titulo: String {
        provincia.isEmpty ? "Elegí la provincia" : partido.isEmpty ? provincia : partido
    }

    // No coincide nada con lo escrito.
    private var sinResultados: Bool {
        if !partido.isEmpty { return Localidades.de(partido, en: provincia, con: texto).isEmpty }
        if !provincia.isEmpty { return Localidades.partidos(de: provincia, con: texto).isEmpty && (texto.isEmpty || !Localidades.buscar(texto, maximo: 200).contains(where: { $0.provincia == provincia })) }
        return Localidades.provincias(con: texto).isEmpty && Localidades.buscar(texto).isEmpty
    }

    // Cambia de paso. Empieza sin texto.
    private func abrir(_ nuevaProvincia: String, _ nuevoPartido: String) {
        cerrarTeclado()
        texto = ""
        provincia = nuevaProvincia
        partido = nuevoPartido
    }

    // Avisa la localidad elegida y cierra la ventana.
    private func terminar(_ localidad: Localidad) {
        cerrarTeclado()
        elegir(localidad.lugar)
        dismiss()
    }
}
