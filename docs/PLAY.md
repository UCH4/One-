# One en Google Play

Todo lo que pide Play Console, listo para copiar. Cuenta: Ucha Labs (personal).

## Armar y subir una versión

1. `cd app-project && ./armar-play.sh`: deja `One-N.aab` en el Escritorio.
2. Play Console → One → Pruebas → Prueba cerrada → Crear versión → subir el .aab.
3. Guardar `Skip.env` en git ("Versión N").

La llave de subida vive en `~/Developer/One-firma/` (fuera del repo). **Hacé una copia en un pendrive o en Drive privado.** Si se pierde, Google la puede reemplazar, pero tarda días.

### Después de la primera subida (una sola vez)

Play firma la app con su propia llave. En Play Console → Configuración → Integridad de la app, copiá el **SHA-1** y el **SHA-256** de la "llave de firma de apps" y:

- cargalos en Firebase (Configuración del proyecto → app Android → Agregar huella digital), si no, "Continuar con Google" no anda en la versión de Play;
- agregá el SHA-256 a `HUELLAS_ANDROID` del servidor, para que los links de partidos abran la app directo.

## Ficha de Play Store

- **Nombre:** One: partidos de fútbol
- **Descripción breve (80):** Encontrá un partido de fútbol cerca o los jugadores que te faltan.
- **Categoría:** Deportes
- **Correo de contacto:** uchalabs@gmail.com (o hola@ con el dominio propio)
- **Sitio web:** https://uchalabs.pages.dev
- **Política de privacidad:** https://uchalabs.pages.dev/privacidad

**Descripción completa:**

> ¿Te falta uno para el partido? ¿Querés jugar y no tenés con quién? One junta a los que quieren jugar.
>
> ⚽ ENCONTRÁ PARTIDOS CERCA
> Partidos de fútbol 5, 7 y 11 en el mapa, con horario, nivel, qué puesto falta y si se paga o es gratis. Los colores te dicen cuáles empiezan pronto. Pedís sumarte y quien organiza te acepta.
>
> 📣 COMPLETÁ TU PARTIDO
> Publicá tu partido en un minuto y mandalo al grupo de WhatsApp: los que no tienen One se anotan desde el link. Te avisamos cuando alguien pide sumarse. Si se paga, tus jugadores copian tu alias con un toque.
>
> 🔁 EL PARTIDO DE TODAS LAS SEMANAS
> Partido fijo: se arma solo cada semana y los que jugaron tienen su lugar guardado.
>
> 🃏 TU CARTA DE JUGADOR
> Tu carta con media, puesto, partidos y reputación, para compartir en historias. Sumá logros jugando y entrá al equipo de la semana de tu barrio.
>
> 🤝 JUGÁ CON TUS AMIGOS
> Agregá amigos, armá grupos fijos, mirá su perfil y chateá con el equipo.
>
> 📍 CANCHAS DE TU ZONA
> Mirá dónde se juega cerca y qué partidos hay en cada cancha.
>
> ⭐ CONFIANZA
> Reputación para saber quién va siempre, equipos parejos, resultados y figura del partido. Podés reportar y bloquear a cualquiera.
>
> One es gratis. Hecha en Argentina por Ucha Labs.

Los emojis van solo en la ficha de la tienda, no en la app.

## Contenido de la app (formularios)

**Funciones financieras:** "Mi app no proporciona ninguna función financiera". El alias es un texto entre jugadores: One no cobra ni mueve plata.

**Declaración de salud:** "Mi app no tiene funciones relacionadas con la salud".

**Países de la prueba cerrada:** Argentina.

**Acceso a la app:** "Todas o algunas funciones están restringidas". Para la revisión hace falta una cuenta de prueba: crearla con Ucha justo antes de mandar a revisión (no dejar claves en el repo).

**Anuncios:** "No, mi app no contiene anuncios". **Cambiar a "Sí" el día que se cargue la primera cancha patrocinada** (Google cuenta los patrocinios como anuncios).

**Clasificación del contenido (cuestionario IARC):** categoría "Social / comunicación".
- Violencia, sexo, lenguaje, drogas, apuestas: No.
- ¿Los usuarios pueden interactuar o intercambiar contenido? **Sí** (chat y partidos).
- ¿Comparte la ubicación del usuario con otros? **No** (se comparte la dirección de la cancha, no la del usuario).
- ¿Compras digitales? No.

**Público objetivo:** 13-15, 16-17 y 18 o más. ¿Atrae a niños? No.

**Seguridad de los datos:**
- ¿Recopila o comparte datos? Sí. ¿Todo cifrado en tránsito? Sí. ¿Se puede pedir el borrado? Sí: https://uchalabs.pages.dev/borrar-cuenta
- ¿Se comparten con terceros? **No** (Firebase y Cloudflare son proveedores que procesan por nosotros: no cuenta como compartir).

| Dato | Recopilado | Para qué | ¿Obligatorio? |
|---|---|---|---|
| Nombre | Sí | Funcionalidad, administración de la cuenta | Sí |
| Correo electrónico | Sí | Administración de la cuenta | Sí |
| IDs de usuario | Sí | Funcionalidad, administración de la cuenta | Sí |
| Ubicación aproximada | Sí | Funcionalidad (zona de búsqueda) | Sí |
| Ubicación precisa | Sí | Funcionalidad (marcar la cancha o tu zona con el GPS) | No (opcional) |
| Fotos | Sí | Funcionalidad (foto de perfil, revisada por IA) | No (opcional) |
| Otra información financiera | Sí | Funcionalidad (alias, CBU o CVU de quien organiza; One no cobra) | No (opcional) |
| Otros mensajes en la app | Sí | Funcionalidad (chats) | No |
| Otro contenido generado por el usuario | Sí | Funcionalidad (partidos, ideas, reportes) | No |
| Interacciones con la app | Sí | Estadísticas | Sí |
| Registros de fallas | Sí | Estadísticas | Sí |
| Diagnóstico | Sí | Estadísticas | Sí |
| ID de dispositivo u otros | Sí | Funcionalidad (avisos), estadísticas | Sí |

**Otras declaraciones:** app de noticias No · app de salud No · funciones financieras Ninguna · app gubernamental No.

## Prueba cerrada (cuentas personales nuevas)

Hacen falta **12 testers anotados durante 14 días seguidos** antes de pedir la publicación. Crear una lista de correos "Testers One" con los de Firebase y sumar 5 más. Mandarles el link de "Unirse a la prueba" de Play Console y pedirles que abran la app seguido.
