import Foundation
// Observation avisa a las pantallas cuando cambia un dato, para que se redibujen.
import Observation
#if SKIP
// Versión de Firebase para Android.
import SkipFirebaseAuth
#else
// Versión de Firebase para iPhone.
import FirebaseAuth
#endif

/// Quién está usando la app: entrar, crear la cuenta y salir.
@MainActor @Observable final class Sesion {
    // Momentos posibles de la cuenta. Cada uno muestra una pantalla distinta.
    enum Estado {
        case cargando, fuera, sinPerfil, sinConexion, dentro
    }

    // private(set): todos lo pueden leer, pero solo esta clase lo cambia.
    private(set) var estado: Estado = .cargando
    // Datos de la app. Es nil hasta que la persona entra.
    private(set) var tienda: Tienda? = nil
    // Mail de la cuenta abierta.
    private(set) var mail: String = ""
    // true mientras espera a Firebase. Evita tocar dos veces el mismo botón.
    private(set) var ocupada: Bool = false
    // Texto para mostrarle a la persona, casi siempre un error.
    var mensaje: String = ""
    // Con qué se puede entrar a esta cuenta: "password" (mail y contraseña) y/o "google.com".
    private(set) var formasDeEntrar: [String] = []

    // Conexión con los datos de Firebase.
    private var nube: Nube? = nil
    // Código de un enlace de invitación que llegó antes de entrar a la cuenta.
    private var codigoPendiente: String = ""
    private var partidoPendiente: String = ""
    private var grupoPendiente: String = ""

    /// Guarda el código del enlace; se agrega a ese amigo apenas la persona está adentro.
    func recibirEnlace(_ enlace: String) {
        // Desde el widget: abrir un grupo mío para votar (onefutbol://votar/ID).
        if enlace.hasPrefix("onefutbol://votar/") {
            let id = String(enlace.dropFirst("onefutbol://votar/".count))
            if let tienda, estado == .dentro, !id.isEmpty, id.count <= 160 { tienda.grupoAbrir = id }
            return
        }
        // Link de un grupo: entra apenas la persona está adentro.
        if let codigo = Grupo.codigoDeEnlace(enlace) {
            if let tienda, estado == .dentro { tienda.grupoPendiente = codigo } else { grupoPendiente = codigo }
            return
        }
        // Enlace de un partido: se abre apenas la persona está adentro.
        if let id = Tienda.partidoDeEnlace(enlace) {
            if let tienda, estado == .dentro { tienda.partidoPendiente = id } else { partidoPendiente = id }
            return
        }
        guard let codigo = Tienda.codigoDeEnlace(enlace) else { return }
        if let tienda, estado == .dentro {
            tienda.codigoPendiente = codigo
        } else {
            codigoPendiente = codigo
        }
    }

    /// Se llama una sola vez, al abrir la app.
    func empezar() {
        // Si ya había empezado, no hace nada.
        guard estado == .cargando, tienda == nil, nube == nil else { return }
        #if DEBUG && !SKIP
        // Para grabar publicidades: datos inventados, sin tocar Firebase ni usuarios reales.
        if ProcessInfo.processInfo.arguments.contains("-demo") {
            tienda = Tienda(almacen: AlmacenEnMemoria(datos: DatosDePrueba.publicidad()))
            estado = .dentro
            return
        }
        #endif
        // Sin configuración de Firebase, abre la app con datos de prueba.
        guard Nube.disponible else {
            tienda = Tienda(almacen: AlmacenLocal())
            estado = .dentro
            return
        }
        // Firebase llama a esta función cada vez que alguien entra o sale.
        _ = Auth.auth().addStateDidChangeListener { _, usuario in
            // Código único de la cuenta. Es nil si no hay nadie.
            let uid: String? = usuario?.uid
            let correo: String = usuario?.email ?? ""
            // Entró a mirar sin cuenta (anónimo).
            let anonimo: Bool = usuario?.isAnonymous ?? false
            let formas: [String] = (usuario?.providerData ?? []).map { $0.providerID }
            Task { @MainActor in self.formasDeEntrar = formas }
            // Task lanza trabajo asíncrono. @MainActor: en el hilo que dibuja la pantalla.
            Task { @MainActor in await self.cambiarUsuario(uid, correo, anonimo: anonimo) }
        }
    }

    // async: puede tardar sin congelar la pantalla.
    private func cambiarUsuario(_ uid: String?, _ correo: String, anonimo: Bool) async {
        // Es la misma persona: no hay nada que cambiar.
        if let uid, uid == nube?.uid { return }
        // Corta la conexión del usuario anterior y limpia sus datos.
        tienda?.desconectar()
        tienda = nil
        nube = nil
        mail = correo
        // Si no hay cuenta, muestra la pantalla de ingreso.
        guard let uid else {
            estado = .fuera
            return
        }
        // Conecta con los datos de esta persona.
        let nueva = Nube(uid: uid)
        nube = nueva
        // Sin cuenta: directo al mapa, con los partidos públicos.
        if anonimo {
            abrirVisitante(nueva)
            return
        }
        await cargarPerfil()
    }

    /// true mientras mira sin cuenta.
    var esVisitante: Bool { tienda?.esVisitante ?? false }

    /// "Mirar partidos sin cuenta": entra anónimo. Puede ver, pero no sumarse ni publicar.
    func mirarSinCuenta() async {
        guard !ocupada else { return }
        ocupada = true
        mensaje = ""
        do {
            _ = try await Auth.auth().signInAnonymously()
            Metricas.evento("mirar_sin_cuenta")
        } catch {
            logger.error("No se pudo entrar sin cuenta: \(error)")
            let codigo = Sesion.codigo(error)
            // 17006 o 17085: falta activar "Anónimo" en Firebase > Authentication.
            mensaje = codigo == 17006 || codigo == 17085 ? "Mirar sin cuenta todavía no está activado. Creá tu cuenta: es gratis." : Sesion.explicar(codigo)
        }
        ocupada = false
    }

    /// Para sumarse hace falta una cuenta: vuelve a la pantalla de ingreso y, al entrar, abre ese partido.
    func crearCuentaDesdeVisitante(partido partidoId: String?) {
        if let partidoId { partidoPendiente = partidoId }
        mensaje = partidoId == nil ? "Creá tu cuenta o entrá: es gratis y tarda un minuto." : "Creá tu cuenta o entrá, y te llevamos de vuelta a ese partido."
        let anterior = tienda
        anterior?.desconectar()
        do {
            try Auth.auth().signOut()
        } catch {
            logger.error("No se pudo salir del modo sin cuenta: \(error)")
        }
    }

    // La app sin cuenta: un perfil de mentira (no se guarda) centrado en el Obelisco, con 10 km.
    private func abrirVisitante(_ nube: Nube) {
        let perfil = Perfil(id: nube.uid, nombre: "", puestos: [:], zona: "", punto: Coordenada.inicial, radioKm: 10, appMapas: .sistema, presentacion: "", codigo: "")
        let nueva = Tienda(visitante: nube, perfil: perfil)
        nueva.partidoPendiente = partidoPendiente
        partidoPendiente = ""
        nueva.grupoPendiente = grupoPendiente
        grupoPendiente = ""
        tienda = nueva
        estado = .dentro
    }

    // Trae el perfil y decide qué pantalla mostrar.
    func cargarPerfil() async {
        guard let nube else { return }
        estado = .cargando
        do {
            // await espera la respuesta. try: puede fallar, por ejemplo sin internet.
            let perfil = try await nube.traerPerfil()
            // Mientras esperaba pudo cerrar sesión o entrar otra persona.
            guard self.nube?.uid == nube.uid else { return }
            // Con perfil entra a la app, y sin perfil lo tiene que crear.
            if let perfil { abrir(nube, perfil) } else { estado = .sinPerfil }
        } catch {
            logger.error("No se pudo leer el perfil: \(error)")
            // No se pudo leer: ofrece reintentar.
            if self.nube?.uid == nube.uid { estado = .sinConexion }
        }
    }

    // Crea la Tienda con los datos y abre la app.
    private func abrir(_ nube: Nube, _ perfil: Perfil) {
        let nueva = Tienda(nube: nube, perfil: perfil)
        nueva.codigoPendiente = codigoPendiente
        codigoPendiente = ""
        nueva.partidoPendiente = partidoPendiente
        partidoPendiente = ""
        nueva.grupoPendiente = grupoPendiente
        grupoPendiente = ""
        tienda = nueva
        estado = .dentro
    }

    // Guarda el perfil de alguien nuevo.
    func completarPerfil(nombre: String, puestos: [String: String], lugar: Lugar?) async {
        guard let nube else { return }
        // Saca espacios de las puntas y corta en 40 letras.
        let limpio = String(nombre.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        // Zona elegida, o vacío.
        let elegida = lugar?.zona ?? ""
        // Si el punto no tiene nombre, pone "Zona marcada".
        let zona = String((elegida.isEmpty ? "Zona marcada" : elegida).prefix(60))
        // Arma el perfil, con 5 km de distancia para empezar.
        let perfil = Perfil(id: nube.uid, nombre: limpio, puestos: puestos, zona: zona, punto: lugar?.punto ?? Coordenada.inicial, radioKm: 5, appMapas: .sistema, presentacion: "", codigo: Tienda.nuevoCodigo())
        // Lo guarda en Firebase y, si sale bien, entra.
        await intentar {
            try await nube.guardarPerfil(perfil)
            self.abrir(nube, perfil)
        }
    }

    // Inicia sesión. El _ descarta la respuesta: el aviso llega por la función de arriba.
    func entrar(mail: String, clave: String) async {
        await intentar { _ = try await Auth.auth().signIn(withEmail: self.limpiar(mail), password: clave) }
    }

    // Crea una cuenta nueva.
    func crearCuenta(mail: String, clave: String) async {
        await intentar { _ = try await Auth.auth().createUser(withEmail: self.limpiar(mail), password: clave) }
    }

    /// Entrar (o crear la cuenta) con Google. Si ya había una cuenta con ese mail, entra a la misma.
    func entrarConGoogle() async {
        await intentar {
            guard let credencial = try await self.credencialGoogle() else { return }
            _ = try await Auth.auth().signIn(with: credencial)
        }
    }

    /// Suma Google a la cuenta abierta: después se puede entrar con cualquiera de las dos.
    func vincularGoogle() async {
        await intentar {
            guard let usuario = Auth.auth().currentUser, let credencial = try await self.credencialGoogle() else { return }
            _ = try await usuario.link(with: credencial)
            self.leerFormas()
            self.mensaje = "Listo: ahora también podés entrar con Google."
        }
    }

    /// Suma mail y contraseña a una cuenta que entró con Google.
    func agregarClave(_ clave: String) async {
        await intentar {
            guard let usuario = Auth.auth().currentUser, !self.mail.isEmpty else { return }
            _ = try await usuario.link(with: EmailAuthProvider.credential(withEmail: self.mail, password: clave))
            self.leerFormas()
            self.mensaje = "Listo: ahora también podés entrar con tu mail y esta contraseña."
        }
    }

    var tieneGoogle: Bool { formasDeEntrar.contains("google.com") }
    var tieneClave: Bool { formasDeEntrar.contains("password") }

    private func leerFormas() {
        formasDeEntrar = (Auth.auth().currentUser?.providerData ?? []).map { $0.providerID }
    }

    /// Pide los tokens a Google; nil si la persona cerró la ventana.
    private func credencialGoogle() async throws -> AuthCredential? {
        do {
            guard let tokens = try await EntradaGoogle.pedir() else { return nil }
            return GoogleAuthProvider.credential(withIDToken: tokens.idToken, accessToken: tokens.accessToken)
        } catch ErrorGoogle.sinConfigurar {
            self.mensaje = "Entrar con Google todavía no está activado. Usá tu mail por ahora."
            return nil
        }
    }

    // Pide a Firebase el mail para cambiar la contraseña.
    func recuperarClave(mail: String) async {
        await intentar {
            try await Auth.auth().sendPasswordReset(withEmail: self.limpiar(mail))
            // No dice si el mail existe, para no revelar quién tiene cuenta.
            self.mensaje = "Si ese mail tiene una cuenta, te llega un enlace para cambiar la contraseña."
        }
    }

    /// Borra los datos y después la cuenta. No se puede deshacer.
    func borrarCuenta(clave: String) async {
        guard let nube else { return }
        await intentar {
            // Vuelve a entrar: comprueba quién es, y Firebase lo exige para borrar la cuenta.
            if self.tieneClave || !self.tieneGoogle {
                _ = try await Auth.auth().signIn(withEmail: self.mail, password: clave)
            } else {
                // Cuenta solo de Google: se confirma entrando con Google de nuevo.
                guard let usuario = Auth.auth().currentUser, let credencial = try await self.credencialGoogle() else { return }
                try await usuario.reauthenticate(with: credencial)
            }
            // Primero los datos: sin la cuenta ya no habría permiso para borrarlos.
            try await nube.borrarTodo()
            try await Auth.auth().currentUser?.delete()
            self.mensaje = "Tu cuenta y tus datos se borraron."
        }
    }

    // Cierra la sesión.
    func salir() {
        let anterior = tienda
        anterior?.desconectar()
        Task { @MainActor in
            // Saca el token de este teléfono. Sin internet no se puede esperar: le da un segundo y medio.
            Task { @MainActor in await anterior?.olvidarTelefono() }
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            do {
                try Auth.auth().signOut()
            } catch {
                logger.error("No se pudo cerrar la sesión: \(error)")
            }
        }
    }

    // Saca los espacios que suele agregar el teclado.
    private func limpiar(_ mail: String) -> String {
        mail.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // Hace una acción de la cuenta: controla la espera y los errores en un solo lugar.
    private func intentar(_ accion: @escaping () async throws -> Void) async {
        // Si ya hay una en curso, no empieza otra.
        guard !ocupada else { return }
        // Marca que está ocupada y borra el mensaje anterior.
        ocupada = true
        mensaje = ""
        do {
            // Hace lo que le pasaron.
            try await accion()
        } catch {
            logger.error("Falló una operación de la cuenta: \(error)")
            // Si falla, traduce el error a algo entendible.
            mensaje = Sesion.explicar(Sesion.codigo(error))
        }
        // Termina la espera, haya salido bien o mal.
        ocupada = false
    }

    /// Los códigos son los de Firebase Auth, iguales en iOS y Android.
    /// Número del error de Firebase, el mismo en iPhone y en Android.
    nonisolated static func codigo(_ error: Error) -> Int {
        #if SKIP
        // skip-firebase ya traduce casi todos al número de iPhone; los que no (como entrar sin cuenta) se traducen acá.
        if let conocido = error as? NSError { return conocido.code }
        return codigoDeErrorAndroid(error)
        #else
        return (error as NSError).code
        #endif
    }

    nonisolated static func explicar(_ codigo: Int) -> String {
        // Cada número es un error de Firebase.
        switch codigo {
        case 17004, 17009, 17011: return "El mail o la contraseña no coinciden."
        case 17005: return "Esta cuenta está deshabilitada."
        case 17006: return "El ingreso con mail no está activado en Firebase."
        case 17007: return "Ya hay una cuenta con ese mail. Probá entrar."
        case 17008, 17034: return "Revisá el mail, parece mal escrito."
        case 17010: return "Demasiados intentos. Esperá unos minutos."
        case 17020: return "No hay conexión. Revisá internet y probá de nuevo."
        case 17026: return "La contraseña es muy corta: usá al menos 6 caracteres."
        case 17015: return "Esa forma de entrar ya está en tu cuenta."
        case 17025: return "Esa cuenta de Google ya es de otro usuario de One."
        case 17012: return "Ya tenés una cuenta con ese mail: entrá con tu contraseña y vinculá Google desde Configurar."
        case 17014, 17024: return "Volvé a entrar a tu cuenta y probá de nuevo."
        default: return "Algo salió mal. Probá de nuevo."
        }
    }
}
