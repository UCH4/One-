# Implementation Plan: Feed de amigos

**Date**: 2026-12-28 | **Spec**: [spec.md](./spec.md)

## Summary
Colección `one_actividad`: cada uno escribe lo suyo con la lista `para` (sus amigos, validada por reglas contra
`one_privados.amigos`). El feed es una consulta `para array-contains yo` (índice simple, no pide índice compuesto),
filtrado en el teléfono a 14 días y sin bloqueados. Solapa "Amigos" en Avisos y Chats. Reacciones con los 6 emojis
(misma regla `reaccionValida()` del chat).

## Qué se cuenta (versión 1)
- Armé un partido abierto (no privado ni de grupo), con día, hora, cancha y cuántos faltan.
- Me sumé a un partido abierto.
- Conseguí un logro nuevo.
"Jugó y ganó 5-3 / fue figura" quedan para después (necesitan saber el resultado y quién jugó, otro cambio).

## Privacidad
- "Mostrar mi actividad" (Configurar, prendido por defecto): si se apaga, no se escribe más y se borra lo ya contado.
- "Ver el feed de mis amigos": oculta la solapa.
- Lo viejo (más de 14 días) lo borra el mismo autor al publicar algo nuevo.

## Constitución
I ✅ · II ✅ app 84/84, reglas 401/401 · III ✅ solo amigos leen, nadie escribe por otro, `para` solo con amigos · IV ✅ reglas con el sí · V ✅
