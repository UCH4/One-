# Spec 013: Aviso cuando la votación se cierra sola

**Estado**: borrador · 2026-12-29

## Problema
Si nadie cierra la votación, vence sola (7 días, o cuando pasa el primer horario), pero nadie se entera de qué ganó y el partido no se arma.

## Historias
1. (P1) Como integrante, cuando la votación vence me llega "Ganó Jue 21:00 en Los Pibes" y al tocarlo se abre el grupo.
2. (P2) Como organizador, me llega además "Armá el partido con el horario ganador".

## Requisitos
- FR1 Un solo aviso por votación (aunque el servidor pase varias veces).
- FR2 Si hubo empate o 0 votos: "La votación terminó sin ganador".
- FR3 No avisar votaciones cerradas a mano (ya avisan, spec 011).
- FR4 Respeta los avisos apagados de cada persona.

## Fuera de alcance
Armar el partido automáticamente.
