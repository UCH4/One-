# Implementation Plan: Jugadores cerca para invitar

**Branch**: `002-jugadores-cerca` (se trabaja en `portada`, ver constitución IV) | **Date**: 2026-12-27 | **Spec**: [spec.md](./spec.md)

## Summary

Quien organiza un partido con lugares libres abre "Buscar jugadores" y ve jugadores disponibles
cerca, por puesto, con reputación, e invita con un toque. Se agrega una colección pública mínima
de disponibles (casilla aproximada + puestos), invitaciones dentro de cada partido, límites con
contadores validados por reglas, y un aviso push por el servidor de avisos.

## Technical Context

**Language/Version**: Swift 6 + Skip Lite (Kotlin en Android); JavaScript (Cloudflare Worker)

**Primary Dependencies**: SwiftUI, Firebase Auth + Firestore (SDK de Skip), servidor-avisos (FCM)

**Storage**: Firestore: nueva `one_disponibles`, subcolección `one_partidos/{id}/invitaciones`,
contadores `one_limite_invitaciones`

**Testing**: `swift test` (Swift + Kotlin), `pruebas-reglas/prueba.mjs` (emulador),
`servidor-avisos/prueba.mjs`

**Target Platform**: iOS 17+ y Android (Play, prueba cerrada)

**Project Type**: mobile-app + backend serverless

**Performance Goals**: lista en < 2 s; invitar en < 30 s desde el partido (SC-001)

**Constraints**: nunca ubicación exacta ni contacto; máx. 3 invitaciones/día por invitado y 10 por
partido; funciona igual en iOS y Android

**Scale/Scope**: cientos de usuarios; consulta de 9 casillas (~15 km de lado)

## Constitution Check

| Principio | Cómo se cumple | Estado |
|---|---|---|
| I. Una sola app | Vistas SwiftUI compartidas; íconos validados contra Skip | ✅ |
| II. Probado antes de publicar | Pruebas de modelo (filtro, distancia, límites), reglas nuevas con casos, Worker con evento nuevo; consulta `in` por casillas probada en producción (índice) | ✅ |
| III. Seguridad y privacidad | `one_disponibles` guarda solo casilla y puestos; distancia redondeada; reglas validan dueño, límites y estado; bloqueados filtrados | ✅ |
| IV. Publicar con el sí | Reglas, Worker y versión se publican solo con aprobación | ✅ |
| V. Simple | Reusa casillas de `Cerca`, reputación y aceptación existentes; sin chat previo | ✅ |

Post-diseño: sin violaciones.

## Project Structure

### Documentation (this feature)

```text
specs/002-jugadores-cerca/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/firestore-y-eventos.md
└── tasks.md   (lo crea /speckit-tasks)
```

### Source Code (repository root)

```text
app-project/
├── Sources/LoginSwift/Modelo/
│   ├── Disponibles.swift        # nuevo: filtro, orden, distancia redondeada, límites
│   ├── Nube.swift               # publicar/quitar disponible, buscar, invitar, responder
│   └── Tienda.swift             # estado y acciones
├── Sources/LoginSwift/Vistas/
│   ├── BuscarJugadoresView.swift  # nuevo
│   ├── DetalleView.swift          # botón "Buscar jugadores"
│   ├── AvisosView.swift           # invitaciones recibidas
│   └── PerfilView.swift / Ajustes # opción "Aparecer en Buscar jugadores"
├── Tests/LoginSwiftTests/LoginSwiftTests.swift
├── firestore.rules
└── pruebas-reglas/prueba.mjs
servidor-avisos/src/index.js     # evento invitacionPartido
servidor-avisos/prueba.mjs
```

**Structure Decision**: misma estructura existente de la app (modelo/vistas) + reglas + Worker.

## Complexity Tracking

Sin violaciones que justificar.
