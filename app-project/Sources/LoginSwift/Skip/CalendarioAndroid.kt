package login.swift

import android.content.Intent
import android.provider.CalendarContract
import skip.foundation.ProcessInfo

// Abre la app de calendario con el partido cargado, para guardarlo con un toque. No hace falta pedir permiso.
// Lo usa CalendarioView.swift. Devuelve false si el teléfono no tiene app de calendario.
internal fun agregarAlCalendarioAndroid(titulo: String, inicio: Double, fin: Double, lugar: String, detalle: String): Boolean {
    val contexto = ProcessInfo.processInfo.androidContext
    val intento = Intent(Intent.ACTION_INSERT).apply {
        data = CalendarContract.Events.CONTENT_URI
        putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, (inicio * 1000.0).toLong())
        putExtra(CalendarContract.EXTRA_EVENT_END_TIME, (fin * 1000.0).toLong())
        putExtra(CalendarContract.Events.TITLE, titulo)
        putExtra(CalendarContract.Events.EVENT_LOCATION, lugar)
        putExtra(CalendarContract.Events.DESCRIPTION, detalle)
        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    }
    return try {
        contexto.startActivity(intento)
        true
    } catch (e: Exception) {
        false
    }
}
