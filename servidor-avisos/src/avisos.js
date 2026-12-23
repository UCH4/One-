// Qué avisar y a quién, según lo que pasó. Cada caso comprueba en Firestore que pasó de verdad
// y que lo hizo quien llama (uid). Devuelve { para: [uids], titulo, texto } o null.
// Está aparte para poder probarlo sin internet (prueba.mjs).

const POSICIONES = {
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
// Todos los del partido menos quien hizo el cambio.
const delPartido = (partido, menos) => [partido.organizadorId, ...Object.keys(partido.aceptados ?? {})].filter((id) => id && id !== menos);

export async function armarAviso(evento, uid, leer, listar, ahora) {
  switch (evento?.tipo) {
    case 'pedido': {
      if (!idValido(evento.solicitudId)) return null;
      const s = await leer(`one_solicitudes/${evento.solicitudId}`);
      if (!s || s.jugadorId !== uid || s.estado !== 'pendiente') return null;
      const p = await leer(`one_partidos/${s.partidoId}`);
      return { para: [s.organizadorId], titulo: `${s.jugadorNombre} quiere sumarse`, texto: `De ${POSICIONES[s.posicion] ?? s.posicion} en ${p?.direccion ?? 'tu partido'}. Entrá para responder.` };
    }
    case 'respuesta': {
      if (!idValido(evento.solicitudId)) return null;
      const s = await leer(`one_solicitudes/${evento.solicitudId}`);
      if (!s || s.organizadorId !== uid || !['aceptada', 'rechazada'].includes(s.estado)) return null;
      const p = await leer(`one_partidos/${s.partidoId}`);
      if (!p) return null;
      return s.estado === 'aceptada'
        ? { para: [s.jugadorId], titulo: '¡Te aceptaron!', texto: `${p.direccion}, ${cuando(p.fecha)}. Ya podés escribir en el chat.` }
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
      return { para: delPartido(p, uid), titulo: p.direccion, texto: corto(`${m.autorNombre}: ${m.texto}`, 180) };
    }
    case 'edicion': {
      if (!idValido(evento.partidoId)) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.organizadorId !== uid || p.cancelado) return null;
      return { para: delPartido(p, uid), titulo: `Cambió ${p.direccion}`, texto: `Ahora es ${cuando(p.fecha)}. Entrá para ver el detalle.` };
    }
    case 'cancelacion': {
      if (!idValido(evento.partidoId)) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.organizadorId !== uid || !p.cancelado) return null;
      return { para: delPartido(p, uid), titulo: 'Se canceló un partido', texto: `${p.direccion}, ${cuando(p.fecha)}.` };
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
    case 'partidoNuevo': {
      if (!idValido(evento.partidoId)) return null;
      const p = await leer(`one_partidos/${evento.partidoId}`);
      if (!p || p.organizadorId !== uid || p.cancelado || p.fecha < ahora) return null;
      // Mis amigos, que están en mi documento privado (puede ser un mapa o, en los viejos, una lista).
      const privado = await leer(`one_privados/${uid}`);
      const amigos = privado?.amigos ?? {};
      const ids = Array.isArray(amigos) ? amigos : Object.keys(amigos);
      if (ids.length === 0) return null;
      // Un aviso por organizador cada 30 minutos: los partidos que se repiten cada semana no mandan cuatro.
      return {
        para: ids.slice(0, 15),
        titulo: `${p.organizadorNombre} armó un partido`,
        texto: `${p.direccion}, ${cuando(p.fecha)}. ¿Te sumás?`,
        unaVez: `partido-${uid}`,
      };
    }
    default:
      return null;
  }
}
