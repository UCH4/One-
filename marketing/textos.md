# Instagram de Ucha Labs

La cuenta es el estudio (Ucha Labs) y cada proyecto tiene su serie. Orden para arrancar:
1. `0-hola` (carrusel de 3): quién sos.
2. `1-que-es` (carrusel de 6): qué es One.
3. `2-testers`: el llamado a testers.
4. `3-novedades-v14`, y después una de novedades por versión.

Foto de perfil: `posts/perfil-ucha-labs.png`.

Las imágenes están en `posts/` (1080×1350, el formato vertical de Instagram).
Para cambiarlas: editá `fuente/armar.py` y corré `python3 marketing/fuente/armar.py`.

**Link de la bio:** https://one-avisos.almacena-gemini.workers.dev/bajar
(lleva a anotarse en la beta de Android).

**Bio sugerida:**
> Apps chiquitas para problemas de todos los días.
> Hechas por Ucha, desde Argentina.
> Ahora: One, armá tu partido (beta Android)
> ↓ probala

---

## Post 1: carrusel "¿Qué es One?" (subí las 6 imágenes `1-que-es-*` en orden)

¿Te falta uno para el fútbol? 🙋‍♂️

Armé One porque siempre pasaba lo mismo: el grupo que no contesta, el que se baja a último momento y el arquero que nunca aparece.

Con One:
📍 Ves los partidos cerca tuyo a los que les falta gente
🧤 Pedís tu puesto (y si está lleno, quedás de suplente)
✅ Un día antes te pregunta “¿Venís?”
🏆 Resultado validado por los que jugaron, figura del partido e historial

Está en beta para Android y es gratis. Link en la bio 👆

#futbol #futbol5 #futbolamateur #futbolconamigos #app #startup #buildinpublic

---

## Post 2: "Buscamos testers" (`2-testers.png`)

Busco testers ⚽

Si jugás al fútbol con amigos (5, 7 u 11) y tenés Android, probá One antes que nadie.
Lo que me digas entra en la app: ya agregué suplentes, grupos fijos y equipos parejos por pedidos así.

1. Tocá el link de la bio
2. Anotate con tu mail
3. Instalala y armá un partido con tus amigos

Comentá “YO” y te mando el link por privado.

#testers #beta #futbol5 #appargentina #buildinpublic

---

## Post 3: "Lo nuevo de One" (`3-novedades-v14.png`)

Versión 14 🚀

¿Venís? · Suplentes · Equipos parejos · Grupos fijos · Figura del partido · Quién pagó · Historial validado · Estadísticas · Desafíos vs · Guía interactiva

Si ya la tenés, actualizá desde el aviso de la app. Si no, link en la bio.

---

## Historias (todas las semanas)

- **Encuesta:** “¿Qué es lo peor de armar un partido?” Opciones: “El que se baja” y “Que falte uno”.
- **Caja de preguntas:** “¿Qué le agregarías a One?”
- **Avance:** captura de lo que estás haciendo hoy, con un texto corto.
- **Repost:** cuando un tester te mande una captura de su partido.

---

## Reel de 30 segundos (grabación de pantalla + CapCut)

| Segundos | Qué se ve | Texto en pantalla |
|---|---|---|
| 0–3 | Chat de WhatsApp: “¿alguien juega hoy? falta 1” sin respuesta | ¿Te falta uno? |
| 3–10 | Mapa de One → tocás un partido → pedís lugar de arquero | Partidos cerca tuyo |
| 10–18 | Crear → “Estoy solo yo” → se llenan los puestos → Publicar | Armá el tuyo en 10 segundos |
| 18–25 | Aviso “Te aceptaron” → “¿Venís?” → Voy | Nadie se baja |
| 25–30 | Resultado 5-3 validado y figura | One · Beta gratis · Link en la bio |

---

## Versión 18 (23/12/2026)

**Qué se eligió:** la tapa es "Tester fundador" porque es lo único de la 18 que le habla al que todavía no tiene la app y le da un motivo honesto para entrar ahora y no "cuando salga". El link de WhatsApp, que es lo más útil, va adentro del carrusel y es el protagonista del reel.

**Si la cuenta todavía está vacía:** publicá primero `0-hola` y `1-que-es`, y después este carrusel. Saltearía `2-testers`, `3-novedades-v14` y `3-novedades-v16`: este carrusel es un mejor llamado a testers, y tres posts de novedades seguidos en una cuenta nueva aburren.

**Bio, mientras dure la beta:** cambiá la última línea por `↓ entrá a la beta y quedá como fundador`.

### Post: carrusel "Quedá como fundador" (`4-novedades-v18-1` a `-4`)

`node marketing/publicar.mjs carrusel 4-novedades-v18` (texto: `textos/4-novedades-v18.txt`). Fijalo arriba del perfil.

Si entrás ahora a la beta de One, quedás como tester fundador. Para siempre.

La insignia sale en tu perfil y en tu tarjeta de jugador, y la ve el organizador cuando pedís lugar. Es para los que usan One durante la beta: cuando salga en las tiendas, se corta.

Qué más trae la versión 18:

Pasá el partido por WhatsApp. Los partidos se arman en el grupo, así que One ahora entra por ahí: tocás Compartir y el link dice qué puesto falta, la cancha y la hora. El que lo abre pide lugar ahí mismo. Si no tiene One, la baja desde el link.

Tu tarjeta de jugador. Partidos, puesto, veces figura y reputación, lista para tus historias. La sacás desde tu perfil: Ver mi tarjeta de jugador.

Y por dentro, el mapa ahora baja solo los partidos de tu zona, así carga más rápido.

¿Tenés Android y jugás con amigos? Anotate en el link de la bio, instalala y entrá. Es gratis. En iPhone todavía no está.

¿Ya la tenés? Actualizá desde el aviso o en Configurar → Buscar actualización.

#futbol5 #futbolconamigos #futbolamateur #buildinpublic #uchalabs

### Historias (1080×1920, se suben desde el teléfono)

Los stickers se ponen a mano en Instagram: `publicar.mjs` no sube historias.

1. **Encuesta** (`4-historias-v18-1.png`): sticker de encuesta en el espacio libre del medio, sin pregunta (ya está en la imagen).
   Opciones: "Ninguna, de milagro" / "Una o dos" / "Todas las semanas".
   Al otro día: compartí el resultado tal cual salió y sumá "Para eso hice el link de WhatsApp. Link en la bio."
2. **Avance** (`4-historias-v18-2.png`): sticker de link abajo de la página, con el texto "Probá la beta",
   a https://one-avisos.almacena-gemini.workers.dev/bajar
3. **Pregunta** (`4-historias-v18-3.png`): sticker de preguntas entre la tarjeta y el texto de abajo: "¿Qué le sumarías?".
   Las respuestas se comparten sin el nombre de quien la mandó. Si alguna entra en la app, se cuenta: "lo pidieron acá y salió en la versión X".
   Subila cuando la tarjeta de Android esté arreglada (con la insignia, la línea pisa los números), así los que la compartan no la ven cortada.

### Reel "Falta 1 arquero" (25 segundos)

| Segundos | Qué se ve | Texto en pantalla |
|---|---|---|
| 0–2 | Grupo de WhatsApp de prueba: "¿Quién se prende el martes? Falta 1". Nadie contesta. | Martes 20 h. Falta 1. |
| 2–5 | One, en el partido: tocás Compartir y elegís el grupo. | Ahora lo pasás desde One |
| 5–8 | Llega el mensaje con la vista previa ("¿Te sumás al partido?") y "Falta arquero para Fútbol 5". | El link dice qué falta |
| 8–11 | Otro teléfono toca el link: "Falta 1 para jugar · Buscan: arquero 1". | Falta 1: arquero |
| 11–14 | Toca "Abrir en One y pedir lugar": One se abre en ese partido y pide lugar de arquero. | Un toque y pide lugar |
| 14–17 | Teléfono del organizador: aviso "Tomi quiere sumarse" → Aceptar. | Lo aceptás |
| 17–20 | Del otro lado, "¡Te aceptaron!", y el partido queda completo. | Partido completo |
| 20–25 | Placa final `4-reel-v18-cierre.png`. | (ya está en la imagen) |

- **Cómo grabarlo:** dos Android (o uno y el emulador) con cuentas de prueba; la segunda con un nombre genérico (Tomi).
  Un grupo de WhatsApp de prueba solo con esos teléfonos. Tapá números y fotos. Nada de grupos ni nombres de testers reales.
- **Edición:** grabación de pantalla de Android y CapCut. Texto grande, en el tercio de arriba (abajo lo tapa la barra de Instagram).
  Audio en tendencia de la biblioteca de Instagram, bajito; el sonido de notificación en el segundo 14 y en el 17.
- **Portada:** el cuadro de 8–11 ("Falta 1 para jugar").
- **Texto del reel:**

Falta 1 y el grupo no contesta. Ahora lo pasás desde One: el link dice qué puesto falta y el que lo abre pide lugar ahí mismo.

Beta gratis para Android, link en la bio. Los que entran ahora quedan como tester fundador.

#futbol5 #futbolconamigos #buildinpublic

### Para tus grupos de WhatsApp (los tuyos, nada de spam)

La mejor pieza de esta versión no es de Instagram: es el link del partido. Armá tu próximo partido en One y pasalo por tu grupo; el que no tiene la app ve "Bajar One para Android (beta)". Si querés presentarla antes:

> Che, estoy haciendo One, una app para cuando falta uno. Está en beta para Android y es gratis. Los que entran ahora quedan como tester fundador. Si se prenden: https://one-avisos.almacena-gemini.workers.dev/bajar

### Cierre de año: "Un año armando One" (`5-cierre-2026.png`, del estudio)

`node marketing/publicar.mjs post 5-cierre-2026` (texto: `textos/5-cierre-2026.txt`).
Solo dice lo que está en el git, sin números de usuarios ni de versiones (la versión cambia seguido).
Si querés, sumale una línea tuya sobre qué aprendiste en el año: es lo que más engancha y no la puedo escribir por vos.

Un año armando One. Con pausas, la verdad.

Arrancó a fines de 2025 como una app de iPhone para aprender Swift. En mayo la empecé a rehacer para que ande también en Android. Y en diciembre salió la beta.

Lo que sigue: iPhone y salir en las tiendas. Y lo más difícil: que en tu zona haya partidos a los que sumarse.

Gracias a los que la están probando: quedan como testers fundadores.

¿Qué le pedís a One para 2027? Te leo.

#buildinpublic #uchalabs #futbol5

### Calendario

| Cuándo | Qué |
|---|---|
| Mié 23/12, 19:30 | Carrusel v18 (si `0-hola` y `1-que-es` ya están; si no, hoy van esos dos y el carrusel pasa al mar 29/12, 19:30) |
| Mié 23/12, 20:30 | Historia 1 (encuesta) |
| Mar 29/12, 19:30 | Resultado de la encuesta e historia 2 (link) |
| Mié 30/12, 19:30 | Cierre de año |
| Jue 31/12 | Nada: es Año Nuevo y nadie arma partido |
| Mar 5/1 o mié 6/1, 20:00 | Reel (si lo tenés antes, adelantalo: en una cuenta nueva es lo que más llega a gente que no te sigue) |
| Con la tarjeta arreglada, mar a jue, 20:00 | Historia 3 (tarjeta y preguntas) |
