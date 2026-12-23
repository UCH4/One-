# Servidor de avisos

Manda las notificaciones push de One. Corre en [Cloudflare Workers](https://developers.cloudflare.com/workers/), en el plan gratis (100 mil pedidos por día), sin tarjeta.

## Cómo funciona

1. La app hace algo, como aceptar un pedido o escribir en el chat, y lo guarda en Firestore.
2. Después le avisa al servidor: `POST /avisar` con el tipo de evento y su id, y el token de Firebase Auth de la persona.
3. El servidor comprueba el token, lee en Firestore que el evento existe y que lo hizo esa persona, y arma el texto.
4. Manda la notificación por Firebase Cloud Messaging a los teléfonos de quienes corresponde (`one_tokens/{uid}`).

Nadie puede mandar avisos inventados: el texto sale de lo que hay en Firestore, y los mensajes de chat solo avisan si tienen menos de 2 minutos.

| Evento | Avisa a |
|---|---|
| `pedido` | quien organiza: "Beto quiere sumarse" |
| `respuesta` | quien pidió: "¡Te aceptaron!" o "No te aceptaron" |
| `sacar` | quien fue sacado |
| `mensaje` | todos los del partido menos quien escribió |
| `edicion` / `cancelacion` | los que juegan |
| `invitacion` | el invitado al equipo |
| `mensajeTorneo` | organizador y anotados del torneo |

Hoy llega solo a Android. Para iPhone hace falta la cuenta paga de Apple: con ella se sube una clave APNs a Firebase y este mismo servidor empieza a llegarle también al iPhone.

## Archivos

- `src/index.js`: recibe el pedido, verifica el token, habla con Firestore y con FCM.
- `src/avisos.js`: qué se avisa y a quién en cada caso.
- `prueba.mjs`: pruebas de `avisos.js` sin internet. Se corren con `npm test`.

## Publicarlo

```bash
wrangler login                                            # una vez
wrangler secret put CUENTA_SERVICIO < ~/Downloads/clave.json   # la clave de la cuenta de servicio de Firebase
wrangler deploy
```

La clave se genera en la consola de Firebase → Configuración del proyecto → Cuentas de servicio. **Nunca** va al repositorio. Después de publicarlo, la dirección que da `wrangler deploy` va en `Nube.servidorAvisos`.
