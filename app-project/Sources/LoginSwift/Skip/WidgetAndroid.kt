package login.swift

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import skip.foundation.ProcessInfo

// Guarda mi próximo partido para el widget (WidgetOne.kt, en la app de Android) y le pide que se redibuje.
// id vacío = no hay partido.
internal fun guardarWidgetAndroid(modo: String, id: String, fecha: Double, cancha: String, libres: Int, total: Int, falta: String, clima: String, esMio: Boolean, cabecera: String, grande: String, detalle: String, opciones: String, votos: String) {
    val contexto: Context = ProcessInfo.processInfo.androidContext
    contexto.getSharedPreferences("one_widget", Context.MODE_PRIVATE).edit()
        .putString("modo", modo)
        .putString("id", id)
        .putBoolean("esMio", esMio)
        .putString("cabecera", cabecera)
        .putString("grande", grande)
        .putString("detalle", detalle)
        .putString("opciones", opciones)
        .putString("votos", votos)
        .putLong("fecha", (fecha * 1000.0).toLong())
        .putString("cancha", cancha)
        .putInt("libres", libres)
        .putInt("total", total)
        .putString("falta", falta)
        .putString("clima", clima)
        .apply()
    val componente = ComponentName(contexto.packageName, "login.swift.WidgetOne")
    val ids = AppWidgetManager.getInstance(contexto).getAppWidgetIds(componente)
    if (ids.isEmpty()) return
    val pedido = Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).setComponent(componente)
    pedido.putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
    contexto.sendBroadcast(pedido)
}
