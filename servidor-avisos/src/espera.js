// Lista de espera automática: cuando alguien se baja (o lo sacan), entra solo el primero que esperaba
// en ese puesto, por orden de llegada. Solo en los partidos que la tienen prendida (esperaAutomatica).
// Está aparte, con la base de datos "inyectada", para poder probarlo sin internet (prueba.mjs).
import { POSICIONES, cuando } from './avisos.js';

const idValido = (id) => typeof id === 'string' && /^[A-Za-z0-9_-]{1,160}$/.test(id);
const puestoValido = (puesto) => typeof puesto === 'string' && /^[A-Za-z]{1,30}$/.test(puesto);

/// Lugares libres de un puesto, igual que en la app (Tienda.libres): los pedidos menos los aceptados
/// y los guardados para amigos que todavía no confirmaron.
export function libresDe(p, puesto) {
  const pedidos = Number((p.cupos ?? {})[puesto] ?? 0);
  const aceptados = p.aceptados ?? {};
  const ocupados = Object.values(aceptados).filter((x) => x === puesto).length;
  const guardados = Object.entries(p.reservados ?? {}).filter(([id, x]) => x === puesto && !aceptados[id]).length;
  return Math.max(0, pedidos - ocupados - guardados);
}

/// Se liberó un lugar: si corresponde, hace entrar al primero de la lista y devuelve los avisos.
/// base.leerConHora(camino) -> { datos, actualizado } o null
/// base.pendientes(partidoId, puesto) -> [{ id, datos, creado, actualizado }]
/// base.confirmar(partidoId, actualizadoPartido, pedido) -> true si se pudo (nadie lo cambió mientras tanto)
export async function avanzarEspera(evento, base, ahora) {
  if (!idValido(evento?.partidoId) || !puestoValido(evento?.posicion)) return null;
  const leido = await base.leerConHora(`one_partidos/${evento.partidoId}`);
  if (!leido) return null;
  const p = leido.datos;
  if (p.esperaAutomatica !== true || p.cancelado || !(p.fecha > ahora)) return null;
  // Un aviso de "lugar libre" hace entrar a una sola persona: la que estaba primera.
  if (libresDe(p, evento.posicion) < 1) return null;
  const aceptados = p.aceptados ?? {};
  const fila = (await base.pendientes(evento.partidoId, evento.posicion))
    .filter((s) => s.datos.estado === 'pendiente' && s.datos.posicion === evento.posicion && s.datos.partidoId === evento.partidoId
      && s.id === `${evento.partidoId}_${s.datos.jugadorId}` && s.datos.jugadorId !== p.organizadorId && !aceptados[s.datos.jugadorId])
    .sort((a, b) => Date.parse(a.creado) - Date.parse(b.creado));
  const primero = fila[0];
  if (!primero) return null;
  if (!(await base.confirmar(evento.partidoId, leido.actualizado, primero))) return null;
  const s = primero.datos;
  const puesto = POSICIONES[s.posicion] ?? s.posicion;
  return [
    { para: [s.jugadorId], titulo: '¡Entraste al partido!', texto: `Se liberó un lugar de ${puesto} en ${p.direccion}, ${cuando(p.fecha)}. Ya estás adentro.`, partidoId: evento.partidoId },
    { para: [p.organizadorId], titulo: `${s.jugadorNombre} entró de la lista de espera`, texto: `De ${puesto} en ${p.direccion}. Entró solo, por orden de llegada.`, partidoId: evento.partidoId },
  ];
}
