package login.swift

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.activity.ComponentActivity
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import kotlinx.coroutines.CompletableDeferred
import skip.foundation.ProcessInfo

// Recordatorios de partidos en Android: los agenda el AlarmManager y los muestra ReceptorRecordatorio.
// Se llaman desde Recordatorios.swift.

private val contexto: Context get() = ProcessInfo.processInfo.androidContext
// Un canal ya creado no se puede subir de importancia: por eso estos nombres nuevos.
private const val CANAL = "recordatorios_alta"
/// Canal de las notificaciones del servidor. Tiene que coincidir con servidor-avisos/src/index.js.
private const val CANAL_AVISOS = "avisos"

/// Crea los dos canales con importancia alta: suenan, vibran, aparecen arriba y en la pantalla bloqueada.
internal fun crearCanalesAndroid(context: Context = contexto) {
    val gestor = context.getSystemService(NotificationManager::class.java)
    gestor.deleteNotificationChannel("recordatorios")
    for ((id, nombre) in listOf(CANAL to "Recordatorios de partidos", CANAL_AVISOS to "Pedidos, mensajes y cambios")) {
        if (gestor.getNotificationChannel(id) != null) continue
        val canal = NotificationChannel(id, nombre, NotificationManager.IMPORTANCE_HIGH)
        canal.enableVibration(true)
        canal.lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
        gestor.createNotificationChannel(canal)
    }
}
private const val GUARDADOS = "one_recordatorios"

/// Pide permiso para mostrar avisos. Desde Android 13 hay que pedirlo; antes ya estaba dado.
object PermisoAvisos {
    private var lanzador: ActivityResultLauncher<String>? = null
    private var espera: CompletableDeferred<Boolean>? = null

    /// Hay que llamarla al crear la actividad, como la de la ubicación.
    /// La pantalla abierta: la necesita la ventana de "Entrar con Google".
    internal var actividadActual: java.lang.ref.WeakReference<ComponentActivity>? = null

    fun registrar(actividad: ComponentActivity) {
        actividadActual = java.lang.ref.WeakReference(actividad)
        lanzador = actividad.registerForActivityResult(ActivityResultContracts.RequestPermission()) { dado ->
            espera?.complete(dado)
            espera = null
        }
    }

    internal suspend fun pedir(): Boolean {
        if (Build.VERSION.SDK_INT < 33) return true
        if (ContextCompat.checkSelfPermission(contexto, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) return true
        // Si ya dijo que no una vez, no se insiste en cada cambio.
        val preferencias = contexto.getSharedPreferences(GUARDADOS, Context.MODE_PRIVATE)
        if (preferencias.getBoolean("pedido", false)) return false
        preferencias.edit().putBoolean("pedido", true).apply()
        val boton = lanzador ?: return false
        espera?.complete(false)
        val nueva = CompletableDeferred<Boolean>()
        espera = nueva
        boton.launch(Manifest.permission.POST_NOTIFICATIONS)
        return nueva.await()
    }
}

// El aviso que se dispara a la hora: cada uno con su propio número, a partir de su id.
private fun aviso(id: String, titulo: String, texto: String): PendingIntent {
    val intento = Intent(contexto, ReceptorRecordatorio::class.java)
        .setAction("login.swift.RECORDATORIO." + id)
        .putExtra("id", id)
        .putExtra("titulo", titulo)
        .putExtra("texto", texto)
    return PendingIntent.getBroadcast(contexto, id.hashCode(), intento, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
}

/// Saca todos los recordatorios agendados.
internal fun cancelarRecordatoriosAndroid() {
    val preferencias = contexto.getSharedPreferences(GUARDADOS, Context.MODE_PRIVATE)
    val alarmas = contexto.getSystemService(AlarmManager::class.java)
    for (id in preferencias.getStringSet("ids", emptySet()) ?: emptySet()) {
        alarmas.cancel(aviso(id, "", ""))
    }
    preferencias.edit().putStringSet("ids", emptySet()).apply()
}

/// Agenda uno. segundos: la hora del aviso, en segundos desde 1970.
internal fun programarRecordatorioAndroid(id: String, titulo: String, texto: String, segundos: Double) {
    val alarmas = contexto.getSystemService(AlarmManager::class.java)
    // Inexacto pero seguro: puede atrasarse unos minutos para ahorrar batería, y no pide permisos especiales.
    alarmas.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, (segundos * 1000.0).toLong(), aviso(id, titulo, texto))
    val preferencias = contexto.getSharedPreferences(GUARDADOS, Context.MODE_PRIVATE)
    val ids = (preferencias.getStringSet("ids", emptySet()) ?: emptySet()).toMutableSet()
    ids.add(id)
    preferencias.edit().putStringSet("ids", ids).apply()
}

/// Recibe la alarma y muestra el aviso. Está anotado en el AndroidManifest de la app.
class ReceptorRecordatorio : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val gestor = context.getSystemService(NotificationManager::class.java)
        crearCanalesAndroid(context)
        // Tocar el aviso abre la app.
        val abrir = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val alTocar = PendingIntent.getActivity(context, 0, abrir, PendingIntent.FLAG_IMMUTABLE)
        val aviso = NotificationCompat.Builder(context, CANAL)
            // El ícono de una sola tinta, que es el que Android muestra arriba.
            .setSmallIcon(context.resources.getIdentifier("ic_launcher_monochrome", "mipmap", context.packageName).takeIf { it != 0 } ?: context.applicationInfo.icon)
            .setContentTitle(intent.getStringExtra("titulo") ?: "One")
            .setContentText(intent.getStringExtra("texto") ?: "")
            .setStyle(NotificationCompat.BigTextStyle().bigText(intent.getStringExtra("texto") ?: ""))
            .setContentIntent(alTocar)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setDefaults(NotificationCompat.DEFAULT_ALL)
            .build()
        if (Build.VERSION.SDK_INT < 33 || ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) {
            NotificationManagerCompat.from(context).notify((intent.getStringExtra("id") ?: "").hashCode(), aviso)
        }
    }
}

/// "Buscar actualización" de Configurar. La carga la app de Android al abrir (solo en la beta).
object BuscarVersion {
    var accion: (() -> Unit)? = null
}

internal fun hayBuscadorDeVersion(): Boolean = BuscarVersion.accion != null

internal fun buscarVersionAndroid() {
    BuscarVersion.accion?.invoke()
}
