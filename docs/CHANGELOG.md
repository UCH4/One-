# Changelog de One

> Se anota cada cambio apenas se hace (lo que ve quien juega primero, lo interno después).
> Al publicar una versión, lo de "En preparación" pasa a su número y se resume en `Novedades.swift`.

## En preparación (versión 33)
**Para quien juega**
- **Partido fijo con repetición a medida**: cada 3 días, todas las semanas, cada 2 semanas o una vez por mes,
  y cuántos partidos en total (o sin fin). Se elige al crear y al editar; el detalle muestra "Se repite: …".

**Interno**
- Servidor de avisos: arma el siguiente según `cadaDias` (mensual en hora argentina) y descuenta `vecesFijo`.
- Reglas: `cadaDias` ∈ {3, 7, 14, 30} y `vecesFijo` de 1 a 52. Pruebas: reglas 271/271, servidor 67/67, app 65.
- Falta publicar reglas y servidor.

## Versión 32 (26/12/2026, en revisión en Play)
**Para quien juega**
- "Alquilar jugador" pasa a llamarse **Refuerzo**: etiqueta "Refuerzo $X", botón "Refuerzo", "Pedir refuerzo",
  "Viene como refuerzo", filtro "Buscan refuerzo", Ajustes → "Cobrar refuerzos".
- Aviso del servidor: "Buscan refuerzo cerca: pagan $X" (falta publicar el servidor).
- **Equipos parejos** ahora usan las notas de calificación (si el jugador tiene 3 o más) para separar a los mejores;
  los votos de figura quedan como desempate.
- **Android: barra de abajo** cambia de pestaña directo con un fundido corto (antes pasaba deslizando por todas
  las páginas del medio, mapa incluido, y se veía trabado). Cada pestaña queda armada al volver.

**Interno**
- Modo demo (`-demo`, solo Debug en iPhone) con datos inventados y recorrido automático (`-demoGuion`)
  para grabar publicidades: `marketing/grabar-app.sh`.
- Marketing: publicar en Instagram por Make (`marketing/publicar.sh`), reels con Remotion (`marketing/video`),
  voz con ElevenLabs, música propia.
- `docs/ESTADO.md`: qué tiene la app, qué falta y qué sigue.

## Versión 31 (26/12/2026)
- Alias para cobrar en el pedido de alquiler, "Disponible para reemplazos" y filtro "Pagan por jugar".
- Subida a Play con la API (`publicar-play.mjs`).

## Versión 30
- Los links de partido e invitación llevan a la prueba de Play; la beta APK avisa que hay que pasarse a Play.

## Versión 29
- Alquilar jugador, calificar compañeros, chats con buscador y secciones plegables.

## Antes
- Ver `app-project/Sources/LoginSwift/Modelo/Novedades.swift` (versiones 14 a 28).
