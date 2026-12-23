package login.swift

import androidx.credentials.CredentialManager
import androidx.credentials.GetCredentialRequest
import androidx.credentials.exceptions.GetCredentialCancellationException
import com.google.android.libraries.identity.googleid.GetSignInWithGoogleOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential

/// "Entrar con Google" en Android, con Credential Manager.
/// Devuelve el token de Google, "" si se canceló, o "sin-configurar" si falta activar Google en Firebase.
internal suspend fun tokenGoogleAndroid(): String {
    val actividad = PermisoAvisos.actividadActual?.get() ?: return "sin-configurar"
    // Este texto lo genera Firebase cuando Google está activado (sale de google-services.json).
    val recurso = actividad.resources.getIdentifier("default_web_client_id", "string", actividad.packageName)
    if (recurso == 0) return "sin-configurar"
    val opcion = GetSignInWithGoogleOption.Builder(actividad.getString(recurso)).build()
    val pedido = GetCredentialRequest.Builder().addCredentialOption(opcion).build()
    return try {
        val respuesta = CredentialManager.create(actividad).getCredential(actividad, pedido)
        GoogleIdTokenCredential.createFrom(respuesta.credential.data).idToken
    } catch (e: GetCredentialCancellationException) {
        ""
    }
}
