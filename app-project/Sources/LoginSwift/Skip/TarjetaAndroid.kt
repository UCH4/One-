package login.swift

import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import androidx.core.content.FileProvider
import java.io.File

/// Dibuja la tarjeta de jugador (la misma de TarjetaView) y abre "Compartir" de Android con la imagen.
internal fun compartirTarjetaAndroid(nombre: String, puesto: String, jugados: Int, organizados: Int, figura: Int, reputacion: String, tester: Boolean) {
    val actividad = PermisoAvisos.actividadActual?.get() ?: return
    val ancho = 1080
    val alto = 1500
    val imagen = Bitmap.createBitmap(ancho, alto, Bitmap.Config.ARGB_8888)
    val lienzo = Canvas(imagen)
    val fondo = Color.rgb(14, 59, 42)
    val panel = Color.rgb(21, 80, 58)
    val lima = Color.rgb(216, 243, 78)
    val tenue = Color.rgb(201, 222, 211)
    lienzo.drawColor(Color.rgb(10, 44, 31))
    val pincel = Paint(Paint.ANTI_ALIAS_FLAG)
    // Carta con borde lima.
    val carta = RectF(60f, 60f, ancho - 60f, alto - 60f)
    pincel.color = fondo
    lienzo.drawRoundRect(carta, 84f, 84f, pincel)
    pincel.style = Paint.Style.STROKE
    pincel.strokeWidth = 10f
    pincel.color = lima
    lienzo.drawRoundRect(carta, 84f, 84f, pincel)
    pincel.style = Paint.Style.FILL

    fun texto(t: String, x: Float, y: Float, tamano: Float, color: Int, negrita: Boolean = true, centro: Boolean = false) {
        val p = Paint(Paint.ANTI_ALIAS_FLAG)
        p.color = color
        p.textSize = tamano
        p.typeface = Typeface.create(Typeface.SANS_SERIF, if (negrita) Typeface.BOLD else Typeface.NORMAL)
        if (centro) p.textAlign = Paint.Align.CENTER
        lienzo.drawText(t, x, y, p)
    }
    // Arriba: partidos jugados grande y el puesto.
    texto("$jugados", 150f, 330f, 220f, lima)
    texto("PARTIDOS", 156f, 400f, 44f, tenue)
    texto(puesto, ancho - 150f, 300f, 110f, Color.WHITE, centro = true)
    // Círculo con las iniciales.
    val iniciales = nombre.split(" ").filter { it.isNotEmpty() }.take(2).joinToString("") { it.take(1) }.uppercase()
    pincel.color = panel
    lienzo.drawCircle(ancho / 2f, 680f, 190f, pincel)
    pincel.style = Paint.Style.STROKE
    pincel.strokeWidth = 8f
    pincel.color = lima
    lienzo.drawCircle(ancho / 2f, 680f, 190f, pincel)
    pincel.style = Paint.Style.FILL
    texto(iniciales, ancho / 2f, 730f, 150f, Color.WHITE, centro = true)
    // Nombre.
    texto(nombre.uppercase().take(18), ancho / 2f, 1000f, 96f, Color.WHITE, centro = true)
    // Insignia de tester fundador: cápsula lima con el texto.
    if (tester) {
        pincel.color = lima
        lienzo.drawRoundRect(RectF(ancho / 2f - 230f, 1030f, ancho / 2f + 230f, 1100f), 35f, 35f, pincel)
        texto("★ TESTER FUNDADOR", ancho / 2f, 1080f, 40f, Color.rgb(10, 44, 31), centro = true)
    }
    pincel.color = Color.rgb(59, 114, 89)
    lienzo.drawRect(160f, if (tester) 1125f else 1050f, ancho - 160f, if (tester) 1129f else 1054f, pincel)
    // Números de abajo.
    val columnas = listOf(Pair("$organizados", "ORGANIZÓ"), Pair("$figura", "FIGURA"))
    columnas.forEachIndexed { i, (n, t) ->
        val x = if (i == 0) ancho * 0.33f else ancho * 0.67f
        texto(n, x, 1190f, 110f, lima, centro = true)
        texto(t, x, 1245f, 38f, tenue, centro = true)
    }
    if (reputacion.isNotEmpty()) texto(reputacion, ancho / 2f, 1330f, 40f, Color.WHITE, negrita = false, centro = true)
    texto("One · @uchalabs", ancho / 2f, alto - 100f, 36f, tenue, negrita = false, centro = true)

    val carpeta = File(actividad.cacheDir, "tarjetas")
    carpeta.mkdirs()
    val archivo = File(carpeta, "tarjeta-one.png")
    archivo.outputStream().use { imagen.compress(Bitmap.CompressFormat.PNG, 100, it) }
    val uri = FileProvider.getUriForFile(actividad, actividad.packageName + ".tarjetas", archivo)
    val compartir = Intent(Intent.ACTION_SEND).apply {
        type = "image/png"
        putExtra(Intent.EXTRA_STREAM, uri)
        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    }
    actividad.startActivity(Intent.createChooser(compartir, "Compartir tu tarjeta"))
}
