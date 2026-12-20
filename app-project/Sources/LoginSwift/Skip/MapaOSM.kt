// KOTLIN PARA QUIEN VIENE DE SWIFT: fun es func, val es let, var es var, y ?: es ??.
// suspend es async, apply { } configura un objeto recién creado, y it es $0.
package login.swift

// Herramientas de dibujo de Android.
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color as ColorAndroid
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.graphics.drawable.BitmapDrawable
import android.content.Context
import android.view.MotionEvent
// Compose es el SwiftUI de Android.
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.viewinterop.AndroidView
// osmdroid es la biblioteca del mapa de OpenStreetMap.
import org.osmdroid.config.Configuration
import org.osmdroid.events.MapEventsReceiver
import org.osmdroid.tileprovider.tilesource.TileSourceFactory
import org.osmdroid.util.GeoPoint
import org.osmdroid.views.CustomZoomButtonsController
import org.osmdroid.views.MapView
import org.osmdroid.views.overlay.CopyrightOverlay
import org.osmdroid.views.overlay.MapEventsOverlay
import org.osmdroid.views.overlay.Marker
import kotlin.math.cos
import kotlin.math.ln

/// MapView que no le cede el arrastre al paginador de pestañas, o que ignora los toques si es fijo.
private class MapaConGestos(context: Context, val interactivo: Boolean) : MapView(context) {
    // Último centro mostrado, para no mover el mapa sin necesidad.
    var centroActual: Coordenada? = null
    var llamadoActual: Int = 0

    // Recibe cada toque.
    override fun dispatchTouchEvent(event: MotionEvent): Boolean {
        if (!interactivo) return false
        // Evita que, al mover el mapa, se cambie de pestaña.
        parent?.requestDisallowInterceptTouchEvent(true)
        return super.dispatchTouchEvent(event)
    }
}

// @Composable marca una función que dibuja en pantalla.
@Composable
internal fun MapaOSM(
    // Los mismos datos que recibe MapaView en Swift.
    puntos: skip.lib.Array<PuntoMapa>,
    centro: Coordenada,
    km: Double,
    llamado: Int,
    interactivo: Boolean,
    alTocarPunto: (String) -> Unit,
    alTocarMapa: (Coordenada) -> Unit,
    modifier: Modifier
) {
    // Usa siempre la última versión de estas funciones.
    val tocarPunto by rememberUpdatedState(alTocarPunto)
    val tocarMapa by rememberUpdatedState(alTocarMapa)

    // Mete una vista clásica de Android adentro de Compose.
    AndroidView(
        modifier = modifier.clipToBounds(),
        // factory crea el mapa, una sola vez.
        factory = { context ->
            // OpenStreetMap exige identificar la app que pide los mapas.
            Configuration.getInstance().userAgentValue = context.packageName
            MapaConGestos(context, interactivo).apply {
                // De dónde salen las imágenes del mapa.
                setTileSource(TileSourceFactory.MAPNIK)
                // Acercar con dos dedos.
                setMultiTouchControls(interactivo)
                // Sin botones de zoom.
                zoomController.setVisibility(CustomZoomButtonsController.Visibility.NEVER)
                // Agranda el mapa según la pantalla, para que se lea.
                isTilesScaledToDpi = true
                // Límite para alejarse.
                minZoomLevel = 4.0
                onResume()
            }
        },
        // Al cerrar la pantalla, libera el mapa.
        onRelease = { it.onPause(); it.onDetach() },
        // update corre cada vez que cambian los datos.
        update = { mapa ->
            // Mueve el mapa solo si cambió el centro o se lo pidieron.
            if (mapa.centroActual != centro || mapa.llamadoActual != llamado) {
                mapa.centroActual = centro
                mapa.llamadoActual = llamado
                mapa.controller.setZoom(zoomPara(km, centro.latitud))
                mapa.controller.setCenter(GeoPoint(centro.latitud, centro.longitud))
            }
            // Borra los marcadores y los vuelve a poner.
            mapa.overlays.clear()
            // Crédito de OpenStreetMap, que es obligatorio.
            mapa.overlays.add(CopyrightOverlay(mapa.context).apply { setAlignBottom(false); setAlignRight(false) })
            // Detecta los toques en el mapa.
            mapa.overlays.add(MapEventsOverlay(object : MapEventsReceiver {
                override fun singleTapConfirmedHelper(p: GeoPoint): Boolean {
                    tocarMapa(Coordenada(latitud = p.latitude, longitud = p.longitude))
                    return true
                }
                override fun longPressHelper(p: GeoPoint): Boolean = false
            }))
            // Un marcador por punto.
            for (punto in puntos) {
                val id = punto.id
                mapa.overlays.add(Marker(mapa).apply {
                    position = GeoPoint(punto.lugar.latitud, punto.lugar.longitud)
                    // Punto azul si no tiene texto, o la etiqueta con la hora.
                    icon = if (punto.texto.isEmpty()) puntoCentro(mapa.context) else etiqueta(mapa.context, punto.texto, punto.destacado, punto.propio)
                    title = punto.texto
                    // La punta de la etiqueta va en el lugar exacto.
                    setAnchor(Marker.ANCHOR_CENTER, if (punto.texto.isEmpty()) Marker.ANCHOR_CENTER else Marker.ANCHOR_BOTTOM)
                    // Sin el globo de información que trae la biblioteca.
                    setInfoWindow(null)
                    // Al tocarlo, avisa cuál fue.
                    setOnMarkerClickListener { _, _ -> tocarPunto(id); true }
                })
            }
            // Pide que se redibuje.
            mapa.invalidate()
        }
    )
}

/// Zoom que muestra unos `km` kilómetros en 400 dp.
private fun zoomPara(km: Double, latitud: Double): Double {
    // Cuántos metros entran en cada punto de la pantalla.
    val metrosPorPunto = km * 1000.0 / 400.0
    // Cada nivel de zoom muestra la mitad que el anterior, por eso el logaritmo.
    return ln(156543.03 * cos(Math.toRadians(latitud)) / metrosPorPunto) / ln(2.0)
}

/// Punto azul desde el que se busca.
private fun puntoCentro(context: Context): BitmapDrawable {
    // density adapta el tamaño a la calidad de cada pantalla.
    val lado = 20f * context.resources.displayMetrics.density
    // Bitmap es una imagen vacía y Canvas, el lápiz para dibujar en ella.
    val bitmap = Bitmap.createBitmap(lado.toInt(), lado.toInt(), Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    val pintura = Paint(Paint.ANTI_ALIAS_FLAG)
    pintura.color = ColorAndroid.WHITE
    // Círculo blanco y, encima, uno azul más chico.
    canvas.drawCircle(lado / 2f, lado / 2f, lado / 2f, pintura)
    pintura.color = ColorAndroid.rgb(10, 122, 255)
    canvas.drawCircle(lado / 2f, lado / 2f, lado * 0.33f, pintura)
    return BitmapDrawable(context.resources, bitmap)
}

// Dibuja la etiqueta de un partido.
private fun etiqueta(context: Context, texto: String, destacado: Boolean, propio: Boolean): BitmapDrawable {
    val dp = context.resources.displayMetrics.density
    // Cómo es la letra.
    val letra = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = if (destacado) ColorAndroid.rgb(10, 44, 31) else ColorAndroid.WHITE
        textSize = 17f * dp
        typeface = Typeface.create("sans-serif-condensed", Typeface.BOLD)
        textAlign = Paint.Align.CENTER
    }
    // El ancho depende del texto.
    val ancho = letra.measureText(texto) + 24f * dp
    val alto = 36f * dp
    val punta = 9f * dp
    val bitmap = Bitmap.createBitmap(ancho.toInt(), (alto + punta).toInt(), Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    // Color de fondo: lima si está elegido.
    val fondo = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = if (destacado) ColorAndroid.rgb(216, 243, 78) else ColorAndroid.rgb(14, 59, 42)
    }
    // Rectángulo de puntas redondeadas.
    canvas.drawRoundRect(RectF(0f, 0f, ancho, alto), 8f * dp, 8f * dp, fondo)
    // Triángulo de abajo.
    canvas.drawPath(Path().apply {
        moveTo(ancho / 2f - 8f * dp, alto - 1f)
        lineTo(ancho / 2f + 8f * dp, alto - 1f)
        lineTo(ancho / 2f, alto + punta)
        close()
    }, fondo)
    // Borde lima en los partidos propios.
    if (propio && !destacado) {
        val borde = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 2f * dp
            color = ColorAndroid.rgb(216, 243, 78)
        }
        canvas.drawRoundRect(RectF(dp, dp, ancho - dp, alto - dp), 8f * dp, 8f * dp, borde)
    }
    // Escribe el texto centrado.
    canvas.drawText(texto, ancho / 2f, alto / 2f - (letra.ascent() + letra.descent()) / 2f, letra)
    return BitmapDrawable(context.resources, bitmap)
}
