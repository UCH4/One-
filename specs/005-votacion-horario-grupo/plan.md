# Implementation Plan: Votación de día y hora en grupos

**Date**: 2026-12-28 | **Spec**: [spec.md](./spec.md)

## Summary
Se reusan las encuestas de grupo que ya existían (versión 36): una encuesta con `horarios` (un horario por opción)
es una votación de día y hora. Quien la armó toca "Armar el partido" y se abre Crear con esa fecha y el grupo.

## Decisiones (y diferencias con la spec)
- **Un voto por persona** (el que mejor le queda), cambiable: es como andan las encuestas del grupo. La spec pedía varias opciones por persona; se deja para más adelante si hace falta.
- **Sin cierre por fecha**: la votación queda abierta la semana que se muestran las encuestas; el creador decide cuándo armar.
- **Empate**: gana el horario que es antes; igual el creador puede no armarlo.
- **Los votantes no quedan anotados solos**: el partido de grupo les avisa a todos (lo que ya existía) y cada uno se suma. Anotarlos solos necesitaría elegir puesto por ellos.

## Constitución
I ✅ mismas vistas (DatePicker sin rango, que Android no tiene) · II ✅ app 83/83, reglas 389/389 · III ✅ reglas validan horarios futuros y uno por opción; solo miembros · IV ✅ reglas se publican con el sí · V ✅ reusa encuestas.
