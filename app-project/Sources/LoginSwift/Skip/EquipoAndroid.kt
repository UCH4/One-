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

/// Dibuja el equipo de la semana (el mismo de EquipoSemanaView) y abre "Compartir" de Android con la imagen.
/// nombres y detalles vienen separados por "|", en el mismo orden.
internal fun compartirEquipoAndroid(barrio: String, nombres: String, detalles: String) {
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

    fun texto(t: String, x: Float, y: Float, tamano: Float, color: Int, negrita: Boolean = true, maximo: Float = 0f) {
        val p = Paint(Paint.ANTI_ALIAS_FLAG)
        p.color = color
        p.textSize = tamano
        p.typeface = Typeface.create(Typeface.SANS_SERIF, if (negrita) Typeface.BOLD else Typeface.NORMAL)
        if (maximo > 0f) {
            val medida = p.measureText(t)
            if (medida > maximo) p.textSize = tamano * maximo / medida
        }
        lienzo.drawText(t, x, y, p)
    }

    texto("EQUIPO DE LA SEMANA", 150f, 280f, 92f, lima, maximo = 780f)
    texto(barrio.uppercase(), 150f, 380f, 64f, Color.WHITE, maximo = 780f)
    pincel.color = Color.argb(128, Color.red(lima), Color.green(lima), Color.blue(lima))
    lienzo.drawRect(150f, 440f, ancho - 150f, 444f, pincel)
    val lista = nombres.split("|").filter { it.isNotEmpty() }
    val extras = detalles.split("|")
    lista.take(5).forEachIndexed { i, nombre ->
        val y = 600f + i * 180f
        texto("${i + 1}", 150f, y, 96f, if (i == 0) lima else tenue)
        texto(nombre.take(24), 270f, y - 20f, 64f, Color.WHITE, maximo = 660f)
        texto(extras.getOrElse(i) { "" }, 270f, y + 44f, 40f, tenue, negrita = false, maximo = 660f)
    }
    val firma = Paint(Paint.ANTI_ALIAS_FLAG)
    firma.color = tenue
    firma.textSize = 38f
    firma.textAlign = Paint.Align.CENTER
    lienzo.drawText("One · @ucha.lab", ancho / 2f, alto - 110f, firma)

    // Misma carpeta que la tarjeta de jugador: el FileProvider ".tarjetas" ya la comparte.
    val carpeta = File(actividad.cacheDir, "tarjetas")
    carpeta.mkdirs()
    val archivo = File(carpeta, "equipo-semana-one.png")
    archivo.outputStream().use { imagen.compress(Bitmap.CompressFormat.PNG, 100, it) }
    val uri = FileProvider.getUriForFile(actividad, actividad.packageName + ".tarjetas", archivo)
    val compartir = Intent(Intent.ACTION_SEND).apply {
        type = "image/png"
        putExtra(Intent.EXTRA_STREAM, uri)
        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    }
    actividad.startActivity(Intent.createChooser(compartir, "Compartir el equipo de la semana"))
}
