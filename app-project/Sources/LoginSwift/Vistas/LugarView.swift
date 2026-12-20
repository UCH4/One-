import SwiftUI

/// Campo para encontrar un lugar: dirección, barrio, nombre de la cancha, enlace de Google Maps o GPS.
struct BuscadorLugar: View {
    let sugerencia: String
    let cerca: Coordenada
    let elegir: (Lugar) -> Void
    @State private var texto: String = ""
    @State private var resultados: [Lugar] = []
    @State private var mensaje: String = ""
    /// Último texto buscado con el botón del teclado.
    @State private var pedidoEnviado: String = ""
    @State private var ocupado: Bool = false
    @State private var ubicando: Bool = false
    @State private var verLista: Bool = false
    @FocusState private var escribiendo: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Tema.tenue)
                    TextField(sugerencia, text: $texto, prompt: Text(sugerencia).foregroundStyle(Tema.tenue))
                        .textFieldStyle(.plain)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .focused($escribiendo)
                        .onSubmit { Task { await buscar(enviado: true) } }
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
            if ocupado || ubicando {
                Text(ubicando ? "Buscando tu ubicación..." : "Buscando...").font(.footnote).foregroundStyle(Tema.tenue)
            } else if !mensaje.isEmpty {
                Text(mensaje).font(.footnote).foregroundStyle(Tema.aviso)
            }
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
        .task(id: texto) {
            // Las localidades están en la app: salen al instante y sin conexión.
            resultados = locales(texto)
            mensaje = ""
            guard texto.trimmingCharacters(in: .whitespacesAndNewlines).count >= 4 else {
                ocupado = false
                return
            }
            try? await Task.sleep(nanoseconds: 600_000_000)
            if !Task.isCancelled { await buscar(enviado: false) }
        }
    }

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

    private func locales(_ pedido: String) -> [Lugar] {
        Localidades.buscar(pedido, maximo: 4).map { $0.lugar }
    }

    private func limpiar() {
        texto = ""
        resultados = []
        mensaje = ""
        pedidoEnviado = ""
        ocupado = false
        // Baja el teclado, que si no tapa el mapa y los botones.
        escribiendo = false
    }

    private func buscar(enviado: Bool) async {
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
            encontrados = locales(pedido) + encontrados
            if encontrados.isEmpty { problema = "No encontramos ese lugar. Probá con calle, altura y barrio." }
        } catch {
            logger.error("Falló la búsqueda de un lugar: \(error)")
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
            mensaje = ((error as? ProblemaUbicacion) ?? ProblemaUbicacion.noDisponible).texto
        }
    }
}

/// Buscador más mapa: se elige escribiendo, con el GPS o tocando el punto exacto.
struct SelectorLugar: View {
    @Binding var lugar: Lugar?
    let cerca: Coordenada
    let sugerencia: String
    let marcador: String
    /// Hace falta el punto justo: elegir una localidad solo acerca el mapa.
    var exacto: Bool = false
    @State private var foco: Coordenada? = nil
    @State private var llamado: Int = 0
    @State private var km: Double = 4.0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BuscadorLugar(sugerencia: sugerencia, cerca: cerca) { elegido in
                lugar = exacto && elegido.esZona ? nil : elegido
                km = elegido.esZona ? 4.0 : 0.8
                foco = elegido.punto
                llamado += 1
            }
            MapaView(
                puntos: puntos,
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

    private var puntos: [PuntoMapa] {
        guard let lugar else { return [] }
        return [PuntoMapa(id: "elegido", lugar: lugar.punto, texto: marcador, destacado: true)]
    }

    private var ayuda: String {
        guard let lugar else {
            return foco == nil ? "Buscá, usá tu ubicación o tocá el mapa." : "Ahora tocá el mapa justo donde queda."
        }
        let partes = [lugar.nombre, lugar.zona].filter { !$0.isEmpty }
        if partes.isEmpty { return "Punto marcado en el mapa." }
        let texto = partes.count == 2 && partes[0] == partes[1] ? partes[0] : partes.joined(separator: ", ")
        return "\(texto). Tocá el mapa para corregir el punto."
    }

    private func marcar(_ punto: Coordenada) {
        if foco == nil { foco = cerca }
        lugar = Lugar(nombre: "", detalle: "", zona: lugar?.zona ?? "", punto: punto)
        Task {
            let completo = await Ubicador.describir(punto)
            if lugar?.punto == punto { lugar = completo }
        }
    }
}

/// Ventana para elegir la zona del perfil.
struct ElegirZonaView: View {
    let actual: Lugar?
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
