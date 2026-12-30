# Plan 015
- **Modelo**: colección `one_canchas_datos/{canchaId}` con `telefono`, `precioHora`, `actualizado`, `porUid`. `Cancha` (Modelo/Canchas.swift) gana campos opcionales.
- **Sugerencias**: `one_canchas_datos/{id}/sugerencias/{uid}`; el servidor (cron) aplica la más votada o la del admin.
- **App**: en la elección de cancha (Crear) y en el detalle: fila con teléfono y precio; hoja "Sugerir datos".
- **Reglas + pruebas**: teléfono con formato AR, precio entre 0 y 1.000.000, una sugerencia por uid.
