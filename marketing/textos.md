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
   Ya está: la versión 19 la arregló.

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

Reemplazado por el de las versiones 19 y 20, más abajo.

| Cuándo | Qué |
|---|---|
| Mié 23/12, 19:30 | Carrusel v18 (si `0-hola` y `1-que-es` ya están; si no, hoy van esos dos y el carrusel pasa al mar 29/12, 19:30) |
| Mié 23/12, 20:30 | Historia 1 (encuesta) |
| Mar 29/12, 19:30 | Resultado de la encuesta e historia 2 (link) |
| Mié 30/12, 19:30 | Cierre de año |
| Jue 31/12 | Nada: es Año Nuevo y nadie arma partido |
| Mar 5/1 o mié 6/1, 20:00 | Reel (si lo tenés antes, adelantalo: en una cuenta nueva es lo que más llega a gente que no te sigue) |
| Con la tarjeta arreglada, mar a jue, 20:00 | Historia 3 (tarjeta y preguntas) |

---

## Versiones 19 y 20 (23/12/2026)

Salieron el mismo día, así que van en una sola tanda.

**Qué se eligió:** la tapa es "Partido fijo" porque le sirve a cualquiera que juega todas las semanas con los mismos, aunque en su zona todavía no haya nadie con One: lo usa con su grupo y listo. Enseguida va "Falta uno cerca", con las dos caras (el que organiza y el que quiere jugar más seguido) y la letra chica a la vista. El resto de la 19 y la 20 entra en una sola placa ("Y además").

**Lo que no hay que prometer** (sale del código, no del folleto):
- El aviso de la zona llega solo a los que prendieron "Avisarme si falta uno cerca" y tienen la zona de su perfil cerca de la cancha (más o menos de 5 a 10 km). Solo en Android: en iPhone no hay avisos.
- "Avisar a los de la zona" aparece en partidos públicos que se juegan en los próximos 3 días y tienen lugares libres. Una sola vez por partido.
- El formulario del link también es solo para partidos públicos (no los de "Solo para mis amigos" ni los de un grupo), con lugar libre y que todavía no empezaron.
- El partido fijo se arma una o dos horas después de que termina el de esa semana, no en el momento. A los que se anotaron sin la app no les llega ningún aviso: su lugar queda guardado con su nombre.
- La beta es chica: no digas que "te llegan avisos de tu zona" como si hubiera muchos. Por eso el carrusel dice "cuantos más jueguen en tu zona, más sirve".

**Las capturas** están en `fuente/capturas/`, recortadas de capturas reales del emulador (datos de prueba): el interruptor de Partido fijo, el bloque Avisos de Configurar (sin la versión, que en la captura entera se ve abajo) y el mapa. El mapa dice "partidos de prueba" y lleva el crédito de OpenStreetMap, que es obligatorio. Los nombres de las demás placas (Juan, Nico, Fede, Tomi, La Canchita) son de ejemplo.

### Post: carrusel "El de los martes se arma solo" (`6-novedades-v20-1` a `-7`)

`node marketing/publicar.mjs carrusel 6-novedades-v20` (texto: `textos/6-novedades-v20.txt`). Fijalo arriba del perfil en lugar del de la 18.

1. Tapa: el de los martes se arma solo (los dos avisos que llegan).
2. Lo prendés una vez (captura del interruptor y los lugares guardados con Liberar).
3. ¿Se bajó uno? Avisá a la zona (el botón y el aviso que llega).
4. ¿Querés jugar más seguido? (captura de Configurar, con la letra chica).
5. Sin la app, igual se anota (el link con el formulario).
6. Y además (lo demás de la 19 y la 20).
7. ¿Tenés Android y jugás con amigos? (cómo sumarse e insignia de fundador).

El partido de todas las semanas ahora se arma solo.

Salieron dos versiones de One el mismo día, la 19 y la 20. Lo principal:

Partido fijo. Lo prendés al crear el partido. Cuando termina, se arma solo el de la semana siguiente y los que jugaron tienen su lugar guardado hasta que confirman. Si uno no viene, liberás su lugar.

Falta uno cerca. Si a tu partido le falta gente y se juega en los próximos 3 días, tocás "Avisar a los de la zona" y les llega un aviso a los que juegan cerca de la cancha. Ojo: solo a los que prendieron el aviso en Configurar, y una vez por partido. ¿Querés jugar más seguido? Prendelo.

Sin la app, igual se anota. El link que pasás por WhatsApp ahora tiene un formulario: tu amigo pone su nombre y su puesto, y vos lo aceptás.

El aviso y el formulario andan en los partidos públicos, no en los que son solo para amigos o de un grupo.

Y además: agregar al calendario, repetir otra semana, lista de espera automática, nivel del partido, alias para pagar, mirar partidos sin cuenta y reportar problemas sacudiendo el teléfono. Y ya no se cierra el mapa en algunos Android.

La beta todavía es chica: el aviso sirve más cuantos más jueguen en tu zona. ¿Tenés Android y jugás con amigos? Anotate en el link de la bio. Es gratis. En iPhone todavía no está.

¿Ya la tenés? Actualizá desde el aviso o en Configurar → Buscar actualización.

#futbol5 #futbolconamigos #futbolamateur #buildinpublic #uchalabs

### Historias (1080×1920, se suben desde el teléfono)

Los stickers se ponen a mano en Instagram: `publicar.mjs` no sube historias.

1. **Encuesta** (`6-historias-v20-1.png`): sticker de encuesta en el espacio entre la pregunta y la lista, sin pregunta (ya está en la imagen).
   Opciones: "Yo" / "Otro del grupo" / "Nadie, y así nos va".
   Después: compartí el resultado tal cual salió y sumá "Para el que siempre arma: partido fijo. Se arma solo cada semana. Link en la bio."
2. **Avance** (`6-historias-v20-2.png`): sticker de link entre el aviso y "Por ahora, solo en Android", con el texto "Probá la beta",
   a https://one-avisos.almacena-gemini.workers.dev/bajar
3. **Pregunta** (`6-historias-v20-3.png`): sticker de preguntas entre el texto y el mapa: "Barrio o ciudad".
   Sirve para elegir por qué zona arrancar (grupos de WhatsApp y carteles en canchas de esa zona, de a una).
   Si compartís alguna respuesta, que no se vea quién la mandó.

### Reel "Se bajó el arquero" (20 segundos)

| Segundos | Qué se ve | Texto en pantalla |
|---|---|---|
| 0–2 | Teléfono del que organiza, en su partido de hoy: "Falta 1 · arquero". | Hoy 21 h. Se bajó el arquero. |
| 2–5 | Baja hasta "¿Te falta gente?", toca "Avisar a los de la zona" y "Avisar ahora". | Un toque y avisás a la zona |
| 5–8 | Otro teléfono, en la pantalla de inicio: llega "Falta 1 arquero cerca". | Le llega al que juega cerca |
| 8–11 | Toca el aviso: se abre el partido y pide lugar de arquero. | Pide lugar ahí mismo |
| 11–14 | Vuelve al primero: aviso "Tomi quiere sumarse" → Aceptar. | Lo aceptás |
| 14–17 | Del otro lado, "¡Te aceptaron!", y el partido queda completo. | Partido completo |
| 17–20 | Placa final `4-reel-v18-cierre.png` (sirve tal cual). Abajo, chico: "Llega solo a los que prendieron el aviso. Solo Android." | (ya está en la imagen) |

- **Cómo grabarlo:** dos Android (o uno y el emulador) con cuentas de prueba; la segunda con un nombre genérico (Tomi), "Avisarme si falta uno cerca" prendido y la zona del perfil cerca de la cancha.
  El partido tiene que ser público, para hoy o los próximos 3 días y con el puesto de arquero libre.
  El aviso sale una sola vez por partido: si la toma sale mal, hace falta otro partido. Grabá los dos teléfonos a la vez.
  Nada de cuentas, nombres ni zonas de testers reales.
- **Edición:** grabación de pantalla de Android y CapCut. Texto grande, en el tercio de arriba (abajo lo tapa la barra de Instagram).
  Audio en tendencia de la biblioteca de Instagram, bajito; sonido de notificación en el segundo 5 y en el 11.
- **Portada:** `6-reel-v20-portada.png` (lo importante está en el medio, porque la grilla del perfil la recorta).
- **Texto del reel** (`textos/6-reel-v20.txt`, se sube a mano):

Se bajó el arquero y el partido es hoy. En One tocás "Avisar a los de la zona" y les llega a los que juegan cerca de la cancha.

Solo a los que prendieron el aviso, y una vez por partido. Por ahora, solo en Android.

Beta gratis, link en la bio. Los que entran ahora quedan como tester fundador.

#futbol5 #futbolconamigos #buildinpublic

El reel de la 18 ("Falta 1 arquero" por WhatsApp) se parece mucho a este. Si grabás uno solo, que sea este.

### Para tus grupos de WhatsApp (los tuyos, nada de spam)

Lo mejor de esta versión es usarla con tu propio partido: armá el de todas las semanas como partido fijo y pasá el link en tu grupo. Para que los que no tienen la app se puedan anotar desde el link, el partido no puede ser "Solo para mis amigos".

> Che, el de los martes lo voy a armar en One, una app que estoy haciendo. Queda como partido fijo: cada semana se arma solo y el que jugó tiene el lugar guardado hasta que confirma. El que no tiene la app se anota desde el link que paso acá. Si la quieren probar (beta gratis, Android): https://one-avisos.almacena-gemini.workers.dev/bajar

### Calendario (reemplaza al de la versión 18)

El carrusel de la 20 va en lugar del de la 18: el link y la insignia de fundador ya están en este, y dos carruseles de novedades en la misma semana, en una cuenta nueva, cansan.

| Cuándo | Qué |
|---|---|
| Mié 23/12, 19:30 | **Carrusel v20.** Si el de la 18 ya está programado o la cuenta todavía está vacía (van `0-hola` y `1-que-es`), este pasa al mar 29/12, 19:30. |
| Mié 23/12, 20:30 | Historia v20-1 (encuesta) |
| Jue 24 y vie 25/12 | Nada: Nochebuena y Navidad |
| Mar 29/12, 19:30 | Resultado de la encuesta e historia v20-2 (falta uno cerca, con link) |
| Mié 30/12, 19:30 | Cierre de año (`5-cierre-2026`) |
| Jue 31/12 | Nada: Año Nuevo |
| Mar 5/1, 20:00 | Reel v20 "Se bajó el arquero" (si lo tenés antes, adelantalo) |
| Mié 6/1, 20:00 | Historia v20-3 (¿dónde jugás?) |
| Jue 7/1, 20:00 | Historia v18-3 (tarjeta y preguntas) |

Las historias v18-1 y v18-2 quedan de reserva. La v18-2 muestra el link sin el formulario: si la usás, mejor después de la placa 5/7.
El carrusel de la 18 también queda de reserva, para empujar la insignia antes de salir en las tiendas (sacale "Versión 18" de la tapa).

## Versión 34 (26/12/2026): torneos con semis, final y campeón

Carrusel de 4 placas: `posts/9-torneos-v34-1.png` a `-4.png` (equipos y resultados de ejemplo). Texto en `textos/9-torneos-v34.txt`.
Propuesta: martes 29/12 a las 20:00. Sin publicar: esperar el ok de Ucha.
