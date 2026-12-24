package login.swift

import android.graphics.Bitmap
import android.graphics.ImageDecoder
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import java.io.File

/// Abre el selector de fotos de Android (no pide permisos) y devuelve la ruta de un JPEG cuadrado
/// de 512 px, listo para subir. null si la persona no eligió nada o la foto no se pudo leer.
internal fun elegirFotoAndroid(listo: (String?) -> Unit) {
    val actividad = PermisoAvisos.actividadActual?.get()
    if (actividad == null) {
        listo(null)
        return
    }
    var lanzador: ActivityResultLauncher<PickVisualMediaRequest>? = null
    // Se registra en el momento (y se borra al terminar), así no hace falta tocar MainActivity.
    lanzador = actividad.activityResultRegistry.register("one_foto_" + System.nanoTime(), ActivityResultContracts.PickVisualMedia()) { uri ->
        lanzador?.unregister()
        if (uri == null) {
            listo(null)
            return@register
        }
        val ruta = try {
            // ImageDecoder ya endereza las fotos sacadas de costado.
            val fuente = ImageDecoder.createSource(actividad.contentResolver, uri)
            val original = ImageDecoder.decodeBitmap(fuente) { decodificador, info, _ ->
                // Se lee ya achicada: una foto de 12 MP no entra cómoda en memoria.
                val lado = minOf(info.size.width, info.size.height)
                val escala = if (lado > 1024) 1024f / lado else 1f
                decodificador.setTargetSize((info.size.width * escala).toInt().coerceAtLeast(1), (info.size.height * escala).toInt().coerceAtLeast(1))
                decodificador.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            }
            // Cuadrado del centro, a 512 px.
            val lado = minOf(original.width, original.height)
            val cuadrado = Bitmap.createBitmap(original, (original.width - lado) / 2, (original.height - lado) / 2, lado, lado)
            val final = Bitmap.createScaledBitmap(cuadrado, 512, 512, true)
            val archivo = File(actividad.cacheDir, "foto-perfil.jpg")
            archivo.outputStream().use { final.compress(Bitmap.CompressFormat.JPEG, 82, it) }
            archivo.absolutePath
        } catch (e: Exception) {
            android.util.Log.w("One", "No se pudo leer la foto", e)
            null
        }
        listo(ruta)
    }
    lanzador.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
}
