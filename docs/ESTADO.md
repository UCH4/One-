# Estado de One: qué hay, qué falta, qué sigue

> Fuente de verdad para no proponer cosas que ya existen. **Leer antes de sugerir features** y
> actualizar cada vez que algo se termina, se descarta o aparece una idea nueva.
> Última actualización: 2026-12-31 (versión 48 en revisión en Play: widget con racha y a elección, spec 019).

## Ya está en la app (no proponer de nuevo)

**Partidos**
- Crear partido (formato 5/7/11, lugar, fecha, puestos, nivel, precio o gratis, alias para pagar). Repetir un partido, partido fijo (cada 3 días / semana / 2 semanas / mes, N veces o sin fin; en la 33).
- Buscar en mapa y lista, mapa por horario, filtros (puesto, formato, localidad, "Buscan refuerzo"), canchas de la zona.
- Pedir lugar por puesto; el organizador acepta. Suplentes. **Lista de espera automática** (entra el primero si alguien se baja).
- **¿Venís? / Voy – No voy** el día del partido.
- **Equipos parejos automáticos** (hoy usan votos de figura; ver "Mejoras").
- Figura del partido (votación 7 días). Resultado del partido cargado y validado.
- "Falta uno cerca" (aviso urgente a la zona). **Refuerzo pago** (v29 como "Alquilar"; renombrado a Refuerzo en la 32): en las últimas 24 h el organizador ofrece $X, el jugador va "como refuerzo", alias para cobrar, "Disponible para reemplazos".
- Compartir por WhatsApp, anotarse sin la app (página web), agregar al calendario, los avisos abren el partido.
- Faltas y reputación ("Siempre cumple"), reportar un problema, moderación, bloquear.

- (v35–41) Check-in y "llegaron", deudores y recordar pago, lluvia, encuestas de grupo, revancha, racha semanal, ranking de grupos (ELO), compartir resultado como imagen, canchas favoritas (⭐), aviso "¿Jugás esta semana?".
- (v42–44) Feed de amigos, jugadores cerca para completar, votación de día y hora en el grupo (vence y se cierra), fotos del partido, imagen del link según lugares libres, carteles 9:16, widget de Android, avisos de votación cerrada y fotos, **invitar al grupo por link** (44; "Cambiar el link" para la 45).
- (v39–40) Toda la Argentina: provincia → partido → localidad (3930). Reacciones y copiar en el chat.

**Gente**
- Perfil con foto, puestos por formato, zona y radio. Carta / tarjeta de jugador compartible. Logros.
- **Calificar compañeros** (5 aspectos del 1 al 10, etiquetas, anónimo; nota visible con 3 o más).
- Amigos con aceptación (33), @usuario único (33), partidos de amigos, grupos fijos por invitación con chat (33).
- Chats de partido, grupo y amigos, con buscador y secciones plegables.

- (v35–41) Carta con notas, "Tu mes en One", avisos por puesto ("Disponible para reemplazos"), carta dorada por invitar 3 amigos (Embajador).

**Competir**
- Torneos con equipos e inscriptos (mi puesto resaltado, próximo partido, cómo se juega, fechas estimadas, fase final), ranking, equipo de la semana, desafío entre organizadores.

**App**
- Entrar con Google o mail, modo visitante (solo mapa), borrar cuenta.
- Alertas de partidos nuevos, notificaciones (servidor de avisos en Cloudflare).
- Guía, botón ?, novedades al actualizar, buscar actualización.
- Android (Play, prueba cerrada) e iPhone (instalación directa, sin App Store todavía).

## Herramientas internas
- Administrar → Cuentas y bots (en Configurar), solo para quien tiene su documento en `one_admins/{uid}` (se crea a mano en la consola de Firebase). Marca cuentas en `one_sospechas`.
- Modo demo con datos inventados para grabar publicidades: `marketing/grabar-app.sh` (solo Debug).
- Publicar en Instagram por Make: `marketing/publicar.sh`. Reels con Remotion: `marketing/video`.
- Subir a Play: `app-project/publicar-play.mjs`.

## En curso / pendiente
- [x] Versión 32 subida a Play (Refuerzo, equipos con notas, barra de Android). Servidor publicado.
- [x] Versión 33 aprobada en Play (26/12).
- [x] Versión 34: fase final de torneos y App Check.
- [x] Versión 38 subida a Play (26/12, en revisión): marcador de bots (Administrar) y arreglo de la foto de perfil. Reglas publicadas.
- [x] Versión 37 subida a Play (26/12): ranking de grupos (Worker), racha, revancha. Reglas y Worker publicados.
- [x] Versión 36 subida a Play (26/12): avisos por puesto, llegadas, Tu mes en One, encuestas de grupo, deudores y lluvia. Reglas y Worker publicados.
- [x] Versión 35 subida a Play (26/12): check-in, torneos femeninos/mixtos, resultados de capitanes, goleadores de grupo, carta con notas, compartir campeón, logros Puntual y Embajador. Reglas publicadas. Servidor e índices publicados.
- [x] Seguridad: reglas nuevas publicadas (26/12) y claves de Firebase limitadas a la app y a 5 APIs.
- [ ] App Check (antibots): código en Android listo (v34, Play Integrity). Falta registrar la app en Firebase → App Check y, cuando la mayoría tenga la 34, exigirlo. iOS cuando haya cuenta de Apple.
- [ ] Clave del webhook de Make: MAKE_SECRETO en marketing/.env + filtro en Make.
- [ ] Probar en Android que se inicie sesión con la clave limitada.
- [x] Torneos: semis, final y campeón con resultados reales (v34).
- [x] Foto de perfil que desaparecía al redibujarse la pantalla en iPhone: ahora se guarda en memoria y se reintenta (v38).
- [ ] Recortar permisos de la cuenta de servicio de Play a 2.
- [ ] Cuenta de revisión en "Acceso a la app" de Play.
- [ ] 12 testers × 14 días → pedir producción en Play.
- [ ] Apple: cuenta de desarrollador y dominio (falta permiso de la tarjeta).

## Mejoras detectadas (no son features nuevas)
- Probar con dos cuentas: link de grupo, borrado de fotos con la cuenta, avisos nuevos (specs 006, 011, 012).
- Widget de Android sin confirmar en un celular real (spec 003). Widget de iPhone: necesita cuenta paga de Apple.
- Aviso cuando una votación se cierra sola por tiempo (necesita tarea programada en el servidor).
- Verificación por teléfono (spec 004): especificada, sin empezar.

## Ideas sin hacer (para charlar)
- Cancha patrocinada → poner Anuncios en "Sí" en Play cuando exista.
- Pago dentro de la app: descartado por ahora (One no maneja plata).

## Ideas pendientes
- Canchas con teléfono y precio (necesita datos reales).

## Ideas anotadas para cuando se hable de ingresos (27/12)
- Sin planes pagos para jugadores (a Ucha no le gusta): preferir **publicidad** (ver un anuncio en vez de pagar).
- Perfil de complejos/canchas con horario, precio y reservar (publicidad paga para el complejo).
- "One Pro" para organizadores: descartado como pago; si vuelve, que sea a cambio de ver anuncios.
- Cobro con link de Mercado Pago: necesita la API de Mercado Pago (cada organizador conecta su cuenta + servidor). Por ahora alcanza con alias + deudores.
- Nivel por resultados (1 a 7, estilo Playtomic): hoy existe nivel de carta (Debut/Titular/Crack) y ranking; ampliar más adelante.

## Para especificar con Spec Kit (27/12)
Especificadas en `specs/001`–`006`. **002 Jugadores cerca: publicada en v41.** **005 Votación de horario: hecha** (v42, reglas publicadas). **001 Feed de amigos: hecho** (v42, reglas publicadas). **006 Fotos del partido: hecha** (v42, publicada). **007 Encuestas vencen: hecha** (v42, publicada). Ver docs/INVESTIGACION-2026-12-28.md. **003 Widget: Android hecho (falta probar en teléfono), iPhone bloqueado por cuenta gratis de Apple**. **008 imagen del link, 009 carteles 9:16, 010 demo novedades: hechas** (falta publicar el servidor para la 008). Las demás: falta plan, tareas e implementación.
1. Feed de amigos (con opción para apagarlo). 2. Jugadores cerca para invitar (con opción para no aparecer). 3. Widget del próximo partido. 4. Perfil verificado por teléfono. 6. Votación de día y hora en grupos. 8. Fotos del partido.
