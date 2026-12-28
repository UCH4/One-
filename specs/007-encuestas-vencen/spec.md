# Spec 007: Las encuestas vencen y se pueden cerrar

**Estado**: implementada (falta publicar reglas) · **Fecha**: 2026-12-28

## Problema
Una votación de "¿cuándo jugamos?" con opción "mañana 18 h" seguía votable y "armable" a las 19 h de mañana: no sirve de nada. Las encuestas nunca se cerraban.

## Historias
1. **(P1)** Como integrante, no puedo votar un horario que ya pasó: se ve tachado con "ya pasó".
2. **(P1)** Como autor, no me ofrece "Armar el partido" con un horario vencido.
3. **(P1)** Como autor, puedo tocar "Cerrar encuesta" y nadie más vota.
4. **(P2)** Las encuestas se cierran solas: las de horario cuando pasan todos los horarios; las de pregunta a los 7 días.

## Requisitos
- FR1 Opción de horario con fecha <= ahora: no se vota (app y reglas).
- FR2 `cerrada == true`: no se vota (app y reglas). Solo el autor la pone, nunca se reabre.
- FR3 Ganadora vigente = la más votada si su horario no pasó; si pasó, no hay botón de armar.
- FR4 Etiqueta "Cerrada" visible en la tarjeta.

## Decisiones
- No se elige "la siguiente más votada" si la ganadora venció: el autor puede crear otra votación (más claro).
- El cierre por tiempo se calcula en la app (sin servidor): no hace falta escribir nada.
