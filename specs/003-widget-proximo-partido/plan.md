# Plan 003: Widget del próximo partido

## Hallazgo clave
- **iPhone: bloqueado.** El widget de iOS es una extensión aparte que necesita un App Group para leer los datos de la app. La cuenta gratis de Apple (perfiles de 7 días) no permite App Groups. Se retoma con la cuenta paga (USD 99/año), la misma que hace falta para el App Store.
- **Android: hecho** con AppWidgetProvider + RemoteViews (sin librerías nuevas).

## Diseño Android
- La app calcula `Tienda.resumenWidget` (ResumenWidget.elegir: próximo partido mío no cancelado, sigue 2 h después de empezar).
- `RaizView` (solo SKIP) llama `guardarWidgetAndroid` cada vez que cambia `claveWidget`: guarda id, fecha, cancha y libres en SharedPreferences `one_widget` y manda APPWIDGET_UPDATE.
- `Android/app/.../WidgetOne.kt` dibuja: "⚽ Tu próximo partido", "Hoy 21:00 / Mañana / Jue 8/1 / Jugando ahora", cancha, "Faltan N / Equipo completo". Toque: onefutbol://partido/ID (o abre la app).
- Se redibuja cada 30 min (updatePeriodMillis) para que "Hoy/Mañana" no quede viejo.
- Sin nombres ni fotos de nadie (FR-005).
