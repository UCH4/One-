# Tasks: Jugadores cerca para invitar

**Input**: Design documents from `specs/002-jugadores-cerca/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: incluidos: la constitución (principio II) exige pruebas de app, reglas y Worker.

Rutas: `APP = app-project/Sources/LoginSwift`, `TESTS = app-project/Tests/LoginSwiftTests/LoginSwiftTests.swift`.

## Phase 1: Setup

- [ ] T001 Crear `APP/Modelo/Disponibles.swift` vacío con el tipo `Disponible` y la estructura `InvitacionPartido` (sin lógica) según data-model.md `Disponible.*` e `Invitación.*`

## Phase 2: Foundational (bloquea las historias)

- [ ] T002 Implementar en `APP/Modelo/Disponibles.swift` las funciones puras: `distanciaRedondeada` (km, mínimo 1), `filtrar(perfiles, puestos, cancha, radio, bloqueados)` y `ordenar` (distancia asc, reputación desc) según data-model.md "Valores calculados"
- [ ] T003 [P] Agregar pruebas de T002 en `TESTS`: filtra por puesto y radio de ambos, excluye bloqueados, redondea distancia, orden correcto (tipos explícitos para Skip)
- [ ] T004 Agregar en `app-project/firestore.rules` la colección `one_disponibles/{uid}` (data-model.md `Disponible.celda`, `Disponible.puestos`, `Disponible.desde`): leer autenticado, escribir/borrar solo el dueño
- [ ] T005 [P] Casos en `app-project/pruebas-reglas/prueba.mjs`: crear disponible propio sí, ajeno no, campos de más no, más de 3 puestos no

## Phase 3: User Story 2 - Decidir si quiero aparecer (P1) 🎯 base del MVP

**Goal**: el jugador prende/apaga "Aparecer en Buscar jugadores" y eso crea/borra su disponible.
**Independent Test**: prender la opción crea el documento; apagarla lo borra.

- [ ] T006 [US2] En `APP/Modelo/Nube.swift` agregar `publicarDisponible(celda:puestos:)` y `quitarDisponible()`; celda con `Cerca.fila/columna` (research.md §1)
- [ ] T007 [US2] En `APP/Modelo/Tienda.swift` agregar `apareceEnBusqueda` (UserDefaults `one_aparecer_busqueda`, por defecto = `Cerca.activado`, research.md §5) y `cambiarApareceEnBusqueda(_:)` que llama a T006; resincronizar al cambiar zona o puestos
- [ ] T008 [US2] En la pantalla de Configurar (`APP/Vistas/PerfilView.swift` o la vista de ajustes donde está "Disponible para reemplazos") agregar el interruptor "Aparecer en Buscar jugadores" con texto explicativo

## Phase 4: User Story 1 - Encontrar e invitar a un jugador (P1) 🎯 MVP

**Goal**: el organizador ve jugadores cerca por puesto e invita; el invitado acepta y queda anotado.
**Independent Test**: quickstart.md pasos 3 a 5.

### Reglas y servidor (primero)
- [ ] T009 [US1] En `app-project/firestore.rules` agregar `one_partidos/{id}/invitaciones/{invitado}`: crear solo el organizador con disponible existente, puesto libre, partido no empezado, y contadores con `getAfter` (data-model.md `Invitación.organizadorId`, `Invitación.puesto`, `Invitación.estado`, `Invitación.vence`, `Límite diario.cuenta`, `Partido.invitacionesEnviadas`); actualizar solo el invitado de `pendiente` a `aceptada`/`rechazada` antes de `vence`
- [ ] T010 [US1] En `app-project/firestore.rules` permitir que el invitado agregue `aceptados[auth.uid]` con su puesto si su invitación queda `aceptada` en el mismo lote (`entroPorInvitacion()`, research.md §3); `one_limite_invitaciones` solo escribible dentro del lote de invitar
- [ ] T011 [P] [US1] Casos en `app-project/pruebas-reglas/prueba.mjs` según contracts/firestore-y-eventos.md (invitar organizador sí/otro no, 4.ª del día no, 11.ª del partido no, aceptar invitado sí/otro no, vencida no, entrar sin invitación no)
- [ ] T012 [P] [US1] En `servidor-avisos/src/index.js` manejar el evento `invitacionPartido` (verifica invitación pendiente y manda push al invitado) y agregar casos en `servidor-avisos/prueba.mjs`

### App
- [ ] T013 [US1] En `APP/Modelo/Nube.swift`: `buscarDisponibles(celdas:)` (consulta `celda in`), `invitar(partido:invitado:puesto:)` en lote con contadores, `seguirInvitaciones()` para el invitado, `responderInvitacion(_:aceptar:)` en lote con `aceptados`, y evento `invitacionPartido`
- [ ] T014 [US1] En `APP/Modelo/Tienda.swift`: `jugadoresCerca(para partido)` (usa T013 + perfiles + T002, excluye ya anotados/invitados), `invitar`, `invitacionesRecibidas`, `responderInvitacion`, mensajes de error por límite
- [ ] T015 [US1] Crear `APP/Vistas/BuscarJugadoresView.swift`: lista con foto, nombre, puesto, "a N km", nivel de carta, "Siempre cumple", botón Invitar/Invitado; vacío → botón "Avisar a los de la zona"
- [ ] T016 [US1] En `APP/Vistas/DetalleView.swift` agregar "Buscar jugadores" para el organizador cuando hay lugares libres y el partido no empezó; ruta nueva en `APP/Vistas/RaizView.swift`
- [ ] T017 [US1] En `APP/Vistas/AvisosView.swift` mostrar invitaciones recibidas con Aceptar / Rechazar y abrir el partido
- [ ] T018 [P] [US1] Pruebas en `TESTS`: exclusión de ya anotados/invitados, vencimiento (`min(24 h, inicio)`), textos de límite

## Phase 5: Polish & Cross-Cutting

- [ ] T019 [P] Validar íconos nuevos contra Skip y revisar las vistas en el simulador (modo demo)
- [ ] T020 [P] Actualizar `docs/CHANGELOG.md`, `APP/Modelo/Novedades.swift` y `docs/ESTADO.md`
- [ ] T021 Correr `swift test` (Swift + Kotlin), reglas y Worker; todo en verde
- [ ] T022 Pedir el sí del dueño; publicar reglas, Worker (requiere `wrangler login`) y probar la consulta `celda in` en producción (quickstart.md paso 8)

## Dependencies & Execution Order

- Setup (T001) → Foundational (T002–T005) → US2 (T006–T008) → US1 (T009–T018) → Polish.
- US1 depende de US2 (sin disponibles no hay a quién buscar).
- Dentro de US1: reglas (T009–T011) y Worker (T012) antes de la app (T013–T017).

## Parallel Opportunities

- T003 y T005 en paralelo con T004.
- T011 y T012 en paralelo (archivos distintos).
- T018, T019 y T020 en paralelo al final.

## Implementation Strategy

- **MVP**: US2 + US1 completas (las dos son P1 y US1 necesita a US2).
- Entrega única en una versión de la app, con reglas y Worker publicados antes de subirla a Play.
