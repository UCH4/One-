package login.swift

import android.app.Activity
import android.app.AlertDialog
import android.util.Log
import com.google.firebase.appdistribution.AppDistributionRelease
import com.google.firebase.appdistribution.FirebaseAppDistribution

/// Avisa a los testers cuando hay una versión nueva en Firebase App Distribution.
internal class Actualizador(private val actividad: Activity) {
    // Se crea al usarla: las versiones que no son beta no la necesitan.
    private val firebase by lazy { FirebaseAppDistribution.getInstance() }

    fun revisar() {
        if (!BuildConfig.ES_BETA) return
        if (firebase.isTesterSignedIn) buscar() else pedirCuenta()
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

    private fun buscar() {
        firebase.checkForNewRelease()
            .addOnSuccessListener { nueva -> if (nueva != null) ofrecer(nueva) }
            .addOnFailureListener { anotar(it) }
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
        val progreso = AlertDialog.Builder(actividad)
            .setTitle("Actualizando One")
            .setMessage("Descargando...")
            .setCancelable(false)
            .show()
        firebase.updateApp()
            .addOnProgressListener { avance ->
                val total = avance.apkFileTotalBytes
                if (total > 0) progreso.setMessage("Descargando: ${avance.apkBytesDownloaded * 100 / total}%")
            }
            .addOnCompleteListener { tarea ->
                if (!cerrada()) progreso.dismiss()
                tarea.exception?.let {
                    anotar(it)
                    preguntar("No se pudo actualizar", "Revisá tu conexión y probá de nuevo.", "Reintentar") { instalar() }
                }
            }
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
