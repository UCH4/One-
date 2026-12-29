# Spec 011: Avisos de votación cerrada y de fotos nuevas

**Estado**: hecha · 2026-12-29 (versión 43)

## Historias
1. (P1) Cuando el autor cierra una votación, los del grupo reciben "Los Pibes: votación cerrada — Ganó jue 8/1 · 21:00. Juan arma el partido."
2. (P1) Cuando alguien sube una foto del partido, los que jugaron reciben "Fotos del partido 📸 — Nico subió fotos de La Canchita". Como mucho una vez por día por partido.

## Requisitos
- FR1 El servidor verifica: la votación está cerrada y la cerró su autor; la foto existe, es de quien avisa y es reciente (5 min).
- FR2 Empate: gana el horario más temprano (igual que la app).
- FR3 Sin aviso para el que hizo la acción.

## Fuera de alcance
Aviso cuando la votación se cierra sola por tiempo (no hay evento: necesitaría una tarea programada del servidor).
