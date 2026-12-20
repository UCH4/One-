package login.swift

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
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.viewinterop.AndroidView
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
    var centroActual: Coordenada? = null
    var llamadoActual: Int = 0

    override fun dispatchTouchEvent(event: MotionEvent): Boolean {
        if (!interactivo) return false
        parent?.requestDisallowInterceptTouchEvent(true)
        return super.dispatchTouchEvent(event)
    }
}

@Composable
internal fun MapaOSM(
    puntos: skip.lib.Array<PuntoMapa>,
    centro: Coordenada,
    km: Double,
    llamado: Int,
    interactivo: Boolean,
    alTocarPunto: (String) -> Unit,
    alTocarMapa: (Coordenada) -> Unit,
    modifier: Modifier
) {
    val tocarPunto by rememberUpdatedState(alTocarPunto)
    val tocarMapa by rememberUpdatedState(alTocarMapa)

    AndroidView(
        modifier = modifier.clipToBounds(),
        factory = { context ->
            // OpenStreetMap exige identificar la app que pide los mapas.
            Configuration.getInstance().userAgentValue = context.packageName
            MapaConGestos(context, interactivo).apply {
                setTileSource(TileSourceFactory.MAPNIK)
                setMultiTouchControls(interactivo)
                zoomController.setVisibility(CustomZoomButtonsController.Visibility.NEVER)
                isTilesScaledToDpi = true
                minZoomLevel = 4.0
                onResume()
            }
        },
        onRelease = { it.onPause(); it.onDetach() },
        update = { mapa ->
            if (mapa.centroActual != centro || mapa.llamadoActual != llamado) {
                mapa.centroActual = centro
                mapa.llamadoActual = llamado
                mapa.controller.setZoom(zoomPara(km, centro.latitud))
                mapa.controller.setCenter(GeoPoint(centro.latitud, centro.longitud))
            }
            mapa.overlays.clear()
            mapa.overlays.add(CopyrightOverlay(mapa.context).apply { setAlignBottom(false); setAlignRight(false) })
            mapa.overlays.add(MapEventsOverlay(object : MapEventsReceiver {
                override fun singleTapConfirmedHelper(p: GeoPoint): Boolean {
                    tocarMapa(Coordenada(latitud = p.latitude, longitud = p.longitude))
                    return true
                }
                override fun longPressHelper(p: GeoPoint): Boolean = false
            }))
            for (punto in puntos) {
                val id = punto.id
                mapa.overlays.add(Marker(mapa).apply {
                    position = GeoPoint(punto.lugar.latitud, punto.lugar.longitud)
                    icon = if (punto.texto.isEmpty()) puntoCentro(mapa.context) else etiqueta(mapa.context, punto.texto, punto.destacado, punto.propio)
                    title = punto.texto
                    setAnchor(Marker.ANCHOR_CENTER, if (punto.texto.isEmpty()) Marker.ANCHOR_CENTER else Marker.ANCHOR_BOTTOM)
                    setInfoWindow(null)
                    setOnMarkerClickListener { _, _ -> tocarPunto(id); true }
                })
            }
            mapa.invalidate()
        }
    )
}

/// Zoom que muestra unos `km` kilómetros en 400 dp.
private fun zoomPara(km: Double, latitud: Double): Double {
    val metrosPorPunto = km * 1000.0 / 400.0
    return ln(156543.03 * cos(Math.toRadians(latitud)) / metrosPorPunto) / ln(2.0)
}

/// Punto azul desde el que se busca.
private fun puntoCentro(context: Context): BitmapDrawable {
    val lado = 20f * context.resources.displayMetrics.density
    val bitmap = Bitmap.createBitmap(lado.toInt(), lado.toInt(), Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    val pintura = Paint(Paint.ANTI_ALIAS_FLAG)
    pintura.color = ColorAndroid.WHITE
    canvas.drawCircle(lado / 2f, lado / 2f, lado / 2f, pintura)
    pintura.color = ColorAndroid.rgb(10, 122, 255)
    canvas.drawCircle(lado / 2f, lado / 2f, lado * 0.33f, pintura)
    return BitmapDrawable(context.resources, bitmap)
}

private fun etiqueta(context: Context, texto: String, destacado: Boolean, propio: Boolean): BitmapDrawable {
    val dp = context.resources.displayMetrics.density
    val letra = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = if (destacado) ColorAndroid.rgb(10, 44, 31) else ColorAndroid.WHITE
        textSize = 17f * dp
        typeface = Typeface.create("sans-serif-condensed", Typeface.BOLD)
        textAlign = Paint.Align.CENTER
    }
    val ancho = letra.measureText(texto) + 24f * dp
    val alto = 36f * dp
    val punta = 9f * dp
    val bitmap = Bitmap.createBitmap(ancho.toInt(), (alto + punta).toInt(), Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    val fondo = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = if (destacado) ColorAndroid.rgb(216, 243, 78) else ColorAndroid.rgb(14, 59, 42)
    }
    canvas.drawRoundRect(RectF(0f, 0f, ancho, alto), 8f * dp, 8f * dp, fondo)
    canvas.drawPath(Path().apply {
        moveTo(ancho / 2f - 8f * dp, alto - 1f)
        lineTo(ancho / 2f + 8f * dp, alto - 1f)
        lineTo(ancho / 2f, alto + punta)
        close()
    }, fondo)
    if (propio && !destacado) {
        val borde = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 2f * dp
            color = ColorAndroid.rgb(216, 243, 78)
        }
        canvas.drawRoundRect(RectF(dp, dp, ancho - dp, alto - dp), 8f * dp, 8f * dp, borde)
    }
    canvas.drawText(texto, ancho / 2f, alto / 2f - (letra.ascent() + letra.descent()) / 2f, letra)
    return BitmapDrawable(context.resources, bitmap)
}
