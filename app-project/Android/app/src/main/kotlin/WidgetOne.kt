package login.swift

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

// Widget de la pantalla de inicio: mi próximo partido (día y hora, cancha, cuántos faltan).
// Los datos los guarda la app (Skip/WidgetAndroid.kt) en "one_widget". Sin nombres ni fotos de nadie.
class WidgetOne : AppWidgetProvider() {
    override fun onUpdate(contexto: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, armar(contexto))
    }

    companion object {
        const val HORAS_JUGANDO = 2

        /// "Hoy 21:00", "Mañana 21:00", "Jue 8/1 21:00" o "Jugando ahora".
        fun cuando(fecha: Long, ahora: Long = System.currentTimeMillis()): String {
            if (fecha <= ahora) return "Jugando ahora"
            val hora = SimpleDateFormat("HH:mm", Locale("es", "AR")).format(fecha)
            val c = Calendar.getInstance()
            val hoy = c.get(Calendar.DAY_OF_YEAR) to c.get(Calendar.YEAR)
            c.add(Calendar.DAY_OF_YEAR, 1)
            val manana = c.get(Calendar.DAY_OF_YEAR) to c.get(Calendar.YEAR)
            c.timeInMillis = fecha
            val dia = c.get(Calendar.DAY_OF_YEAR) to c.get(Calendar.YEAR)
            return when (dia) {
                hoy -> "Hoy $hora"
                manana -> "Mañana $hora"
                else -> SimpleDateFormat("EEE d/M", Locale("es", "AR")).format(fecha).replaceFirstChar { it.uppercase() } + " $hora"
            }
        }

        fun armar(contexto: Context): RemoteViews {
            val datos = contexto.getSharedPreferences("one_widget", Context.MODE_PRIVATE)
            val id = datos.getString("id", "") ?: ""
            val fecha = datos.getLong("fecha", 0L)
            val vigente = id.isNotEmpty() && fecha > System.currentTimeMillis() - HORAS_JUGANDO * 3600_000L
            val vista = RemoteViews(contexto.packageName, R.layout.widget_one)
            var destino: Uri = Uri.EMPTY
            if (vigente) {
                val libres = datos.getInt("libres", 0)
                vista.setTextViewText(R.id.widget_cuando, cuando(fecha))
                vista.setTextViewText(R.id.widget_cancha, datos.getString("cancha", "") ?: "")
                vista.setTextViewText(R.id.widget_faltan, if (libres <= 0) "Equipo completo" else if (libres == 1) "Falta 1" else "Faltan $libres")
                destino = Uri.parse("onefutbol://partido/$id")
            } else {
                vista.setTextViewText(R.id.widget_cuando, "Sin partidos")
                vista.setTextViewText(R.id.widget_cancha, "Buscá uno cerca en One")
                vista.setTextViewText(R.id.widget_faltan, "")
            }
            // Con partido: abre ese partido. Sin partido: abre la app.
            val abrir = if (vigente) Intent(Intent.ACTION_VIEW, destino).setPackage(contexto.packageName)
                else Intent(Intent.ACTION_MAIN).setClassName(contexto.packageName, "login.swift.MainActivity")
            val toque = PendingIntent.getActivity(contexto, 0, abrir, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            vista.setOnClickPendingIntent(R.id.widget_raiz, toque)
            return vista
        }
    }
}
