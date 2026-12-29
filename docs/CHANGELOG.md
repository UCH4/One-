# Changelog de One

> Se anota cada cambio apenas se hace (lo que ve quien juega primero, lo interno después).
> Al publicar una versión, lo de "En preparación" pasa a su número y se resume en `Novedades.swift`.

## En preparación (versión 42)

- **Widget de Android** (spec 003): en la pantalla de inicio, tu próximo partido con día, hora, cancha y cuántos faltan; al tocarlo abre el partido.
- **Encuestas que vencen** (spec 007): los horarios que ya pasaron no se votan, se cierran solas y el autor puede cerrarlas.
- **Fotos del partido** (spec 006): en el partido, los que jugaron suben hasta 5 fotos cada uno (30 por partido), desde que empieza hasta 7 días después; la IA las revisa; se pueden compartir, el autor u organizador las borra y con 2 reportes se ocultan.
- **Feed de amigos** (spec 001): solapa "Amigos" en Avisos con lo que hicieron tus amigos en 2 semanas (armó un partido, se sumó, logro) y reacciones; en Configurar "Mostrar mi actividad" y "Ver el feed". Nueva colección `one_actividad`.
- **Votación de día y hora en grupos** (spec 005): en el grupo, "Nueva" → "Día y hora" con 2 a 4 horarios; cada uno vota el que le queda; quien la armó toca "Armar el partido" y se abre Crear con esa fecha y el grupo. También desde el chat del grupo: botón de calendario al lado de escribir, y la encuesta más nueva queda en una barra fija arriba (no se mezcla con los mensajes); al tocarla se vota. En Chats hay un atajo a "Mis grupos".
- **Más fluido**: cartel "¡Estás adentro!" al sumarte, cargas con filas que laten en vez de ruedita, el mapa dibuja como mucho los 80 partidos más cercanos (Android iba lento) y ordena más rápido; las solapas cambian con animación, los botones grandes se achican al apretar, y en Android la tarjeta de Logros ya no traba el scroll del perfil.

## Versión 41

- **Compartir resultado**: en el partido, el resultado sale como imagen ("RESULTADO", marcador, quién ganó y goleadores) para mandar al grupo o a historias. iPhone y Android.
- **Carta dorada**: invitá 3 amigos con tu link (logro Embajador) y tu carta de jugador pasa a dorada. En el perfil se ve el avance (0 de 3) y el botón "Mandar mi link".
- **¿Jugás esta semana?**: el jueves a las 12, si no tenés partido esa semana y hay partidos cerca, te avisa cuántos hay (si estás en racha, sigue el aviso de la racha).
- **Buscar jugadores** (spec 002): quien organiza un partido abierto ve los jugadores cerca de la cancha que juegan de lo que falta (nombre, foto, puesto, "a N km", nunca la ubicación) y los invita con un toque; al invitado le llega un aviso y en Avisos "te invita a jugar" para sumarse. En Configurar, "Aparecer en Buscar jugadores" (arranca igual que "Disponible para reemplazos"). Máximo 3 invitaciones por día por jugador, controlado por las reglas. Nuevas colecciones `one_disponibles` y `one_limite_invitaciones`; evento `invitacionCerca` en el servidor de avisos.
- **Canchas favoritas**: ⭐ en el partido guarda la cancha; al buscar, sus partidos salen primero y con estrella.

## Versión 40

- **Toda la Argentina**: al elegir zona, primero la provincia (24), después partido o departamento y localidad. 3930 localidades de Georef (datos.gob.ar). Buscar por nombre encuentra en todo el país.
- Búsqueda de localidades más rápida (nombres sin acentos calculados una sola vez).
- Android más fluido en chats largos: la lista de mensajes se dibuja a medida que se ve.
- **Chat: reacciones y copiar** (mantener apretado un mensaje): 👍❤️😂⚽🔥👏, cada uno pone o saca la suya. Los links siguen sin abrirse desde el chat (evita estafas), pero se pueden copiar.
- Perfil más fluido en Android: los resultados se cargan todos juntos (antes redibujaba una vez por partido) y el historial muestra de a 20.

## Versión 38 (26/12/2026, en revisión en Play)

- **Administrar → Cuentas y bots**: lista de cuentas con señales de bot (sin zona, sin puestos, sin @usuario, nombre al azar o con números, sin ubicación) y botón para marcarlas (`one_sospechas`). Solo para `one_admins`.
- **Foto de perfil**: en iPhone ya no se pierde al redibujarse la pantalla (se guarda en memoria y reintenta); la versión de mi foto queda guardada entre aperturas.

## Versión 37 (26/12/2026, en revisión en Play)

- **Ranking de grupos** (ELO, arranca en 1000): el Worker suma solo cuando los dos organizadores de un vs entre grupos cargan el mismo resultado (`one_ranking`, `one_ranking_partidos` para no contar dos veces). La app no puede escribirlo.
- **Racha** de semanas jugando, logro "En racha" (4 semanas) y aviso el jueves a las 18 si está por perderse.
- **Revancha**: "Repetir" ahora anda en los vs y deja el aviso en el chat.

## Versión 36 (26/12/2026, en revisión en Play)

- **Disponible para reemplazos por puesto**: elegís tus puestos y solo te avisan si falta uno de esos (temas `cerca_F_C_puesto`; el Worker manda también a esos).
- **Llegadas**: recordatorio 10 minutos antes (check-in para jugadores, "¿Llegaron todos?" para quien organiza) y panel con quién falta.
- **Tu mes en One**: resumen de 30 días (partidos, goles, canchas, organizados, dupla) para compartir como imagen.
- **Encuestas en los grupos** (`one_grupos/{id}/encuestas`, cada uno vota solo lo suyo).
- **Deudores**: quien organiza ve quién no pagó y lo recuerda por el chat con el alias. **Lluvia**: con 60% o más, botón para preguntar en el chat si se juega.
- Reglas nuevas (encuestas) y Worker nuevo (avisos por puesto): publicados.

## Versión 35 (26/12/2026, en revisión en Play)
**Para quien juega**
- **Check-in en la cancha**: desde 45 min antes hasta 1 h después, con la ubicación (a menos de 500 m). En la lista se ve quién llegó.
- **Torneos femeninos y mixtos**.
- **Resultado de torneo por los capitanes**: cada uno carga su partido; si coinciden, el organizador lo pasa solo a la tabla. Si no, decide él.
- **Logros Puntual y Embajador** (amigos nuevos que entran con tu link).
- **Carta con las notas** de los compañeros (nota general y las 2 etiquetas más puestas), también en la imagen de Android.
- **Grupos: goleadores y últimos resultados.**
- **Compartir el campeón** como imagen para historias (iPhone y Android).
- Crear partido: mensajes claros si la hora ya pasó, más de un año, sin puestos o más de 22 amigos.

**Interno**
- Reglas: `llegaron` en partidos (ventana de tiempo), `tipo` en torneos, `resultados/` de capitanes, `one_referidos`. 335/335. Publicadas.
- Reel de torneos con app real + `armar-reel.mjs` (voz de ElevenLabs sincronizada por pausas).

## Versión 34 (26/12/2026, en revisión en Play)
**Para quien juega**
- **Torneos con semis, final y campeón**: cuando termina la liga, el organizador arma la fase final (1° vs 4° y 2° vs 3°; con 3 equipos, final directa). La final se arma sola con los ganadores de las semis. En fase final no hay empate: se suman los penales. La llave muestra goles reales y arriba aparece el campeón.

**Interno**
- App Check en Android con Play Integrity (todavía no exigido).
- Reglas: hasta 31 partidos por torneo (28 de liga + 2 semis + final). Publicadas.
- Claves de Firebase limitadas a la app y a 5 APIs.

## Versión 33 (26/12/2026, aprobada en Play)
**Para quien juega**
- **Partido fijo con repetición a medida**: cada 3 días, todas las semanas, cada 2 semanas o una vez por mes,
  y cuántos partidos en total (o sin fin). Se elige al crear y al editar; el detalle muestra "Se repite: …".
- **Torneos**: franja con mi equipo (puesto, puntos, próximo partido), mi fila marcada en la tabla, "Cómo se juega"
  según cuántos equipos (fechas, partidos, fecha estimada por semana, zona), fechas con día estimado y
  "Fase final" (semis 1°-4° y 2°-3°, final) armada con la tabla de hoy.
- **@usuario único**: el apodo se puede repetir, el usuario no. Se propone solo (apodo + 4 números) y se cambia en Perfil.
- **Amistad con aceptación**: "Te quieren agregar" con Aceptar / No. Antes quedaba de amigo solo.
- **Grupos por invitación**: el que arma el grupo invita; cada uno entra si acepta (con su nombre) o dice que no.

**Interno**
- Servidor de avisos: arma el siguiente según `cadaDias` (mensual en hora argentina) y descuenta `vecesFijo`.
- Reglas: `cadaDias` ∈ {3, 7, 14, 30} y `vecesFijo` de 1 a 52. Pruebas: reglas 271/271, servidor 67/67, app 65.
- Reglas y servidor del partido fijo: publicados.
- Seguridad (revisión completa 26/12): reglas de grupos por invitación, chat de amigos solo con amistad de los dos lados,
  nombre de autor igual al del perfil en todos los chats, `one_usuarios/{usuario}` para el usuario único.
  Servidor: avisos de partido nuevo solo a amigos de los dos lados; el pago del aviso "urgente" sale solo del partido.
- Seguridad, segunda tanda:
  - Partidos privados y de grupo: campo `visibles` (amigos de quien organiza o los del grupo, más reservados e invitados);
    las reglas solo dejan leerlos a quien organiza, a los que juegan y a los de `visibles`. La app pide los abiertos
    y "los que me dejan ver" por separado, y completa sola `visibles` en los partidos de antes (sin mandar avisos).
  - Torneos: a un equipo se entra con invitación del capitán (ya no hay "Sumarme a este equipo").
  - Nombres de organizador, de quien pide lugar, de inscriptos y de solicitudes de amistad: iguales al del perfil.
  - Mensajes: fecha no futura ni de hace más de 2 días. `goles`, `pagaron` y `equipos` con tipos fijos.
  - Código de amigo fuera del perfil público: va en lo privado y en `one_codigos/{código}` (se lee de a uno, no se lista).
  - Ubicación del perfil: la regla exige 2 decimales (unos 1 km).
  - Servidor: cabeceras de seguridad en todas las páginas, límites de avisos por cuenta y por destinatario,
    caché de /p/ sin el ?, chequeo de origen en "anotarme", límite de fotos por conexión, "Sin foto" se guarda
    2 minutos (antes 1 hora), recarga de llaves de Google, registros más cortos.
  - `publicar.sh` solo desde la rama portada; dependencias de las pruebas de reglas al día (0 vulnerabilidades).
  - `firestore.indexes.json` con los índices de producción más los nuevos.
  Pruebas: reglas 313/313, servidor 68/68, app 67. **Reglas: publicar recién cuando la mayoría tenga la 33**
  (las versiones viejas piden todos los partidos de la zona juntos y arman grupos con todos adentro).

## Versión 32 (26/12/2026, en revisión en Play)
**Para quien juega**
- "Alquilar jugador" pasa a llamarse **Refuerzo**: etiqueta "Refuerzo $X", botón "Refuerzo", "Pedir refuerzo",
  "Viene como refuerzo", filtro "Buscan refuerzo", Ajustes → "Cobrar refuerzos".
- Aviso del servidor: "Buscan refuerzo cerca: pagan $X" (falta publicar el servidor).
- **Equipos parejos** ahora usan las notas de calificación (si el jugador tiene 3 o más) para separar a los mejores;
  los votos de figura quedan como desempate.
- **Android: barra de abajo** cambia de pestaña directo con un fundido corto (antes pasaba deslizando por todas
  las páginas del medio, mapa incluido, y se veía trabado). Cada pestaña queda armada al volver.

**Interno**
- Modo demo (`-demo`, solo Debug en iPhone) con datos inventados y recorrido automático (`-demoGuion`)
  para grabar publicidades: `marketing/grabar-app.sh`.
- Marketing: publicar en Instagram por Make (`marketing/publicar.sh`), reels con Remotion (`marketing/video`),
  voz con ElevenLabs, música propia.
- `docs/ESTADO.md`: qué tiene la app, qué falta y qué sigue.

## Versión 31 (26/12/2026)
- Alias para cobrar en el pedido de alquiler, "Disponible para reemplazos" y filtro "Pagan por jugar".
- Subida a Play con la API (`publicar-play.mjs`).

## Versión 30
- Los links de partido e invitación llevan a la prueba de Play; la beta APK avisa que hay que pasarse a Play.

## Versión 29
- Alquilar jugador, calificar compañeros, chats con buscador y secciones plegables.

## Antes
- Ver `app-project/Sources/LoginSwift/Modelo/Novedades.swift` (versiones 14 a 28).
