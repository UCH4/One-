package login.swift

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import skip.foundation.ProcessInfo

// Guarda mi próximo partido para el widget (WidgetOne.kt, en la app de Android) y le pide que se redibuje.
// id vacío = no hay partido.
internal fun guardarWidgetAndroid(id: String, fecha: Double, cancha: String, libres: Int, total: Int, falta: String, clima: String) {
    val contexto: Context = ProcessInfo.processInfo.androidContext
    contexto.getSharedPreferences("one_widget", Context.MODE_PRIVATE).edit()
        .putString("id", id)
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
