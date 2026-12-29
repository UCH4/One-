import Foundation
#if !SKIP && canImport(UIKit)
import UIKit
#endif

/// Fotos de perfil. Las revisa el servidor con IA antes de guardarlas (servidor-avisos/src/fotos.js).
enum Fotos {
    static let servidor = "https://uchalabs.pages.dev/foto"

    /// Dónde se ve la foto de alguien. version cambia la dirección para no ver una vieja guardada.
    static func direccion(_ uid: String, version: Double = 0.0) -> URL? {
        // Los anotados desde la web ("ext:Nombre") no tienen cuenta ni foto: ni se pide.
        guard Fotos.tieneCuenta(uid) else { return nil }
        let extra = version > 0.0 ? "?v=\(Int(version))" : ""
        return URL(string: servidor + "/" + uid + extra)
    }

    /// Baja la foto de alguien (nil si no tiene o no hay internet). Para dibujarla en la tarjeta que se comparte.
    static func bajar(_ uid: String, version: Double = 0.0) async -> Data? {
        guard let url = direccion(uid, version: version) else { return nil }
        do {
            let (datos, respuesta) = try await URLSession.shared.data(from: url)
            guard (respuesta as? HTTPURLResponse)?.statusCode == 200, !datos.isEmpty else { return nil }
            return datos
        } catch {
            return nil
        }
    }

    /// Guarda la foto en un archivo temporal y devuelve la ruta ("" si no hay foto). Android la lee desde ahí.
    static func archivoTemporal(_ datos: Data?) -> String {
        guard let datos else { return "" }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("foto-tarjeta.jpg")
        do {
            try datos.write(to: url)
            return url.path
        } catch {
            return ""
        }
    }

    /// Es un usuario de One (los ids de Firebase son solo letras y números).
    static func tieneCuenta(_ uid: String) -> Bool {
        let permitidos = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        guard !uid.isEmpty && uid.count <= 64 else { return false }
        for letra in uid where !permitidos.contains(letra) { return false }
        return true
    }

    #if !SKIP && canImport(UIKit)
    /// En iPhone: cuadrado del centro, a 512 px, en JPEG. En Android lo hace FotoAndroid.kt.
    static func achicar(_ datos: Data) -> Data? {
        guard let original = UIImage(data: datos) else { return nil }
        let lado = min(original.size.width, original.size.height)
        let formato = UIGraphicsImageRendererFormat()
        formato.scale = 1.0
        let dibujante = UIGraphicsImageRenderer(size: CGSize(width: 512.0, height: 512.0), format: formato)
        let imagen = dibujante.image { _ in
            let escala = 512.0 / lado
            let ancho = original.size.width * escala
            let alto = original.size.height * escala
            original.draw(in: CGRect(x: (512.0 - ancho) / 2.0, y: (512.0 - alto) / 2.0, width: ancho, height: alto))
        }
        return imagen.jpegData(compressionQuality: 0.82)
    }
    #endif
}

/// Una foto del álbum de un partido. Los bytes los guarda el servidor; acá va la ficha.
struct FotoPartido: Identifiable, Hashable {
    var id: String
    var autorId: String
    var autorNombre: String
    var fecha: Date
    var reportes: [String] = []

    static let maximoPorPartido: Int = 30
    static let maximoPorPersona: Int = 5
    /// Con 2 reportes se oculta para todos hasta que se revise.
    static let reportesParaOcultar: Int = 2

    /// Solo para el modo demo: una imagen guardada en el teléfono.
    var local: String = ""

    var direccion: String { local.isEmpty ? "https://uchalabs.pages.dev/ver-foto-partido/\(id)" : local }

    /// Se muestra: no la ocultaron los reportes ni la reporté yo.
    func visible(para yo: String) -> Bool { reportes.count < FotoPartido.reportesParaOcultar && !reportes.contains(yo) }

    /// Se pueden subir desde media hora antes de empezar hasta 7 días después.
    static func puedeSubir(_ partido: Partido, ahora: Date = Date()) -> Bool {
        let desde = partido.fecha.addingTimeInterval(-1800.0)
        let hasta = partido.fecha.addingTimeInterval(7.0 * 86400.0)
        return !partido.cancelado && ahora >= desde && ahora <= hasta
    }
}
