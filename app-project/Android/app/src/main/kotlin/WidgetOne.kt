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

        private val PUNTOS = intArrayOf(R.id.widget_p0, R.id.widget_p1, R.id.widget_p2, R.id.widget_p3, R.id.widget_p4, R.id.widget_p5,
            R.id.widget_p6, R.id.widget_p7, R.id.widget_p8, R.id.widget_p9, R.id.widget_p10, R.id.widget_p11)

        /// Deja todo oculto y vacío; cada modo prende lo suyo.
        private fun limpiar(v: RemoteViews) {
            for (id in intArrayOf(R.id.widget_reloj, R.id.widget_puntos, R.id.widget_fila_cupos, R.id.widget_v0, R.id.widget_v1, R.id.widget_clima, R.id.widget_boton))
                v.setViewVisibility(id, View.GONE)
            for (id in intArrayOf(R.id.widget_cuando, R.id.widget_cancha, R.id.widget_faltan)) v.setTextViewText(id, "")
            v.setFloat(R.id.widget_cuando, "setTextSize", 22f)
            v.setInt(R.id.widget_raiz, "setBackgroundResource", R.drawable.widget_fondo)
        }

        private fun boton(v: RemoteViews, texto: String, naranja: Boolean = false) {
            v.setViewVisibility(R.id.widget_boton, View.VISIBLE)
            v.setTextViewText(R.id.widget_boton, texto)
            v.setInt(R.id.widget_boton, "setBackgroundResource", if (naranja) R.drawable.widget_boton_naranja else R.drawable.widget_boton)
        }

        fun armar(contexto: Context): RemoteViews {
            val datos = contexto.getSharedPreferences("one_widget", Context.MODE_PRIVATE)
            val modo = datos.getString("modo", "partido") ?: "partido"
            val id = datos.getString("id", "") ?: ""
            val fecha = datos.getLong("fecha", 0L)
            val ahora = System.currentTimeMillis()
            val vista = RemoteViews(contexto.packageName, R.layout.widget_one)
            limpiar(vista)
            var destino: Uri? = null
            val cabecera = datos.getString("cabecera", "") ?: ""
            val grande = datos.getString("grande", "") ?: ""
            val detalle = datos.getString("detalle", "") ?: ""
            val vigente = id.isNotEmpty() && when (modo) {
                "partido" -> fecha > ahora - HORAS_JUGANDO * 3600_000L
                "despues" -> fecha > ahora - (HORAS_JUGANDO + 12) * 3600_000L
                "cerca" -> fecha > ahora
                else -> true
            }
            if (!vigente) {
                vista.setTextViewText(R.id.widget_titulo, "⚽ One")
                vista.setTextViewText(R.id.widget_cuando, "Sin partidos")
                vista.setTextViewText(R.id.widget_cancha, "Buscá uno cerca en One")
            } else when (modo) {
                "despues" -> {
                    vista.setTextViewText(R.id.widget_titulo, cabecera)
                    vista.setTextViewText(R.id.widget_cuando, grande)
                    vista.setTextViewText(R.id.widget_cancha, detalle)
                    boton(vista, "Votar figura")
                    destino = Uri.parse("onefutbol://partido/$id")
                }
                "votacion" -> {
                    vista.setTextViewText(R.id.widget_titulo, cabecera)
                    vista.setTextViewText(R.id.widget_cuando, grande)
                    vista.setFloat(R.id.widget_cuando, "setTextSize", 18f)
                    val opciones = (datos.getString("opciones", "") ?: "").split("\n").filter { it.isNotEmpty() }
                    val votos = (datos.getString("votos", "") ?: "").split(",").mapNotNull { it.toIntOrNull() }
                    val maximo = maxOf(1, votos.maxOrNull() ?: 1)
                    val filas = arrayOf(intArrayOf(R.id.widget_v0, R.id.widget_v0_texto, R.id.widget_v0_barra, R.id.widget_v0_n),
                        intArrayOf(R.id.widget_v1, R.id.widget_v1_texto, R.id.widget_v1_barra, R.id.widget_v1_n))
                    for (i in 0 until minOf(2, opciones.size)) {
                        val n = votos.getOrElse(i) { 0 }
                        vista.setViewVisibility(filas[i][0], View.VISIBLE)
                        vista.setTextViewText(filas[i][1], opciones[i])
                        vista.setProgressBar(filas[i][2], maximo, n, false)
                        vista.setTextViewText(filas[i][3], "$n")
                    }
                    boton(vista, "Votar")
                    destino = Uri.parse("onefutbol://votar/$id")
                }
                "racha" -> {
                    vista.setTextViewText(R.id.widget_titulo, cabecera)
                    vista.setTextViewText(R.id.widget_cuando, grande)
                    vista.setFloat(R.id.widget_cuando, "setTextSize", if (grande.length > 12) 22f else 30f)
                    vista.setTextViewText(R.id.widget_cancha, detalle)
                    vista.setTextViewText(R.id.widget_faltan, datos.getString("falta", "") ?: "")
                    // Si esta semana no jugó, la racha está en juego: botón para buscar partido.
                    if (datos.getBoolean("esMio", false)) boton(vista, "Buscar partido", naranja = true)
                }
                "cerca" -> {
                    vista.setTextViewText(R.id.widget_titulo, cabecera)
                    vista.setTextViewText(R.id.widget_cuando, grande)
                    vista.setFloat(R.id.widget_cuando, "setTextSize", 34f)
                    vista.setTextViewText(R.id.widget_cancha, detalle)
                    vista.setTextViewText(R.id.widget_faltan, datos.getString("falta", "") ?: "")
                    boton(vista, "Ver")
                    destino = Uri.parse("onefutbol://partido/$id")
                }
                else -> {
                    val libres = datos.getInt("libres", 0)
                    val total = datos.getInt("total", 0)
                    val falta = datos.getString("falta", "") ?: ""
                    val clima = datos.getString("clima", "") ?: ""
                    val faltaMs = fecha - ahora
                    val urgente = libres > 0 && faltaMs in 1 until 3 * 3600_000L
                    vista.setTextViewText(R.id.widget_titulo, if (faltaMs <= 0) "🟢 En juego" else "⚽ Tu próximo partido")
                    vista.setTextViewText(R.id.widget_cuando, cuando(fecha))
                    vista.setTextViewText(R.id.widget_cancha, datos.getString("cancha", "") ?: "")
                    // Cuenta regresiva que corre sola (la maneja Android), solo dentro de las 24 h.
                    if (faltaMs in 1..(24 * 3600_000L)) {
                        vista.setViewVisibility(R.id.widget_reloj, View.VISIBLE)
                        vista.setChronometer(R.id.widget_reloj, SystemClock.elapsedRealtime() + faltaMs, "Empieza en %s", true)
                        if (Build.VERSION.SDK_INT >= 24) vista.setChronometerCountDown(R.id.widget_reloj, true)
                    }
                    // Cupos: un puntito por lugar (hasta 12); si son más, una barra.
                    val ocupados = (total - libres).coerceIn(0, maxOf(total, 0))
                    if (total in 1..12) {
                        vista.setViewVisibility(R.id.widget_puntos, View.VISIBLE)
                        for (i in 0 until 12) {
                            vista.setViewVisibility(PUNTOS[i], if (i < total) View.VISIBLE else View.GONE)
                            vista.setImageViewResource(PUNTOS[i], if (i < ocupados) R.drawable.widget_punto else R.drawable.widget_punto_vacio)
                        }
                    } else if (total > 12) {
                        vista.setViewVisibility(R.id.widget_fila_cupos, View.VISIBLE)
                        vista.setProgressBar(R.id.widget_barra, total, ocupados, false)
                        vista.setTextViewText(R.id.widget_cuenta, "$ocupados/$total")
                    }
                    vista.setTextViewText(R.id.widget_faltan, if (libres <= 0) "¡Equipo completo!" else falta.ifEmpty { if (libres == 1) "Falta 1" else "Faltan $libres" })
                    if (clima.isNotEmpty()) { vista.setViewVisibility(R.id.widget_clima, View.VISIBLE); vista.setTextViewText(R.id.widget_clima, clima) }
                    val fondo = when {
                        faltaMs <= 0 -> R.drawable.widget_fondo
                        urgente -> R.drawable.widget_fondo_urgente
                        libres <= 0 -> R.drawable.widget_fondo_completo
                        else -> R.drawable.widget_fondo
                    }
                    vista.setInt(R.id.widget_raiz, "setBackgroundResource", fondo)
                    // Al que organiza, si falta gente y empieza pronto: atajo al partido para pedir refuerzo.
                    if (urgente && datos.getBoolean("esMio", false)) boton(vista, "Pedir refuerzo", naranja = true)
                    destino = Uri.parse("onefutbol://partido/$id")
                }
            }
            // Tocar el widget (o su botón) abre lo que muestra; sin nada, abre la app.
            val abrir = if (destino != null) Intent(Intent.ACTION_VIEW, destino).setPackage(contexto.packageName)
                else Intent(Intent.ACTION_MAIN).setClassName(contexto.packageName, "login.swift.MainActivity")
            val toque = PendingIntent.getActivity(contexto, 0, abrir, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            vista.setOnClickPendingIntent(R.id.widget_raiz, toque)
            vista.setOnClickPendingIntent(R.id.widget_boton, toque)
            return vista
        }
    }
}
