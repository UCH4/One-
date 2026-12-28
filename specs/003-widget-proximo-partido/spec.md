# Feature Specification: Widget del próximo partido

**Feature Branch**: `003-widget-proximo-partido`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "Widget en la pantalla de inicio de iPhone y Android con el próximo partido: hora, cancha y cuántos faltan."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver mi próximo partido sin abrir la app (Priority: P1)

Agrego el widget de One a la pantalla de inicio. Muestra mi próximo partido (organizo o juego):
día y hora ("Hoy 21:00"), cancha, y "Faltan 2" o "Equipo completo". Al tocarlo se abre ese partido.

**Why this priority**: mantiene la app a la vista y recuerda el partido sin notificaciones.

**Independent Test**: con un partido mañana a las 21, el widget muestra "Mañana 21:00 · La Canchita ·
Faltan 1"; al tocarlo se abre el detalle.

**Acceptance Scenarios**:

1. **Given** tengo un partido futuro, **When** miro el widget, **Then** veo día, hora, cancha y
   cuántos faltan del más cercano en el tiempo.
2. **Given** no tengo partidos, **When** miro el widget, **Then** veo "Sin partidos · Buscá uno
   cerca" y al tocarlo se abre el mapa.
3. **Given** se suma alguien a mi partido, **When** pasa un rato, **Then** el widget actualiza
   cuántos faltan (como máximo en 30 minutos o al abrir la app).

---

### User Story 2 - Tamaño chico y mediano (Priority: P3)

El widget viene en tamaño chico (hora y cuántos faltan) y mediano (además cancha y clima si lo hay).

**Why this priority**: mejora, no imprescindible.

**Independent Test**: agrego los dos tamaños y cada uno muestra su contenido.

**Acceptance Scenarios**:

1. **Given** el widget mediano, **When** hay pronóstico, **Then** muestra el ícono y la probabilidad
   de lluvia.

---

### Edge Cases

- Partido cancelado: desaparece y pasa al siguiente.
- Sesión cerrada o visitante: "Entrá a One para ver tus partidos".
- Partido ya empezado: muestra "Jugando ahora" hasta 2 h después del inicio.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: La app MUST ofrecer un widget para la pantalla de inicio en iPhone y Android.
- **FR-002**: El widget MUST mostrar el próximo partido no cancelado en el que el usuario organiza o
  está aceptado: día/hora, cancha y lugares libres o "Equipo completo".
- **FR-003**: Tocar el widget MUST abrir el detalle de ese partido (o el mapa si no hay partido).
- **FR-004**: El widget MUST actualizarse al abrir o cerrar la app y al menos cada 30 minutos.
- **FR-005**: El widget MUST NOT mostrar datos de otros jugadores (nombres, fotos).
- **FR-006**: El widget MUST respetar el modo oscuro/claro del sistema con los colores de One.

### Key Entities

- **Resumen de próximo partido**: id, fecha, cancha, lugares libres, estado.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 15% de los usuarios activos agrega el widget en el primer mes.
- **SC-002**: El dato de "faltan" del widget coincide con la app en el 95% de los chequeos.
- **SC-003**: Los usuarios con widget faltan un 20% menos a sus partidos.

## Assumptions

- Solo pantalla de inicio (no pantalla de bloqueo) en esta versión.
- Si una plataforma limita la frecuencia de actualización, se acepta su límite.
