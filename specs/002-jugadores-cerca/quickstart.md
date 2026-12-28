# Quickstart: validar "Jugadores cerca"

## Requisitos
- Emulador de Firestore (ver constitución / CLAUDE de pruebas de reglas) y simulador iOS.
- Dos cuentas de prueba en el emulador: organizador (A) y jugador arquero (B), a < 5 km.

## Pasos
1. Pruebas automáticas: `swift test` (filtro/orden/distancia/límites), reglas
   (`FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 node prueba.mjs ../firestore.rules`) y Worker
   (`node prueba.mjs`). Todas en verde.
2. Con B: Configurar → prender "Aparecer en Buscar jugadores". Esperado: aparece su documento
   de disponible.
3. Con A: crear partido de hoy que busca arquero → "Buscar jugadores". Esperado: B en la lista
   con "a N km", nivel y reputación; sin dirección exacta.
4. A toca "Invitar". Esperado: B recibe el aviso; en Avisos ve la invitación.
5. B acepta. Esperado: B aparece en el partido como arquero; el partido muestra "Equipo completo".
6. Límites: invitar a B 4 veces en el día (partidos distintos) → la 4.ª se rechaza con mensaje.
7. B apaga la opción → A ya no lo ve al refrescar.
8. Consulta en producción: abrir "Buscar jugadores" una vez en producción y confirmar que no pide
   índice (constitución II).
