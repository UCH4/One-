# Feature Specification: Votación de día y hora en grupos

**Feature Branch**: `005-votacion-horario-grupo`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "En un grupo, proponer varios días y horarios, que el grupo vote y el partido se arme con el ganador."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Proponer horarios y votar (Priority: P1)

En mi grupo toco "Elegir día y hora", propongo de 2 a 4 opciones (día, hora y cancha opcional) y
una fecha límite. Los del grupo votan una o varias opciones que les sirven. Todos ven cuántos votos
tiene cada una y quiénes votaron.

**Why this priority**: es el problema real de los grupos: ponerse de acuerdo.

**Independent Test**: creo una votación con 3 opciones; dos miembros votan; los tres vemos los
mismos conteos.

**Acceptance Scenarios**:

1. **Given** soy del grupo, **When** voto "Jueves 21 h", **Then** el conteo de esa opción sube y
   aparece mi nombre.
2. **Given** ya voté, **When** cambio mis opciones antes del cierre, **Then** se actualiza.
3. **Given** no soy del grupo, **When** intento ver o votar, **Then** no puedo.

---

### User Story 2 - Armar el partido con el ganador (Priority: P1)

Al cerrar la votación (por fecha límite o porque el creador la cierra), la opción con más votos
queda elegida y el creador arma el partido con un toque, con esa fecha y hora y los votantes de esa
opción ya anotados como "van".

**Why this priority**: cierra el circuito; sin esto la votación queda en nada.

**Independent Test**: cierro la votación; se crea el partido del grupo con la fecha ganadora y los
que la votaron aparecen anotados.

**Acceptance Scenarios**:

1. **Given** empate entre dos opciones, **When** cierra, **Then** el creador elige cuál.
2. **Given** se armó el partido, **When** los votantes abren el grupo, **Then** ven el partido y
   están anotados; pueden bajarse como en cualquier partido.

---

### Edge Cases

- Opciones en el pasado no se pueden proponer; si una vence antes del cierre, se marca vencida.
- Nadie votó: se cierra sin partido y se avisa al creador.
- Solo una votación abierta por grupo a la vez.
- Alguien sale del grupo: su voto deja de contar.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Cualquier miembro de un grupo MUST poder crear una votación con 2 a 4 opciones de
  fecha/hora (cancha opcional) y una fecha de cierre.
- **FR-002**: Solo miembros MUST poder ver y votar; cada uno puede elegir varias opciones y cambiar
  su voto hasta el cierre.
- **FR-003**: Todos los miembros MUST ver conteo y nombres de votantes por opción, en tiempo real.
- **FR-004**: Al cierre, la opción con más votos MUST quedar elegida (empate: decide el creador).
- **FR-005**: El creador MUST poder crear el partido del grupo con la opción elegida y los votantes
  de esa opción anotados.
- **FR-006**: Los miembros MUST recibir un aviso al abrirse y al cerrarse la votación (respetando
  sus ajustes de avisos).
- **FR-007**: MUST haber como máximo una votación abierta por grupo.

### Key Entities

- **Votación de horario**: grupo, creador, opciones, fecha de cierre, estado, opción elegida.
- **Opción**: fecha/hora, cancha opcional, votantes.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Crear una votación lleva menos de 1 minuto.
- **SC-002**: El 60% de las votaciones terminan en un partido creado.
- **SC-003**: Los grupos que usan votación juegan un 20% más de partidos por mes.

## Assumptions

- Se apoya en los grupos y encuestas que ya existen (versión 36); es una encuesta especial de
  horarios que termina en partido.
- El partido creado usa el formato y la cancha habitual del grupo si la opción no la define.
