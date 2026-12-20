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

private val contexto: Context get() = ProcessInfo.processInfo.androidContext
private val argentina = Locale("es", "AR")

/// Pide juntas la ubicación exacta y la aproximada: desde Android 12 no se puede pedir solo la exacta.
object PermisoUbicacion {
    private var lanzador: ActivityResultLauncher<kotlin.Array<String>>? = null
    private var espera: CompletableDeferred<Boolean>? = null

    /// Hay que llamarla al crear la actividad.
    fun registrar(actividad: ComponentActivity) {
        lanzador = actividad.registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { dados ->
            espera?.complete(dados.values.any { it })
            espera = null
        }
    }

    internal suspend fun pedir(): Boolean {
        if (tiene(Manifest.permission.ACCESS_COARSE_LOCATION)) return true
        val boton = lanzador ?: return false
        espera?.complete(false)
        val nueva = CompletableDeferred<Boolean>()
        espera = nueva
        boton.launch(kotlin.arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION))
        return nueva.await()
    }

    internal fun tiene(permiso: String): Boolean =
        ContextCompat.checkSelfPermission(contexto, permiso) == PackageManager.PERMISSION_GRANTED
}

private val gps: LocationManager get() = contexto.getSystemService(LocationManager::class.java)

internal fun ubicacionPrendida(): Boolean = LocationManagerCompat.isLocationEnabled(gps)

@SuppressLint("MissingPermission")
internal suspend fun ubicacionActualAndroid(): Coordenada? {
    val exacta = PermisoUbicacion.tiene(Manifest.permission.ACCESS_FINE_LOCATION)
    val fuentes = listOf("fused", LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)
        .filter { it in gps.allProviders && gps.isProviderEnabled(it) && (exacta || it != LocationManager.GPS_PROVIDER) }
    for (fuente in fuentes) {
        val lectura = withTimeoutOrNull(10_000L) {
            suspendCancellableCoroutine<android.location.Location?> { continuacion ->
                val cancelar = CancellationSignal()
                continuacion.invokeOnCancellation { cancelar.cancel() }
                LocationManagerCompat.getCurrentLocation(gps, fuente, cancelar, ContextCompat.getMainExecutor(contexto)) {
                    if (continuacion.isActive) continuacion.resume(it)
                }
            }
        }
        if (lectura != null) return Coordenada(latitud = lectura.latitude, longitud = lectura.longitude)
    }
    return null
}

/// Busca con el servicio del teléfono. Si la persona tocó buscar y no hubo suerte, prueba en OpenStreetMap.
internal suspend fun buscarLugaresAndroid(texto: String, cerca: Coordenada, enviado: Boolean): skip.lib.Array<Lugar> {
    val lugares = withContext(Dispatchers.IO) {
        val cercanos = try {
            if (Geocoder.isPresent()) geocodificar(texto, cerca) else emptyList()
        } catch (error: java.io.IOException) {
            if (!enviado) throw error
            emptyList()
        }
        if (cercanos.isEmpty() && enviado) buscarEnOSM(texto, cerca) else cercanos
    }
    return skip.lib.arrayOf(*lugares.distinctBy { it.id }.take(6).toTypedArray())
}

@Suppress("DEPRECATION")
private fun geocodificar(texto: String, cerca: Coordenada): List<Lugar> {
    val buscador = Geocoder(contexto, argentina)
    val margen = 0.8
    val cercanas = buscador.getFromLocationName(
        texto, 6, cerca.latitud - margen, cerca.longitud - margen, cerca.latitud + margen, cerca.longitud + margen
    ) ?: emptyList()
    val todas = cercanas.ifEmpty { buscador.getFromLocationName(texto, 6) ?: emptyList() }
    return todas.filter { it.hasLatitude() && it.hasLongitude() }.map { lugar(it) }
}

@Suppress("DEPRECATION")
internal suspend fun describirPuntoAndroid(punto: Coordenada): Lugar? = withContext(Dispatchers.IO) {
    try {
        Geocoder(contexto, argentina).getFromLocation(punto.latitud, punto.longitud, 1)?.firstOrNull()?.let { lugar(it) }
    } catch (error: java.io.IOException) {
        null
    }
}

private fun lugar(direccion: Address): Lugar {
    val calle = listOfNotNull(direccion.thoroughfare, direccion.subThoroughfare).joinToString(" ")
    val zona = direccion.subLocality ?: direccion.locality ?: direccion.subAdminArea ?: direccion.adminArea ?: ""
    // featureName a veces es solo la altura ("1234"): ahí sirve más la calle.
    val propio = direccion.featureName?.takeIf { nombre -> nombre.any { it.isLetter() } && nombre != direccion.thoroughfare && !nombre.contains("+") }
    val titulo = propio ?: calle.ifEmpty { zona }
    val detalle = listOfNotNull(calle, zona, direccion.locality).filter { it.isNotEmpty() && it != titulo }.distinct().joinToString(", ")
    return Lugar(nombre = titulo, detalle = detalle, zona = zona, punto = Coordenada(latitud = direccion.latitude, longitud = direccion.longitude))
}

private fun buscarEnOSM(texto: String, cerca: Coordenada): List<Lugar> {
    val caja = "${cerca.longitud - 1.0},${cerca.latitud + 1.0},${cerca.longitud + 1.0},${cerca.latitud - 1.0}"
    val consulta = URLEncoder.encode(texto, "UTF-8")
    val conexion = URL("https://nominatim.openstreetmap.org/search?format=jsonv2&addressdetails=1&limit=6&accept-language=es&viewbox=$caja&q=$consulta").openConnection() as HttpURLConnection
    conexion.connectTimeout = 8000
    conexion.readTimeout = 8000
    // OpenStreetMap exige identificar la app que consulta.
    conexion.setRequestProperty("User-Agent", contexto.packageName)
    try {
        val datos = JSONArray(conexion.inputStream.bufferedReader().readText())
        return (0 until datos.length()).map { indice ->
            val dato = datos.getJSONObject(indice)
            val partes = dato.optJSONObject("address")
            val zona = listOf("suburb", "neighbourhood", "city_district", "town", "city", "village", "state")
                .firstNotNullOfOrNull { partes?.optString(it)?.takeIf { valor -> valor.isNotEmpty() } } ?: ""
            val completo = dato.getString("display_name").split(", ")
            Lugar(
                nombre = dato.optString("name").ifEmpty { completo.first() },
                detalle = completo.drop(1).take(3).joinToString(", "), zona = zona,
                punto = Coordenada(latitud = dato.getString("lat").toDouble(), longitud = dato.getString("lon").toDouble())
            )
        }
    } finally {
        conexion.disconnect()
    }
}

/// Sigue los saltos de un enlace corto de Google Maps y devuelve la dirección final.
internal suspend fun abrirEnlaceAndroid(enlace: String): String = withContext(Dispatchers.IO) {
    var actual = enlace
    repeat(5) {
        val conexion = URL(actual).openConnection() as HttpURLConnection
        conexion.instanceFollowRedirects = false
        conexion.connectTimeout = 8000
        conexion.readTimeout = 8000
        val siguiente = try {
            if (conexion.responseCode in 300..399) conexion.getHeaderField("Location") else null
        } finally {
            conexion.disconnect()
        }
        if (siguiente == null || !siguiente.startsWith("https://")) return@withContext actual
        actual = siguiente
    }
    actual
}
