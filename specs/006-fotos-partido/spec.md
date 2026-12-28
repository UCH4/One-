# Feature Specification: Fotos del partido

**Feature Branch**: `006-fotos-partido`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "Álbum compartido por partido donde los jugadores suben fotos, para recordar y compartir."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Subir y ver fotos del partido (Priority: P1)

Después del partido (desde que empieza hasta 7 días después), cualquiera que jugó puede subir fotos
al partido. Todos los que jugaron ven el álbum en el detalle del partido.

**Why this priority**: es la función.

**Independent Test**: dos jugadores suben una foto cada uno; ambos ven las dos en el partido.

**Acceptance Scenarios**:

1. **Given** jugué el partido, **When** subo una foto, **Then** aparece en el álbum para todos los
   que jugaron.
2. **Given** no jugué ese partido, **When** lo abro, **Then** no veo ni puedo subir fotos.
3. **Given** ya hay 30 fotos, **When** intento subir otra, **Then** se me avisa que llegó al límite.

---

### User Story 2 - Compartir y moderar (Priority: P2)

Puedo compartir una foto (WhatsApp, historias). Puedo borrar mis fotos; el organizador puede borrar
cualquiera de su partido; cualquiera puede reportar una foto inapropiada.

**Why this priority**: da alcance y cuida la comunidad.

**Independent Test**: comparto una foto; reporto otra y queda oculta para mí y marcada para revisión.

**Acceptance Scenarios**:

1. **Given** una foto reportada por 2 personas, **When** otros abren el álbum, **Then** la foto queda
   oculta hasta revisión.

---

### Edge Cases

- Fotos muy pesadas se achican antes de subir.
- Partido privado o de grupo: solo los que jugaron.
- Jugador que se baja antes del partido no puede subir.
- Al borrar la cuenta se borran sus fotos.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Los jugadores aceptados y el organizador MUST poder subir fotos al partido desde su
  inicio hasta 7 días después.
- **FR-002**: Solo ellos MUST poder ver el álbum.
- **FR-003**: MUST haber límites: 30 fotos por partido, 5 por persona, tamaño máximo por foto.
- **FR-004**: El autor MUST poder borrar sus fotos; el organizador, cualquiera de su partido.
- **FR-005**: Cualquiera que ve el álbum MUST poder reportar una foto; con 2 reportes se oculta.
- **FR-006**: Los usuarios MUST poder compartir una foto fuera de la app.
- **FR-007**: Las fotos MUST pasar el mismo control de contenido que las fotos de perfil.

### Key Entities

- **Foto de partido**: partido, autor, fecha, reportes, estado (visible, oculta).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Subir una foto lleva menos de 10 segundos con conexión normal.
- **SC-002**: El 20% de los partidos jugados tiene al menos una foto en el primer mes.
- **SC-003**: Menos del 1% de las fotos se reporta.

## Assumptions

- Se reusa el sistema de subida y control de fotos de perfil que ya existe.
- Solo fotos (no videos) en esta versión.
