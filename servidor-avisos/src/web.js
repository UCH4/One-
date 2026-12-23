// Anotarse desde el link del partido, sin tener la app.
// La persona deja su nombre y el puesto; a quien organiza le llega el aviso y lo acepta (o no) desde la app.
// Si lo acepta, su lugar queda guardado con su nombre, como un amigo sin la app ("ext:Nombre").
// Está aparte, con la base de datos "inyectada", para poder probarlo sin internet (prueba.mjs).
import { POSICIONES, cuando } from './avisos.js';
import { libresDe } from './espera.js';
import { ofensivo, simple } from './moderacion.js';

const idValido = (id) => typeof id === 'string' && /^[A-Za-z0-9_-]{1,160}$/.test(id);
// Cuántos pueden quedar esperando respuesta en un mismo partido: frena a quien quiera llenarlo de nombres.
export const MAXIMO_ESPERANDO = 6;

/// El nombre como se va a ver: letras, espacios, apóstrofos y guiones; de 2 a 30. "" si no sirve.
export function limpiarNombre(texto) {
  const limpio = String(texto ?? '').normalize('NFC').replace(/\s+/g, ' ').trim();
  return /^\p{L}[\p{L} '-]{1,29}$/u.test(limpio) ? limpio : '';
}

/// Parte del id del pedido: el nombre sin acentos ni espacios. Así la misma persona no se anota dos veces.
export const claveDeNombre = (nombre) => simple(nombre).replace(/[^a-z0-9]/g, '').slice(0, 30);

/// base.leer(camino) -> datos o null
/// base.contarAnotados(partidoId) -> cuántos esperan respuesta
/// base.crearAnotado(id, datos) -> true, o false si ya existía
/// Devuelve { error } o { nombre, partido, puesto, aviso }.
export async function anotarDesdeLink(partidoId, formulario, base, ahora) {
  if (!idValido(partidoId)) return { error: 'Este partido no existe.' };
  const nombre = limpiarNombre(formulario?.nombre);
  if (!nombre || !claveDeNombre(nombre)) return { error: 'Escribí tu nombre: solo letras, de 2 a 30.' };
  if (ofensivo(nombre)) return { error: 'Ese nombre no se puede usar.' };
  const puesto = String(formulario?.puesto ?? '');
  if (!/^[A-Za-z]{1,30}$/.test(puesto)) return { error: 'Elegí de qué querés jugar.' };
  const p = await base.leer(`one_partidos/${partidoId}`);
  // Solo los partidos abiertos a todos, que todavía no empezaron.
  if (!p || p.cancelado || p.privado || p.grupoId || !(p.fecha > ahora)) return { error: 'Este partido ya no está disponible.' };
  if (libresDe(p, puesto) < 1) return { error: `Ya no queda lugar de ${POSICIONES[puesto] ?? puesto}. Mirá si falta otro puesto.` };
  if ((await base.contarAnotados(partidoId)) >= MAXIMO_ESPERANDO) {
    return { error: 'Ya hay varios esperando que quien organiza responda. Probá más tarde.' };
  }
  const creado = await base.crearAnotado(`${partidoId}_${claveDeNombre(nombre)}`, {
    partidoId, organizadorId: p.organizadorId, nombre, posicion: puesto, fecha: ahora,
  });
  if (!creado) return { error: 'Ya te anotaste con ese nombre. Esperá que te responda.' };
  return {
    nombre,
    partido: p,
    puesto,
    aviso: {
      para: [p.organizadorId],
      titulo: `${nombre} se anotó por el link`,
      texto: `De ${POSICIONES[puesto] ?? puesto} en ${p.direccion}, ${cuando(p.fecha)}. No tiene la app: entrá al partido para aceptarlo.`,
      partidoId,
    },
  };
}
