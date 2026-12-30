package login.swift

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.SystemClock
import android.view.View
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
                val ahora = System.currentTimeMillis()
                val libres = datos.getInt("libres", 0)
                val total = datos.getInt("total", 0)
                val falta = datos.getString("falta", "") ?: ""
                val clima = datos.getString("clima", "") ?: ""
                val faltaMs = fecha - ahora
                vista.setTextViewText(R.id.widget_cuando, cuando(fecha))
                vista.setTextViewText(R.id.widget_cancha, datos.getString("cancha", "") ?: "")
                // Cuenta regresiva que corre sola (la maneja Android), solo dentro de las 24 h.
                if (faltaMs in 1..(24 * 3600_000L)) {
                    vista.setViewVisibility(R.id.widget_reloj, View.VISIBLE)
                    vista.setChronometer(R.id.widget_reloj, SystemClock.elapsedRealtime() + faltaMs, "Empieza en %s", true)
                    if (Build.VERSION.SDK_INT >= 24) vista.setChronometerCountDown(R.id.widget_reloj, true)
                } else {
                    vista.setViewVisibility(R.id.widget_reloj, View.GONE)
                }
                // Barra de cupos: ocupados de total.
                if (total > 0) {
                    val ocupados = (total - libres).coerceIn(0, total)
                    vista.setViewVisibility(R.id.widget_fila_cupos, View.VISIBLE)
                    vista.setProgressBar(R.id.widget_barra, total, ocupados, false)
                    vista.setTextViewText(R.id.widget_cuenta, "$ocupados/$total")
                } else {
                    vista.setViewVisibility(R.id.widget_fila_cupos, View.GONE)
                }
                val texto = if (libres <= 0) "¡Equipo completo!" else falta.ifEmpty { if (libres == 1) "Falta 1" else "Faltan $libres" }
                vista.setTextViewText(R.id.widget_faltan, texto)
                vista.setViewVisibility(R.id.widget_clima, if (clima.isEmpty()) View.GONE else View.VISIBLE)
                vista.setTextViewText(R.id.widget_clima, clima)
                // Color según el momento: naranja si falta gente y empieza en menos de 3 h; lima si está completo.
                val fondo = when {
                    faltaMs <= 0 -> R.drawable.widget_fondo
                    libres > 0 && faltaMs < 3 * 3600_000L -> R.drawable.widget_fondo_urgente
                    libres <= 0 -> R.drawable.widget_fondo_completo
                    else -> R.drawable.widget_fondo
                }
                vista.setInt(R.id.widget_raiz, "setBackgroundResource", fondo)
                vista.setTextViewText(R.id.widget_titulo, if (faltaMs <= 0) "🟢 En juego" else "⚽ Tu próximo partido")
                destino = Uri.parse("onefutbol://partido/$id")
            } else {
                vista.setTextViewText(R.id.widget_cuando, "Sin partidos")
                vista.setTextViewText(R.id.widget_cancha, "Buscá uno cerca en One")
                vista.setTextViewText(R.id.widget_faltan, "")
                vista.setViewVisibility(R.id.widget_reloj, View.GONE)
                vista.setViewVisibility(R.id.widget_fila_cupos, View.GONE)
                vista.setViewVisibility(R.id.widget_clima, View.GONE)
                vista.setInt(R.id.widget_raiz, "setBackgroundResource", R.drawable.widget_fondo)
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
