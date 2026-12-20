// Foundation trae lo básico de Apple: fechas, textos, archivos.
import Foundation
// OSLog escribe mensajes en la consola para encontrar errores.
import OSLog
// SwiftUI es la biblioteca con la que se dibujan las pantallas.
import SwiftUI

/// A logger for the LoginSwift module.
let logger: Logger = Logger(subsystem: "com.uch4.OneMore", category: "LoginSwift")

/// The shared top-level view for the app, loaded from the platform-specific App delegates below.
///
/// Pide la cuenta y después carga las cuatro pestañas de la app.
public struct LoginSwiftRootView : View {
    // init arma el objeto. Está vacío porque no hay nada que preparar, pero tiene que ser público.
    public init() {
    }

    // body es lo que se ve. Toda pantalla de SwiftUI es una View con un body.
    public var body: some View {
        EntradaView()
            // task corre código apenas aparece la pantalla.
            .task {
                logger.info("Skip app logs are viewable in the Xcode console for iOS; Android logs can be viewed in Studio or using adb logcat")
            }
    }
}

/// Global application delegate functions.
///
/// These functions can update a shared observable object to communicate app state changes to interested views.
public final class LoginSwiftAppDelegate : Sendable {
    // shared: un único objeto para toda la app (patrón "singleton").
    public static let shared = LoginSwiftAppDelegate()

    // init privado: nadie más puede crear otro.
    private init() {
    }

    // Se llama una vez, cuando arranca la app: acá se conecta Firebase.
    public func onInit() {
        Nube.configurar()
    }

    // Las que siguen las llama el teléfono en cada momento de la vida de la app. Por ahora solo lo anotan.
    public func onLaunch() {
        logger.debug("onLaunch")
    }

    // La app vuelve a estar en pantalla.
    public func onResume() {
        logger.debug("onResume")
    }

    // La app deja de estar en uso.
    public func onPause() {
        logger.debug("onPause")
    }

    // La app ya no se ve.
    public func onStop() {
        logger.debug("onStop")
    }

    // El teléfono está por cerrar la app.
    public func onDestroy() {
        logger.debug("onDestroy")
    }

    // Al teléfono le queda poca memoria.
    public func onLowMemory() {
        logger.debug("onLowMemory")
    }
}
