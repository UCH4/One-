import SwiftUI

// Segunda pestaña: el mapa.
struct BuscarView: View {
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    // Partido tocado en el mapa.
    @State private var elegidoId: String = ""
    // Abre el WhatsApp o la web de una cancha patrocinada.
    @Environment(\.openURL) private var abrirEnlace

    // Sube de a uno para pedirle al mapa que se vuelva a centrar.
    @State private var llamado: Int = 0

    // Ventana para elegir la posición abierta.
    @State private var verPosiciones: Bool = false
    @State private var verAlertas: Bool = false
    @State private var verCanchas: Bool = false
    @State private var verAyuda: Bool = false
    // Cartel de "falta uno cerca": sale una vez, solo con cuenta y donde hay avisos push.
    @State private var preguntarCerca: Bool = Cerca.disponible && !Cerca.activado && !Cerca.preguntado

    var body: some View {
        // Partidos que pasan los filtros, del más cercano al más lejano.
        let partidos = tienda.enMapa()
        // El tocado o, si no hay, el más cercano.
        // Si no tocó ninguno: primero uno de mis canchas favoritas, si hay.
        let elegido = partidos.first(where: { $0.id == elegidoId }) ?? partidos.first(where: { tienda.esFavorita($0) }) ?? partidos.first
        VStack(spacing: 0) {
            VStack(spacing: 10) {
                // Al elegir un lugar, el mapa va hasta ahí.
                BuscadorLugar(sugerencia: "Barrio, ciudad o dirección", cerca: tienda.centro) { lugar in
                    tienda.mirarEn(lugar)
                    elegidoId = ""
                    llamado += 1
                }
                filtros
                leyenda
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            if preguntarCerca && tienda.conCuenta && !tienda.esVisitante { cartelCerca }
            if let patrocinio = tienda.patrocinioCerca() { franjaPatrocinio(patrocinio) }
            MapaView(
                puntos: puntos(partidos, elegido: elegido),
                centro: tienda.centro,
                // Muestra el doble de la distancia elegida, para que entre todo el círculo.
                km: Double(tienda.perfil.radioKm) * 2.0,
                llamado: llamado,
                // El punto azul no es un partido: tocarlo no hace nada.
                alTocarPunto: { if $0 != "centro" { elegidoId = $0 } }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // Datos del partido elegido.
            panel(elegido, todos: partidos)
        }
        .foregroundStyle(Color.white)
        .background(Tema.fondo)
        .sheet(isPresented: $verAlertas) { AlertasView() }
        .sheet(isPresented: $verCanchas) { CanchasView() }
        .sheet(isPresented: $verAyuda) { AyudaMapaView() }
        .sheet(isPresented: $verPosiciones) {
            PosicionesView(formato: tienda.filtros.formato, elegida: tienda.filtros.posicion) { tienda.filtros.posicion = $0 }
        }
        // Al cerrarse la ventana, Android vuelve al buscador de atrás y abre el teclado: lo baja.
        .onChange(of: verPosiciones) {
            if !verPosiciones {
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 400_000_000)
                    cerrarTeclado()
                }
            }
        }
        // Al abrir, si ya compartió la ubicación, el mapa va a donde está.
        .task { await centrarEnMiUbicacion() }
    }

    // Convierte los partidos en marcadores.
    private func puntos(_ partidos: [Partido], elegido: Partido?) -> [PuntoMapa] {
        // El elegido va último para que quede arriba si se pisan.
        // Como mucho los 80 más cercanos: cada marcador pesa, y en Android cientos juntos trababan el mapa.
        let ordenados = partidos.filter { $0.id != elegido?.id }.prefix(80) + partidos.filter { $0.id == elegido?.id }
        // Primero el punto azul y después uno por partido, con su hora.
        return [PuntoMapa(id: "centro", lugar: tienda.centro, texto: "", destacado: false)] + ordenados.map {
            PuntoMapa(id: $0.id, lugar: $0.lugar, texto: Fechas.hora($0.fecha), destacado: $0.id == elegido?.id, propio: tienda.participo($0), cercania: tienda.cercania($0))
        }
    }

    /// Una vez por apertura de la app: si la ubicación ya está compartida y está lejos de su zona, centra el mapa ahí.
    private func centrarEnMiUbicacion() async {
        guard !tienda.centroEnGPS, tienda.filtros.lugar == nil else { return }
        tienda.centroEnGPS = true
        guard let punto = await Ubicador.siCompartida() else { return }
        // A menos de 300 m de su zona no hace falta mover nada.
        if punto.distancia(a: tienda.perfil.punto) < 0.3 { return }
        let lugar = await Ubicador.describir(punto, nombre: "Tu ubicación")
        // Si mientras tanto buscó otro lugar, no se lo pisa.
        guard tienda.filtros.lugar == nil else { return }
        tienda.mirarEn(lugar)
        elegidoId = ""
        llamado += 1
    }

    /// El botón ? (explica el mapa) y las alertas.
    private var leyenda: some View {
        HStack(spacing: 12) {
            Button { verAyuda = true } label: {
                HStack(spacing: 6) {
                    BotonAyuda()
                    Text("Cómo usar el mapa").font(.caption2).fontWeight(.bold).foregroundStyle(Tema.lima)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Cómo usar el mapa")
            Spacer()
            // Alertas guardadas: los avisos push por ahora llegan solo en Android.
            if Cerca.disponible && tienda.conCuenta {
                Button { verAlertas = true } label: {
                    HStack(spacing: 4) {
                        Icono(nombre: "bell.fill", tamano: 12.0, color: Tema.lima)
                        Text(tienda.alertas.isEmpty ? "Avisame" : "Alertas (\(tienda.alertas.count))").font(.caption2).fontWeight(.bold).foregroundStyle(Tema.lima)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }


    // Fila de filtros, que se desliza de costado.
    /// Una sola vez: si quiere que le avisemos cuando falta uno cerca.
    private var cartelCerca: some View {
        HStack(spacing: 10) {
            Icono(nombre: "bell.fill", tamano: 20.0, color: Tema.lima)
            VStack(alignment: .leading, spacing: 2) {
                Text("¿Te avisamos si falta uno cerca?").fontWeight(.semibold)
                Text("Cuando a alguien de tu zona le falta un jugador.").font(.footnote).foregroundStyle(Tema.tenue)
            }
            Spacer()
            Button("Ahora no") { responderCerca(false) }
                .font(.footnote)
                .foregroundStyle(Tema.tenue)
                .frame(minHeight: 44)
            Button("Sí") { responderCerca(true) }
                .fontWeight(.semibold)
                .foregroundStyle(Tema.lima)
                .frame(minWidth: 44, minHeight: 44)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(Tema.panel)
    }

    private func responderCerca(_ si: Bool) {
        Cerca.preguntado = true
        Cerca.activado = si
        preguntarCerca = false
        tienda.actualizarCerca()
    }

    private var filtros: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // "Mi puesto" aparece solo si elegí alguno.
                if !tienda.perfil.puestos.isEmpty {
                    Button {
                        // Prende o apaga el filtro.
                        tienda.filtros.paraMi = !tienda.filtros.paraMi
                    } label: {
                        chip("Mi puesto", activo: tienda.filtros.paraMi)
                    }
                    .buttonStyle(.plain)
                    .seleccionado(tienda.filtros.paraMi)
                }
                // Alquiler: partidos que pagan por jugar.
                Button {
                    tienda.filtros.alquiler = !tienda.filtros.alquiler
                } label: {
                    chip("Buscan refuerzo", activo: tienda.filtros.alquiler)
                }
                .buttonStyle(.plain)
                .seleccionado(tienda.filtros.alquiler)
                // Menu despliega opciones.
                Menu {
                    // nil saca el filtro.
                    Button("Todos los formatos") { tienda.filtrarFormato(nil) }
                    ForEach(Formato.allCases) { formato in
                        Button(formato.nombre) { tienda.filtrarFormato(formato) }
                    }
                } label: {
                    chip(tienda.filtros.formato?.nombre ?? "Formato", activo: tienda.filtros.formato != nil)
                }
                // Abre una ventana con buscador: en Fútbol 11 hay muchos puestos.
                Button {
                    verPosiciones = true
                } label: {
                    chip(tienda.filtros.posicion?.nombre ?? "Posición", activo: tienda.filtros.posicion != nil)
                }
                .buttonStyle(.plain)
                .seleccionado(tienda.filtros.posicion != nil)
                // El de horario junta día y hora.
                Menu {
                    Section("Día") {
                        ForEach(FiltroDia.allCases) { dia in
                            Button(dia.rawValue) { tienda.filtros.dia = dia }
                        }
                    }
                    Section("Horario") {
                        ForEach(FiltroFranja.allCases) { franja in
                            Button(franja.rawValue) { tienda.filtros.franja = franja }
                        }
                    }
                } label: {
                    chip(textoHorario, activo: tienda.filtros.dia != .cualquiera || tienda.filtros.franja != .cualquiera)
                }
                Menu {
                    Button("Todos los niveles") { tienda.filtros.nivel = nil }
                    ForEach(Nivel.allCases) { nivel in
                        Button(nivel.nombre) { tienda.filtros.nivel = nivel }
                    }
                } label: {
                    chip(tienda.filtros.nivel?.nombre ?? "Nivel", activo: tienda.filtros.nivel != nil)
                }
                Menu {
                    Button("Todos") { tienda.filtros.tipo = nil }
                    ForEach(TipoPartido.allCases) { tipo in
                        Button(tipo.nombre) { tienda.filtros.tipo = tipo }
                    }
                } label: {
                    chip(tienda.filtros.tipo?.nombre ?? "Quiénes juegan", activo: tienda.filtros.tipo != nil)
                }
                // Partidos de amigos: solo si tengo alguno.
                if !tienda.amigos.isEmpty {
                    Menu {
                        Button("Todos los partidos") { tienda.filtros.amigos = nil }
                        ForEach(FiltroAmigos.allCases) { opcion in
                            Button(opcion.rawValue) { tienda.filtros.amigos = opcion }
                        }
                    } label: {
                        chip(tienda.filtros.amigos?.rawValue ?? "Amigos", activo: tienda.filtros.amigos != nil)
                    }
                }
            }
        }
    }

    // Texto del botón de horario, según lo elegido.
    private var textoHorario: String {
        let dia = tienda.filtros.dia
        let franja = tienda.filtros.franja
        if dia != .cualquiera && franja != .cualquiera { return "Horario (2)" }
        if franja != .cualquiera { return franja.rawValue }
        if dia == .semana { return "7 días" }
        return dia == .cualquiera ? "Horario" : dia.rawValue
    }

    // Botón de filtro: lima si está en uso.
    private func chip(_ texto: String, activo: Bool) -> some View {
        Text(texto)
            .font(.subheadline)
            .fontWeight(.semibold)
            .lineLimit(1)
            .foregroundStyle(activo ? Tema.barra : Color.white)
            .padding(.horizontal, 12)
            .frame(height: 44)
            .background(activo ? Tema.lima : Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // Cancha patrocinada: una franja chica arriba del mapa, siempre marcada como "Patrocinado".
    private func franjaPatrocinio(_ patrocinio: Patrocinio) -> some View {
        HStack(spacing: 12) {
            Icono(nombre: "star.fill", tamano: 18.0, color: Tema.lima)
            VStack(alignment: .leading, spacing: 2) {
                Text("Patrocinado · \(patrocinio.nombre)").font(.footnote).fontWeight(.semibold).lineLimit(1)
                Text(patrocinio.texto.isEmpty ? patrocinio.direccion : patrocinio.texto).font(.caption).foregroundStyle(Tema.tenue).lineLimit(1)
            }
            Spacer()
            if let url = URL(string: patrocinio.enlace), !patrocinio.enlace.isEmpty {
                Button {
                    tienda.tocoPatrocinio(patrocinio)
                    abrirEnlace(url)
                } label: {
                    Text("Reservar").font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Tema.panel)
        .onAppear { tienda.vioPatrocinio(patrocinio) }
    }

    // Panel de abajo.
    @ViewBuilder private func panel(_ partido: Partido?, todos: [Partido]) -> some View {
        if let partido {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    if tienda.esFavorita(partido) { Icono(nombre: "star.fill", tamano: 18.0, color: Tema.dorado) }
                    Text(tienda.esMio(partido) ? "Tu partido" : tienda.titulo(partido)).font(Tema.titular(28)).lineLimit(1)
                    // Se paga o es gratis, de un vistazo.
                    if !partido.textoPago.isEmpty { EtiquetaPago(texto: partido.textoPago, gratis: partido.gratis) }
                    if !partido.textoAlquiler.isEmpty { EtiquetaAlquiler(texto: partido.textoAlquiler) }
                    Spacer()
                    Text(Fechas.hora(partido.fecha)).font(Tema.titular(28)).foregroundStyle(Tema.lima)
                }
                Text("\(Fechas.dia(partido.fecha)), \(partido.resumen), a \(textoDistancia(partido)) · \(partido.etiqueta)")
                    .font(.subheadline)
                    .foregroundStyle(Tema.tenue)
                BotonPrincipal(texto: "Ver partido") { abrir(.detalle(partido.id)) }
                HStack {
                    Text(cuenta(todos))
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                    Spacer()
                    Button("Canchas") { verCanchas = true }
                        .font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                }
            }
            .padding(18)
        } else {
            // Sin resultados, ofrece sacar los filtros.
            VStack(spacing: 0) {
                Vacio(titulo: "No hay partidos con esos filtros", detalle: "Probá con otro formato u otro horario.")
                BotonSecundario(texto: "Quitar filtros") {
                    // Los borra todos menos el lugar.
                    tienda.filtros = Filtros(lugar: tienda.filtros.lugar)
                }
            }
            .padding(18)
        }
    }

    // Texto "3 partidos en el mapa, 2 a menos de 5 km".
    private func cuenta(_ partidos: [Partido]) -> String {
        // Cuántos están dentro de mi distancia.
        let cerca = partidos.filter { tienda.distancia($0) <= Double(tienda.perfil.radioKm) }.count
        let total = partidos.count == 1 ? "1 partido en el mapa" : "\(partidos.count) partidos en el mapa"
        return "\(total), \(cerca) a menos de \(tienda.perfil.radioKm) km"
    }

    // Distancia para leer.
    private func textoDistancia(_ partido: Partido) -> String {
        let km = tienda.distancia(partido)
        // A menos de 1 km la muestra en metros, de a 100.
        if km < 1.0 { return "\(Int(km * 10.0) * 100) m" }
        // Con un decimal y coma: "3,9 km". % es el resto de dividir.
        let decimos = Int(km * 10.0)
        return "\(decimos / 10),\(decimos % 10) km"
    }
}
