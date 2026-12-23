package login.swift

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.net.Uri
import android.util.Log
import com.google.firebase.appdistribution.AppDistributionRelease
import com.google.firebase.appdistribution.FirebaseAppDistribution
import com.google.firebase.appdistribution.UpdateStatus

/// Avisa a los testers cuando hay una versión nueva en Firebase App Distribution.
internal class Actualizador(private val actividad: Activity) {
    // Se crea al usarla: las versiones que no son beta no la necesitan.
    private val firebase by lazy { FirebaseAppDistribution.getInstance() }

    /// manual: la pidió la persona desde Configurar; si no hay nada nuevo, se lo dice.
    fun revisar(manual: Boolean = false) {
        if (!BuildConfig.ES_BETA) return
        if (firebase.isTesterSignedIn) buscar(manual) else pedirCuenta()
    }

    /// Revisa si pasaron 6 horas desde la última vez, para no preguntar cada vez que se vuelve a la app.
    fun revisarSiToca() {
        if (!BuildConfig.ES_BETA) return
        val preferencias = actividad.getSharedPreferences("one_actualizador", Activity.MODE_PRIVATE)
        val ahora = System.currentTimeMillis()
        if (ahora - preferencias.getLong("ultima", 0L) < 6 * 3600 * 1000L) return
        preferencias.edit().putLong("ultima", ahora).apply()
        revisar()
    }

    private fun pedirCuenta() = preguntar(
        titulo = "Avisos de versión nueva",
        texto = "Entrá con la cuenta de Google en la que te invitaron y te avisamos cuando haya una versión nueva.",
        boton = "Entrar"
    ) {
        firebase.signInTester().addOnSuccessListener { buscar() }.addOnFailureListener { anotar(it) }
    }

    private fun buscar(manual: Boolean = false) {
        firebase.checkForNewRelease()
            .addOnSuccessListener { nueva ->
                if (nueva != null) ofrecer(nueva)
                else if (manual && !cerrada()) AlertDialog.Builder(actividad).setTitle("Estás al día").setMessage("Tenés la última versión de One.").setPositiveButton("Listo", null).show()
            }
            .addOnFailureListener {
                anotar(it)
                if (manual) preguntar("No se pudo revisar", "Revisá tu conexión, o bajá la última versión desde la web.", "Bajarla desde la web") { abrirDescarga() }
            }
    }

    private fun ofrecer(nueva: AppDistributionRelease) {
        val notas = nueva.releaseNotes.orEmpty().trim()
        preguntar(
            titulo = "Hay una versión nueva",
            texto = if (notas.isEmpty()) "¿Querés actualizar One ahora?" else notas,
            boton = "Actualizar"
        ) { instalar() }
    }

    private fun instalar() {
        if (cerrada()) return
        // Se puede cerrar: si Android frena la instalación, la app no queda trabada.
        val progreso = AlertDialog.Builder(actividad)
            .setTitle("Actualizando One")
            .setMessage("Descargando...")
            .setNegativeButton("Seguir usando One", null)
            .show()
        var resuelto = false
        // Algo salió mal: cierra el cartel y ofrece bajarla desde la web.
        fun fallo(texto: String) {
            if (resuelto) return
            resuelto = true
            if (!cerrada()) progreso.dismiss()
            if (cerrada()) return
            AlertDialog.Builder(actividad)
                .setTitle("No se pudo actualizar")
                .setMessage(texto)
                .setPositiveButton("Bajarla desde la web") { _, _ -> abrirDescarga() }
                .setNeutralButton("Reintentar") { _, _ -> instalar() }
                .setNegativeButton("Ahora no", null)
                .show()
        }
        firebase.updateApp()
            .addOnProgressListener { avance ->
                when (avance.updateStatus) {
                    UpdateStatus.DOWNLOADING -> {
                        val total = avance.apkFileTotalBytes
                        if (total > 0 && !cerrada()) progreso.setMessage("Descargando: ${avance.apkBytesDownloaded * 100 / total}%")
                    }
                    // Descargada: Android muestra su pantalla para instalar.
                    UpdateStatus.DOWNLOADED -> if (!cerrada()) progreso.setMessage("Descargada. Tocá Instalar en la pantalla de Android.")
                    UpdateStatus.INSTALL_CANCELED -> fallo("Se canceló la instalación. Si Android pide permiso para instalar apps de One, activalo y reintentá.")
                    UpdateStatus.INSTALL_FAILED -> fallo("Android no la pudo instalar. Si apareció Play Protect, tocá \"Más detalles\" y \"Instalar de todas formas\". Si no, bajala desde la web.")
                    UpdateStatus.DOWNLOAD_FAILED -> fallo("Se cortó la descarga. Revisá tu conexión.")
                    UpdateStatus.UPDATE_CANCELED -> fallo("Se canceló la actualización.")
                    else -> {}
                }
            }
            .addOnCompleteListener { tarea ->
                tarea.exception?.let {
                    anotar(it)
                    fallo("Revisá tu conexión y probá de nuevo, o bajala desde la web.")
                }
            }
    }

    /// Página de testers: ahí se baja la última versión a mano.
    private fun abrirDescarga() {
        if (cerrada()) return
        try {
            actividad.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(DESCARGA)))
        } catch (e: Exception) {
            anotar(e)
        }
    }

    private companion object {
        const val DESCARGA = "https://appdistribution.firebase.dev/i/ec6f16507beafc74"
    }

    private fun preguntar(titulo: String, texto: String, boton: String, aceptar: () -> Unit) {
        if (cerrada()) return
        AlertDialog.Builder(actividad)
            .setTitle(titulo)
            .setMessage(texto)
            .setPositiveButton(boton) { _, _ -> aceptar() }
            .setNegativeButton("Ahora no", null)
            .show()
    }

    private fun cerrada() = actividad.isFinishing || actividad.isDestroyed

    private fun anotar(error: Exception) {
        Log.w("One", "Falló el aviso de versión nueva", error)
    }
}
