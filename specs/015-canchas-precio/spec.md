# Spec 015: Canchas con teléfono, precio y horarios

**Estado**: hecho en la app (falta publicar reglas y versión) · 2026-12-29

## Problema
Las canchas de la zona salen del mapa sin datos útiles. El organizador igual tiene que buscar el teléfono y el precio por afuera.

## Historias
1. (P1) Como organizador, al elegir cancha veo teléfono (botón WhatsApp/llamar) y precio aproximado por hora.
2. (P2) Como jugador, sugiero o corrijo datos de una cancha ("El precio cambió").
3. (P3, futuro) Complejos con perfil propio y reserva → modelo de ingresos por publicidad (spec 016).

## Requisitos
- FR1 Datos cargados por la comunidad, con fecha de "actualizado hace X".
- FR2 Una sugerencia por persona por cancha por semana; moderación igual que los reportes.
- FR3 Sin datos inventados: si no hay, "Sin datos todavía — ¿lo sabés?".

## Dependencia
Necesita datos reales: arrancar con las canchas más usadas en los partidos creados.
