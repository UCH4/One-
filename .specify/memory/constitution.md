# One Constitution

## Core Principles

### I. Una sola app, iPhone y Android

One es una sola base de código en Swift + Skip Lite (`app-project/Sources/LoginSwift`) que
genera la app de iPhone y la de Android.

- Toda función nueva MUST andar en las dos plataformas, o tener un reemplazo explícito
  (`#if SKIP` / Kotlin en `Skip/*.kt`).
- Cada ícono (SF Symbol) MUST validarse contra Skip; si no existe en Android, se usa un
  reemplazo o un dibujo propio.
- Código que Skip no traduce (`allSatisfy`, `Character.isNumber`, literales ambiguos)
  MUST evitarse: tipos explícitos, `Double` con `.0`, `Set([...])`.

Razón: los testers están en Android y el dueño usa iPhone; una función que anda en una sola
plataforma rompe la experiencia de la mitad.

### II. Probado antes de publicar (NO NEGOCIABLE)

- Cada cambio de la app MUST pasar `swift test` con iPhone (Swift) y Android (Kotlin,
  `BUILD SUCCESSFUL`) antes de subirse a git o a una tienda.
- Cada cambio de `firestore.rules` MUST pasar las pruebas de reglas en el emulador
  (`pruebas-reglas/prueba.mjs`), con casos nuevos para lo que se agregó.
- Cada cambio del servidor de avisos MUST pasar `servidor-avisos/prueba.mjs`.
- Cada consulta nueva a Firestore MUST probarse en producción antes de publicar, porque el
  emulador no exige índices.
- Lo que se ve en pantalla SHOULD revisarse en el simulador (modo demo) cuando cambia una
  vista importante.

Razón: no hay equipo de QA; las pruebas son la única red antes de que llegue a los testers.

### III. Seguridad y privacidad primero (NO NEGOCIABLE)

- Nunca se suben al repo (público) ni se pegan en el chat: claves de Firebase, la llave de
  firma, `keystore.properties`, la cuenta de servicio de Play, `marketing/.env`,
  `marketing/video/.env` ni secretos del Worker.
- El mail personal del dueño MUST NOT aparecer en el repo, en pedidos externos ni en
  respuestas; el mail público es uchalabs@gmail.com.
- Toda escritura de datos MUST estar validada por las reglas de Firestore: cada usuario
  solo cambia lo suyo, con campos y valores permitidos.
- Grabaciones con cuentas o datos reales MUST NOT subirse al repo; las publicidades usan
  el modo demo con datos inventados.
- Borrar cuentas (bots incluidos) MUST tener el sí explícito del dueño: no se deshace.

Razón: el repo es público y la app maneja datos de personas (ubicación, chats, perfiles).

### IV. Publicar solo con el sí de Ucha

- Subir a Play, publicar reglas de Firestore, desplegar el Worker o publicar en Instagram
  MUST tener la aprobación explícita del dueño en el chat para esa acción.
- Commits y PRs MUST ir solo a nombre de UCH4, sin atribución de IA.
- Se trabaja en la rama `portada` y se sube con `git push origin portada portada:main`;
  nunca se empuja el `main` local.
- Lo probado SHOULD subirse a git seguido, sin esperar a juntar muchos cambios.

Razón: cada publicación llega a usuarios reales o a la cuenta pública del estudio.

### V. Simple y explicado

- La solución más simple que resuelve el problema le gana a la más general (YAGNI).
- Antes de proponer funciones MUST leerse `docs/ESTADO.md` para no repetir lo que ya existe,
  y MUST actualizarse después de cada cambio.
- Cada versión MUST anotar sus cambios en `docs/CHANGELOG.md` y en `Novedades.swift`.
- Las explicaciones al dueño van en español rioplatense, claras, sin jerga innecesaria:
  está aprendiendo.

Razón: es un proyecto de una persona; el código y los docs tienen que entenderse solos.

## Restricciones técnicas

- App: Swift 6 + SwiftUI + Skip Lite; Firebase (Auth, Firestore) como backend.
- Avisos y páginas web: Cloudflare Worker en `servidor-avisos/` (uchalabs.pages.dev).
- Android se publica en Play (prueba cerrada) con `armar-play.sh` y `publicar-play.mjs`;
  el número de versión sube solo en `Skip.env`.
- iPhone: se instala en el teléfono del dueño con `xcodebuild` + `devicectl` en cada versión.
- Marketing: reels con Remotion en `marketing/video`, voz de ElevenLabs que genera el dueño,
  publicación por Make con `marketing/publicar.sh`. Nada de automatización no oficial de
  Instagram.
- El estilo de cubos (voxel) de los reels MUST ser original, sin copiar juegos existentes.

## Flujo de trabajo

1. Leer `docs/ESTADO.md` y entender qué hay y qué falta.
2. Implementar el cambio más chico que sirva, en las dos plataformas.
3. Agregar o actualizar pruebas; correr app, reglas y Worker según lo que se tocó.
4. Actualizar `CHANGELOG.md`, `Novedades.swift` y `ESTADO.md`.
5. Commit a nombre de UCH4 y push de `portada` a `main`.
6. Pedir el sí del dueño antes de publicar (Play, reglas, Worker, Instagram) y, al subir una
   versión, reinstalarla en su iPhone.

## Governance

Esta constitución está por encima de cualquier otra práctica del proyecto. Cuando una
instrucción choca con un principio, se avisa al dueño antes de seguir.

- Enmiendas: las propone cualquiera (el dueño o el asistente) y solo valen con el sí del
  dueño; se registran en este archivo con la fecha y la nueva versión.
- Versionado (semver): MAJOR si se quita o redefine un principio; MINOR si se agrega uno o
  se amplía de forma importante; PATCH para aclaraciones y redacción.
- Cumplimiento: cada plan (`/speckit-plan`) y cada revisión de cambios MUST chequear estos
  principios; lo que se aparte MUST justificarse por escrito.
- La guía del día a día está en `docs/ESTADO.md` y en la memoria del asistente.

**Version**: 1.0.0 | **Ratified**: 2026-12-27 | **Last Amended**: 2026-12-27
