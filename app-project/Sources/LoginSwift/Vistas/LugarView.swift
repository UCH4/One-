import SwiftUI

/// Campo para encontrar un lugar: dirección, barrio, nombre de la cancha, enlace de Google Maps o GPS.
struct BuscadorLugar: View {
    // Texto gris de ejemplo.
    let sugerencia: String
    // Prioriza resultados cerca de este punto.
    let cerca: Coordenada
    // Qué hacer con el lugar elegido.
    let elegir: (Lugar) -> Void
    // Lo que se va escribiendo.
    @State private var texto: String = ""
    // Lugares encontrados.
    @State private var resultados: [Lugar] = []
    // Aviso cuando no encuentra nada.
    @State private var mensaje: String = ""
    /// Último texto buscado con el botón del teclado.
    @State private var pedidoEnviado: String = ""
    // Está buscando.
    @State private var ocupado: Bool = false
    // Está leyendo el GPS.
    @State private var ubicando: Bool = false
    // Ventana de partidos y localidades abierta.
    @State private var verLista: Bool = false
    // Dice si el teclado está abierto y permite cerrarlo.
    @FocusState private var escribiendo: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Fila con el campo y el botón de ubicación.
            HStack(spacing: 8) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Tema.tenue)
                    TextField(sugerencia, text: $texto, prompt: Text(sugerencia).foregroundStyle(Tema.tenue))
                        .textFieldStyle(.plain)
                        // Sin corrector: cambiaría los nombres de las calles.
                        .autocorrectionDisabled()
                        // La tecla del teclado dice "buscar".
                        .submitLabel(.search)
                        .focused($escribiendo)
                        .onSubmit { Task { await buscar(enviado: true) } }
                    // La cruz aparece cuando hay algo escrito.
                    if !texto.isEmpty {
                        Button {
                            limpiar()
                        } label: {
                            Image(systemName: "xmark").foregroundStyle(Tema.tenue).frame(width: 36, height: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Borrar búsqueda")
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: Tema.altoCampo)
                .background(Tema.panel)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                // Botón para usar el GPS.
                Button {
                    Task { await ubicarme() }
                } label: {
                    Image(systemName: "location.fill")
                        .foregroundStyle(Tema.barra)
                        .frame(width: Tema.altoCampo, height: Tema.altoCampo)
                        .background(Tema.lima)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .disabled(ubicando)
                .accessibilityLabel("Usar mi ubicación")
            }
            // Debajo va la espera o el aviso.
            if ocupado || ubicando {
                Text(ubicando ? "Buscando tu ubicación..." : "Buscando...").font(.footnote).foregroundStyle(Tema.tenue)
            } else if !mensaje.isEmpty {
                Text(mensaje).font(.footnote).foregroundStyle(Tema.aviso)
            }
            // La lista por partido se ofrece con el campo vacío.
            if resultados.isEmpty && texto.isEmpty {
                Button {
                    verLista = true
                } label: {
                    Text("Elegir por partido y localidad")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(Tema.lima)
                        .frame(minHeight: 36)
                }
                .buttonStyle(.plain)
            }
            if !resultados.isEmpty { lista }
        }
        .sheet(isPresented: $verLista) {
            LocalidadesView { lugar in
                limpiar()
                elegir(lugar)
            }
        }
        // Busca solo cuando la persona deja de escribir.
        // Arranca de nuevo con cada letra y cancela la anterior.
        .task(id: texto) {
            // Las localidades están en la app: salen al instante y sin conexión.
            resultados = locales(texto)
            mensaje = ""
            // Con menos de 4 letras no busca en internet.
            guard texto.trimmingCharacters(in: .whitespacesAndNewlines).count >= 4 else {
                ocupado = false
                return
            }
            // Espera 0,6 segundos.
            try? await Task.sleep(nanoseconds: 600_000_000)
            // Si siguió escribiendo, esta búsqueda se cancela.
            if !Task.isCancelled { await buscar(enviado: false) }
        }
    }

    // Lista de resultados.
    private var lista: some View {
        VStack(spacing: 0) {
            ForEach(resultados) { lugar in
                Button {
                    limpiar()
                    elegir(lugar)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lugar.nombre.isEmpty ? "Punto del enlace" : lugar.nombre).fontWeight(.semibold).lineLimit(1)
                        if !lugar.detalle.isEmpty {
                            Text(lugar.detalle).font(.footnote).foregroundStyle(Tema.tenue).lineLimit(1)
                        }
                    }
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: 52)
                    .padding(.horizontal, 14)
                    .tocableEntero()
                }
                .buttonStyle(.plain)
            }
        }
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // Localidades guardadas en la app que coinciden.
    private func locales(_ pedido: String) -> [Lugar] {
        Localidades.buscar(pedido, maximo: 4).map { $0.lugar }
    }

    // Deja el campo como al principio.
    private func limpiar() {
        texto = ""
        resultados = []
        mensaje = ""
        pedidoEnviado = ""
        ocupado = false
        // Baja el teclado, que si no tapa el mapa y los botones.
        escribiendo = false
    }

    // Busca el texto. enviado: lo pidió la persona con el teclado.
    private func buscar(enviado: Bool) async {
        // Guarda lo que se buscó, porque el texto puede cambiar mientras espera.
        let pedido = texto
        guard !pedido.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        if enviado {
            pedidoEnviado = pedido
        } else if pedidoEnviado == pedido {
            return
        }
        ocupado = true
        var encontrados: [Lugar] = []
        var problema = ""
        do {
            encontrados = try await Ubicador.buscar(pedido, cerca: cerca, enviado: enviado)
            // Primero las localidades y después lo que vino de internet.
            encontrados = locales(pedido) + encontrados
            if encontrados.isEmpty { problema = "No encontramos ese lugar. Probá con calle, altura y barrio." }
        } catch {
            logger.error("Falló la búsqueda de un lugar: \(error)")
            // Sin conexión, al menos muestra las localidades.
            encontrados = locales(pedido)
            problema = "No se pudo buscar. Revisá tu conexión."
        }
        // Si siguió escribiendo, esta respuesta ya es vieja: contesta la búsqueda siguiente.
        guard pedido == texto else { return }
        // La búsqueda automática no pisa la que pidió la persona, que es más completa.
        guard enviado || pedidoEnviado != pedido else { return }
        ocupado = false
        resultados = encontrados
        mensaje = enviado ? problema : ""
    }

    // Usa la ubicación del teléfono.
    private func ubicarme() async {
        ubicando = true
        mensaje = ""
        escribiendo = false
        do {
            let lugar = try await Ubicador.actual()
            ubicando = false
            limpiar()
            elegir(lugar)
        } catch {
            ubicando = false
            // Muestra el motivo, o uno general si no se conoce.
            mensaje = ((error as? ProblemaUbicacion) ?? ProblemaUbicacion.noDisponible).texto
        }
    }
}

/// Buscador más mapa: se elige escribiendo, con el GPS o tocando el punto exacto.
struct SelectorLugar: View {
    // Lugar elegido. Es de la pantalla que usa este selector.
    @Binding var lugar: Lugar?
    // Centro del mapa al empezar.
    let cerca: Coordenada
    let sugerencia: String
    // Texto del marcador.
    let marcador: String
    /// Hace falta el punto justo: elegir una localidad solo acerca el mapa.
    var exacto: Bool = false
    // Dónde se centra el mapa después de elegir.
    @State private var foco: Coordenada? = nil
    @State private var llamado: Int = 0
    // Cuánto se ve: 4 km para una localidad.
    @State private var km: Double = 4.0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BuscadorLugar(sugerencia: sugerencia, cerca: cerca) { elegido in
                // Con exacto, una localidad no alcanza: solo acerca el mapa.
                lugar = exacto && elegido.esZona ? nil : elegido
                km = elegido.esZona ? 4.0 : 0.8
                foco = elegido.punto
                llamado += 1
            }
            MapaView(
                puntos: puntos,
                // Usa el primero que tenga valor.
                centro: foco ?? lugar?.punto ?? cerca,
                km: km,
                llamado: llamado,
                alTocarMapa: { marcar($0) }
            )
            .frame(height: 230)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            Text(ayuda).font(.footnote).foregroundStyle(Tema.tenue)
        }
        // Deja fijo el mapa donde abrió, para que no salte al tocarlo.
        .onAppear { if foco == nil, let lugar { foco = lugar.punto } }
    }

    // El marcador, si ya se eligió un lugar.
    private var puntos: [PuntoMapa] {
        guard let lugar else { return [] }
        return [PuntoMapa(id: "elegido", lugar: lugar.punto, texto: marcador, destacado: true)]
    }

    // Ayuda debajo del mapa.
    private var ayuda: String {
        guard let lugar else {
            return foco == nil ? "Buscá, usá tu ubicación o tocá el mapa." : "Ahora tocá el mapa justo donde queda."
        }
        let partes = [lugar.nombre, lugar.zona].filter { !$0.isEmpty }
        if partes.isEmpty { return "Punto marcado en el mapa." }
        // No repite el nombre si es igual a la zona.
        let texto = partes.count == 2 && partes[0] == partes[1] ? partes[0] : partes.joined(separator: ", ")
        return "\(texto). Tocá el mapa para corregir el punto."
    }

    // Se tocó el mapa.
    private func marcar(_ punto: Coordenada) {
        if foco == nil { foco = cerca }
        // Marca el punto al instante, todavía sin dirección.
        lugar = Lugar(nombre: "", detalle: "", zona: lugar?.zona ?? "", punto: punto)
        Task {
            // Después averigua la dirección.
            let completo = await Ubicador.describir(punto)
            // Solo la usa si no se tocó otro punto mientras tanto.
            if lugar?.punto == punto { lugar = completo }
        }
    }
}

/// Ventana para elegir la zona del perfil.
struct ElegirZonaView: View {
    // Zona que ya tenía.
    let actual: Lugar?
    // Qué hacer con la nueva.
    let guardar: (Lugar) -> Void
    @Environment(\.dismiss) var dismiss
    @State private var lugar: Lugar? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("¿Por dónde jugás?").font(Tema.titular(32))
                Text("Los demás ven el barrio y un punto aproximado, nunca tu dirección.")
                    .font(.subheadline)
                    .foregroundStyle(Tema.tenue)
                SelectorLugar(lugar: $lugar, cerca: actual?.punto ?? Coordenada.inicial, sugerencia: "Barrio, ciudad o dirección", marcador: "Acá")
                // Se habilita al elegir un lugar.
                BotonPrincipal(texto: "Usar esta zona", activo: lugar != nil) {
                    if let lugar { guardar(lugar) }
                    dismiss()
                }
                BotonSecundario(texto: "Volver") { dismiss() }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }
}
