import Foundation
#if !SKIP && canImport(UIKit)
import UIKit
#endif

/// Copiar un texto para pegarlo en otra app (por ejemplo, el alias en Mercado Pago).
enum Portapapeles {
    static func copiar(_ texto: String) {
        #if SKIP
        copiarAndroid(texto)
        #elseif canImport(UIKit)
        UIPasteboard.general.string = texto
        #endif
    }

    /// En la beta de Android se puede sacudir el teléfono para reportar con captura.
    static var sacudirParaReportar: Bool {
        #if SKIP
        return hayReporteConCaptura()
        #else
        return false
        #endif
    }
}
