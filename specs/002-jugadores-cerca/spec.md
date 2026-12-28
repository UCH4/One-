# Feature Specification: Jugadores cerca para invitar

**Feature Branch**: `002-jugadores-cerca`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "Lista de jugadores disponibles en tu zona y tu puesto, con su reputación, para invitar directo a tu partido. Con opción en Configurar para no aparecer, así no es intrusivo."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Encontrar e invitar a un jugador (Priority: P1)

Organizo un partido al que le falta un arquero. Desde el partido toco "Buscar jugadores" y veo una
lista de jugadores cerca de la cancha que juegan de arquero y aceptan invitaciones, con su foto,
nombre, distancia, nivel de carta y "Siempre cumple". Toco "Invitar" y le llega la invitación.

**Why this priority**: resuelve el problema principal (completar el partido) sin esperar que alguien
lo encuentre en el mapa.

**Independent Test**: con una cuenta disponible de arquero a 2 km, el organizador la ve en la lista,
la invita, y la otra cuenta recibe la invitación y puede aceptarla.

**Acceptance Scenarios**:

1. **Given** mi partido busca arquero, **When** abro "Buscar jugadores", **Then** veo solo jugadores
   que juegan de arquero, que aceptan invitaciones, dentro de su radio y del mío, ordenados por
   cercanía y reputación.
2. **Given** invito a un jugador, **When** él acepta, **Then** queda anotado en el puesto como si
   hubiera pedido entrar y yo lo hubiera aceptado.
3. **Given** invito a un jugador, **When** él rechaza o no responde en 24 h o antes del partido,
   **Then** la invitación vence y puedo invitar a otro.

---

### User Story 2 - Decidir si quiero aparecer (Priority: P1)

En Configurar tengo "Aparecer en Buscar jugadores" (prendido por defecto para quien tiene
"Disponible para reemplazos"; apagado para el resto). Si lo apago, nadie me ve en la lista ni me
puede invitar por ahí.

**Why this priority**: es la condición del dueño: que no sea intrusivo.

**Independent Test**: apago la opción y desde otra cuenta ya no aparezco en la lista.

**Acceptance Scenarios**:

1. **Given** la opción apagada, **When** alguien busca jugadores cerca, **Then** no aparezco.
2. **Given** recibí 3 invitaciones en el día, **When** alguien quiere invitarme, **Then** no puede
   hasta el día siguiente (límite anti-spam).

---

### Edge Cases

- Jugadores bloqueados (en cualquier sentido) no aparecen ni pueden invitarse.
- Un jugador que ya está en el partido o ya fue invitado no aparece con "Invitar".
- Si no hay nadie disponible, se ofrece "Avisar a los de la zona" (lo que ya existe).
- La ubicación exacta nunca se muestra: solo distancia aproximada ("a 2 km").
- Visitantes y cuentas sin perfil completo no pueden buscar ni aparecer.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Quien organiza un partido futuro con lugares libres MUST poder abrir una lista de
  jugadores filtrada por los puestos que faltan.
- **FR-002**: La lista MUST incluir solo usuarios con "Aparecer en Buscar jugadores" prendido, cuya
  zona y radio cubran la cancha.
- **FR-003**: Cada jugador MUST mostrarse con nombre, foto, puesto, distancia aproximada (redondeada
  a km), nivel de carta y reputación; nunca su ubicación exacta ni datos de contacto.
- **FR-004**: El organizador MUST poder invitar con un toque; el invitado MUST recibir un aviso y
  poder aceptar o rechazar.
- **FR-005**: Aceptar MUST anotar al jugador en el puesto; la invitación MUST vencer al rechazar, a
  las 24 h o al empezar el partido.
- **FR-006**: Cada jugador MUST recibir como máximo 3 invitaciones por día por esta vía, y cada
  organizador MUST poder mandar como máximo 10 por partido.
- **FR-007**: Cada usuario MUST poder prender o apagar "Aparecer en Buscar jugadores" en Configurar;
  por defecto, prendido solo si ya tenía "Disponible para reemplazos".
- **FR-008**: Bloqueados en cualquier sentido MUST NOT verse ni invitarse.
- **FR-009**: La función MUST andar igual en iPhone y Android.

### Key Entities

- **Invitación a partido**: partido, organizador, invitado, puesto, estado (pendiente, aceptada,
  rechazada, vencida), fecha.
- **Preferencia de visibilidad**: si el usuario aparece en la búsqueda.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El organizador encuentra e invita a un jugador en menos de 30 segundos desde el partido.
- **SC-002**: El 25% de las invitaciones se aceptan.
- **SC-003**: Los partidos que usan "Buscar jugadores" se completan un 30% más que los que no.
- **SC-004**: 0 casos de ubicación exacta o contacto expuestos en las pruebas de privacidad.

## Assumptions

- Se reusa "Disponible para reemplazos" y los puestos del perfil que ya existen.
- El aviso al invitado usa las notificaciones que ya tiene la app.
- No hay chat directo previo a aceptar; si acepta, entra al chat del partido.
