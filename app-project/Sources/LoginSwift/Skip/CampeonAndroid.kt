package login.swift

import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import androidx.core.content.FileProvider
import java.io.File

/// Dibuja el cartel del campeón de un torneo (el mismo de CartelCampeon) y abre "Compartir" de Android.
internal fun compartirCampeonAndroid(torneo: String, campeon: String, final: String, detalle: String) {
    val actividad = PermisoAvisos.actividadActual?.get() ?: return
    val ancho = 1080
    // 9:16, como las historias de Instagram.
    val alto = 1920
    val imagen = Bitmap.createBitmap(ancho, alto, Bitmap.Config.ARGB_8888)
    val lienzo = Canvas(imagen)
    val fondo = Color.rgb(14, 59, 42)
    val panel = Color.rgb(21, 80, 58)
    val barra = Color.rgb(10, 44, 31)
    val lima = Color.rgb(216, 243, 78)
    val tenue = Color.rgb(201, 222, 211)
    lienzo.drawColor(barra)
    val pincel = Paint(Paint.ANTI_ALIAS_FLAG)
    val carta = RectF(60f, 60f, ancho - 60f, alto - 60f)
    pincel.shader = LinearGradient(carta.left, carta.top, carta.right, carta.bottom, intArrayOf(panel, fondo, barra), null, Shader.TileMode.CLAMP)
    lienzo.drawRoundRect(carta, 84f, 84f, pincel)
    pincel.shader = null
    pincel.style = Paint.Style.STROKE
    pincel.strokeWidth = 10f
    pincel.color = lima
    lienzo.drawRoundRect(carta, 84f, 84f, pincel)
    pincel.style = Paint.Style.FILL

    fun texto(t: String, y: Float, tamano: Float, color: Int, negrita: Boolean = true) {
        val p = Paint(Paint.ANTI_ALIAS_FLAG)
        p.color = color
        p.textSize = tamano
        p.typeface = Typeface.create(Typeface.SANS_SERIF, if (negrita) Typeface.BOLD else Typeface.NORMAL)
        p.textAlign = Paint.Align.CENTER
        val medida = p.measureText(t)
        if (medida > 860f) p.textSize = tamano * 860f / medida
        lienzo.drawText(t, ancho / 2f, y, p)
    }
    texto("🏆", 360f, 240f, Color.WHITE)
    texto("CAMPEÓN", 500f, 64f, tenue)
    texto(campeon.uppercase(), 640f, 120f, lima)
    texto(torneo, 760f, 60f, Color.WHITE)
    if (final.isNotEmpty()) texto(final, 880f, 56f, Color.WHITE, negrita = false)
    if (detalle.isNotEmpty()) texto(detalle, 960f, 44f, tenue, negrita = false)
    texto("Armá tu torneo en One · @ucha.lab", alto - 120f, 40f, tenue, negrita = false)

    val carpeta = File(actividad.cacheDir, "tarjetas")
    carpeta.mkdirs()
    val archivo = File(carpeta, "campeon-one.png")
    archivo.outputStream().use { imagen.compress(Bitmap.CompressFormat.PNG, 100, it) }
    val uri = FileProvider.getUriForFile(actividad, actividad.packageName + ".tarjetas", archivo)
    val compartir = Intent(Intent.ACTION_SEND).apply {
        type = "image/png"
        putExtra(Intent.EXTRA_STREAM, uri)
        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    }
    actividad.startActivity(Intent.createChooser(compartir, "Compartir el campeón"))
}

/// "Tu mes en One": el mismo cartel de ResumenMesView, dibujado para compartir en Android.
internal fun compartirMesAndroid(nombre: String, numeros: String, companero: String, titulo: String = "MI MES EN ONE", archivo: String = "mes-one.png", aviso: String = "Compartir mi mes") {
    val actividad = PermisoAvisos.actividadActual?.get() ?: return
    val ancho = 1080
    val alto = 1350
    val imagen = Bitmap.createBitmap(ancho, alto, Bitmap.Config.ARGB_8888)
    val lienzo = Canvas(imagen)
    val fondo = Color.rgb(14, 59, 42)
    val panel = Color.rgb(21, 80, 58)
    val barra = Color.rgb(10, 44, 31)
    val lima = Color.rgb(216, 243, 78)
    val tenue = Color.rgb(201, 222, 211)
    lienzo.drawColor(barra)
    val pincel = Paint(Paint.ANTI_ALIAS_FLAG)
    val carta = RectF(60f, 60f, ancho - 60f, alto - 60f)
    pincel.shader = LinearGradient(carta.left, carta.top, carta.right, carta.bottom, intArrayOf(panel, fondo, barra), null, Shader.TileMode.CLAMP)
    lienzo.drawRoundRect(carta, 84f, 84f, pincel)
    pincel.shader = null
    pincel.style = Paint.Style.STROKE
    pincel.strokeWidth = 10f
    pincel.color = lima
    lienzo.drawRoundRect(carta, 84f, 84f, pincel)

    fun texto(t: String, y: Float, tamano: Float, color: Int, negrita: Boolean = true) {
        val p = Paint(Paint.ANTI_ALIAS_FLAG)
        p.color = color
        p.textSize = tamano
        p.typeface = Typeface.create(Typeface.SANS_SERIF, if (negrita) Typeface.BOLD else Typeface.NORMAL)
        p.textAlign = Paint.Align.CENTER
        val medida = p.measureText(t)
        if (medida > 860f) p.textSize = tamano * 860f / medida
        lienzo.drawText(t, ancho / 2f, y, p)
    }
    texto(titulo, 400f, 64f, tenue)
    texto(nombre.uppercase(), 540f, 96f, Color.WHITE)
    // Cada número en su renglón: "12 partidos", "5 goles"...
    var y = 860f
    for (renglon in numeros.split("\n")) {
        if (renglon.isEmpty()) continue
        texto(renglon, y, 84f, lima)
        y += 130f
    }
    if (companero.isNotEmpty()) texto(companero, y + 40f, 48f, Color.WHITE, negrita = false)
    texto("Sumate en One · @ucha.lab", alto - 120f, 40f, tenue, negrita = false)

    val carpeta = File(actividad.cacheDir, "tarjetas")
    carpeta.mkdirs()
    val salida = File(carpeta, archivo)
    salida.outputStream().use { imagen.compress(Bitmap.CompressFormat.PNG, 100, it) }
    val uri = FileProvider.getUriForFile(actividad, actividad.packageName + ".tarjetas", salida)
    val compartir = Intent(Intent.ACTION_SEND).apply {
        type = "image/png"
        putExtra(Intent.EXTRA_STREAM, uri)
        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    }
    actividad.startActivity(Intent.createChooser(compartir, aviso))
}
