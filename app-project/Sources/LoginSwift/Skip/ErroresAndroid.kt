package login.swift

import com.google.firebase.FirebaseNetworkException
import com.google.firebase.FirebaseTooManyRequestsException
import com.google.firebase.auth.FirebaseAuthException

// En Android los errores de Firebase no son NSError: este traductor da el mismo número que en iPhone,
// para que Sesion.explicar muestre el mismo mensaje en los dos.
internal fun codigoDeErrorAndroid(error: Any): Int {
    var causa: Throwable? = error as? Throwable
    // Skip envuelve la excepción original: se busca adentro, unas pocas capas.
    var vueltas = 0
    while (causa != null && vueltas < 5) {
        if (causa is FirebaseNetworkException) return 17020
        if (causa is FirebaseTooManyRequestsException) return 17010
        if (causa is FirebaseAuthException) {
            return when (causa.errorCode) {
                "ERROR_INVALID_CREDENTIAL", "ERROR_INVALID_LOGIN_CREDENTIALS", "ERROR_WRONG_PASSWORD", "ERROR_USER_NOT_FOUND" -> 17004
                "ERROR_USER_DISABLED" -> 17005
                "ERROR_OPERATION_NOT_ALLOWED" -> 17006
                "ERROR_EMAIL_ALREADY_IN_USE" -> 17007
                "ERROR_INVALID_EMAIL", "ERROR_MISSING_EMAIL" -> 17008
                "ERROR_TOO_MANY_REQUESTS" -> 17010
                "ERROR_ACCOUNT_EXISTS_WITH_DIFFERENT_CREDENTIAL" -> 17012
                "ERROR_REQUIRES_RECENT_LOGIN" -> 17014
                "ERROR_PROVIDER_ALREADY_LINKED" -> 17015
                "ERROR_CREDENTIAL_ALREADY_IN_USE" -> 17025
                "ERROR_WEAK_PASSWORD" -> 17026
                "ERROR_ADMIN_RESTRICTED_OPERATION" -> 17085
                else -> 0
            }
        }
        causa = causa.cause
        vueltas++
    }
    return 0
}
