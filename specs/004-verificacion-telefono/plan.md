# Plan 004
- **Cómo**: Firebase Auth con teléfono, *vinculando* el número a la cuenta actual (linkWithCredential), no como inicio de sesión nuevo. Un número no se puede vincular a dos cuentas: Firebase ya lo impide (FR "un número, una cuenta").
- **Insignia**: el servidor lee el token (`phone_number` presente) y escribe `verificado: true` en `one_perfiles/{uid}`; la app no puede escribirlo (reglas).
- **Android**: Play Integrity / reCAPTCHA que pide Firebase para SMS. **iPhone**: necesita notificaciones silenciosas (APNs) o reCAPTCHA; probar con la cuenta gratis.
- **Costo**: Firebase cobra cada SMS (Argentina ≈ USD 0,05 aprox.; verificar precio actual antes). Límite: 1 verificación por cuenta, 5 códigos por día.
- **Privacidad**: el número no se guarda en Firestore ni se muestra; solo la insignia.
