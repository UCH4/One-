package login.swift

import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import skip.ui.UIApplication

internal fun cerrarTecladoAndroid() {
    val ventana = UIApplication.shared.androidActivity?.window ?: return
    WindowCompat.getInsetsController(ventana, ventana.decorView).hide(WindowInsetsCompat.Type.ime())
}
