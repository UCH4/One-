package login.swift

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Address
import android.location.Geocoder
import android.location.LocationManager
import android.os.CancellationSignal
import androidx.activity.ComponentActivity
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.ContextCompat
import androidx.core.location.LocationManagerCompat
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.util.Locale
import kotlin.coroutines.resume
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import org.json.JSONArray
import skip.foundation.ProcessInfo

// Acceso a los servicios de Android.
private val contexto: Context get() = ProcessInfo.processInfo.androidContext
// Idioma y país de las direcciones.
private val argentina = Locale("es", "AR")

/// Pide juntas la ubicación exacta y la aproximada: desde Android 12 no se puede pedir solo la exacta.
object PermisoUbicacion {
    // Muestra el cartel de permiso.
    private var lanzador: ActivityResultLauncher<kotlin.Array<String>>? = null
    // Guarda a quién responderle cuando la persona contesta.
    private var espera: CompletableDeferred<Boolean>? = null

    /// Hay que llamarla al crear la actividad.
    fun registrar(actividad: ComponentActivity) {
        lanzador = actividad.registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { dados ->
            // Con aceptar uno de los dos permisos alcanza.
            espera?.complete(dados.values.any { it })
            espera = null
        }
    }

    // Pide el permiso y espera la respuesta.
    internal suspend fun pedir(): Boolean {
        // Si ya lo tiene, no pregunta.
        if (tiene(Manifest.permission.ACCESS_COARSE_LOCATION)) return true
        val boton = lanzador ?: return false
        espera?.complete(false)
        val nueva = CompletableDeferred<Boolean>()
        espera = nueva
        boton.launch(kotlin.arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION))
        return nueva.await()
    }

    // Dice si la app tiene un permiso.
    internal fun tiene(permiso: String): Boolean =
        ContextCompat.checkSelfPermission(contexto, permiso) == PackageManager.PERMISSION_GRANTED
}

// El servicio de ubicación del teléfono.
private val gps: LocationManager get() = contexto.getSystemService(LocationManager::class.java)

// Ya dio permiso y la ubicación está prendida: se puede leer sin preguntar nada.
internal fun ubicacionCompartidaAndroid(): Boolean =
    PermisoUbicacion.tiene(Manifest.permission.ACCESS_COARSE_LOCATION) && LocationManagerCompat.isLocationEnabled(gps)

// La ubicación puede estar apagada para todo el teléfono.
internal fun ubicacionPrendida(): Boolean = LocationManagerCompat.isLocationEnabled(gps)

// El permiso se revisa antes, en Ubicador.swift.
@SuppressLint("MissingPermission")
internal suspend fun ubicacionActualAndroid(): Coordenada? {
    // Permiso de ubicación exacta.
    val exacta = PermisoUbicacion.tiene(Manifest.permission.ACCESS_FINE_LOCATION)
    // Formas de ubicarse, de mejor a peor.
    val fuentes = listOf("fused", LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)
        // Se queda con las que están disponibles.
        .filter { it in gps.allProviders && gps.isProviderEnabled(it) && (exacta || it != LocationManager.GPS_PROVIDER) }
    // Prueba una por una.
    for (fuente in fuentes) {
        // Espera hasta 10 segundos a cada una.
        val lectura = withTimeoutOrNull(10_000L) {
            // Permite esperar una respuesta que llega por una función.
            suspendCancellableCoroutine<android.location.Location?> { continuacion ->
                val cancelar = CancellationSignal()
                // Si se cancela la espera, corta la lectura.
                continuacion.invokeOnCancellation { cancelar.cancel() }
                LocationManagerCompat.getCurrentLocation(gps, fuente, cancelar, ContextCompat.getMainExecutor(contexto)) {
                    if (continuacion.isActive) continuacion.resume(it)
                }
            }
        }
        // Con la primera que responda, alcanza.
        if (lectura != null) return Coordenada(latitud = lectura.latitude, longitud = lectura.longitude)
    }
    return null
}

/// Busca con el servicio del teléfono. Si la persona tocó buscar y no hubo suerte, prueba en OpenStreetMap.
internal suspend fun buscarLugaresAndroid(texto: String, cerca: Coordenada, enviado: Boolean): skip.lib.Array<Lugar> {
    // Dispatchers.IO: trabaja aparte, sin trabar la pantalla.
    val lugares = withContext(Dispatchers.IO) {
        val cercanos = try {
            // Geocoder es el buscador de direcciones del teléfono.
            if (Geocoder.isPresent()) geocodificar(texto, cerca) else emptyList()
        } catch (error: java.io.IOException) {
            // Mientras escribe, avisa del error. Si tocó buscar, sigue con OpenStreetMap.
            if (!enviado) throw error
            emptyList()
        }
        if (cercanos.isEmpty() && enviado) buscarEnOSM(texto, cerca) else cercanos
    }
    // Saca los repetidos y deja hasta 6.
    return skip.lib.arrayOf(*lugares.distinctBy { it.id }.take(6).toTypedArray())
}

@Suppress("DEPRECATION")
private fun geocodificar(texto: String, cerca: Coordenada): List<Lugar> {
    // Buscador en español.
    val buscador = Geocoder(contexto, argentina)
    // Unos 80 km alrededor.
    val margen = 0.8
    // Primero busca cerca.
    val cercanas = buscador.getFromLocationName(
        texto, 6, cerca.latitud - margen, cerca.longitud - margen, cerca.latitud + margen, cerca.longitud + margen
    ) ?: emptyList()
    // Si no hay nada, busca en todos lados.
    val todas = cercanas.ifEmpty { buscador.getFromLocationName(texto, 6) ?: emptyList() }
    return todas.filter { it.hasLatitude() && it.hasLongitude() }.map { lugar(it) }
}

@Suppress("DEPRECATION")
internal suspend fun describirPuntoAndroid(punto: Coordenada): Lugar? = withContext(Dispatchers.IO) {
    // De un punto a su dirección. Sin conexión devuelve null.
    try {
        Geocoder(contexto, argentina).getFromLocation(punto.latitud, punto.longitud, 1)?.firstOrNull()?.let { lugar(it) }
    } catch (error: java.io.IOException) {
        null
    }
}

// Pasa una dirección de Android a un Lugar.
private fun lugar(direccion: Address): Lugar {
    // Calle y altura, sin lo que falte.
    val calle = listOfNotNull(direccion.thoroughfare, direccion.subThoroughfare).joinToString(" ")
    // El dato más preciso que haya.
    val zona = direccion.subLocality ?: direccion.locality ?: direccion.subAdminArea ?: direccion.adminArea ?: ""
    // featureName a veces es solo la altura ("1234"): ahí sirve más la calle.
    val propio = direccion.featureName?.takeIf { nombre -> nombre.any { it.isLetter() } && nombre != direccion.thoroughfare && !nombre.contains("+") }
    // Título: el nombre propio, la calle o la zona.
    val titulo = propio ?: calle.ifEmpty { zona }
    // Segundo renglón, sin repetir.
    val detalle = listOfNotNull(calle, zona, direccion.locality).filter { it.isNotEmpty() && it != titulo }.distinct().joinToString(", ")
    return Lugar(nombre = titulo, detalle = detalle, zona = zona, punto = Coordenada(latitud = direccion.latitude, longitud = direccion.longitude))
}

// Segunda opción: el buscador de OpenStreetMap.
private fun buscarEnOSM(texto: String, cerca: Coordenada): List<Lugar> {
    // Zona donde buscar primero.
    val caja = "${cerca.longitud - 1.0},${cerca.latitud + 1.0},${cerca.longitud + 1.0},${cerca.latitud - 1.0}"
    // Escribe el texto de forma segura para un enlace.
    val consulta = URLEncoder.encode(texto, "UTF-8")
    val conexion = URL("https://nominatim.openstreetmap.org/search?format=jsonv2&addressdetails=1&limit=6&accept-language=es&viewbox=$caja&q=$consulta").openConnection() as HttpURLConnection
    // Espera hasta 8 segundos.
    conexion.connectTimeout = 8000
    conexion.readTimeout = 8000
    // OpenStreetMap exige identificar la app que consulta.
    conexion.setRequestProperty("User-Agent", contexto.packageName)
    try {
        // Lee la respuesta, que es una lista en JSON.
        val datos = JSONArray(conexion.inputStream.bufferedReader().readText())
        return (0 until datos.length()).map { indice ->
            val dato = datos.getJSONObject(indice)
            val partes = dato.optJSONObject("address")
            // Prueba del más preciso al más general.
            val zona = listOf("suburb", "neighbourhood", "city_district", "town", "city", "village", "state")
                .firstNotNullOfOrNull { partes?.optString(it)?.takeIf { valor -> valor.isNotEmpty() } } ?: ""
            val completo = dato.getString("display_name").split(", ")
            Lugar(
                nombre = dato.optString("name").ifEmpty { completo.first() },
                detalle = completo.drop(1).take(3).joinToString(", "), zona = zona,
                punto = Coordenada(latitud = dato.getString("lat").toDouble(), longitud = dato.getString("lon").toDouble())
            )
        }
    // finally corre siempre, salga bien o mal.
    } finally {
        conexion.disconnect()
    }
}

/// Sigue los saltos de un enlace corto de Google Maps y devuelve la dirección final.
internal suspend fun abrirEnlaceAndroid(enlace: String): String = withContext(Dispatchers.IO) {
    var actual = enlace
    // Sigue hasta 5 saltos.
    repeat(5) {
        val conexion = URL(actual).openConnection() as HttpURLConnection
        // Los sigue a mano, para controlar cada uno.
        conexion.instanceFollowRedirects = false
        conexion.connectTimeout = 8000
        conexion.readTimeout = 8000
        val siguiente = try {
            // Los códigos 300 a 399 significan "está en otro lado".
            if (conexion.responseCode in 300..399) conexion.getHeaderField("Location") else null
        } finally {
            conexion.disconnect()
        }
        // Si no hay más saltos, esta es la dirección final.
        if (siguiente == null || !siguiente.startsWith("https://")) return@withContext actual
        actual = siguiente
    }
    actual
}
