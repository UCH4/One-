# Lo que tenés que hacer vos (actualizado 2026-12-29)

> Cosas que yo no puedo hacer: necesitan tu cuenta, tu celular o una decisión tuya.
> Tachá (- [x]) lo que vayas haciendo y avisame.

## Urgente (destraba todo)
- [ ] **Testers para Play**: mandá por privado el mensaje de `marketing/textos/whatsapp-testers.txt` a tus amigos con Android. Hacen falta 12 personas durante 14 días seguidos para pedir producción.

## Probar (con otra persona que tenga One)
- [ ] **Link de grupo** (en tu iPhone ya está; en Android cuando Google apruebe la 46): abrí un grupo tuyo → "Crear el link" → mandalo por WhatsApp → la otra persona lo toca y debería entrar sola.
- [ ] **Widget de Android**: mantené apretada la pantalla de inicio → Widgets → One. Cambia según el momento: partido (cuenta regresiva y puntitos), después del partido (votar figura), votación abierta o partidos cerca. Contame si alguno se ve mal.
- [ ] **Avisos nuevos**: cerrar una votación del grupo y subir una foto de un partido; al otro le tiene que llegar el aviso.
- [ ] **Votación que vence sola**: armá una votación con un horario cercano (por ejemplo en 1 hora) y no la cierres. A la media hora siguiente de pasar el horario, a todos les llega "terminó la votación".

## Marketing
- [ ] **Voz del reel "El grupo indeciso"**: grabala en ElevenLabs (voz Tomás) con el texto de `marketing/video/guion-indeciso.txt` y guardala como `marketing/video/public/voz-indeciso.mp3`. Después avisame y armo el video.

## Consola de Firebase (https://console.firebase.google.com → proyecto onemore)
- [x] **Teléfono para el perfil verificado (spec 004)**: Authentication → Sign-in method → Agregar proveedor → Teléfono → Habilitar. Antes mirá el precio del SMS a Argentina (Firebase cobra cada SMS) y decime si te parece bien.
- [x] **App Check (spec 014)**: App Check → Apps → registrar la app de Android con Play Integrity. NO toques "Exigir" (enforce): eso lo decidimos juntos.

## Decisiones que te tocan
- [x] **App Check**: ¿esperamos a la cuenta de Apple para exigirlo (recomendado) o lo exigimos ya con un permiso especial para tu iPhone?
- [ ] **Publicidad (spec 016)**: ¿te gusta "cancha destacada" (un complejo paga por salir primero en su zona)?
- [ ] **Cuenta de Apple** (USD 99 por año): sin ella no hay App Store ni widget de iPhone. Necesita el permiso de la tarjeta.

## Play Console (pendientes viejos)
- [ ] Cuenta de revisión en "Acceso a la app" (para que Google pueda entrar a probar).
- [ ] Recortar los permisos de la cuenta de servicio de Play a 2 (publicar versiones y ver la app).
- [ ] Clave del webhook de Make: poner `MAKE_SECRETO` en `marketing/.env` y el mismo filtro en Make.

## Reels del 15 al 30 de enero (Ucha de viaje) — anotado 31/12
- [ ] Claude arma 16 guiones (uno por día) con etiquetas de ElevenLabs, en un solo archivo.
- [ ] Ucha genera las 16 voces y las deja en `marketing/video/public/voz-dia-N.mp3`.
- [ ] Claude arma los 16 reels con grabaciones de la app en modo demo (antes del 13/1).
- [ ] Ucha los revisa y los programa en Meta Business Suite a las 19:30 (Claude deja video + texto + fecha de cada uno).

## Pendiente de publicar
- [ ] Post día 1 "Propósitos futboleros 2027" (`marketing/posts/d1-prop-*.png`, texto `textos/dia-1-post.txt`): publicar el 1/1 a las 12:30 cuando Ucha diga.
- [ ] Siguen los días 2 a 7 de `marketing/PLAN-DIARIO.md` (cada reel necesita la voz de Ucha).
