package login.swift

import skip.lib.*
import skip.model.*
import skip.foundation.*
import skip.ui.*

import android.Manifest
import android.app.Application
import android.graphics.Color as AndroidColor
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.SystemBarStyle
import androidx.activity.ComponentActivity
import androidx.appcompat.app.AppCompatActivity
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.Box
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.platform.LocalContext
import androidx.compose.material3.MaterialTheme
import androidx.core.app.ActivityCompat
import android.content.Intent
import android.net.Uri
import com.google.firebase.appdistribution.FirebaseAppDistribution

internal val logger: SkipLogger = SkipLogger(subsystem = "login.swift", category = "LoginSwift")

private typealias AppRootView = LoginSwiftRootView
private typealias AppDelegate = LoginSwiftAppDelegate

/// AndroidAppMain is the `android.app.Application` entry point, and must match `application android:name` in the AndroidMainfest.xml file.
open class AndroidAppMain: Application {
    constructor() {
    }

    override fun onCreate() {
        super.onCreate()
        logger.info("starting app")
        ProcessInfo.launch(applicationContext)
        AppDelegate.shared.onInit()
    }

    companion object {
    }
}

/// AndroidAppMain is initial `androidx.appcompat.app.AppCompatActivity`, and must match `activity android:name` in the AndroidMainfest.xml file.
open class MainActivity: AppCompatActivity {
    constructor() {
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        // Si la app se abrió tocando una notificación de un partido, la convierte en el enlace de ese partido.
        abrirPartidoDelAviso(intent)
        super.onCreate(savedInstanceState)
        logger.info("starting activity")
        UIApplication.launch(this)
        PermisoUbicacion.registrar(this)
        PermisoAvisos.registrar(this)
        // El botón "Buscar actualización" de Configurar (solo en la beta).
        if (BuildConfig.ES_BETA) BuscarVersion.accion = { actualizador.revisar(manual = true) }
        // En la beta, sacudir el teléfono abre el reporte con captura (Configurar lo explica).
        ReporteConCaptura.activo = BuildConfig.ES_BETA
        enableEdgeToEdge()

        setContent {
            val saveableStateHolder = rememberSaveableStateHolder()
            saveableStateHolder.SaveableStateProvider(true) {
                PresentationRootView(ComposeContext())
                SideEffect { saveableStateHolder.removeState(true) }
            }
        }

        AppDelegate.shared.onLaunch()

        // Example of requesting permissions on startup.
        // These must match the permissions in the AndroidManifest.xml file.
        //let permissions = listOf(
        //    Manifest.permission.ACCESS_COARSE_LOCATION,
        //    Manifest.permission.ACCESS_FINE_LOCATION
        //    Manifest.permission.CAMERA,
        //    Manifest.permission.WRITE_EXTERNAL_STORAGE,
        //)
        //let requestTag = 1
        //ActivityCompat.requestPermissions(self, permissions.toTypedArray(), requestTag)
    }

    override fun onStart() {
        logger.info("onStart")
        super.onStart()
    }

    override fun onResume() {
        super.onResume()
        AppDelegate.shared.onResume()
        // Testers: al abrir o volver a la app, busca si hay versión nueva (como mucho cada 6 horas).
        actualizador.revisarSiToca()
        if (BuildConfig.ES_BETA) sacudida.empezar()
    }

    private val actualizador by lazy { Actualizador(this) }

    // Testers: sacudir el teléfono abre el reporte de Firebase con una captura de lo que se ve.
    private val sacudida by lazy {
        Sacudida(this) {
            try {
                FirebaseAppDistribution.getInstance().startFeedback("¿Qué pasó? Contanos qué estabas haciendo y qué esperabas que pase.")
            } catch (error: Exception) {
                logger.error("No se pudo abrir el reporte: ${error}")
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        abrirPartidoDelAviso(intent)
        super.onNewIntent(intent)
    }

    /// Las notificaciones de un partido traen su id: se abre como si fuera el enlace onefutbol://partido/ID.
    private fun abrirPartidoDelAviso(intent: Intent?) {
        val id = intent?.extras?.getString("partidoId") ?: return
        if (intent.action == Intent.ACTION_VIEW && intent.data != null) return
        // Solo letras sin acentos, números y guiones, como los ids de la app.
        val valido = id.length in 1..160 && id.all { it in 'a'..'z' || it in 'A'..'Z' || it in '0'..'9' || it == '-' || it == '_' }
        if (!valido) return
        intent.action = Intent.ACTION_VIEW
        intent.data = Uri.parse("onefutbol://partido/" + id)
    }

    override fun onPause() {
        super.onPause()
        AppDelegate.shared.onPause()
        if (BuildConfig.ES_BETA) sacudida.parar()
    }

    override fun onStop() {
        super.onStop()
        AppDelegate.shared.onStop()
    }

    override fun onDestroy() {
        super.onDestroy()
        AppDelegate.shared.onDestroy()
    }

    override fun onLowMemory() {
        super.onLowMemory()
        AppDelegate.shared.onLowMemory()
    }

    override fun onRestart() {
        logger.info("onRestart")
        super.onRestart()
    }

    override fun onSaveInstanceState(outState: android.os.Bundle): Unit = super.onSaveInstanceState(outState)

    override fun onRestoreInstanceState(bundle: android.os.Bundle) {
        // Usually you restore your state in onCreate(). It is possible to restore it in onRestoreInstanceState() as well, but not very common. (onRestoreInstanceState() is called after onStart(), whereas onCreate() is called before onStart().
        logger.info("onRestoreInstanceState")
        super.onRestoreInstanceState(bundle)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: kotlin.Array<String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        logger.info("onRequestPermissionsResult: ${requestCode}")
    }

    companion object {
    }
}

@Composable
internal fun SyncSystemBarsWithTheme() {
    val dark = MaterialTheme.colorScheme.background.luminance() < 0.5f

    val transparent = AndroidColor.TRANSPARENT
    val style = if (dark) {
        SystemBarStyle.dark(transparent)
    } else {
        SystemBarStyle.light(transparent, transparent)
    }

    val activity = LocalContext.current as? ComponentActivity
    DisposableEffect(style) {
        activity?.enableEdgeToEdge(
            statusBarStyle = style,
            navigationBarStyle = style
        )
        onDispose { }
    }
}

@Composable
internal fun PresentationRootView(context: ComposeContext) {
    val colorScheme = if (isSystemInDarkTheme()) ColorScheme.dark else ColorScheme.light
    PresentationRoot(defaultColorScheme = colorScheme, context = context) { ctx ->
        SyncSystemBarsWithTheme()
        val contentContext = ctx.content()
        Box(modifier = ctx.modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
            AppRootView().Compose(context = contentContext)
        }
    }
}
