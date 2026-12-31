import SwiftUI

// Primera pestaña: mi perfil y mis partidos.
struct PerfilView: View {
    // Función que abre otra pantalla. La pasa RaizView.
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    // 0 es "Me uní" y 1 es "Creé".
    @State private var solapa: Int = 0

    @State private var viendoTarjeta: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Nombre y zona a la izquierda, configuración a la derecha.
                HStack(spacing: 14) {
                    if tienda.conCuenta {
                        Avatar(uid: tienda.perfil.id, nombre: tienda.perfil.nombre, tamano: 64.0, version: tienda.versionFoto)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tienda.perfil.nombre).font(Tema.titular(36))
                        if tienda.perfil.tester == true { InsigniaTester() }
                        Text("\(tienda.perfil.zona), hasta \(tienda.perfil.radioKm) km")
                            .foregroundStyle(Tema.tenue)
                        // Cómo te ven los organizadores.
                        if let reputacion = tienda.reputacion(tienda.perfil.id) {
                            Text(reputacion.titulo).font(.footnote).fontWeight(.semibold).foregroundStyle(reputacion.buena ? Tema.lima : Tema.aviso)
                        }
                    }
                    Spacer()
                    // Amigos: código, invitar y lista.
                    Button {
                        abrir(.amigos)
                    } label: {
                        Icono(nombre: "person.2.fill", tamano: 20.0, color: Color.white)
                            .frame(width: 46, height: 46)
                            .background(Tema.panel)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Amigos")
                    Button {
                        abrir(.ajustes)
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 46, height: 46)
                            .background(Tema.panel)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Configurar perfil")
                }
                // Mis números y mi tarjeta para compartir.
                EstadisticasView()
                BotonSecundario(texto: "Ver mi tarjeta de jugador") { viendoTarjeta = true }
                InvitarPremioView()
                ResumenLogros()
                ResumenMesView()
                // Lo que me pusieron mis compañeros.
                NotasView(jugadorId: tienda.perfil.id)
                // La cancha para elegir puesto. Se guarda al tocar.
                PuestosView(puestos: tienda.perfil.puestos) { tienda.tocarPuesto($0, $1) }
                // Las solapas muestran cuántos hay de cada uno.
                Solapas(nombres: ["Me uní (\(tienda.unidos.count))", "Creé (\(tienda.creados.count))", "Historial"], elegida: $solapa)
                lista
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo)
        // Lo que viene de internet, como mucho una vez por minuto (antes se pedía cada vez que se abría el perfil).
        .task { await tienda.refrescarPerfil() }
        .sheet(isPresented: $viendoTarjeta) { MiTarjetaView() }
    }

    // Lista según la solapa elegida.
    private var partidos: [Partido] {
        solapa == 0 ? tienda.unidos : tienda.creados
    }

    // Muestra un mensaje si está vacía, o una tarjeta por partido.
    @ViewBuilder private var lista: some View {
        if solapa == 2 {
            historial
        } else if partidos.isEmpty {
            Vacio(
                titulo: solapa == 0 ? "Todavía no te uniste a ninguno" : "Todavía no creaste partidos",
                detalle: solapa == 0 ? "Buscá uno cerca en la pestaña Mapa." : "Armá el primero en la pestaña Crear."
            )
        } else {
            VStack(spacing: 10) {
                ForEach(partidos) { partido in
                    Button {
                        // Al tocarla abre el detalle.
                        abrir(.detalle(partido.id))
                    } label: {
                        FilaPartido(partido: partido, titulo: partido.direccion, estado: estado(partido))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // Los partidos ya jugados, con su resultado.
    @ViewBuilder private var historial: some View {
        if tienda.historial.isEmpty {
            Vacio(titulo: "Todavía no jugaste", detalle: "Cuando juegues, acá queda cada partido con su resultado, los goles y la cancha.")
        } else {
            let todos = tienda.historial
            VStack(spacing: 10) {
                // Los 20 más nuevos; el resto, al tocar "Ver más" (dibujar cientos juntos trababa Android).
                ForEach(Array(todos.prefix(historialVisible))) { partido in
                    Button {
                        abrir(.detalle(partido.id))
                    } label: {
                        FilaHistorial(partido: partido)
                    }
                    .buttonStyle(.plain)
                }
                if todos.count > historialVisible {
                    BotonSecundario(texto: "Ver más (\(todos.count - historialVisible))") { historialVisible += 20 }
                }
            }
        }
    }

    @State private var historialVisible: Int = 20

    // Texto de estado de cada tarjeta.
    private func estado(_ partido: Partido) -> String {
        if partido.cancelado { return "Se canceló" }
        if tienda.esMio(partido) { return tienda.titulo(partido) }
        return tienda.miSolicitud(partido.id)?.estado == .aceptada ? "Confirmado" : "Esperando al organizador"
    }
}

// Pantalla para editar el perfil.
struct AjustesView: View {
    /// "versión 0.0.1 (11)": el número de la app y el de la compilación.
    static var version: String {
        let info = Bundle.main.infoDictionary ?? [:]
        let numero = info["CFBundleShortVersionString"] as? String ?? ""
        let compilacion = info["CFBundleVersion"] as? String ?? ""
        return "versión \(numero) (\(compilacion))"
    }

    @Environment(Tienda.self) var tienda
    @Environment(Sesion.self) var sesion
    // dismiss cierra esta pantalla.
    @Environment(\.dismiss) var dismiss
    // Copia con los cambios. Nada se guarda hasta tocar "Guardar".
    @State private var borrador: Perfil? = nil
    // true muestra el cartel de confirmación.
    @State private var confirmarReinicio: Bool = false
    @State private var elegirZona: Bool = false
    @State private var recordatorios: Bool = Recordatorios.activados
    @State private var cerca: Bool = Cerca.activado
    @State private var aparecer: Bool = false
    @State private var mostrarActividad: Bool = true
    @State private var verFeed: Bool = true
    @State private var aliasCobro: String = AliasCobro.guardado
    @State private var verAlertas: Bool = false
    // Ventana para borrar la cuenta abierta.
    @State private var borrarCuenta: Bool = false
    // Ventana para contar un problema de la app.
    @State private var reportando: Bool = false
    // Cuenta de Google que quiere poder entrar también con mail y contraseña.
    @State private var agregandoClave: Bool = false
    @State private var claveNueva: String = ""

    // Muestra el borrador o, si no se cambió nada, el perfil guardado.
    private var perfil: Perfil { borrador ?? tienda.perfil }

    // Nombre y frase los ven todos: no pueden tener palabras prohibidas.
    private var textoOfensivo: Bool { Moderacion.ofensivo(perfil.nombre + " " + perfil.presentacion) }

    // Cambia la distancia, siempre entre 1 y 50 km.
    private func cambiarRadio(_ km: Int) {
        var p = perfil
        p.radioKm = min(50, max(1, p.radioKm + km))
        borrador = p
    }

    var body: some View {
        // Form es una lista de ajustes, como la del sistema.
        Form {
            // Foto de perfil: solo con cuenta (la sube el servidor después de revisarla).
            if tienda.conCuenta {
                Section("Foto") { ElegirFotoView() }
                    .listRowBackground(Tema.panel)
            }
            Section("Jugador") {
                // Binding con get y set: lee del perfil y escribe en el borrador.
                TextField("Apodo", text: Binding(get: { perfil.nombre }, set: { var p = perfil; p.nombre = $0; borrador = p }))
                if tienda.conCuenta { CambiarUsuario() }
                // Corta en 200 letras, el máximo que aceptan las reglas.
                TextField("Cómo jugás, en una frase", text: Binding(get: { perfil.presentacion }, set: { var p = perfil; p.presentacion = String($0.prefix(200)); borrador = p }))
                if textoOfensivo {
                    Text(Moderacion.aviso).font(.footnote).foregroundStyle(Tema.aviso)
                }
            }
            .listRowBackground(Tema.panel)
            // Solo si bloqueó a alguien.
            if !tienda.bloqueados.isEmpty {
                Section("Bloqueados") {
                    ForEach(tienda.bloqueados) { persona in
                        HStack {
                            Text(persona.nombre)
                            Spacer()
                            Button("Desbloquear") { tienda.desbloquear(persona.id) }
                                .foregroundStyle(Tema.lima)
                        }
                    }
                }
                .listRowBackground(Tema.panel)
            }
            Section("Dónde buscar") {
                Button {
                    elegirZona = true
                } label: {
                    HStack {
                        Text("Zona").foregroundStyle(Color.white)
                        Spacer()
                        Text(perfil.zona).foregroundStyle(Tema.lima)
                    }
                }
                // Botones de más y menos.
                Stepper("Cerca es hasta \(perfil.radioKm) km", onIncrement: { cambiarRadio(1) }, onDecrement: { cambiarRadio(-1) })
            }
            .listRowBackground(Tema.panel)
            Section("Cobrar refuerzos") {
                TextField("Tu alias, CBU o CVU", text: Binding(get: { aliasCobro }, set: {
                    aliasCobro = $0
                    AliasCobro.guardado = $0
                }))
                Text("Cuando vas como refuerzo, se lo mandamos solo a quien organiza para que te pague. Queda guardado en tu teléfono.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
            }
            .listRowBackground(Tema.panel)
            Section("Avisos") {
                // Recordatorios que agenda el teléfono antes de cada partido.
                Toggle("Recordatorios de partidos", isOn: Binding(get: { recordatorios }, set: {
                    recordatorios = $0
                    Recordatorios.activados = $0
                    tienda.agendarRecordatorios(forzar: true)
                }))
                .tint(Tema.lima)
                // Avisos push de la zona: por ahora solo en Android.
                if Cerca.disponible {
                    Toggle("Disponible para reemplazos", isOn: Binding(get: { cerca }, set: {
                        cerca = $0
                        Cerca.activado = $0
                        Cerca.preguntado = true
                        tienda.actualizarCerca()
                    }))
                    .tint(Tema.lima)
                    Text("Te avisamos cuando a alguien de tu zona le falta un jugador de urgencia, y cuando buscan un refuerzo pago. Como mucho, un aviso por partido.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                    if cerca {
                        PuestosDisponible { tienda.actualizarCerca() }
                    }
                    Button(tienda.alertas.isEmpty ? "Crear una alerta de partido" : "Mis alertas (\(tienda.alertas.count))") { verAlertas = true }
                        .foregroundStyle(Tema.lima)
                }
            }
            .listRowBackground(Tema.panel)
            Section("Feed de amigos") {
                // Lo que hago lo ven mis amigos (partidos abiertos que armo o a los que me sumo, y logros).
                Toggle("Mostrar mi actividad", isOn: Binding(get: { mostrarActividad }, set: {
                    mostrarActividad = $0
                    tienda.cambiarMostrarMiActividad($0)
                }))
                .tint(Tema.lima)
                Toggle("Ver el feed de mis amigos", isOn: Binding(get: { verFeed }, set: {
                    verFeed = $0
                    tienda.cambiarVerFeed($0)
                }))
                .tint(Tema.lima)
                Text("Solo lo ven tus amigos. Los partidos privados y de grupo nunca aparecen. Si apagás \"Mostrar mi actividad\", se borra lo que ya contaste.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
            }
            .listRowBackground(Tema.panel)
            .onAppear {
                mostrarActividad = tienda.mostrarMiActividad
                verFeed = tienda.verFeed
            }
            Section("Widget") {
                // Qué muestra el widget de la pantalla de inicio (un partido mío en las próximas 24 h siempre aparece).
                Picker("El widget muestra", selection: Binding(get: { tienda.widgetMuestra }, set: { tienda.widgetMuestra = $0 })) {
                    Text("Automático").tag("auto")
                    Text("Mi racha").tag("racha")
                    Text("Partidos cerca").tag("cerca")
                }
                Text("Si tenés un partido en las próximas 24 horas, el widget lo muestra igual.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
            }
            .listRowBackground(Tema.panel)
            Section("Buscar jugadores") {
                // Aparecer en la lista que ven los organizadores cerca. Se puede apagar cuando quieras.
                Toggle("Aparecer en Buscar jugadores", isOn: Binding(get: { aparecer }, set: {
                    aparecer = $0
                    tienda.cambiarApareceEnBusqueda($0)
                }))
                .tint(Tema.lima)
                Text("Los que organizan partidos cerca te pueden ver e invitar. Ven tu nombre, tu foto, tu puesto y a cuántos km estás, nunca dónde vivís. Como mucho \(Disponibles.porDia) invitaciones por día.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
            }
            .listRowBackground(Tema.panel)
            .onAppear { aparecer = tienda.apareceEnBusqueda }
            Section("Cómo llegar") {
                // Lista para elegir una opción.
                Picker("Abrir con", selection: Binding(get: { perfil.appMapas }, set: { var p = perfil; p.appMapas = $0; borrador = p })) {
                    ForEach(AppMapas.allCases) { Text($0.nombre).tag($0) }
                }
            }
            .listRowBackground(Tema.panel)
            // Solo quien administra la app.
            if tienda.soyAdmin {
                Section("Administrar") {
                    NavigationLink("Cuentas y bots") { AdminCuentasView() }
                }
                .listRowBackground(Tema.panel)
            }
            // Con cuenta muestra el mail, y sin cuenta la opción de restaurar.
            if tienda.conCuenta {
                Section("Cuenta") {
                    Text(sesion.mail)
                    // Formas de entrar: mail y contraseña, Google, o las dos.
                    HStack {
                        Text("Google")
                        Spacer()
                        if sesion.tieneGoogle {
                            Text("Vinculada").foregroundStyle(Tema.lima)
                        } else {
                            Button("Vincular") { Task { await sesion.vincularGoogle() } }.foregroundStyle(Tema.lima).disabled(sesion.ocupada)
                        }
                    }
                    if sesion.tieneClave {
                        Button("Cambiar contraseña") { Task { await sesion.recuperarClave(mail: sesion.mail) } }
                    } else if sesion.tieneGoogle {
                        Button("Agregar contraseña") { agregandoClave = true }
                    }
                    if !sesion.mensaje.isEmpty && !borrarCuenta {
                        Text(sesion.mensaje).font(.footnote).foregroundStyle(Tema.tenue)
                    }
                    Button("Cerrar sesión") { sesion.salir() }
                    Button {
                        sesion.mensaje = ""
                        borrarCuenta = true
                    } label: {
                        Text("Borrar mi cuenta").foregroundStyle(Tema.aviso)
                    }
                }
                .listRowBackground(Tema.panel)
            } else {
                Section("Versión de prueba") {
                    Button("Restaurar partidos de prueba") { confirmarReinicio = true }
                }
                .listRowBackground(Tema.panel)
            }
            Section("Legal") {
                if let url = URL(string: Tienda.terminos) { Link("Términos y condiciones", destination: url) }
                if let url = URL(string: Tienda.privacidad) { Link("Política de privacidad", destination: url) }
            }
            .listRowBackground(Tema.panel)
            // Qué versión está instalada: sirve para saber si ya llegó la última.
            Section("Ayuda") {
                Button("Cómo usar One: la guía") { tienda.mostrarBienvenida = true }
                    .foregroundStyle(Tema.lima)
                if tienda.conCuenta {
                    Button("Reportar un problema") { reportando = true }
                        .foregroundStyle(Tema.lima)
                }
            }
            Section {
                Text("One \(AjustesView.version)").font(.footnote).foregroundStyle(Tema.tenue)
                #if SKIP
                // Beta de Android: revisa ahora si hay una versión nueva.
                if hayBuscadorDeVersion() {
                    Button("Buscar actualización") { buscarVersionAndroid() }
                        .foregroundStyle(Tema.lima)
                }
                #endif
            }
            .listRowBackground(Color.clear)
        }
        // Saca el fondo gris del sistema.
        .scrollContentBackground(.hidden)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Configurar perfil")
        .task { await tienda.revisarAdmin() }
        .sheet(isPresented: $elegirZona) {
            ElegirZonaView(actual: Lugar(nombre: "", detalle: "", zona: perfil.zona, punto: perfil.punto)) { lugar in
                var p = perfil
                // Pasa al borrador la zona elegida.
                p.zona = String((lugar.zona.isEmpty ? "Zona marcada" : lugar.zona).prefix(60))
                p.punto = lugar.punto
                borrador = p
            }
        }
        .sheet(isPresented: $borrarCuenta) { BorrarCuentaView() }
        .sheet(isPresented: $reportando) { ReportarProblemaView() }
        .sheet(isPresented: $verAlertas) { AlertasView() }
        .alert("Agregar contraseña", isPresented: $agregandoClave) {
            SecureField("Contraseña (mínimo 6)", text: $claveNueva)
            Button("Guardar") {
                let clave = claveNueva
                claveNueva = ""
                Task { await sesion.agregarClave(clave) }
            }
            Button("Cancelar", role: .cancel) { claveNueva = "" }
        } message: {
            Text("Así también podés entrar con \(sesion.mail) y esta contraseña.")
        }
        // Botones de la barra de arriba.
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") {
                    // Limpia el nombre, guarda y cierra.
                    var nuevo = perfil
                    nuevo.nombre = String(nuevo.nombre.trimmingCharacters(in: .whitespaces).prefix(40))
                    // Amigos y bloqueados pueden haber cambiado mientras se editaba: van los actuales.
                    nuevo.amigos = tienda.perfil.amigos
                    nuevo.bloqueados = tienda.perfil.bloqueados
                    tienda.guardarPerfil(nuevo)
                    dismiss()
                }
                // No deja guardar sin nombre.
                .disabled(perfil.nombre.trimmingCharacters(in: .whitespaces).isEmpty || textoOfensivo)
            }
        }
        // Pide confirmación antes de borrar.
        .confirmationDialog("Se borran los partidos y mensajes que creaste", isPresented: $confirmarReinicio, titleVisibility: .visible) {
            Button("Restaurar", role: .destructive) { tienda.restaurarDatosDePrueba() }
            Button("Volver", role: .cancel) { }
        }
    }
}

/// Contar un problema de la app. Llega con la versión y el sistema del teléfono, nada más.
struct ReportarProblemaView: View {
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var dismiss
    @State private var texto: String = ""
    @State private var enviado: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(enviado ? "¡Gracias!" : "Reportar un problema").font(Tema.titular(32))
                if enviado {
                    Text("Lo recibimos. Si hace falta, lo arreglamos en la próxima versión.").foregroundStyle(Tema.tenue)
                    BotonPrincipal(texto: "Listo") { dismiss() }
                } else {
                    Text("Contanos qué pasó, en qué pantalla estabas y qué esperabas que pase. Se manda con la versión de One y del sistema, nada más.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                    TextField("Qué pasó", text: $texto, prompt: Text("Ej.: al tocar Unirme no pasa nada").foregroundStyle(Tema.tenue), axis: .vertical)
                        .lineLimit(8)
                        .textFieldStyle(.plain)
                        .frame(minHeight: 90, alignment: .topLeading)
                        .enCampo()
                    if Portapapeles.sacudirParaReportar {
                        Text("Con captura: andá a la pantalla del problema y sacudí el teléfono. Se abre el reporte de testers con la imagen.")
                            .font(.footnote)
                            .foregroundStyle(Tema.lima)
                    }
                    BotonPrincipal(texto: "Mandar", activo: !texto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !tienda.sinConexion) {
                        if tienda.reportarProblema(texto) { enviado = true }
                    }
                    BotonSecundario(texto: "Volver") { dismiss() }
                }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }
}

/// Mi usuario único: el apodo se puede repetir, el @usuario no.
struct CambiarUsuario: View {
    @Environment(Tienda.self) var tienda
    @State private var texto: String = ""
    @State private var resultado: String = ""
    @State private var guardando: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("@").foregroundStyle(Tema.tenue)
                TextField("usuario", text: $texto, prompt: Text(tienda.perfil.usuario.isEmpty ? "usuario" : tienda.perfil.usuario).foregroundStyle(Tema.tenue))
                Button {
                    guardando = true
                    Task {
                        resultado = await tienda.cambiarUsuario(texto)
                        if resultado.hasPrefix("Listo") { texto = "" }
                        guardando = false
                    }
                } label: {
                    Text("Cambiar").font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                }
                .buttonStyle(.plain)
                .disabled(guardando || texto.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Text(resultado.isEmpty ? "Tu usuario es único: así te encuentran aunque haya otro con tu apodo." : resultado)
                .font(.caption)
                .foregroundStyle(resultado.hasPrefix("Listo") || resultado.isEmpty ? Tema.tenue : Tema.aviso)
        }
    }
}


/// Para qué puestos me avisan de "falta uno cerca". Sin ninguno marcado, me avisan de todos.
struct PuestosDisponible: View {
    let cambio: () -> Void
    @State private var elegidos: [Posicion] = Cerca.puestos
    // Los puestos de fútbol 5 y los más comunes de 7 y 11, para no llenar la pantalla.
    private let opciones: [Posicion] = [.arquero, .cierre, .ala, .pivot, .defensor, .mediocampista, .delantero]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(elegidos.isEmpty ? "Te avisamos para cualquier puesto. Tocá los tuyos si querés solo esos." : "Solo te avisamos si falta uno de estos puestos.")
                .font(.footnote)
                .foregroundStyle(Tema.tenue)
            let filas = stride(from: 0, to: opciones.count, by: 4).map { Array(opciones[$0..<min($0 + 4, opciones.count)]) }
            ForEach(0..<filas.count, id: \.self) { i in
                HStack(spacing: 6) {
                    ForEach(filas[i]) { puesto in
                        let marcado = elegidos.contains(puesto)
                        Button {
                            if marcado { elegidos.removeAll { $0 == puesto } } else { elegidos.append(puesto) }
                            Cerca.puestos = elegidos
                            cambio()
                        } label: {
                            Text(puesto.nombre)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .foregroundStyle(marcado ? Tema.barra : Color.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background(marcado ? Tema.lima : Tema.fondo)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

/// "Mi mes en One": lo de los últimos 30 días, con botón para compartirlo en historias.
struct ResumenMesView: View {
    @Environment(Tienda.self) var tienda
    @State private var imagen: URL? = nil

    var body: some View {
        let r = tienda.resumenMes
        if r.jugados > 0 {
            let cartel = CartelMes(nombre: tienda.perfil.nombre, numeros: ResumenMesView.renglones(r), companero: r.companero.isEmpty ? "" : "Mi dupla: \(tienda.nombreDe(r.companero)) (\(r.vecesCompanero) partidos)")
            VStack(alignment: .leading, spacing: 10) {
                Text("Tu mes en One").font(.headline)
                let e = tienda.estadisticas
                if e.racha >= 2 {
                    Text(e.jugoEstaSemana ? "🔥 \(e.racha) semanas seguidas jugando" : "🔥 \(e.racha) semanas seguidas: jugá esta semana para no perderla")
                        .font(.subheadline).fontWeight(.semibold)
                }
                Text(ResumenMesView.renglones(r).joined(separator: " · ")).foregroundStyle(Tema.lima).fontWeight(.semibold)
                if !cartel.companero.isEmpty { Text(cartel.companero).font(.footnote).foregroundStyle(Tema.tenue) }
                #if SKIP
                BotonSecundario(texto: "Compartir mi mes") { compartirMesAndroid(nombre: cartel.nombre, numeros: cartel.numeros.joined(separator: "\n"), companero: cartel.companero) }
                #elseif canImport(UIKit)
                if let imagen {
                    ShareLink(item: imagen) {
                        Text("Compartir mi mes").fontWeight(.semibold).foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity).frame(height: Tema.altoCampo)
                            .background(Tema.fondo).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                #endif
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            #if !SKIP && canImport(UIKit)
            .task(id: cartel.numeros) { imagen = CartelMes.guardar(cartel) }
            #endif
        }
    }

    static func renglones(_ r: ResumenMes) -> [String] {
        var lista = [r.jugados == 1 ? "1 partido" : "\(r.jugados) partidos"]
        if r.goles > 0 { lista.append(r.goles == 1 ? "1 gol" : "\(r.goles) goles") }
        if r.canchas > 1 { lista.append("\(r.canchas) canchas") }
        if r.organizados > 0 { lista.append(r.organizados == 1 ? "1 organizado" : "\(r.organizados) organizados") }
        return lista
    }
}

/// El cartel de "Mi mes en One". En Android se dibuja igual en CampeonAndroid.kt.
struct CartelMes: View {
    let nombre: String
    let numeros: [String]
    let companero: String
    var titulo: String = "MI MES EN ONE"

    var body: some View {
        VStack(spacing: 12) {
            Text(titulo).font(.caption).fontWeight(.bold).foregroundStyle(Tema.tenue).padding(.top, 30)
            Text(nombre.uppercased()).font(Tema.titular(32)).foregroundStyle(Color.white).lineLimit(1).minimumScaleFactor(0.5)
            Spacer()
            ForEach(numeros, id: \.self) { Text($0).font(Tema.titular(30)).foregroundStyle(Tema.lima) }
            if !companero.isEmpty { Text(companero).font(.subheadline).foregroundStyle(Color.white).padding(.top, 8) }
            Spacer()
            Text("Sumate en One · @ucha.lab").font(.caption2).foregroundStyle(Tema.tenue)
        }
        .padding(24)
        // 9:16, como las historias de Instagram y los estados de WhatsApp.
        .frame(width: 320, height: 568)
        .background(LinearGradient(colors: [Tema.panel, Tema.fondo, Tema.barra], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(Tema.lima, lineWidth: 3))
    }

    #if !SKIP && canImport(UIKit)
    @MainActor static func guardar(_ cartel: CartelMes, archivo: String = "mes-one.png") -> URL? {
        let renderer = ImageRenderer(content: cartel.padding(30).background(Tema.barra))
        renderer.scale = 3.0
        guard let datos = renderer.uiImage?.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(archivo)
        try? datos.write(to: url)
        return url
    }
    #endif
}

/// Solo para quien administra: las cuentas, con las sospechosas de ser bots arriba, y un botón para marcarlas.
struct AdminCuentasView: View {
    @Environment(Tienda.self) var tienda
    @State private var filtro: Int = 0
    @State private var cargando: Bool = true

    var body: some View {
        let todas = tienda.cuentas.sorted { Admin.senales($0).count > Admin.senales($1).count }
        let lista = filtro == 0 ? todas.filter { Admin.sospechosa($0) || tienda.sospechas[$0.id] != nil }
            : filtro == 1 ? todas.filter { tienda.sospechas[$0.id] != nil } : todas
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Cuentas").font(Tema.titular(32))
                Text("\(tienda.cuentas.count) cuentas · \(todas.filter { Admin.sospechosa($0) }.count) sospechosas · \(tienda.sospechas.count) marcadas como bot")
                    .font(.footnote).foregroundStyle(Tema.tenue)
                Solapas(nombres: ["Sospechosas", "Marcadas", "Todas"], elegida: $filtro)
                if cargando { ProgressView().frame(maxWidth: .infinity) }
                ForEach(lista, id: \.id) { p in
                    let marcada = tienda.sospechas[p.id] != nil
                    let senales = Admin.senales(p)
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(p.nombre.isEmpty ? "(sin nombre)" : p.nombre).fontWeight(.semibold)
                                Text(p.usuario.isEmpty ? p.id : "@\(p.usuario)").font(.caption).foregroundStyle(Tema.tenue).lineLimit(1)
                            }
                            Spacer()
                            if marcada {
                                Text("BOT").font(.caption).fontWeight(.bold).foregroundStyle(Tema.barra)
                                    .padding(.horizontal, 8).padding(.vertical, 4).background(Tema.aviso).clipShape(RoundedRectangle(cornerRadius: 6))
                            } else if Admin.sospechosa(p) {
                                Text("SOSPECHA").font(.caption).fontWeight(.bold).foregroundStyle(Tema.barra)
                                    .padding(.horizontal, 8).padding(.vertical, 4).background(Tema.lima).clipShape(RoundedRectangle(cornerRadius: 6))
                            }
                        }
                        if !senales.isEmpty { Text(senales.joined(separator: " · ")).font(.caption).foregroundStyle(Tema.tenue) }
                        Button(marcada ? "Quitar la marca" : "Marcar como bot") { tienda.marcarBot(p, !marcada) }
                            .font(.footnote).fontWeight(.semibold)
                            .foregroundStyle(marcada ? Tema.lima : Tema.aviso)
                    }
                    .padding(12)
                    .background(Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Administrar")
        .tituloChico()
        .task {
            await tienda.cargarCuentas()
            cargando = false
        }
    }
}

/// "Invitá 3 amigos y tu carta pasa a dorada": cuántos entraron con mi link y el botón para mandarlo.
struct InvitarPremioView: View {
    @Environment(Tienda.self) var tienda

    var body: some View {
        let traidos = min(tienda.traidos, Tienda.metaInvitados)
        let listo = tienda.cartaDorada
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: listo ? "star.fill" : "person.2.fill").foregroundStyle(Tema.dorado)
                Text(listo ? "¡Tu carta es dorada!" : "Invitá amigos, ganá la carta dorada").font(.headline)
            }
            Text(listo ? "Gracias por traer gente a One. Seguí invitando: más jugadores, más partidos cerca." : "Cuando \(Tienda.metaInvitados) amigos entren a One con tu link, tu carta de jugador pasa a dorada.")
                .font(.footnote).foregroundStyle(Tema.tenue)
            if !listo {
                HStack(spacing: 6) {
                    ForEach(0..<Tienda.metaInvitados, id: \.self) { i in
                        Capsule().fill(i < traidos ? Tema.dorado : Tema.fondo).frame(height: 8)
                    }
                }
                Text("\(traidos) de \(Tienda.metaInvitados)").font(.caption).foregroundStyle(Tema.tenue)
            }
            ShareLink(item: tienda.invitacion) {
                Text("Mandar mi link").fontWeight(.semibold).foregroundStyle(Tema.barra)
                    .frame(maxWidth: .infinity).frame(height: Tema.altoCampo)
                    .background(Tema.dorado).clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(16)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .task { await tienda.actualizarTraidos() }
    }
}
