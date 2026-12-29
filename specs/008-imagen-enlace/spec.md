# Spec 008: Imagen del link del partido según lo que falta

**Estado**: hecha · 2026-12-29

## Problema
Al compartir un partido por WhatsApp la vista previa mostraba siempre la misma imagen. Lo que atrae es ver grande "FALTAN 2".

## Historia
(P1) Como organizador, comparto el link y en el chat se ve un cartel grande "FALTAN N" (o "COMPLETO"), así más gente toca.

## Requisitos
- FR1 Partido visible con N libres → imagen `faltan-N` (N de 1 a 10; más de 10 muestra 10).
- FR2 Completo → `completo`. Privado, de grupo, cancelado o viejo → imagen general (no revela nada).
- FR3 Tamaño 1200×630 (el que usa WhatsApp/Facebook).

## Decisión
Imágenes fijas pre-dibujadas en `marketing/posts/enlace/` (servidas desde GitHub) en vez de dibujarlas en el servidor: el plan gratis de Workers tiene poco tiempo de CPU y una librería de imágenes no entra. El texto de cancha/hora ya va en el título de la vista previa.
