// Partidos fijos: cuando termina el de esta semana, el servidor arma solo el de la siguiente.
// Los que jugaron (y los que ya tenían el lugar guardado) quedan con su lugar guardado hasta que confirman.
// Trabaja con los campos de Firestore tal como vienen (con su tipo), para copiarlos sin cambiar nada:
// por ejemplo, el precio tiene que seguir siendo un número entero, o las reglas no dejarían editarlo.
// Está aparte para poder probarlo sin internet (prueba.mjs).
import { campos as decodificar } from './valores.js';
import { POSICIONES, cuando } from './avisos.js';

export const SEMANA = 7 * 86400;
const idValido = (id) => typeof id === 'string' && /^[A-Za-z0-9_-]{1,160}$/.test(id);

// Lo que pasa igual de una semana a la otra.
const COPIAR = ['formato', 'direccion', 'zona', 'latitud', 'longitud', 'organizadorId', 'organizadorNombre', 'cupos',
  'precio', 'nota', 'puestoOrganizador', 'privado', 'grupoId', 'nivel', 'tipo', 'alias', 'gratis', 'esperaAutomatica', 'cadaDias', 'visibles'];

/// Cada cuántos días se repite (3, 7, 14 o 30 = mismo día del mes siguiente). Sin el campo: todas las semanas.
export const intervalo = (p) => ([3, 7, 14, 30].includes(p.cadaDias) ? p.cadaDias : 7);

/// La fecha siguiente: suma los días o, si es mensual, un mes (misma hora; si el mes no tiene ese día, el último).
export function siguienteFecha(segundos, cadaDias) {
  if (cadaDias !== 30) return segundos + cadaDias * 86400;
  // En hora argentina (UTC-3, sin horario de verano), así un partido de las 22 no cambia de día.
  const AR = 3 * 3600;
  const d = new Date((segundos - AR) * 1000);
  const dia = d.getUTCDate();
  const destino = new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + 1, 1, d.getUTCHours(), d.getUTCMinutes()));
  const ultimo = new Date(Date.UTC(destino.getUTCFullYear(), destino.getUTCMonth() + 1, 0)).getUTCDate();
  destino.setUTCDate(Math.min(dia, ultimo));
  return destino.getTime() / 1000 + AR;
}

/// "20261230": el día en hora de Buenos Aires, para el id del partido de esa semana.
export function diaDe(segundos) {
  const partes = Object.fromEntries(new Intl.DateTimeFormat('en-CA', {
    timeZone: 'America/Argentina/Buenos_Aires', year: 'numeric', month: '2-digit', day: '2-digit',
  }).formatToParts(new Date(segundos * 1000)).map((p) => [p.type, p.value]));
  return `${partes.year}${partes.month}${partes.day}`;
}

/// Qué hacer con un partido fijo:
/// - null si todavía no terminó (o no es fijo);
/// - { cortar: true } si ya no corresponde seguir (cuenta borrada o partido vs);
/// - si no, el de la semana siguiente: { nuevoId, campos (con su tipo), fecha, guardados, partido }.
export function siguienteFijo(id, crudos, ahora) {
  const p = decodificar(crudos);
  if (p.fijo !== true || !idValido(id) || typeof p.fecha !== 'number') return null;
  // Se arma cuando terminó: dos horas después de la hora del partido.
  if (p.fecha + 2 * 3600 > ahora) return null;
  if (p.organizadorNombre === 'Cuenta eliminada' || p.vsId) return { cortar: true };
  // Con cantidad: vecesFijo cuenta los que quedan contando este. Con 1, este era el último.
  const veces = Number.isInteger(p.vecesFijo) && p.vecesFijo > 0 ? p.vecesFijo : 0;
  if (veces === 1) return { cortar: true };
  // La misma hora en el siguiente o, si el servidor estuvo parado, el primero que todavía no llegó.
  const cada = intervalo(p);
  let fecha = siguienteFecha(p.fecha, cada);
  while (fecha < ahora + 3600) fecha = siguienteFecha(fecha, cada);
  // Todos los de la cadena comparten la raíz: el id del primero.
  const raiz = idValido(p.fijoRaiz) ? p.fijoRaiz : id;
  const nuevoId = `${raiz.slice(0, 140)}_${diaDe(fecha)}`;
  // Lugares guardados: los que ya los tenían y los que jugaron, menos quien organiza. Hasta 22, como en las reglas.
  const todos = {};
  for (const [uid, puesto] of Object.entries(p.reservados ?? {})) if (typeof puesto === 'string') todos[uid] = puesto;
  for (const [uid, puesto] of Object.entries(p.aceptados ?? {})) {
    if (uid !== p.organizadorId && typeof puesto === 'string') todos[uid] = puesto;
  }
  const guardados = Object.fromEntries(Object.keys(todos).sort().slice(0, 22).map((uid) => [uid, todos[uid]]));
  const campos = {};
  for (const clave of COPIAR) if (crudos[clave] !== undefined) campos[clave] = crudos[clave];
  Object.assign(campos, {
    fecha: { doubleValue: fecha },
    aceptados: { mapValue: {} },
    cancelado: { booleanValue: false },
    vsId: { stringValue: '' },
    equipo: { stringValue: '' },
    reservados: { mapValue: { fields: Object.fromEntries(Object.entries(guardados).map(([uid, puesto]) => [uid, { stringValue: puesto }])) } },
    invitados: { mapValue: {} },
    fijo: { booleanValue: true },
    fijoRaiz: { stringValue: raiz },
  });
  if (veces > 1) campos.vecesFijo = { integerValue: String(veces - 1) };
  return { nuevoId, campos, fecha, guardados, partido: p };
}

/// Avisos del partido nuevo: a cada uno con lugar guardado (los que no tienen la app no reciben nada) y a quien organiza.
export function avisosDelFijo(plan) {
  const { partido: p, nuevoId, fecha, guardados } = plan;
  const avisos = [];
  const conApp = Object.entries(guardados).filter(([uid]) => !uid.startsWith('ext:') && idValido(uid)).slice(0, 10);
  for (const [uid, puesto] of conApp) {
    avisos.push({
      para: [uid],
      titulo: 'Ya está el próximo partido',
      texto: `${p.direccion}, ${cuando(fecha)}. Tu lugar de ${POSICIONES[puesto] ?? puesto} está guardado: tocá para confirmar.`,
      partidoId: nuevoId,
    });
  }
  avisos.push({
    para: [p.organizadorId],
    titulo: 'Se armó tu partido fijo',
    texto: `${p.direccion}, ${cuando(fecha)}. Los que jugaron tienen su lugar guardado hasta que confirman.`,
    partidoId: nuevoId,
  });
  return avisos;
}
