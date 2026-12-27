package login.swift

import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Path
import android.graphics.Rect
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import androidx.core.content.FileProvider
import java.io.File

/// Dibuja la tarjeta de jugador (la misma de TarjetaView) y abre "Compartir" de Android con la imagen.
internal fun compartirTarjetaAndroid(nombre: String, puesto: String, jugados: Int, organizados: Int, figura: Int, media: Int, nivel: String, rep: Int, tester: Boolean, foto: String, nota: String = "", dorada: Boolean = false) {
    val actividad = PermisoAvisos.actividadActual?.get() ?: return
    val ancho = 1080
    val alto = 1600
    val imagen = Bitmap.createBitmap(ancho, alto, Bitmap.Config.ARGB_8888)
    val lienzo = Canvas(imagen)
    val fondo = Color.rgb(14, 59, 42)
    val panel = Color.rgb(21, 80, 58)
    val barra = Color.rgb(10, 44, 31)
    val lima = Color.rgb(216, 243, 78)
    val tenue = Color.rgb(201, 222, 211)
    // El color del nivel: más brillante cuanto más alto (igual que en la app).
    val acento = if (dorada) Color.rgb(242, 196, 64) else when (nivel) {
        "Crack" -> lima
        "Titular" -> Color.WHITE
        else -> tenue
    }
    lienzo.drawColor(barra)
    val pincel = Paint(Paint.ANTI_ALIAS_FLAG)
    // Carta con degradé y borde del color del nivel.
    val carta = RectF(60f, 60f, ancho - 60f, alto - 60f)
    pincel.shader = LinearGradient(carta.left, carta.top, carta.right, carta.bottom, intArrayOf(panel, fondo, barra), null, Shader.TileMode.CLAMP)
    lienzo.drawRoundRect(carta, 84f, 84f, pincel)
    pincel.shader = null
    pincel.style = Paint.Style.STROKE
    pincel.strokeWidth = 10f
    pincel.color = acento
    lienzo.drawRoundRect(carta, 84f, 84f, pincel)
    pincel.style = Paint.Style.FILL

    // maximo: ancho que puede ocupar. Si el texto no entra, se achica la letra.
    fun texto(t: String, x: Float, y: Float, tamano: Float, color: Int, negrita: Boolean = true, centro: Boolean = false, derecha: Boolean = false, maximo: Float = 0f) {
        val p = Paint(Paint.ANTI_ALIAS_FLAG)
        p.color = color
        p.textSize = tamano
        p.typeface = Typeface.create(Typeface.SANS_SERIF, if (negrita) Typeface.BOLD else Typeface.NORMAL)
        if (maximo > 0f) {
            val medida = p.measureText(t)
            if (medida > maximo) p.textSize = tamano * maximo / medida
        }
        if (centro) p.textAlign = Paint.Align.CENTER
        if (derecha) p.textAlign = Paint.Align.RIGHT
        lienzo.drawText(t, x, y, p)
    }
    // Arriba a la izquierda: media, puesto y "MEDIA".
    texto("$media", 140f, 360f, 240f, acento, maximo = 380f)
    texto(puesto, 146f, 460f, 96f, Color.WHITE, maximo = 380f)
    texto("MEDIA", 148f, 525f, 38f, tenue)
    // Arriba a la derecha: círculo con las iniciales.
    val iniciales = nombre.split(" ").filter { it.isNotEmpty() }.take(2).joinToString("") { it.take(1) }.uppercase()
    val cx = ancho - 140f - 215f
    val cy = 360f
    pincel.color = panel
    lienzo.drawCircle(cx, cy, 215f, pincel)
    // Si tiene foto, va recortada en el círculo; si no, las iniciales.
    val retrato = if (foto.isNotEmpty()) BitmapFactory.decodeFile(foto) else null
    if (retrato != null) {
        lienzo.save()
        lienzo.clipPath(Path().apply { addCircle(cx, cy, 215f, Path.Direction.CW) })
        val lado = minOf(retrato.width, retrato.height)
        val origen = Rect((retrato.width - lado) / 2, (retrato.height - lado) / 2, (retrato.width + lado) / 2, (retrato.height + lado) / 2)
        lienzo.drawBitmap(retrato, origen, RectF(cx - 215f, cy - 215f, cx + 215f, cy + 215f), Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG))
        lienzo.restore()
    }
    pincel.style = Paint.Style.STROKE
    pincel.strokeWidth = 10f
    pincel.color = acento
    lienzo.drawCircle(cx, cy, 215f, pincel)
    pincel.style = Paint.Style.FILL
    if (retrato == null) texto(iniciales, cx, cy + 58f, 160f, Color.WHITE, centro = true, maximo = 320f)
    // Nombre: si es largo, la letra se achica para que entre en la carta.
    texto(nombre.uppercase().take(20), ancho / 2f, 790f, 108f, Color.WHITE, centro = true, maximo = 860f)
    // Nivel en una cápsula del color del nivel, y la insignia de tester al lado.
    val nivelTexto = nivel.uppercase()
    val medidor = Paint(Paint.ANTI_ALIAS_FLAG)
    medidor.textSize = 44f
    medidor.typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
    val anchoNivel = medidor.measureText(nivelTexto) + 80f
    val anchoTester = if (tester) medidor.measureText("★ TESTER FUNDADOR") + 80f else 0f
    val separacion = if (tester) 24f else 0f
    var x = ancho / 2f - (anchoNivel + separacion + anchoTester) / 2f
    pincel.color = acento
    lienzo.drawRoundRect(RectF(x, 840f, x + anchoNivel, 920f), 40f, 40f, pincel)
    texto(nivelTexto, x + anchoNivel / 2f, 896f, 44f, barra, centro = true)
    if (tester) {
        x += anchoNivel + separacion
        pincel.color = lima
        lienzo.drawRoundRect(RectF(x, 840f, x + anchoTester, 920f), 40f, 40f, pincel)
        texto("★ TESTER FUNDADOR", x + anchoTester / 2f, 896f, 44f, barra, centro = true)
    }
    // Línea y los cuatro números en dos columnas.
    pincel.color = Color.argb(128, Color.red(acento), Color.green(acento), Color.blue(acento))
    lienzo.drawRect(140f, 990f, ancho - 140f, 994f, pincel)
    val datos = listOf(Pair("$jugados", "PJ"), Pair("$organizados", "ORG"), Pair("$figura", "FIG"), Pair("$rep", "REP"))
    datos.forEachIndexed { i, (n, t) ->
        val columna = if (i % 2 == 0) 160f else ancho / 2f + 40f
        val fila = if (i < 2) 1160f else 1320f
        val pn = Paint(Paint.ANTI_ALIAS_FLAG)
        pn.textSize = 120f
        pn.typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
        texto(n, columna, fila, 120f, acento)
        texto(t, columna + pn.measureText(n) + 28f, fila, 44f, tenue)
    }
    // Lo que le pusieron sus compañeros.
    if (nota.isNotEmpty()) texto(nota, ancho / 2f, 1430f, 46f, acento, centro = true, maximo = 860f)
    texto("One · @ucha.lab", ancho / 2f, alto - 110f, 38f, tenue, negrita = false, centro = true)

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
