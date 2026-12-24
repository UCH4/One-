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
import android.content.Context
import android.view.MotionEvent
// Compose es el SwiftUI de Android.
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.viewinterop.AndroidView
// MapLibre dibuja mapas vectoriales, suaves como los de Google o Apple.
import org.maplibre.android.MapLibre
import org.maplibre.android.annotations.IconFactory
import org.maplibre.android.annotations.MarkerOptions
import org.maplibre.android.camera.CameraPosition
import org.maplibre.android.geometry.LatLng
import org.maplibre.android.maps.MapLibreMap
import org.maplibre.android.maps.MapView
import org.maplibre.android.maps.Style
import org.maplibre.android.style.layers.Property
import org.maplibre.android.style.layers.PropertyFactory
import kotlin.math.cos
import kotlin.math.ln

/// Estilo oscuro de OpenFreeMap: gratis, sin clave y sin límite, con los datos de OpenStreetMap.
/// Combina con el modo oscuro de la app y con el mapa del iPhone.
// Estilo claro de OpenFreeMap; después se pinta en tonos crema (ver pintarCrema).
private const val ESTILO = "https://tiles.openfreemap.org/styles/positron"

/// Pasa el mapa gris a tonos crema, cálidos, que combinan con el verde y el lima de la app.
private fun pintarCrema(estilo: Style) {
    fun relleno(capa: String, color: String) {
        estilo.getLayer(capa)?.setProperties(org.maplibre.android.style.layers.PropertyFactory.fillColor(color))
    }
    fun linea(capa: String, color: String) {
        estilo.getLayer(capa)?.setProperties(org.maplibre.android.style.layers.PropertyFactory.lineColor(color))
    }
    estilo.getLayer("background")?.setProperties(org.maplibre.android.style.layers.PropertyFactory.backgroundColor("#F5EFE2"))
    relleno("landuse_residential", "#F0E8D8")
    relleno("building", "#E7DDC9")
    relleno("park", "#DDE8C6")
    relleno("landcover_wood", "#D5E3BC")
    relleno("water", "#BCD9D3")
    linea("waterway", "#BCD9D3")
    for (capa in listOf("highway_minor", "highway_major_inner", "highway_motorway_inner", "highway_path")) linea(capa, "#FFFFFF")
    for (capa in listOf("highway_major_casing", "highway_motorway_casing")) linea(capa, "#E2D6BF")
}

/// MapView que no le cede el arrastre al paginador de pestañas, o que ignora los toques si es fijo.
private class MapaConGestos(context: Context, val interactivo: Boolean) : MapView(context) {
    // El mapa, cuando terminó de cargar.
    var mapa: MapLibreMap? = null
    // Lo que hay que dibujar apenas cargue.
    var pendiente: (() -> Unit)? = null
    // Último centro mostrado, para no mover el mapa sin necesidad.
    var centroActual: Coordenada? = null
    var llamadoActual: Int = 0
    // Qué punto es cada marcador.
    val puntoDe = mutableMapOf<Long, String>()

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
            MapLibre.getInstance(context)
            MapaConGestos(context, interactivo).apply {
                // El mapa de MapLibre necesita saber en qué momento de la vida de la pantalla está.
                onCreate(null)
                onStart()
                onResume()
                val vista = this
                getMapAsync { m ->
                    m.uiSettings.setAllGesturesEnabled(interactivo)
                    m.uiSettings.isRotateGesturesEnabled = false
                    m.uiSettings.isTiltGesturesEnabled = false
                    m.uiSettings.isCompassEnabled = false
                    m.uiSettings.isLogoEnabled = false
                    // El crédito de OpenStreetMap queda (es obligatorio): la "i" de la esquina.
                    m.uiSettings.isAttributionEnabled = true
                    m.setMinZoomPreference(3.0)
                    m.addOnMapClickListener { p ->
                        tocarMapa(Coordenada(latitud = p.latitude, longitud = p.longitude))
                        true
                    }
                    m.setOnMarkerClickListener { marcador ->
                        vista.puntoDe[marcador.id]?.let { tocarPunto(it) }
                        true
                    }
                    m.setStyle(Style.Builder().fromUri(ESTILO)) { estilo ->
                        pintarCrema(estilo)
                        vista.mapa = m
                        vista.pendiente?.invoke()
                        vista.pendiente = null
                    }
                }
            }
        },
        // Al cerrar la pantalla, libera el mapa.
        onRelease = { it.onPause(); it.onStop(); it.onDestroy() },
        // update corre cada vez que cambian los datos.
        update = { vista ->
            val dibujar = {
                val m = vista.mapa
                if (m != null) {
                    // Mueve el mapa solo si cambió el centro o se lo pidieron.
                    if (vista.centroActual != centro || vista.llamadoActual != llamado) {
                        vista.centroActual = centro
                        vista.llamadoActual = llamado
                        m.cameraPosition = CameraPosition.Builder()
                            .target(LatLng(centro.latitud, centro.longitud))
                            .zoom(zoomPara(km, centro.latitud))
                            .build()
                    }
                    // Borra los marcadores y los vuelve a poner.
                    m.removeAnnotations()
                    vista.puntoDe.clear()
                    val iconos = IconFactory.getInstance(vista.context)
                    for (punto in puntos) {
                        val dibujo = if (punto.texto.isEmpty()) puntoCentro(vista.context) else etiqueta(vista.context, if (punto.propio) "✓ " + punto.texto else punto.texto, punto.destacado, punto.cercania)
                        val marcador = m.addMarker(
                            MarkerOptions()
                                .position(LatLng(punto.lugar.latitud, punto.lugar.longitud))
                                .icon(iconos.fromBitmap(dibujo))
                        )
                        vista.puntoDe[marcador.id] = punto.id
                    }
                    // Si dos se pisan, MapLibre pone arriba el de más abajo en la pantalla.
                    // Así respeta el orden en que se agregaron: el elegido va último y queda arriba.
                    m.style?.getLayer("org.maplibre.annotations.points")?.setProperties(PropertyFactory.symbolZOrder(Property.SYMBOL_Z_ORDER_SOURCE))
                }
            }
            // Si el mapa todavía carga, lo dibuja apenas esté.
            if (vista.mapa == null) vista.pendiente = dibujar else dibujar()
        }
    )
}

/// Zoom de MapLibre que muestra unos `km` kilómetros en 400 dp.
private fun zoomPara(km: Double, latitud: Double): Double {
    // Cuántos metros entran en cada punto de la pantalla.
    val metrosPorPunto = km * 1000.0 / 400.0
    // Cada nivel de zoom muestra la mitad que el anterior, por eso el logaritmo.
    return ln(78271.517 * cos(Math.toRadians(latitud)) / metrosPorPunto) / ln(2.0)
}

/// Punto azul desde el que se busca.
private fun puntoCentro(context: Context): Bitmap {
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
    return bitmap
}

// Dibuja la etiqueta de un partido (igual que en MapaView): el color dice qué tan pronto empieza,
// lima en menos de 3 horas, blanco hoy y verde más adelante. El elegido, más grande y con borde.
private fun etiqueta(context: Context, texto: String, destacado: Boolean, cercania: Int): Bitmap {
    val dp = context.resources.displayMetrics.density
    val lima = ColorAndroid.rgb(216, 243, 78)
    val barra = ColorAndroid.rgb(10, 44, 31)
    val verde = ColorAndroid.rgb(14, 59, 42)
    val colorFondo = if (cercania == 0) lima else if (cercania == 1) ColorAndroid.WHITE else verde
    // Cómo es la letra.
    val letra = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = if (cercania == 2) ColorAndroid.WHITE else barra
        textSize = (if (destacado) 20f else 17f) * dp
        typeface = Typeface.create("sans-serif-condensed", Typeface.BOLD)
        textAlign = Paint.Align.CENTER
    }
    // El ancho depende del texto.
    val ancho = letra.measureText(texto) + 24f * dp
    val alto = (if (destacado) 42f else 36f) * dp
    val punta = 9f * dp
    val bitmap = Bitmap.createBitmap(ancho.toInt(), (alto + punta).toInt(), Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    val fondo = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = colorFondo }
    // Rectángulo de puntas redondeadas.
    canvas.drawRoundRect(RectF(0f, 0f, ancho, alto), 8f * dp, 8f * dp, fondo)
    // Triángulo de abajo.
    canvas.drawPath(Path().apply {
        moveTo(ancho / 2f - 8f * dp, alto - 1f)
        lineTo(ancho / 2f + 8f * dp, alto - 1f)
        lineTo(ancho / 2f, alto + punta)
        close()
    }, fondo)
    // Borde del elegido: lima sobre verde, oscuro sobre lima o blanco.
    if (destacado) {
        val borde = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 3f * dp
            color = if (cercania == 2) lima else barra
        }
        canvas.drawRoundRect(RectF(1.5f * dp, 1.5f * dp, ancho - 1.5f * dp, alto - 1.5f * dp), 8f * dp, 8f * dp, borde)
    }
    // Escribe el texto centrado.
    canvas.drawText(texto, ancho / 2f, alto / 2f - (letra.ascent() + letra.descent()) / 2f, letra)
    return bitmap
}
