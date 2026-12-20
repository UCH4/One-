package login.swift

import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import skip.ui.UIApplication

// Llamada desde cerrarTeclado(), en Estilo.swift.
internal fun cerrarTecladoAndroid() {
    // La ventana de la app. Si no hay, no hace nada.
    val ventana = UIApplication.shared.androidActivity?.window ?: return
    // ime es el teclado en pantalla.
    WindowCompat.getInsetsController(ventana, ventana.decorView).hide(WindowInsetsCompat.Type.ime())
}
