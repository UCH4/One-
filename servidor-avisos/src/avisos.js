// Qué avisar y a quién, según lo que pasó. Cada caso comprueba en Firestore que pasó de verdad
// y que lo hizo quien llama (uid). Devuelve { para: [uids], titulo, texto } o null.
// Está aparte para poder probarlo sin internet (prueba.mjs).

export const POSICIONES = {
  arquero: 'arquero', cierre: 'cierre', defensor: 'defensor', central: 'defensor central', lateral: 'lateral',
  lateralDerecho: 'lateral derecho', lateralIzquierdo: 'lateral izquierdo', ala: 'ala', mediocampista: 'mediocampista',
  volante: 'volante por afuera', volanteCentral: 'volante central', volanteDerecho: 'volante derecho',
  volanteIzquierdo: 'volante izquierdo', enganche: 'enganche', pivot: 'pivot', delantero: 'delantero',
  extremoDerecho: 'extremo derecho', extremoIzquierdo: 'extremo izquierdo',
};

// Los ids que vienen de la app solo pueden tener letras, números, guiones y guiones bajos.
const idValido = (id) => typeof id === 'string' && /^[A-Za-z0-9_-]{1,160}$/.test(id);

// "vie 25/12 21:00", en hora de Buenos Aires.
export function cuando(segundos) {
  const partes = Object.fromEntries(new Intl.DateTimeFormat('es-AR', {
    timeZone: 'America/Argentina/Buenos_Aires', weekday: 'short', day: 'numeric', month: 'numeric',
    hour: '2-digit', minute: '2-digit', hour12: false,
  }).formatToParts(new Date(segundos * 1000)).map((p) => [p.type, p.value]));
  return `${partes.weekday.replace('.', '')} ${partes.day}/${partes.month} ${partes.hour}:${partes.minute}`;
}

const corto = (texto, largo) => (texto.length > largo ? texto.slice(0, largo - 1) + '…' : texto);

/// Puestos que todavía faltan: los pedidos menos los ocupados y los guardados para amigos.
/// clave es el nombre interno del puesto ("arquero") y puesto, el que se lee ("arquero", "volante central").
export function faltantes(p) {
  const lista = [];
  const ocupados = {};
  for (const puesto of Object.values(p.aceptados ?? {})) ocupados[puesto] = (ocupados[puesto] ?? 0) + 1;
  for (const [id, puesto] of Object.entries(p.reservados ?? {})) {
    if (!(p.aceptados ?? {})[id]) ocupados[puesto] = (ocupados[puesto] ?? 0) + 1;
  }
  for (const [puesto, cantidad] of Object.entries(p.cupos ?? {})) {
    const libres = Number(cantidad) - (ocupados[puesto] ?? 0);
    if (libres > 0) lista.push({ clave: puesto, puesto: POSICIONES[puesto] ?? puesto, libres });
  }
  return lista;
}

// "Falta uno cerca": el mapa se divide en casillas de unos 5 km y cada teléfono que lo activa se anota en la suya
// y en las 8 de alrededor. Tiene que dar lo mismo que Cerca.swift en la app.
export const PASO_CERCA = 0.05;
export const temaCerca = (latitud, longitud) => `cerca_${Math.floor((latitud + 90) / PASO_CERCA)}_${Math.floor((longitud + 180) / PASO_CERCA)}`;
// Alertas guardadas ("avisame cuando haya F5 los martes de noche que busque arquero"). Cada teléfono se anota
// en temas con su casilla (y las 8 de alrededor), formato, día, franja y puesto; "x" es "cualquiera".
// El servidor no guarda ni busca alertas: arma los temas que le corresponden al partido y manda a esos.
// Tiene que dar lo mismo que Alertas.swift en la app.
export function temasAlerta(p) {
  const fila = Math.floor((p.latitud + 90) / PASO_CERCA);
  const columna = Math.floor((p.longitud + 180) / PASO_CERCA);
  // Día y hora en Buenos Aires (UTC−3, sin horario de verano). Día: 0 domingo … 6 sábado.
  const local = new Date((p.fecha - 3 * 3600) * 1000);
  const hora = local.getUTCHours();
  const franja = hora < 13 ? 'm' : (hora < 19 ? 't' : 'n');
  const puestos = [...new Set(faltantes(p).map((f) => f.clave)), 'x'];
  const temas = [];
  for (const formato of [String(p.formato), 'x']) {
    for (const dia of [String(local.getUTCDay()), 'x']) {
      for (const f of [franja, 'x']) {
        for (const puesto of puestos) temas.push(`al_${fila}_${columna}_${formato}_${dia}_${f}_${puesto}`);
      }
    }
  }
  return temas;
}

// FCM acepta hasta 5 temas por condición: "'a' in topics || 'b' in topics".
export function condiciones(temas) {
  const lista = [];
  for (let i = 0; i < temas.length; i += 5) lista.push(temas.slice(i, i + 5).map((t) => `'${t}' in topics`).join(' || '));
  return lista;
}

// Lista de amigos de un documento privado (mapa o, en los viejos, lista).
const listaAmigos = (privado) => {
  const a = privado?.amigos ?? {};
  return Array.isArray(a) ? a : Object.keys(a);
};

// De estos ids, los que son amigos de los dos lados con uid y no lo bloquearon.
// Así nadie recibe avisos de alguien que no aceptó como amigo.
async function mutuos(uid, ids, leer) {
  const mios = new Set(listaAmigos(await leer(`one_privados/${uid}`)));
  const candidatos = [...new Set(ids)].filter((id) => id !== uid && mios.has(id) && idValido(id)).slice(0, 25);
  const ok = await Promise.all(candidatos.map(async (id) => {
    const suyo = await leer(`one_privados/${id}`);
    return listaAmigos(suyo).includes(uid) && !((suyo?.bloqueados ?? {})[uid]);
  }));
  return candidatos.filter((_, i) => ok[i]);
}

// Todos los del partido menos quien hizo el cambio.
const delPartido = (partido, menos) => [partido.organizadorId, ...Object.keys(partido.aceptados ?? {})].filter((id) => id && id !== menos);

/// La opción más votada; si empatan, la de horario más temprano (o la primera). null si nadie votó.
export function ganadoraEncuesta(e) {
  const cuenta = (e.opciones ?? []).map((_, i) => Object.values(e.votos ?? {}).filter((v) => v === i).length);
  let mejor = null;
  cuenta.forEach((n, i) => {
    if (n === 0) return;
    if (mejor === null || n > cuenta[mejor] || (n === cuenta[mejor] && (e.horarios?.[i] ?? 0) < (e.horarios?.[mejor] ?? 0))) mejor = i;
  });
  return mejor;
}

export async function armarAviso(evento, uid, leer, listar, ahora) {
  switch (evento?.tipo) {
    case 'pedido': {
      if (!idValido(evento.solicitudId)) return null;
      const s = await leer(`one_solicitudes/${evento.solicitudId}`);
      if (!s || s.jugadorId !== uid || s.estado !== 'pendiente') return null;
      const p = await leer(`one_partidos/${s.partidoId}`);
      return { para: [s.organizadorId], titulo: `${s.jugadorNombre} quiere sumarse`, texto: `De ${POSICIONES[s.posicion] ?? s.posicion} en ${p?.direccion ?? 'tu partido'}. Entrá para responder.`, partidoId: s.partidoId };
    }
    case 'respuesta': {
      if (!idValido(evento.solicitudId)) return null;
      const s = await leer(`one_solicitudes/${evento.solicitudId}`);
      if (!s || s.organizadorId !== uid || !['aceptada', 'rechazada'].includes(s.estado)) return null;
      const p = await leer(`one_partidos/${s.partidoId}`);
      if (!p) return null;
      return s.estado === 'aceptada'
        ? { para: [s.jugadorId], titulo: '¡Te aceptaron!', texto: `${p.direccion}, ${cuando(p.fecha)}. Ya podés escribir en el chat.`, partidoId: s.partidoId }
        : { para: [s.jugadorId], titulo: 'No te aceptaron', texto: `${p.direccion}. Buscá otro partido en el mapa.` };
    }
    case 'sacar': {
      if (!idValido(evento.solicitudId)) return null;
      const s = await leer(`one_solicitudes/${evento.solicitudId}`);
      if (!s || s.organizadorId !== uid || s.estado !== 'rechazada') return null;
      const p = await leer(`one_partidos/${s.partidoId}`);
      if (!p || s.jugadorId in (p.aceptados ?? {})) return null;
      return { para: [s.jugadorId], titulo: 'Te sacaron de un partido', texto: `${p.direccion}, ${cuando(p.fecha)}.` };
    }
    case 'mensaje': {
      if (!idValido(evento.partidoId) || !idValido(evento.mensajeId)) return null;
      const m = await leer(`one_partidos/${evento.partidoId}/mensajes/${evento.mensajeId}`);
      // Solo mensajes propios y recién escritos: no se puede repetir el aviso de uno viejo.
      if (!m || m.autorId !== uid || Math.abs(ahora - m.fecha) > 120) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.cancelado) return null;
      return { para: delPartido(p, uid), titulo: p.direccion, texto: corto(`${m.autorNombre}: ${m.texto}`, 180), partidoId: evento.partidoId };
    }
    case 'edicion': {
      if (!idValido(evento.partidoId)) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.organizadorId !== uid || p.cancelado) return null;
      return { para: delPartido(p, uid), titulo: `Cambió ${p.direccion}`, texto: `Ahora es ${cuando(p.fecha)}. Entrá para ver el detalle.`, partidoId: evento.partidoId };
    }
    case 'cancelacion': {
      if (!idValido(evento.partidoId)) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.organizadorId !== uid || !p.cancelado) return null;
      return { para: delPartido(p, uid), titulo: 'Se canceló un partido', texto: `${p.direccion}, ${cuando(p.fecha)}.`, partidoId: evento.partidoId };
    }
    case 'invitacion': {
      if (!idValido(evento.torneoId) || !idValido(evento.invitacionId)) return null;
      const i = await leer(`one_torneos/${evento.torneoId}/invitaciones/${evento.invitacionId}`);
      if (!i || i.equipo !== uid) return null;
      const t = await leer(`one_torneos/${evento.torneoId}`);
      return { para: [i.jugador], titulo: `Te invitaron a ${i.nombreEquipo}`, texto: `Para el torneo ${t?.nombre ?? ''}. Entrá para sumarte.` };
    }
    case 'mensajeTorneo': {
      if (!idValido(evento.torneoId) || !idValido(evento.mensajeId)) return null;
      const m = await leer(`one_torneos/${evento.torneoId}/mensajes/${evento.mensajeId}`);
      if (!m || m.autorId !== uid || Math.abs(ahora - m.fecha) > 120) return null;
      const t = await leer(`one_torneos/${evento.torneoId}`);
      if (!t) return null;
      const anotados = await listar(`one_torneos/${evento.torneoId}/inscriptos`);
      const para = [...new Set([t.organizadorId, ...anotados])].filter((id) => id !== uid);
      return { para, titulo: t.nombre, texto: corto(`${m.autorNombre}: ${m.texto}`, 180) };
    }
    case 'mensajeAmigo': {
      if (!idValido(evento.charlaId) || !idValido(evento.mensajeId)) return null;
      const miembros = evento.charlaId.split('_');
      if (miembros.length !== 2 || !miembros.includes(uid)) return null;
      const m = await leer(`one_charlas/${evento.charlaId}/mensajes/${evento.mensajeId}`);
      if (!m || m.autorId !== uid || Math.abs(ahora - m.fecha) > 120) return null;
      const otro = miembros[0] === uid ? miembros[1] : miembros[0];
      return { para: [otro], titulo: m.autorNombre, texto: corto(m.texto, 180) };
    }
    // Invitación de "Buscar jugadores": solo a quien eligió aparecer, y si sigue invitado en un partido mío.
    case 'invitacionCerca': {
      if (!idValido(evento.partidoId) || !idValido(evento.jugadorId) || evento.jugadorId === uid) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.organizadorId !== uid || p.cancelado || p.fecha < ahora) return null;
      const puesto = (p.invitados ?? {})[evento.jugadorId];
      if (!puesto || !(await leer(`one_disponibles/${evento.jugadorId}`))) return null;
      const privado = await leer(`one_privados/${evento.jugadorId}`);
      if (Object.keys(privado?.bloqueados ?? {}).includes(uid)) return null;
      return { para: [evento.jugadorId], titulo: `${p.organizadorNombre} te invita a jugar de ${POSICIONES[puesto] ?? puesto}`, texto: `${p.direccion}, ${cuando(p.fecha)}. Tocá para ver el partido y sumarte.`, unaVez: `cerca-${evento.partidoId}-${evento.jugadorId}`, partidoId: evento.partidoId };
    }
    case 'partidoNuevo': {
      if (!idValido(evento.partidoId)) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.organizadorId !== uid || p.cancelado || p.fecha < ahora) return null;
      const avisos = [];
      // Alertas guardadas de la zona: solo partidos abiertos a los que les falta alguien.
      const faltan = faltantes(p);
      if (!p.privado && !p.grupoId && faltan.length && typeof p.latitud === 'number' && typeof p.longitud === 'number') {
        const total = faltan.reduce((n, f) => n + f.libres, 0);
        avisos.push({
          temas: temasAlerta(p),
          titulo: 'Hay un partido para tu alerta',
          texto: `Fútbol ${p.formato} en ${p.direccion}, ${cuando(p.fecha)}. ${total === 1 ? `Falta 1 ${faltan[0].puesto}` : `Faltan ${total} jugadores`}.`,
          unaVez: `alerta-${evento.partidoId}`,
          partidoId: evento.partidoId,
        });
      }
      // Amigos que ya juegan (lugar guardado) e invitados con prioridad: un aviso para cada uno.
      // Los que no tienen la app ("ext:Nombre") no reciben nada.
      // Solo amigos de los dos lados: no se puede "invitar" a cualquiera para mandarle avisos.
      const reservadosTodos = Object.entries(p.reservados ?? {}).filter(([id]) => !id.startsWith('ext:'));
      const invitadosTodos = Object.entries(p.invitados ?? {});
      const validos = new Set(await mutuos(uid, [...reservadosTodos, ...invitadosTodos].map(([id]) => id), leer));
      const reservados = reservadosTodos.filter(([id]) => validos.has(id));
      const invitados = invitadosTodos.filter(([id]) => validos.has(id));
      for (const [id, puesto] of reservados.slice(0, 10)) {
        avisos.push({ para: [id], titulo: `${p.organizadorNombre} te sumó a su partido`, texto: `De ${POSICIONES[puesto] ?? puesto} en ${p.direccion}, ${cuando(p.fecha)}. Tocá para confirmar tu lugar.`, partidoId: evento.partidoId });
      }
      for (const [id, puesto] of invitados.slice(0, 10)) {
        avisos.push({ para: [id], titulo: `${p.organizadorNombre} te quiere de ${POSICIONES[puesto] ?? puesto}`, texto: `${p.direccion}, ${cuando(p.fecha)}. El lugar está abierto: sumate antes que otro.`, partidoId: evento.partidoId });
      }
      const yaAvisados = new Set([...reservados, ...invitados].map(([id]) => id));
      // Partido de un grupo fijo: les avisa a los del grupo, no a todos los amigos.
      if (p.grupoId) {
        const g = idValido(p.grupoId) ? await leer(`one_grupos/${p.grupoId}`) : null;
        if (g && (g.ids ?? []).includes(uid)) {
          const para = (g.ids ?? []).filter((id) => id !== uid && !yaAvisados.has(id));
          if (para.length) avisos.push({ para: para.slice(0, 15), titulo: `${g.nombre}: nuevo partido`, texto: `${p.direccion}, ${cuando(p.fecha)}. ¿Te sumás?`, unaVez: `grupo-${p.grupoId}`, partidoId: evento.partidoId });
        }
        return avisos.length ? avisos : null;
      }
      // Mis amigos de los dos lados (los que me aceptaron y no me bloquearon).
      const ids = (await mutuos(uid, listaAmigos(await leer(`one_privados/${uid}`)), leer)).filter((id) => !yaAvisados.has(id));
      if (ids.length === 0) return avisos.length ? avisos : null;
      // Un aviso por organizador cada 30 minutos: los partidos que se repiten cada semana no mandan cuatro.
      avisos.push({
        para: ids.slice(0, 15),
        titulo: `${p.organizadorNombre} armó un partido`,
        texto: `${p.direccion}, ${cuando(p.fecha)}. ¿Te sumás?`,
        unaVez: `partido-${uid}`,
        partidoId: evento.partidoId,
      });
      return avisos;
    }
    case 'mensajeGrupo': {
      if (!idValido(evento.grupoId) || !idValido(evento.mensajeId)) return null;
      const g = await leer(`one_grupos/${evento.grupoId}`);
      if (!g || !(g.ids ?? []).includes(uid)) return null;
      const m = await leer(`one_grupos/${evento.grupoId}/mensajes/${evento.mensajeId}`);
      if (!m || m.autorId !== uid || Math.abs(ahora - m.fecha) > 120) return null;
      return { para: (g.ids ?? []).filter((id) => id !== uid), titulo: g.nombre, texto: corto(`${m.autorNombre}: ${m.texto}`, 180) };
    }
    // Quien creó la votación la cerró: el grupo se entera de qué ganó.
    case 'encuestaCerrada': {
      if (!idValido(evento.grupoId) || !idValido(evento.encuestaId)) return null;
      const g = await leer(`one_grupos/${evento.grupoId}`);
      if (!g || !(g.ids ?? []).includes(uid)) return null;
      const e = await leer(`one_grupos/${evento.grupoId}/encuestas/${evento.encuestaId}`);
      if (!e || e.autorId !== uid || e.cerrada !== true) return null;
      const gana = ganadoraEncuesta(e);
      const texto = gana === null ? `Se cerró "${corto(e.pregunta, 80)}" sin votos.`
        : (e.horarios ?? []).length ? `Ganó ${e.opciones[gana]}. ${e.autorNombre} arma el partido.`
        : `Ganó "${e.opciones[gana]}" en "${corto(e.pregunta, 80)}".`;
      return { para: (g.ids ?? []).filter((id) => id !== uid), titulo: `${g.nombre}: votación cerrada`, texto, unaVez: `cerrada-${evento.encuestaId}` };
    }
    // Subieron fotos del partido: a los que jugaron, una vez por día por partido.
    case 'fotosPartido': {
      if (!idValido(evento.partidoId) || !/^[A-Za-z0-9_-]{1,160}$/.test(evento.fotoId ?? '')) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.cancelado) return null;
      const f = await leer(`one_partidos/${evento.partidoId}/fotos/${evento.fotoId}`);
      if (!f || f.autorId !== uid || Math.abs(ahora - f.fecha) > 300) return null;
      const dia = Math.floor(ahora / 86400);
      return { para: delPartido(p, uid), titulo: 'Fotos del partido 📸', texto: `${corto(f.autorNombre, 30)} subió fotos de ${p.direccion}. Tocá para verlas.`, unaVez: `fotos-${evento.partidoId}-${dia}`, partidoId: evento.partidoId };
    }
    case 'desafio': {
      if (!idValido(evento.partidoId) || !idValido(evento.rivalId)) return null;
      const mio = await leer(`one_partidos/${evento.partidoId}`);
      if (!mio || mio.organizadorId !== uid || mio.vsId !== evento.rivalId) return null;
      const rival = await leer(`one_partidos/${evento.rivalId}`);
      if (!rival || rival.cancelado || rival.organizadorId === uid) return null;
      // Si el rival ya apuntaba al mío, es la respuesta: "aceptó el desafío".
      if (rival.vsId === evento.partidoId) {
        return { para: [rival.organizadorId], titulo: `¡${mio.equipo} aceptó el desafío!`, texto: `Ahora juegan vs en ${rival.direccion}, ${cuando(rival.fecha)}.`, partidoId: evento.rivalId };
      }
      return { para: [rival.organizadorId], titulo: `${mio.equipo} desafía a tu partido`, texto: `${rival.direccion}, ${cuando(rival.fecha)}. Entrá para aceptar.`, unaVez: `desafio-${evento.partidoId}`, partidoId: evento.rivalId };
    }
    case 'yaPague': {
      // "Ya le pagué": le avisa a quien organiza para que lo marque. Solo quien juega y todavía no figura como pago.
      if (!idValido(evento.partidoId)) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.cancelado || !(uid in (p.aceptados ?? {})) || !(p.precio > 0) || (p.pagaron ?? {})[uid] === true) return null;
      const s = await leer(`one_solicitudes/${evento.partidoId}_${uid}`);
      return {
        para: [p.organizadorId],
        titulo: `${s?.jugadorNombre ?? 'Alguien'} dice que ya te pagó`,
        texto: `$${p.precio} de ${p.direccion}. Entrá al partido para marcarlo.`,
        unaVez: `pago-${evento.partidoId}-${uid}`,
        partidoId: evento.partidoId,
      };
    }
    case 'urgente': {
      // "Falta gente": quien organiza les avisa a los jugadores de la zona que lo activaron. Una sola vez por partido:
      // el servidor lo anota en el partido (urgente) antes de mandarlo.
      if (!idValido(evento.partidoId)) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.organizadorId !== uid || p.cancelado || p.privado || p.grupoId || p.urgente) return null;
      // Para los que empiezan en menos de 3 días.
      if (!(p.fecha > ahora) || p.fecha > ahora + 72 * 3600) return null;
      if (typeof p.latitud !== 'number' || typeof p.longitud !== 'number') return null;
      const faltan = faltantes(p);
      const total = faltan.reduce((n, f) => n + f.libres, 0);
      if (total === 0) return null;
      // Refuerzo pago: solo el que está guardado en el partido (el que manda la app no se cree).
      const pago = Number.isInteger(p.pagoJugador) ? Math.min(1000000, Math.max(0, p.pagoJugador)) : 0;
      return {
        tema: temaCerca(p.latitud, p.longitud),
        // Los que eligieron puestos se anotan en "cerca_F_C_puesto": les llega solo si falta uno de esos.
        temasExtra: [...new Set(faltan.map((f) => f.clave))].map((clave) => `${temaCerca(p.latitud, p.longitud)}_${clave}`),
        marcarUrgente: evento.partidoId,
        titulo: pago > 0
          ? `Buscan refuerzo cerca: pagan $${pago}`
          : total === 1 ? `Falta 1 ${faltan[0].puesto} cerca` : `Faltan ${total} jugadores cerca`,
        texto: pago > 0
          ? `Fútbol ${p.formato} en ${p.direccion}, ${cuando(p.fecha)}. ${total === 1 ? `Falta 1 ${faltan[0].puesto}` : `Faltan ${total}`}: tocá para pedir tu lugar.`
          : `Fútbol ${p.formato} en ${p.direccion}, ${cuando(p.fecha)}. Tocá para pedir tu lugar.`,
        partidoId: evento.partidoId,
      };
    }
    default:
      return null;
  }
}
