package login.swift

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import skip.foundation.ProcessInfo

// Copiar texto en Android (el alias para pagar). Lo usa Portapapeles.swift.
internal fun copiarAndroid(texto: String) {
    val contexto = ProcessInfo.processInfo.androidContext
    val portapapeles = contexto.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
    portapapeles.setPrimaryClip(ClipData.newPlainText("One", texto))
}

/// En la beta de Android, sacudir el teléfono abre el reporte con captura. Lo prende MainActivity.
object ReporteConCaptura {
    var activo: Boolean = false
}

internal fun hayReporteConCaptura(): Boolean = ReporteConCaptura.activo
