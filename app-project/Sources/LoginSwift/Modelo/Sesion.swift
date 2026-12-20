import Foundation
import Observation
#if SKIP
import SkipFirebaseAuth
#else
import FirebaseAuth
#endif

/// Quién está usando la app: entrar, crear la cuenta y salir.
@MainActor @Observable final class Sesion {
    enum Estado {
        case cargando, fuera, sinPerfil, sinConexion, dentro
    }

    private(set) var estado: Estado = .cargando
    private(set) var tienda: Tienda? = nil
    private(set) var mail: String = ""
    private(set) var ocupada: Bool = false
    var mensaje: String = ""

    private var nube: Nube? = nil

    /// Se llama una sola vez, al abrir la app.
    func empezar() {
        guard estado == .cargando, tienda == nil, nube == nil else { return }
        guard Nube.disponible else {
            tienda = Tienda(almacen: AlmacenLocal())
            estado = .dentro
            return
        }
        _ = Auth.auth().addStateDidChangeListener { _, usuario in
            let uid: String? = usuario?.uid
            let correo: String = usuario?.email ?? ""
            Task { @MainActor in await self.cambiarUsuario(uid, correo) }
        }
    }

    private func cambiarUsuario(_ uid: String?, _ correo: String) async {
        if let uid, uid == nube?.uid { return }
        tienda?.desconectar()
        tienda = nil
        nube = nil
        mail = correo
        guard let uid else {
            estado = .fuera
            return
        }
        nube = Nube(uid: uid)
        await cargarPerfil()
    }

    func cargarPerfil() async {
        guard let nube else { return }
        estado = .cargando
        do {
            let perfil = try await nube.traerPerfil()
            // Mientras esperaba pudo cerrar sesión o entrar otra persona.
            guard self.nube?.uid == nube.uid else { return }
            if let perfil { abrir(nube, perfil) } else { estado = .sinPerfil }
        } catch {
            logger.error("No se pudo leer el perfil: \(error)")
            if self.nube?.uid == nube.uid { estado = .sinConexion }
        }
    }

    private func abrir(_ nube: Nube, _ perfil: Perfil) {
        tienda = Tienda(nube: nube, perfil: perfil)
        estado = .dentro
    }

    func completarPerfil(nombre: String, puestos: [String: String], lugar: Lugar?) async {
        guard let nube else { return }
        let limpio = String(nombre.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        let elegida = lugar?.zona ?? ""
        let zona = String((elegida.isEmpty ? "Zona marcada" : elegida).prefix(60))
        let perfil = Perfil(id: nube.uid, nombre: limpio, puestos: puestos, zona: zona, punto: lugar?.punto ?? Coordenada.inicial, radioKm: 5, appMapas: .sistema)
        await intentar {
            try await nube.guardarPerfil(perfil)
            self.abrir(nube, perfil)
        }
    }

    func entrar(mail: String, clave: String) async {
        await intentar { _ = try await Auth.auth().signIn(withEmail: self.limpiar(mail), password: clave) }
    }

    func crearCuenta(mail: String, clave: String) async {
        await intentar { _ = try await Auth.auth().createUser(withEmail: self.limpiar(mail), password: clave) }
    }

    func recuperarClave(mail: String) async {
        await intentar {
            try await Auth.auth().sendPasswordReset(withEmail: self.limpiar(mail))
            self.mensaje = "Si ese mail tiene una cuenta, te llega un enlace para cambiar la contraseña."
        }
    }

    func salir() {
        tienda?.desconectar()
        do {
            try Auth.auth().signOut()
        } catch {
            logger.error("No se pudo cerrar la sesión: \(error)")
        }
    }

    private func limpiar(_ mail: String) -> String {
        mail.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func intentar(_ accion: @escaping () async throws -> Void) async {
        guard !ocupada else { return }
        ocupada = true
        mensaje = ""
        do {
            try await accion()
        } catch {
            logger.error("Falló una operación de la cuenta: \(error)")
            mensaje = Sesion.explicar((error as NSError).code)
        }
        ocupada = false
    }

    /// Los códigos son los de Firebase Auth, iguales en iOS y Android.
    nonisolated static func explicar(_ codigo: Int) -> String {
        switch codigo {
        case 17004, 17009, 17011: return "El mail o la contraseña no coinciden."
        case 17005: return "Esta cuenta está deshabilitada."
        case 17006: return "El ingreso con mail no está activado en Firebase."
        case 17007: return "Ya hay una cuenta con ese mail. Probá entrar."
        case 17008, 17034: return "Revisá el mail, parece mal escrito."
        case 17010: return "Demasiados intentos. Esperá unos minutos."
        case 17020: return "No hay conexión. Revisá internet y probá de nuevo."
        case 17026: return "La contraseña es muy corta: usá al menos 6 caracteres."
        default: return "Algo salió mal. Probá de nuevo."
        }
    }
}
