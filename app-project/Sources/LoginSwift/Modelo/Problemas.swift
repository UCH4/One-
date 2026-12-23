import Foundation

/// Un problema que reporta alguien desde la app (Configurar > Reportar un problema).
/// Se guarda en one_problemas y se lee solo desde la consola de Firebase.
struct Problema: Hashable {
    var id: String
    var autorId: String
    /// Qué pasó, con sus palabras (hasta 1000 letras).
    var texto: String
    /// Número de versión instalada, sistema y teléfono: sin nada personal.
    var version: Int
    var plataforma: String
    var sistema: String
    var fecha: Date

    /// "android" o "ios".
    static var plataformaActual: String {
        #if SKIP
        return "android"
        #else
        return "ios"
        #endif
    }

    /// Versión del sistema, por ejemplo "Version 17.2 (Build 21C62)" o la de Android.
    static var sistemaActual: String {
        String(ProcessInfo.processInfo.operatingSystemVersionString.prefix(60))
    }
}
