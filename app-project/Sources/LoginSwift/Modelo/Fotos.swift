import Foundation
#if !SKIP && canImport(UIKit)
import UIKit
#endif

/// Fotos de perfil. Las revisa el servidor con IA antes de guardarlas (servidor-avisos/src/fotos.js).
enum Fotos {
    static let servidor = "https://uchalabs.pages.dev/foto"

    /// Dónde se ve la foto de alguien. version cambia la dirección para no ver una vieja guardada.
    static func direccion(_ uid: String, version: Double = 0.0) -> URL? {
        let extra = version > 0.0 ? "?v=\(Int(version))" : ""
        return URL(string: servidor + "/" + uid + extra)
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
