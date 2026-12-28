# Feature Specification: Feed de amigos

**Feature Branch**: `001-feed-amigos`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "Feed de amigos: ver la actividad reciente de tus amigos aceptados (jugó y ganó, fue figura, racha, creó un partido que busca gente), con reacciones de 6 emojis y tocar para abrir el partido o el perfil. Opciones en Configurar para no compartir mi actividad y para ocultar el feed; por defecto prendido. Solo amigos aceptados; partidos privados no aparecen. Sin notificaciones push."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver qué hicieron mis amigos (Priority: P1)

Como jugador con amigos en One, abro la sección "Amigos" y veo una lista de lo último que hicieron:
"Nico jugó en La Canchita, ganó 5-3 e hizo 2 goles", "Lucía fue figura", "Bruno llegó a 4 semanas
de racha", "Sofi armó un partido el jueves 21 h y le faltan 2". Lo más nuevo, arriba.

**Why this priority**: es el corazón de la función: da un motivo para abrir la app aunque ese día no
juegue, y muestra partidos de amigos que buscan gente.

**Independent Test**: con dos cuentas amigas, una juega un partido con resultado validado; la otra
abre el feed y ve la tarjeta con el resultado y los goles.

**Acceptance Scenarios**:

1. **Given** Nico es mi amigo y su partido tiene resultado validado, **When** abro el feed, **Then**
   veo "Nico jugó en [cancha], ganó/perdió/empató [marcador]" y sus goles si hizo.
2. **Given** Sofi es mi amiga y creó un partido abierto que busca gente, **When** abro el feed,
   **Then** veo la tarjeta con día, hora y cuántos faltan, y al tocarla se abre el partido.
3. **Given** Juan no es mi amigo, **When** abro el feed, **Then** no veo nada de Juan.
4. **Given** un amigo creó un partido privado, **When** abro el feed, **Then** ese partido no aparece.
5. **Given** no tengo amigos o ninguno tuvo actividad, **When** abro el feed, **Then** veo un mensaje
   que invita a sumar amigos, con el botón para mandar mi link.

---

### User Story 2 - Reaccionar a la actividad (Priority: P2)

Mantengo apretada (o toco el botón de reacción de) una tarjeta y elijo uno de los 6 emojis del chat
(👍 ❤️ 😂 ⚽ 🔥 👏). Debajo de la tarjeta se ve el resumen ("🔥 3 👏 1"). Puedo cambiar o sacar mi
reacción.

**Why this priority**: suma interacción entre amigos, pero el feed ya sirve sin esto.

**Independent Test**: reacciono con 🔥 a una tarjeta; desde la cuenta del amigo y desde otra amiga
común se ve "🔥 1"; la saco y desaparece.

**Acceptance Scenarios**:

1. **Given** una tarjeta de un amigo, **When** elijo 🔥, **Then** la tarjeta muestra mi reacción y el
   conteo sube en 1.
2. **Given** ya reaccioné con 🔥, **When** elijo 🔥 de nuevo, **Then** se saca mi reacción.
3. **Given** ya reaccioné con 🔥, **When** elijo 👏, **Then** mi reacción pasa a 👏 (una por persona).

---

### User Story 3 - Controlar mi privacidad y el feed (Priority: P2)

En Configurar tengo dos interruptores, prendidos por defecto: "Mostrar mi actividad a mis amigos" y
"Ver el feed de amigos". Si apago el primero, mis amigos dejan de ver mi actividad nueva y también
la de antes. Si apago el segundo, la sección del feed desaparece de mi app.

**Why this priority**: es lo que hace que la función no sea intrusiva; el dueño lo pidió explícito.

**Independent Test**: apago "Mostrar mi actividad"; desde la cuenta de un amigo, mis tarjetas ya no
aparecen al refrescar. Apago "Ver el feed"; la sección deja de verse.

**Acceptance Scenarios**:

1. **Given** "Mostrar mi actividad" apagado, **When** un amigo abre el feed, **Then** no ve ninguna
   tarjeta mía, ni nuevas ni viejas.
2. **Given** "Ver el feed" apagado, **When** navego la app, **Then** no veo la sección del feed ni
   avisos de ella, y mi actividad sigue visible para mis amigos si no apagué la otra opción.
3. **Given** vuelvo a prender "Mostrar mi actividad", **When** juego un partido nuevo, **Then** mis
   amigos ven esa actividad nueva.

---

### User Story 4 - Ir al partido o al perfil (Priority: P3)

Al tocar una tarjeta se abre el partido (si sigue existiendo y lo puedo ver); al tocar el nombre o la
foto se abre el perfil del amigo.

**Why this priority**: mejora la navegación; el feed se entiende igual sin esto.

**Independent Test**: toco una tarjeta de "armó un partido" y se abre ese partido; toco el nombre y
se abre su perfil.

**Acceptance Scenarios**:

1. **Given** una tarjeta de partido que ya fue borrado o cancelado, **When** la toco, **Then** veo un
   aviso "Este partido ya no está" y no se rompe nada.

---

### Edge Cases

- Dejo de ser amigo de alguien: sus tarjetas desaparecen de mi feed y las mías del suyo.
- Bloqueo a alguien: no vemos la actividad del otro ni sus reacciones.
- Un amigo borra su cuenta: su actividad y sus reacciones desaparecen.
- Resultado corregido después: la tarjeta muestra el resultado vigente (o se actualiza).
- Muchas actividades: se muestran las de los últimos 14 días, de a 20, con "Ver más".
- Sin conexión: se ve lo último cargado y un aviso de que puede no estar al día.
- Modo visitante: no hay feed (no tiene amigos).
- Partido de un amigo al que ya estoy anotado: puede aparecer igual, marcado "Vos también jugás".

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El sistema MUST mostrar a cada usuario la actividad de sus amigos aceptados (amistad
  confirmada por los dos), ordenada de la más nueva a la más vieja.
- **FR-002**: El sistema MUST generar actividad para estos hechos: (a) jugó un partido con resultado
  validado (marcador, ganó/perdió/empató, sus goles); (b) fue elegido figura; (c) alcanzó una racha de
  4, 8, 12… semanas; (d) creó un partido abierto que busca gente (día, hora, cuántos faltan);
  (e) completó un logro.
- **FR-003**: El sistema MUST NOT mostrar actividad de partidos privados, de grupos cerrados a los que
  el que mira no pertenece, ni de usuarios bloqueados en cualquier sentido.
- **FR-004**: Cada usuario MUST poder apagar "Mostrar mi actividad a mis amigos"; con eso apagado,
  ningún amigo ve su actividad, ni pasada ni nueva.
- **FR-005**: Cada usuario MUST poder apagar "Ver el feed de amigos"; con eso apagado la sección no
  aparece en su app.
- **FR-006**: Las dos opciones MUST arrancar prendidas para cuentas nuevas y existentes, y el cambio
  MUST verse en menos de 1 minuto.
- **FR-007**: Los usuarios MUST poder reaccionar a una tarjeta con uno de 6 emojis (👍 ❤️ 😂 ⚽ 🔥 👏);
  una reacción por persona por tarjeta, que se puede cambiar o sacar.
- **FR-008**: Solo los amigos del autor de una actividad MUST poder verla y reaccionar; nadie MUST
  poder reaccionar en nombre de otro.
- **FR-009**: Tocar una tarjeta MUST abrir el partido relacionado (si existe y el usuario puede verlo);
  tocar el nombre MUST abrir el perfil del amigo.
- **FR-010**: El feed MUST mostrar actividad de los últimos 14 días, de a 20 tarjetas, con "Ver más".
- **FR-011**: El feed MUST NOT mandar notificaciones push ni sumar contadores de "nuevo" en la barra.
- **FR-012**: Si no hay actividad, el feed MUST mostrar un mensaje con el botón para invitar amigos.
- **FR-013**: La función MUST andar igual en iPhone y Android.
- **FR-014**: Al dejar de ser amigos, borrar la cuenta o bloquear, la actividad y reacciones entre
  esas personas MUST dejar de verse.

### Key Entities

- **Actividad**: un hecho de un usuario visible para sus amigos. Tiene autor, tipo (jugó, figura,
  racha, creó partido, logro), fecha, partido relacionado (opcional) y datos para el texto
  (cancha, marcador, goles, semanas, cuántos faltan).
- **Reacción a actividad**: quién reaccionó y con qué emoji (uno por persona).
- **Preferencias de feed**: dos opciones por usuario: compartir mi actividad, ver el feed.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El feed abre y muestra las primeras tarjetas en menos de 2 segundos con conexión normal.
- **SC-002**: El 100% de las pruebas de privacidad pasan: un no-amigo, un bloqueado o alguien con la
  actividad apagada nunca aparece en el feed de otro.
- **SC-003**: Entre los usuarios con al menos 1 amigo, el 40% abre el feed al menos una vez por semana
  en el primer mes.
- **SC-004**: Las aperturas semanales de la app de usuarios con amigos suben un 15% respecto de antes.
- **SC-005**: Menos del 10% de los usuarios apaga "Ver el feed" en el primer mes (señal de que no
  molesta).

## Assumptions

- "Amigos" son los amigos aceptados que ya existen en la app (versión 33); no se agrega "seguir".
- La actividad se guarda 14 días; después deja de mostrarse.
- El feed vive dentro de la pantalla de amigos/comunidad, no como pestaña nueva de la barra.
- Las reacciones son las mismas 6 del chat, para mantener una sola lista.
- Los partidos fijos generan una sola tarjeta por cada vez que se juegan, no por la serie.
- No hay comentarios en las tarjetas en esta versión (solo reacciones).
- Partidos con resultado sin validar no generan tarjeta hasta validarse.
