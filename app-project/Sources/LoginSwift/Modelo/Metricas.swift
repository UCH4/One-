import Foundation
#if SKIP
import SkipFirebaseAnalytics
import SkipFirebaseCrashlytics
#else
import FirebaseAnalytics
import FirebaseCrashlytics
#endif

/// Qué se usa de la app y qué falla, para saber qué mejorar. Nunca lleva nombres, mails ni ubicaciones.
/// Los eventos se ven en Firebase > Analytics y los errores en Firebase > Crashlytics.
enum Metricas {
    /// Un evento: "partido_creado", "pidio_lugar"... Los datos son cortos y sin nada personal.
    static func evento(_ nombre: String, _ datos: [String: String] = [:]) {
        guard Nube.disponible else { return }
        var parametros: [String: Any] = [:]
        for (clave, valor) in datos { parametros[clave] = String(valor.prefix(100)) }
        Analytics.logEvent(nombre, parameters: parametros.isEmpty ? nil : parametros)
    }

    /// Un error que no cerró la app pero conviene ver (por ejemplo, Firestore rechazó un cambio).
    static func error(_ error: Error, en donde: String) {
        guard Nube.disponible else { return }
        Crashlytics.crashlytics().log(donde)
        Crashlytics.crashlytics().record(error: error)
    }
}
