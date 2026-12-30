// Pruebas de firestore.rules contra el emulador local. Nunca tocan los datos reales.
// Uso: con el emulador de Firestore andando (firebase emulators:start --only firestore), npm test.
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { doc, setDoc, getDoc, getDocs, updateDoc, deleteDoc, deleteField, collection, writeBatch, query, where } from 'firebase/firestore';

const env = await initializeTestEnvironment({ projectId: 'demo-reglas', firestore: { rules: readFileSync(process.argv[2] ?? '../firestore.rules', 'utf8') } });
let bien = 0, mal = 0;
async function t(nombre, promesa) {
  try { await promesa; bien++; } catch (e) { mal++; console.log('FALLA', nombre, e.message.split('\n')[0]); }
}
const si = (p) => assertSucceeds(p), no = (p) => assertFails(p);
const db = (uid) => env.authenticatedContext(uid).firestore();
const ana = db('ana'), beto = db('beto'), caro = db('caro'), nadie = env.unauthenticatedContext().firestore();
const ahora = Date.now() / 1000;
const daniDb = db('dani'); const dani = () => daniDb;

// --- Perfiles
const perfil = { nombre: 'Ana', puestos: { '5': 'ala' }, zona: 'Palermo', latitud: -34.58, longitud: -58.43, radioKm: 5, appMapas: 'sistema', presentacion: '' };
await t('perfil propio', si(setDoc(doc(ana, 'one_perfiles/ana'), perfil)));
await t('perfil con código', si(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, codigo: 'K7P2QX' })));
await t('perfil de tester', si(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, codigo: 'K7P2QX', tester: true })));
await t('tester que no es sí o no', no(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, tester: 'sí' })));
await t('código muy largo', no(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, codigo: 'ABCDEFGHIJ' })));
await t('perfil con usuario sin reservar', no(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, usuario: 'ana123' })));
await t('reservo mi usuario', si(setDoc(doc(ana, 'one_usuarios/ana123'), { uid: 'ana' })));
await t('perfil con mi usuario', si(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, usuario: 'ana123' })));
await t('no piso el usuario de otro', no(setDoc(doc(beto, 'one_usuarios/ana123'), { uid: 'beto' })));
await t('no uso el usuario de otro', no(setDoc(doc(beto, 'one_perfiles/beto'), { ...perfil, nombre: 'Beto', usuario: 'ana123' })));
await t('usuario con mayúsculas', no(setDoc(doc(beto, 'one_usuarios/Beto1'), { uid: 'beto' })));
await t('no reservo a nombre de otro', no(setDoc(doc(beto, 'one_usuarios/beto99'), { uid: 'ana' })));
await t('no libero el usuario de otro', no(deleteDoc(doc(beto, 'one_usuarios/ana123'))));
await t('ubicación exacta no', no(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, latitud: -34.583912 })));
await t('reservo mi código', si(setDoc(doc(ana, 'one_codigos/K7P2QX'), { uid: 'ana' })));
await t('buscar un código', si(getDoc(doc(beto, 'one_codigos/K7P2QX'))));
await t('no se listan los códigos', no(getDocs(collection(beto, 'one_codigos'))));
await t('no piso el código de otro', no(setDoc(doc(beto, 'one_codigos/K7P2QX'), { uid: 'beto' })));
await t('código en lo privado', si(setDoc(doc(ana, 'one_privados/ana'), { amigos: {}, bloqueados: {}, codigo: 'K7P2QX' })));
await t('perfil ajeno', no(setDoc(doc(ana, 'one_perfiles/beto'), perfil)));
await t('amigos ya no van en el perfil', no(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, amigos: ['beto'] })));

// --- Lo privado: amigos y bloqueados, solo para su dueño.
await t('privado propio', si(setDoc(doc(ana, 'one_privados/ana'), { amigos: ['beto'], bloqueados: {} })));
await t('leer mi privado', si(getDoc(doc(ana, 'one_privados/ana'))));
await t('leer privado ajeno', no(getDoc(doc(beto, 'one_privados/ana'))));
await t('escribir privado ajeno', no(setDoc(doc(beto, 'one_privados/ana'), { amigos: [], bloqueados: {} })));
await t('amigos no lista', no(setDoc(doc(ana, 'one_privados/ana'), { amigos: 'beto', bloqueados: {} })));
await t('demasiados amigos', no(setDoc(doc(ana, 'one_privados/ana'), { amigos: Array.from({ length: 301 }, (_, i) => 'u' + i), bloqueados: {} })));
await t('amigos con nombre', si(setDoc(doc(ana, 'one_privados/ana'), { amigos: { beto: 'Beto' }, bloqueados: {} })));
await t('bloqueados no mapa', no(setDoc(doc(ana, 'one_privados/ana'), { amigos: [], bloqueados: ['caro'] })));
await t('privado con campo extra', no(setDoc(doc(ana, 'one_privados/ana'), { amigos: [], bloqueados: {}, mail: 'x' })));

// --- Chat privado entre amigos. ana < beto, así que el id es ana_beto.
{
  const msj = (autor) => ({ autorId: autor, autorNombre: autor[0].toUpperCase() + autor.slice(1), texto: 'hola', fecha: Math.floor(Date.now() / 1000) });
  await env.withSecurityRulesDisabled(async (c) => {
    for (const quien of ['ana', 'beto', 'caro', 'dani', 'eva']) await setDoc(doc(c.firestore(), `one_perfiles/${quien}`), { ...perfil, nombre: quien[0].toUpperCase() + quien.slice(1) });
    await setDoc(doc(c.firestore(), 'one_privados/ana'), { amigos: { beto: 'Beto' } });
    await setDoc(doc(c.firestore(), 'one_privados/beto'), { amigos: { ana: 'Ana' } });
    await setDoc(doc(c.firestore(), 'one_privados/caro'), { amigos: {}, bloqueados: {} });
  });
  await t('chat amigo: escribir', si(setDoc(doc(ana, 'one_charlas/ana_beto/mensajes/m1'), msj('ana'))));
  await t('chat amigo: el otro lee', si(getDoc(doc(beto, 'one_charlas/ana_beto/mensajes/m1'))));
  await t('reacción: el otro reacciona', si(updateDoc(doc(beto, 'one_charlas/ana_beto/mensajes/m1'), { 'reacciones.beto': '🔥' })));
  await t('reacción: la saco', si(updateDoc(doc(beto, 'one_charlas/ana_beto/mensajes/m1'), { 'reacciones.beto': deleteField() })));
  await t('reacción: emoji que no está en la lista no', no(updateDoc(doc(beto, 'one_charlas/ana_beto/mensajes/m1'), { 'reacciones.beto': '💩' })));
  await t('reacción: por otro no', no(updateDoc(doc(beto, 'one_charlas/ana_beto/mensajes/m1'), { 'reacciones.ana': '👍' })));
  await t('reacción: cambiar el texto no', no(updateDoc(doc(beto, 'one_charlas/ana_beto/mensajes/m1'), { texto: 'otro' })));
  await t('reacción: un tercero no', no(updateDoc(doc(caro, 'one_charlas/ana_beto/mensajes/m1'), { 'reacciones.caro': '👍' })));
  await t('chat amigo: un tercero no lee', no(getDoc(doc(caro, 'one_charlas/ana_beto/mensajes/m1'))));
  await t('chat amigo: sin ser amigo no escribe', no(setDoc(doc(caro, 'one_charlas/ana_caro/mensajes/m2'), msj('caro'))));
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_privados/caro'), { amigos: { ana: 'Ana' }, bloqueados: {} });
  });
  await t('chat amigo: amistad de un solo lado no escribe', no(setDoc(doc(caro, 'one_charlas/ana_caro/mensajes/m2'), msj('caro'))));
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_privados/caro'), { amigos: {}, bloqueados: {} });
  });
  await t('chat amigo: firmar con otro nombre', no(setDoc(doc(ana, 'one_charlas/ana_beto/mensajes/m9'), { ...msj('ana'), autorNombre: 'Soporte One' })));
  await t('chat amigo: fecha futura no', no(setDoc(doc(ana, 'one_charlas/ana_beto/mensajes/m8'), { ...msj('ana'), fecha: Math.floor(Date.now() / 1000) + 86400 })));
  await t('chat amigo: id desordenado', no(setDoc(doc(beto, 'one_charlas/beto_ana/mensajes/m3'), msj('beto'))));
  await t('chat amigo: firmar por otro', no(setDoc(doc(beto, 'one_charlas/ana_beto/mensajes/m4'), msj('ana'))));
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_privados/beto'), { amigos: { ana: 'Ana' }, bloqueados: { ana: 'Ana' } });
  });
  await t('chat amigo: bloqueada no escribe', no(setDoc(doc(ana, 'one_charlas/ana_beto/mensajes/m5'), msj('ana'))));
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_privados/beto'), { amigos: { ana: 'Ana' } });
  });
}


// --- Tokens de notificaciones: solo su dueño.
await t('guardar mi token', si(setDoc(doc(ana, 'one_tokens/ana'), { tokens: ['t1'] })));
await t('leer token ajeno', no(getDoc(doc(beto, 'one_tokens/ana'))));
await t('escribir token ajeno', no(setDoc(doc(beto, 'one_tokens/ana'), { tokens: ['x'] })));
await t('demasiados tokens', no(setDoc(doc(ana, 'one_tokens/ana'), { tokens: Array.from({ length: 11 }, (_, i) => 't' + i) })));

// --- Avisos de amistad
const aviso = { de: 'beto', para: 'ana', nombre: 'Beto' };
await t('avisar amistad', si(setDoc(doc(beto, 'one_amistades/beto_ana'), aviso)));
await t('aviso a nombre de otro', no(setDoc(doc(caro, 'one_amistades/beto_ana'), aviso)));
await t('aviso con id falso', no(setDoc(doc(beto, 'one_amistades/beto_caro'), aviso)));
await t('aviso a uno mismo', no(setDoc(doc(beto, 'one_amistades/beto_beto'), { ...aviso, para: 'beto' })));
await t('leer avisos para mí', si(getDocs(query(collection(ana, 'one_amistades'), where('para', '==', 'ana')))));
await t('leer avisos ajenos', no(getDocs(collection(caro, 'one_amistades'))));
await t('quien recibe lo borra', si(deleteDoc(doc(ana, 'one_amistades/beto_ana'))));

// --- Ideas
const idea = { autorId: 'beto', autorNombre: 'Beto', tipo: 'idea', texto: 'Modo oscuro', fecha: ahora, votos: [] };
await t('publicar idea', si(setDoc(doc(beto, 'one_ideas/i1'), idea)));
await t('idea a nombre de otro', no(setDoc(doc(caro, 'one_ideas/i2'), idea)));
await t('idea con votos de entrada', no(setDoc(doc(beto, 'one_ideas/i3'), { ...idea, votos: ['beto', 'caro'] })));
await t('leer ideas', si(getDocs(collection(caro, 'one_ideas'))));
await t('votar', si(updateDoc(doc(caro, 'one_ideas/i1'), { votos: ['caro'] })));
await t('votar por otro', no(updateDoc(doc(caro, 'one_ideas/i1'), { votos: ['caro', 'dani'] })));
await t('sacar voto ajeno', no(updateDoc(doc(ana, 'one_ideas/i1'), { votos: [] })));
await t('cambiar texto ajeno', no(updateDoc(doc(caro, 'one_ideas/i1'), { texto: 'X' })));
await t('sacar mi voto', si(updateDoc(doc(caro, 'one_ideas/i1'), { votos: [] })));
await t('borrar idea ajena', no(deleteDoc(doc(caro, 'one_ideas/i1'))));
await t('borrar mi idea', si(deleteDoc(doc(beto, 'one_ideas/i1'))));

// --- Reportes: se crean, nadie los lee desde la app.
const reporte = { autorId: 'beto', reportadoId: 'caro', reportadoNombre: 'Caro', motivo: 'insultos', detalle: '', contexto: 'chat:p', fecha: ahora };
await t('reportar', si(setDoc(doc(beto, 'one_reportes/r1'), reporte)));
await t('reportar a nombre de otro', no(setDoc(doc(ana, 'one_reportes/r2'), reporte)));
await t('reportarse a uno mismo', no(setDoc(doc(caro, 'one_reportes/r3'), { ...reporte, autorId: 'caro' })));
await t('motivo inventado', no(setDoc(doc(beto, 'one_reportes/r4'), { ...reporte, motivo: 'spam' })));
await t('leer reportes', no(getDoc(doc(beto, 'one_reportes/r1'))));
await t('borrar reporte', no(deleteDoc(doc(beto, 'one_reportes/r1'))));
await t('campo extra', no(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, email: 'a@b.c' })));
await t('perfil sin cuenta', no(getDoc(doc(nadie, 'one_perfiles/ana'))));
await t('leer perfiles', si(getDocs(collection(beto, 'one_perfiles'))));
await setDoc(doc(beto, 'one_perfiles/beto'), { ...perfil, nombre: 'Beto' });

// --- Partidos (lo esencial)
const partido = { formato: 5, direccion: 'Cancha', zona: 'Palermo', latitud: -34.58, longitud: -58.43, fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', cupos: { ala: 1 }, aceptados: {}, cancelado: false };
// --- Partido privado: solo los amigos de quien organiza piden lugar.
{
  const pedidoPP = (quien) => ({ partidoId: 'pp', organizadorId: 'ana', jugadorId: quien, jugadorNombre: quien[0].toUpperCase() + quien.slice(1), posicion: 'ala', estado: 'pendiente' });
  await t('crear partido privado jugando de arquero', si(setDoc(doc(ana, 'one_partidos/pp'), { ...partido, privado: true, puestoOrganizador: 'arquero' })));
  await t('privado: amigo pide lugar', si(setDoc(doc(beto, 'one_solicitudes/pp_beto'), pedidoPP('beto'))));
  await t('privado: no amigo no pide', no(setDoc(doc(caro, 'one_solicitudes/pp_caro'), pedidoPP('caro'))));
  await t('crear partido vs', si(setDoc(doc(ana, 'one_partidos/vs1'), { ...partido, vsId: 'vs2', equipo: 'Los Pibes' })));
  await t('nombre de equipo muy largo', no(setDoc(doc(ana, 'one_partidos/vs3'), { ...partido, vsId: 'vs4', equipo: 'x'.repeat(31) })));
  await t('privado tiene que ser sí o no', no(setDoc(doc(ana, 'one_partidos/pp2'), { ...partido, privado: 'si' })));
}
await t('crear partido', si(setDoc(doc(ana, 'one_partidos/p'), partido)));
await t('partido a nombre de otro', no(setDoc(doc(beto, 'one_partidos/q'), partido)));
await t('anotar sin pedido', no(updateDoc(doc(ana, 'one_partidos/p'), { 'aceptados.beto': 'ala' })));
await t('pedir lugar', si(setDoc(doc(beto, 'one_solicitudes/p_beto'), { partidoId: 'p', organizadorId: 'ana', jugadorId: 'beto', jugadorNombre: 'Beto', posicion: 'ala', estado: 'pendiente' })));
const b = writeBatch(ana); b.update(doc(ana, 'one_solicitudes/p_beto'), { estado: 'aceptada' }); b.update(doc(ana, 'one_partidos/p'), { 'aceptados.beto': 'ala' });
await t('aceptar', si(b.commit()));
// Ana bloquea a Caro: Caro ya no puede pedirle lugar.
await setDoc(doc(ana, 'one_privados/ana'), { amigos: ['beto'], bloqueados: { caro: 'Caro' } });
await t('bloqueado no pide lugar', no(setDoc(doc(caro, 'one_solicitudes/p_caro'), { partidoId: 'p', organizadorId: 'ana', jugadorId: 'caro', jugadorNombre: 'Caro', posicion: 'ala', estado: 'pendiente' })));
await t('vieja cerrada', no(getDocs(collection(ana, 'Jugadores'))));

// --- Precio, nota y edición
await t('partido con precio y nota', si(setDoc(doc(ana, 'one_partidos/pn'), { ...partido, precio: 5000, nota: 'Remera blanca' })));
await t('precio negativo', no(setDoc(doc(ana, 'one_partidos/px'), { ...partido, precio: -5 })));
await t('nota larguísima', no(setDoc(doc(ana, 'one_partidos/px'), { ...partido, nota: 'x'.repeat(141) })));
await t('org edita', si(updateDoc(doc(ana, 'one_partidos/p'), { fecha: ahora + 90000, direccion: 'Otra cancha', precio: 4000, nota: 'Puntual', cupos: { ala: 2 } })));
await t('edita sin el puesto de un aceptado', no(updateDoc(doc(ana, 'one_partidos/p'), { cupos: { arquero: 1 } })));
await t('edita a una fecha pasada', no(updateDoc(doc(ana, 'one_partidos/p'), { fecha: ahora - 86400 })));
await t('otro edita', no(updateDoc(doc(beto, 'one_partidos/p'), { direccion: 'X' })));

// --- Horarios: bajarse y sacar
const conBeto = (fecha) => ({ ...partido, fecha, aceptados: { beto: 'ala' } });
const pedidoBeto = (id) => ({ partidoId: id, organizadorId: 'ana', jugadorId: 'beto', jugadorNombre: 'Beto', posicion: 'ala', estado: 'aceptada' });
await env.withSecurityRulesDisabled(async (x) => {
  const f = x.firestore();
  for (const [id, horas] of [['h25', 2.5], ['h1', 1], ['h5', 5], ['h6', 6], ['h8', 8], ['h20', 20], ['h30', 30], ['pas', -1]]) {
    await setDoc(doc(f, `one_partidos/${id}`), conBeto(ahora + horas * 3600));
    await setDoc(doc(f, `one_solicitudes/${id}_beto`), pedidoBeto(id));
  }
});
// tipo: la falta que se anota al bajarse (null: ninguna). Cuesta más cuanto más cerca del partido.
const bajarse = (id, tipo) => {
  const l = writeBatch(beto);
  l.delete(doc(beto, `one_solicitudes/${id}_beto`));
  l.update(doc(beto, `one_partidos/${id}`), { 'aceptados.beto': deleteField() });
  if (tipo) l.set(doc(beto, `one_faltas/${id}_beto`), { partidoId: id, jugadorId: 'beto', tipo, fecha: ahora });
  return l.commit();
};
await t('bajarse a 2,5 h sin falta', no(bajarse('h25', null)));
await t('bajarse a 1 h', no(bajarse('h1', 'tarde')));
await t('bajarse a 2,5 h con una falta más leve', no(bajarse('h25', 'aviso12')));
await t('bajarse a 2,5 h con falta', si(bajarse('h25', 'tarde')));
await t('bajarse a 8 h sin falta (app vieja, transición)', si(bajarse('h8', null)));
await t('bajarse a 6 h con poco aviso', si(bajarse('h6', 'aviso12')));
await t('bajarse a 20 h con la falta equivocada', no(bajarse('h20', 'aviso12')));
await t('bajarse a 20 h con aviso', si(bajarse('h20', 'aviso24')));
await t('bajarse a 30 h gratis', si(bajarse('h30', null)));
const sacar = (id) => {
  const l = writeBatch(ana);
  l.update(doc(ana, `one_solicitudes/${id}_beto`), { estado: 'rechazada' });
  l.update(doc(ana, `one_partidos/${id}`), { 'aceptados.beto': deleteField() });
  return l.commit();
};
await t('sacar a 1 h', no(sacar('h1')));
await t('sacar sin rechazar', no(updateDoc(doc(ana, 'one_partidos/h5'), { 'aceptados.beto': deleteField() })));
await t('sacar a 5 h', si(sacar('h5')));

// --- Faltas: "no vino" después del partido
const noVino = (id) => ({ partidoId: id, jugadorId: 'beto', tipo: 'noVino', fecha: ahora });
await t('org marca no vino', si(setDoc(doc(ana, 'one_faltas/pas_beto'), noVino('pas'))));
await t('otro marca no vino', no(setDoc(doc(caro, 'one_faltas/h1_beto'), noVino('h1'))));
await t('no vino antes del partido', no(setDoc(doc(ana, 'one_faltas/h1_beto'), noVino('h1'))));
await t('falta con id falso', no(setDoc(doc(ana, 'one_faltas/otro'), noVino('pas'))));
await t('leer faltas', si(getDocs(query(collection(caro, 'one_faltas'), where('jugadorId', '==', 'beto')))));
await t('jugador borra su falta', no(deleteDoc(doc(beto, 'one_faltas/pas_beto'))));
await t('org corrige no vino', si(deleteDoc(doc(ana, 'one_faltas/pas_beto'))));

// --- Torneos
const torneo = { nombre: 'Copa', formato: 5, zona: 'Palermo', latitud: -34.58, longitud: -58.43, fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', maxEquipos: 4, estado: 'inscripcion', partidos: {} };
await t('entré con el link de un amigo', si(setDoc(doc(beto, 'one_referidos/beto'), { por: 'ana', fecha: ahora })));
await t('referido a nombre de otro', no(setDoc(doc(beto, 'one_referidos/caro'), { por: 'ana', fecha: ahora })));
await t('referido de mí mismo', no(setDoc(doc(caro, 'one_referidos/caro'), { por: 'caro', fecha: ahora })));
await t('referido no se cambia', no(setDoc(doc(beto, 'one_referidos/beto'), { por: 'caro', fecha: ahora })));
await t('el que trajo cuenta sus referidos', si(getDocs(query(collection(ana, 'one_referidos'), where('por', '==', 'ana')))));
await t('otro no ve referidos ajenos', no(getDocs(query(collection(caro, 'one_referidos'), where('por', '==', 'ana')))));
await t('crear torneo', si(setDoc(doc(ana, 'one_torneos/t'), torneo)));
await t('torneo a nombre de otro', no(setDoc(doc(beto, 'one_torneos/x'), torneo)));
await t('torneo jugando de entrada', no(setDoc(doc(ana, 'one_torneos/x'), { ...torneo, estado: 'jugando' })));
await t('torneo con 32 partidos', no(setDoc(doc(ana, 'one_torneos/x'), { ...torneo, partidos: Object.fromEntries([...Array(32)].map((_, i) => ['p' + i, { ronda: 1, local: 'a', visitante: 'b' }])) })));
await t('torneo femenino', si(setDoc(doc(ana, 'one_torneos/fem'), { ...torneo, tipo: 'femenino' })));
await t('torneo de tipo raro', no(setDoc(doc(ana, 'one_torneos/x'), { ...torneo, tipo: 'veteranos' })));
await t('torneo de 20 equipos', no(setDoc(doc(ana, 'one_torneos/x'), { ...torneo, maxEquipos: 20 })));
await t('torneo viejo', no(setDoc(doc(ana, 'one_torneos/x'), { ...torneo, fecha: 1 })));
await t('leer torneo sin cuenta', no(getDoc(doc(nadie, 'one_torneos/t'))));
await t('bloqueado no se anota', no(setDoc(doc(caro, 'one_torneos/t/inscriptos/caro'), { nombre: 'Caro', equipo: '' })));
// Al desbloquearla, vuelve a poder.
await setDoc(doc(ana, 'one_privados/ana'), { amigos: ['beto'], bloqueados: {} });
await t('desbloqueada pide lugar', si(setDoc(doc(caro, 'one_solicitudes/p_caro'), { partidoId: 'p', organizadorId: 'ana', jugadorId: 'caro', jugadorNombre: 'Caro', posicion: 'ala', estado: 'pendiente' })));

// Equipo: se crea junto con el capitán anotado.
const eq = (yo, nombre) => { const l = writeBatch(yo.db); l.set(doc(yo.db, `one_torneos/t/equipos/${yo.id}`), { nombre }); l.set(doc(yo.db, `one_torneos/t/inscriptos/${yo.id}`), { nombre: yo.id[0].toUpperCase() + yo.id.slice(1), equipo: yo.id }); return l.commit(); };
await t('anotar equipo', si(eq({ db: beto, id: 'beto' }, 'Los Pibes')));
await t('equipo con id ajeno', no(setDoc(doc(caro, 'one_torneos/t/equipos/zoe'), { nombre: 'X' })));
await t('equipo sin capitán', no(setDoc(doc(caro, 'one_torneos/t/equipos/caro'), { nombre: 'X' })));
await t('no entra a un equipo sin invitación', no(setDoc(doc(caro, 'one_torneos/t/inscriptos/caro'), { nombre: 'Caro', equipo: 'beto' })));
await t('anotar a otro', no(setDoc(doc(caro, 'one_torneos/t/inscriptos/zoe'), { nombre: 'Zoe', equipo: '' })));
await t('equipo inexistente', no(setDoc(doc(caro, 'one_torneos/t/inscriptos/caro'), { nombre: 'Caro', equipo: 'nada' })));
await t('pasar a suelto', si(setDoc(doc(caro, 'one_torneos/t/inscriptos/caro'), { nombre: 'Caro', equipo: '' })));
// Invitaciones: el capitán invita a quien está suelto.
const inv = { equipo: 'beto', jugador: 'caro', nombreEquipo: 'Los Pibes' };
await t('capitán invita', si(setDoc(doc(beto, 'one_torneos/t/invitaciones/beto_caro'), inv)));
await t('invita sin equipo', no(setDoc(doc(ana, 'one_torneos/t/invitaciones/ana_caro'), { ...inv, equipo: 'ana' })));
await t('invita a quien no está', no(setDoc(doc(beto, 'one_torneos/t/invitaciones/beto_zoe'), { ...inv, jugador: 'zoe' })));
await t('invitada la lee', si(getDocs(query(collection(caro, 'one_torneos/t/invitaciones'), where('jugador', '==', 'caro')))));
await t('otro no la lee', no(getDoc(doc(ana, 'one_torneos/t/invitaciones/beto_caro'))));
await t('con invitación entra al equipo', si(setDoc(doc(caro, 'one_torneos/t/inscriptos/caro'), { nombre: 'Caro', equipo: 'beto' })));
await t('invitada la borra', si(deleteDoc(doc(caro, 'one_torneos/t/invitaciones/beto_caro'))));
// Chat del torneo: organizador y anotados.
const msj = (autorId) => ({ autorId, autorNombre: autorId[0].toUpperCase() + autorId.slice(1), texto: 'Hola', fecha: ahora });
await t('anotada escribe', si(setDoc(doc(caro, 'one_torneos/t/mensajes/m1'), msj('caro'))));
await t('org escribe', si(setDoc(doc(ana, 'one_torneos/t/mensajes/m2'), msj('ana'))));
await t('no anotado escribe', no(setDoc(doc(db('zoe'), 'one_torneos/t/mensajes/m3'), msj('zoe'))));
await t('no anotado lee', no(getDocs(collection(db('zoe'), 'one_torneos/t/mensajes'))));
await t('anotada lee', si(getDocs(collection(caro, 'one_torneos/t/mensajes'))));
await t('borra mensaje ajeno', no(deleteDoc(doc(caro, 'one_torneos/t/mensajes/m2'))));
await t('cambiar nombre ajeno', no(updateDoc(doc(beto, 'one_torneos/t/inscriptos/caro'), { nombre: 'X' })));
await t('org ubica suelto', si(updateDoc(doc(ana, 'one_torneos/t/inscriptos/caro'), { equipo: 'beto' })));
await t('org cambia nombre', no(updateDoc(doc(ana, 'one_torneos/t/inscriptos/caro'), { nombre: 'X' })));
await t('borrar equipo ajeno', no(deleteDoc(doc(caro, 'one_torneos/t/equipos/beto'))));
await t('no org cambia torneo', no(updateDoc(doc(beto, 'one_torneos/t'), { estado: 'jugando' })));
await env.withSecurityRulesDisabled(async (x) => {
  await setDoc(doc(x.firestore(), 'one_torneos/t/equipos/e2'), { nombre: 'B' });
  await setDoc(doc(x.firestore(), 'one_torneos/t/equipos/e3'), { nombre: 'C' });
});
const fixture = { 'f1-1': { ronda: 1, local: 'beto', visitante: 'e2' }, 'f2-1': { ronda: 2, local: 'e3', visitante: 'beto' }, 'f3-1': { ronda: 3, local: 'e2', visitante: 'e3' } };
await t('org arma fixture', si(updateDoc(doc(ana, 'one_torneos/t'), { estado: 'jugando', partidos: fixture })));
await t('anotarse ya empezado', no(setDoc(doc(db('dani'), 'one_torneos/t/inscriptos/dani'), { nombre: 'Dani', equipo: '' })));
await t('borrar equipo ya empezado', no(deleteDoc(doc(beto, 'one_torneos/t/equipos/beto'))));
await t('salir siempre se puede', si(deleteDoc(doc(caro, 'one_torneos/t/inscriptos/caro'))));
await t('salir sin estar anotado', si(deleteDoc(doc(caro, 'one_torneos/t/inscriptos/caro'))));
await t('org carga resultado', si(updateDoc(doc(ana, 'one_torneos/t'), { 'partidos.f1-1.golesLocal': 2, 'partidos.f1-1.golesVisitante': 1 })));
const rc = (partidoId, equipo, gl = 2, gv = 1) => ({ partidoId, equipo, golesLocal: gl, golesVisitante: gv });
await t('capitán carga su resultado', si(setDoc(doc(beto, 'one_torneos/t/resultados/f2-1_beto'), rc('f2-1', 'beto'))));
await t('capitán corrige su resultado', si(setDoc(doc(beto, 'one_torneos/t/resultados/f2-1_beto'), rc('f2-1', 'beto', 3, 1))));
await t('capitán carga partido ajeno', no(setDoc(doc(beto, 'one_torneos/t/resultados/f3-1_beto'), rc('f3-1', 'beto'))));
await t('carga a nombre de otro equipo', no(setDoc(doc(beto, 'one_torneos/t/resultados/f2-1_e3'), rc('f2-1', 'e3'))));
await t('no capitán carga resultado', no(setDoc(doc(caro, 'one_torneos/t/resultados/f2-1_caro'), rc('f2-1', 'caro'))));
await t('resultado con goles raros', no(setDoc(doc(beto, 'one_torneos/t/resultados/f2-1_beto'), rc('f2-1', 'beto', -1, 200))));
await t('leer resultados', si(getDoc(doc(caro, 'one_torneos/t/resultados/f2-1_beto'))));
await t('jugador carga resultado', no(updateDoc(doc(beto, 'one_torneos/t'), { 'partidos.f1-1.golesLocal': 9 })));
await t('org cambia de dueño', no(updateDoc(doc(ana, 'one_torneos/t'), { organizadorId: 'beto' })));
await t('org termina', si(updateDoc(doc(ana, 'one_torneos/t'), { estado: 'terminado' })));
await t('terminado no cambia', no(updateDoc(doc(ana, 'one_torneos/t'), { estado: 'jugando' })));
await t('saca su nombre al borrar cuenta', si(updateDoc(doc(ana, 'one_torneos/t'), { organizadorNombre: 'Cuenta eliminada' })));
await t('borrar torneo', no(deleteDoc(doc(ana, 'one_torneos/t'))));

// --- ¿Venís?, quién pagó, equipos, grupos y figura.
{
  const base = { formato: 5, direccion: 'Cancha', zona: 'Palermo', latitud: -34.58, longitud: -58.43, organizadorId: 'ana', organizadorNombre: 'Ana', cupos: { ala: 2 }, cancelado: false, puestoOrganizador: 'arquero' };
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_partidos/futuro'), { ...base, fecha: ahora + 86400, aceptados: { beto: 'ala' } });
    await setDoc(doc(c.firestore(), 'one_partidos/jugado'), { ...base, fecha: ahora - 7200, aceptados: { beto: 'ala', caro: 'ala' } });
    await setDoc(doc(c.firestore(), 'one_partidos/viejo'), { ...base, fecha: ahora - 10 * 86400, aceptados: { beto: 'ala' } });
    await setDoc(doc(c.firestore(), 'one_partidos/ahora'), { ...base, fecha: ahora + 600, aceptados: { beto: 'ala' } });
  });
  await t('check-in en la cancha', si(updateDoc(doc(beto, 'one_partidos/ahora'), { 'llegaron.beto': true })));
  await t('organizador hace check-in', si(updateDoc(doc(ana, 'one_partidos/ahora'), { 'llegaron.ana': true })));
  await t('check-in por otro', no(updateDoc(doc(beto, 'one_partidos/ahora'), { 'llegaron.caro': true })));
  await t('check-in sin jugar', no(updateDoc(doc(caro, 'one_partidos/ahora'), { 'llegaron.caro': true })));
  await t('check-in un día antes', no(updateDoc(doc(beto, 'one_partidos/futuro'), { 'llegaron.beto': true })));
  await t('check-in mucho después', no(updateDoc(doc(beto, 'one_partidos/jugado'), { 'llegaron.beto': true })));
  await t('confirmo que voy', si(updateDoc(doc(beto, 'one_partidos/futuro'), { 'confirmados.beto': true })));
  await t('no confirmo por otro', no(updateDoc(doc(beto, 'one_partidos/futuro'), { 'confirmados.caro': true })));
  await t('sin estar aceptado no confirmo', no(updateDoc(doc(caro, 'one_partidos/futuro'), { 'confirmados.caro': true })));
  await t('organizador marca quién pagó', si(updateDoc(doc(ana, 'one_partidos/futuro'), { pagaron: { beto: true } })));
  await t('pagos solo sí o no', no(updateDoc(doc(ana, 'one_partidos/futuro'), { pagaron: { beto: 'x'.repeat(1000) } })));
  await t('equipos solo 0 o 1', no(updateDoc(doc(ana, 'one_partidos/futuro'), { equipos: { beto: 7 } })));
  await t('organizador arma equipos', si(updateDoc(doc(ana, 'one_partidos/futuro'), { equipos: { ana: 0, beto: 1 } })));
  await t('jugador no marca pagos', no(updateDoc(doc(beto, 'one_partidos/futuro'), { pagaron: { beto: true, caro: true } })));

  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_perfiles/beto'), { ...perfil, nombre: 'Beto' });
  });
  const grupo = { nombre: 'Los del martes', duenoId: 'ana', miembros: { ana: 'Ana' }, ids: ['ana'], invitados: { beto: 'Beto', caro: 'Caro' }, invitadosIds: ['beto', 'caro'] };
  await t('grupo: no se crea con otros adentro', no(setDoc(doc(ana, 'one_grupos/g0'), { ...grupo, miembros: { ana: 'Ana', beto: 'Beto' }, ids: ['ana', 'beto'] })));
  await t('crear grupo con invitados', si(setDoc(doc(ana, 'one_grupos/g1'), grupo)));
  await t('invitado lee la invitación', si(getDoc(doc(beto, 'one_grupos/g1'))));
  await t('mis invitaciones', si(getDocs(query(collection(beto, 'one_grupos'), where('invitadosIds', 'array-contains', 'beto')))));
  await t('grupo con ids que no coinciden', no(setDoc(doc(ana, 'one_grupos/g2'), { ...grupo, ids: ['ana', 'beto'] })));
  await t('invitado no escribe antes de entrar', no(setDoc(doc(beto, 'one_grupos/g1/mensajes/m0'), { autorId: 'beto', autorNombre: 'Beto', texto: 'hola', fecha: Math.floor(Date.now() / 1000) })));
  await t('el dueño no mete a nadie', no(updateDoc(doc(ana, 'one_grupos/g1'), { 'miembros.beto': 'Beto', ids: ['ana', 'beto'] })));
  await t('el dueño no le cambia el nombre a otro', no(updateDoc(doc(ana, 'one_grupos/g1'), { 'miembros.ana': 'Ana', 'invitados.beto': 'Tonto' }).then(() => updateDoc(doc(ana, 'one_grupos/g1'), { 'miembros.beto': 'X', ids: ['ana', 'beto'] }))));
  await t('entro con otro nombre', no(updateDoc(doc(beto, 'one_grupos/g1'), { 'miembros.beto': 'Soporte', ids: ['ana', 'beto'], 'invitados.beto': deleteField(), invitadosIds: ['caro'] })));
  await t('acepto la invitación', si(updateDoc(doc(beto, 'one_grupos/g1'), { 'miembros.beto': 'Beto', ids: ['ana', 'beto'], 'invitados.beto': deleteField(), invitadosIds: ['caro'] })));
  // Administración: marcar cuentas como bots.
  await env.withSecurityRulesDisabled(async (c) => { await setDoc(doc(c.firestore(), 'one_admins/ana'), { desde: 1 }); });
  await t('admin: se ve a sí mismo', si(getDoc(doc(ana, 'one_admins/ana'))));
  await t('admin: nadie se hace admin', no(setDoc(doc(beto, 'one_admins/beto'), { desde: 1 })));
  await t('admin: marca un bot', si(setDoc(doc(ana, 'one_sospechas/caro'), { motivo: 'sin zona', fecha: 1 })));
  await t('admin: lee las marcas', si(getDoc(doc(ana, 'one_sospechas/caro'))));
  await t('admin: otro no ve las marcas', no(getDoc(doc(beto, 'one_sospechas/caro'))));
  await t('admin: otro no marca', no(setDoc(doc(beto, 'one_sospechas/ana'), { motivo: 'x', fecha: 1 })));
  await t('admin: campos de más no', no(setDoc(doc(ana, 'one_sospechas/beto'), { motivo: 'x', fecha: 1, borrar: true })));
  await t('admin: quita la marca', si(deleteDoc(doc(ana, 'one_sospechas/caro'))));
  // Ranking de grupos: se lee, pero lo escribe solo el servidor.
  await t('ranking: cualquiera lo lee', si(getDoc(doc(caro, 'one_ranking/g1'))));
  await t('ranking: nadie lo escribe desde la app', no(setDoc(doc(ana, 'one_ranking/g1'), { nombre: 'Los Pibes', puntos: 5000 })));
  await t('ranking: partidos contados ocultos', no(getDoc(doc(ana, 'one_ranking_partidos/a_b'))));
  // Encuestas del grupo.
  const encuesta = { autorId: 'ana', autorNombre: 'Ana', pregunta: '¿Quién va el jueves?', opciones: ['Voy', 'No puedo'], votos: {}, fecha: Math.floor(Date.now() / 1000) };
  await t('grupo: el dueño crea el link', si(updateDoc(doc(ana, 'one_grupos/g1'), { codigo: 'ABCDE23456' })));
  await t('grupo: código mal formado no', no(updateDoc(doc(ana, 'one_grupos/g1'), { codigo: 'hola' })));
  await t('grupo: otro integrante no cambia el link', no(updateDoc(doc(beto, 'one_grupos/g1'), { codigo: 'ZZZZZ23456' })));
  await t('encuesta: la arma un integrante', si(setDoc(doc(ana, 'one_grupos/g1/encuestas/e1'), encuesta)));
  await t('encuesta: la app no marca avisadaVencida', no(updateDoc(doc(ana, 'one_grupos/g1/encuestas/e1'), { avisadaVencida: true })));
  await t('encuesta: con votos de entrada no', no(setDoc(doc(ana, 'one_grupos/g1/encuestas/e2'), { ...encuesta, votos: { beto: 0 } })));
  await t('encuesta: una sola opción no', no(setDoc(doc(ana, 'one_grupos/g1/encuestas/e3'), { ...encuesta, opciones: ['Voy'] })));
  await t('encuesta: firmada por otro no', no(setDoc(doc(beto, 'one_grupos/g1/encuestas/e4'), encuesta)));
  await t('encuesta: el de afuera no lee', no(getDoc(doc(caro, 'one_grupos/g1/encuestas/e1'))));
  await t('encuesta: voto', si(updateDoc(doc(beto, 'one_grupos/g1/encuestas/e1'), { 'votos.beto': 1 })));
  await t('encuesta: cambio mi voto', si(updateDoc(doc(beto, 'one_grupos/g1/encuestas/e1'), { 'votos.beto': 0 })));
  await t('encuesta: voto por otro no', no(updateDoc(doc(beto, 'one_grupos/g1/encuestas/e1'), { 'votos.ana': 1 })));
  await t('encuesta: opción que no existe no', no(updateDoc(doc(beto, 'one_grupos/g1/encuestas/e1'), { 'votos.beto': 5 })));
  await t('encuesta: cambiar la pregunta no', no(updateDoc(doc(beto, 'one_grupos/g1/encuestas/e1'), { pregunta: 'Otra' })));
  await t('encuesta: el de afuera no vota', no(updateDoc(doc(caro, 'one_grupos/g1/encuestas/e1'), { 'votos.caro': 0 })));
  await t('no meto a otro invitado', no(updateDoc(doc(beto, 'one_grupos/g1'), { 'miembros.caro': 'Caro', ids: ['ana', 'beto', 'caro'], 'invitados.caro': deleteField(), invitadosIds: [] })));
  await t('rechazo la invitación', si(updateDoc(doc(caro, 'one_grupos/g1'), { 'invitados.caro': deleteField(), invitadosIds: [] })));
  await t('el dueño invita', si(updateDoc(doc(ana, 'one_grupos/g1'), { 'invitados.caro': 'Caro', invitadosIds: ['caro'] })));
  await t('el dueño retira la invitación', si(updateDoc(doc(ana, 'one_grupos/g1'), { 'invitados.caro': deleteField(), invitadosIds: [] })));
  await t('integrante lee el grupo', si(getDoc(doc(beto, 'one_grupos/g1'))));
  await t('ajeno no lee el grupo', no(getDoc(doc(caro, 'one_grupos/g1'))));
  await t('mis grupos', si(getDocs(query(collection(beto, 'one_grupos'), where('ids', 'array-contains', 'beto')))));
  await t('chat del grupo', si(setDoc(doc(beto, 'one_grupos/g1/mensajes/m1'), { autorId: 'beto', autorNombre: 'Beto', texto: 'hola', fecha: Math.floor(Date.now() / 1000) })));
  await t('ajeno no escribe en el grupo', no(setDoc(doc(caro, 'one_grupos/g1/mensajes/m2'), { autorId: 'caro', autorNombre: 'Caro', texto: 'hola', fecha: Math.floor(Date.now() / 1000) })));
  await t('partido del grupo', si(setDoc(doc(ana, 'one_partidos/pg'), { ...partido, grupoId: 'g1' })));
  await t('integrante pide lugar', si(setDoc(doc(beto, 'one_solicitudes/pg_beto'), { partidoId: 'pg', organizadorId: 'ana', jugadorId: 'beto', jugadorNombre: 'Beto', posicion: 'ala', estado: 'pendiente' })));
  await t('ajeno no pide lugar', no(setDoc(doc(caro, 'one_solicitudes/pg_caro'), { partidoId: 'pg', organizadorId: 'ana', jugadorId: 'caro', jugadorNombre: 'Caro', posicion: 'ala', estado: 'pendiente' })));
  await t('el dueño no se saca a otro como si se fuera', no(updateDoc(doc(caro, 'one_grupos/g1'), { 'miembros.beto': deleteField(), ids: ['ana'] })));
  await t('me voy del grupo', si(updateDoc(doc(beto, 'one_grupos/g1'), { 'miembros.beto': deleteField(), ids: ['ana'] })));

  const voto = (quien, a, partidoId = 'jugado') => setDoc(doc(db(quien), `one_votos/${partidoId}_${quien}`), { partidoId, votante: quien, elegido: a });
  await t('voto a la figura', si(voto('beto', 'caro')));
  await t('cambio mi voto', si(voto('beto', 'ana')));
  await t('no me voto a mí', no(voto('caro', 'caro')));
  await t('no voto a alguien que no jugó', no(voto('caro', 'dani')));
  await t('no voto antes del partido', no(voto('beto', 'ana', 'futuro')));
  await t('no voto después de 7 días', no(voto('beto', 'ana', 'viejo')));
  await t('no voto sin haber jugado', no(voto('dani', 'beto')));

  // Calificaciones: entre los que jugaron, una vez, hasta 48 h, anónimas.
  const notas = { ataque: 14, defensa: 12, pase: 16, fisico: 11, actitud: 20 };
  const califico = (quien, a, extra = {}, partidoId = 'jugado') => setDoc(doc(db(quien), `one_calificaciones/${partidoId}_${quien}_${a}`), { partidoId, votante: quien, elegido: a, fecha: Date.now() / 1000, ...notas, ...extra });
  await t('califico a un compañero', si(califico('beto', 'caro', { etiquetas: ['Crack', 'Re buena onda'] })));
  await t('no califico dos veces', no(califico('beto', 'caro')));
  await t('no me califico a mí', no(califico('caro', 'caro')));
  await t('nota fuera de rango', no(califico('caro', 'beto', { ataque: 21 })));
  await t('nota con decimales', no(califico('caro', 'beto', { ataque: 7.5 })));
  await t('etiqueta inventada', no(califico('caro', 'beto', { etiquetas: ['Malo'] })));
  await t('no califico a quien no jugó', no(califico('caro', 'dani')));
  await t('no califico sin haber jugado', no(califico('dani', 'beto')));
  await t('no califico antes del partido', no(califico('beto', 'ana', {}, 'futuro')));
  await t('no califico pasado el plazo', no(califico('beto', 'ana', {}, 'viejo')));
  await t('leo lo que puse', si(getDoc(doc(db('beto'), 'one_calificaciones/jugado_beto_caro'))));
  await t('el calificado no ve quién lo calificó', no(getDoc(doc(db('caro'), 'one_calificaciones/jugado_beto_caro'))));
  await t('leer promedios', si(getDoc(doc(db('ana'), 'one_notas/caro'))));
  await t('nadie escribe promedios', no(setDoc(doc(db('caro'), 'one_notas/caro'), { cantidad: 99 })));
}

// --- Lugar guardado, desafío vs y resultado validado.
{
  const base = { formato: 5, direccion: 'Cancha', zona: 'Palermo', latitud: -34.58, longitud: -58.43, organizadorId: 'ana', organizadorNombre: 'Ana', cupos: { ala: 2, arquero: 1 }, cancelado: false, puestoOrganizador: 'arquero' };
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_partidos/guardado'), { ...base, fecha: ahora + 86400, aceptados: {}, reservados: { caro: 'ala' }, invitados: { beto: 'ala' } });
    await setDoc(doc(c.firestore(), 'one_partidos/otro'), { ...base, organizadorId: 'beto', organizadorNombre: 'Beto', fecha: ahora + 86400, aceptados: {} });
    await setDoc(doc(c.firestore(), 'one_partidos/hecho'), { ...base, fecha: ahora - 7200, aceptados: { beto: 'ala', caro: 'ala' } });
  });
  const sumarme = (quien, puesto, partidoId = 'guardado') => {
    const f = db(quien);
    const lote = writeBatch(f);
    lote.set(doc(f, `one_solicitudes/${partidoId}_${quien}`), { partidoId, organizadorId: 'ana', jugadorId: quien, jugadorNombre: quien[0].toUpperCase() + quien.slice(1), posicion: puesto, estado: 'aceptada' });
    lote.update(doc(f, `one_partidos/${partidoId}`), { [`aceptados.${quien}`]: puesto });
    return lote.commit();
  };
  await t('amigo con lugar guardado se suma', si(sumarme('caro', 'ala')));
  await t('invitado se suma', si(sumarme('beto', 'ala')));
  await t('sin lugar guardado no se suma directo', no(sumarme('dani', 'ala')));
  await t('no se suma en otro puesto', no(sumarme('dani', 'arquero')));
  await t('organizador desafía a otro partido', si(updateDoc(doc(ana, 'one_partidos/guardado'), { vsId: 'otro', equipo: 'Los Pibes' })));
  await t('otro no enlaza mi partido', no(updateDoc(doc(beto, 'one_partidos/guardado'), { vsId: 'x', equipo: 'X' })));

  const resultado = { golesA: 5, golesB: 3, goles: { beto: 2 }, comentario: 'Golazo', version: 1 };
  await t('organizador carga el resultado', si(setDoc(doc(ana, 'one_resultados/hecho'), resultado)));
  await t('jugador no carga el resultado', no(setDoc(doc(beto, 'one_resultados/hecho'), { ...resultado, version: 2 })));
  await t('no se carga antes de jugar', no(setDoc(doc(ana, 'one_resultados/guardado'), resultado)));
  await t('jugador valida', si(setDoc(doc(beto, 'one_resultados/hecho/validaciones/beto'), { deAcuerdo: true, version: 1 })));
  await t('no valida por otro', no(setDoc(doc(beto, 'one_resultados/hecho/validaciones/caro'), { deAcuerdo: true, version: 1 })));
  await t('quien no jugó no valida', no(setDoc(doc(dani(), 'one_resultados/hecho/validaciones/dani'), { deAcuerdo: true, version: 1 })));
  await t('organizador no se valida solo', no(setDoc(doc(ana, 'one_resultados/hecho/validaciones/ana'), { deAcuerdo: true, version: 1 })));
  await t('corregir sube la versión', si(setDoc(doc(ana, 'one_resultados/hecho'), { ...resultado, golesA: 6, version: 2 })));
  await t('no se corrige sin subir la versión', no(setDoc(doc(ana, 'one_resultados/hecho'), { ...resultado, golesA: 9, version: 2 })));
  await t('validar una versión vieja no sirve', no(setDoc(doc(caro, 'one_resultados/hecho/validaciones/caro'), { deAcuerdo: true, version: 1 })));
  await t('jugador lee el resultado', si(getDoc(doc(caro, 'one_resultados/hecho'))));
  await t('ajeno no lee el resultado', no(getDoc(doc(dani(), 'one_resultados/hecho'))));
}

// --- Privados y de grupo: solo los ven quien organiza, los que juegan y los de "visibles".
{
  const ahoraP = Math.floor(Date.now() / 1000);
  await env.withSecurityRulesDisabled(async (c) => {
    const base = { formato: 5, direccion: 'X', zona: '', latitud: -34.6, longitud: -58.4, fecha: ahoraP + 3600, organizadorId: 'ana', organizadorNombre: 'Ana', cupos: { ala: 1 }, aceptados: { caro: 'ala' }, cancelado: false };
    await setDoc(doc(c.firestore(), 'one_partidos/priv'), { ...base, privado: true, grupoId: '', visibles: ['beto'] });
    await setDoc(doc(c.firestore(), 'one_partidos/pub'), { ...base, privado: false, grupoId: '' });
  });
  const zoe = env.authenticatedContext('zoe', { firebase: { sign_in_provider: 'google.com' } }).firestore();
  await t('privado: lo ve un amigo de visibles', si(getDoc(doc(beto, 'one_partidos/priv'))));
  await t('privado: lo ve quien juega', si(getDoc(doc(caro, 'one_partidos/priv'))));
  await t('privado: lo ve quien organiza', si(getDoc(doc(ana, 'one_partidos/priv'))));
  await t('privado: un ajeno no lo ve', no(getDoc(doc(zoe, 'one_partidos/priv'))));
  await t('privado: un ajeno no lista todo', no(getDocs(query(collection(zoe, 'one_partidos'), where('fecha', '>', ahoraP)))));
  await t('abierto: cualquiera lo ve', si(getDoc(doc(zoe, 'one_partidos/pub'))));
  await t('lista de abiertos', si(getDocs(query(collection(zoe, 'one_partidos'), where('privado', '==', false), where('grupoId', '==', ''), where('fecha', '>', ahoraP)))));
  await t('lista de los que me dejan ver', si(getDocs(query(collection(beto, 'one_partidos'), where('visibles', 'array-contains', 'beto'), where('fecha', '>', ahoraP)))));
  await t('lista de los que organizo', si(getDocs(query(collection(ana, 'one_partidos'), where('organizadorId', '==', 'ana')))));
  await t('lista de los que juego', si(getDocs(query(collection(caro, 'one_partidos'), where('aceptados.caro', '>', '')))));
}

// --- Versión 19: mirar sin cuenta, nivel, alias, lista de espera y problemas.
{
  const anon = env.authenticatedContext('anon1', { firebase: { sign_in_provider: 'anonymous' } }).firestore();
  const base = { formato: 5, direccion: 'Cancha', zona: 'Palermo', latitud: -34.58, longitud: -58.43, organizadorId: 'ana', organizadorNombre: 'Ana', cupos: { ala: 2 }, aceptados: {}, cancelado: false, fecha: ahora + 86400 };
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_partidos/publico'), { ...base, privado: false, grupoId: '' });
    await setDoc(doc(c.firestore(), 'one_partidos/privado1'), { ...base, privado: true, grupoId: '' });
    await setDoc(doc(c.firestore(), 'one_partidos/degrupo'), { ...base, privado: false, grupoId: 'g1' });
  });
  await t('sin cuenta: ve un partido público', si(getDoc(doc(anon, 'one_partidos/publico'))));
  await t('sin cuenta: no ve uno privado', no(getDoc(doc(anon, 'one_partidos/privado1'))));
  await t('sin cuenta: no ve uno de grupo', no(getDoc(doc(anon, 'one_partidos/degrupo'))));
  await t('sin cuenta: lista los públicos de la zona', si(getDocs(query(collection(anon, 'one_partidos'), where('latitud', '>', -35), where('latitud', '<', -34), where('fecha', '>', ahora - 86400), where('privado', '==', false), where('grupoId', '==', '')))));
  await t('sin cuenta: no lista sin filtrar', no(getDocs(query(collection(anon, 'one_partidos'), where('latitud', '>', -35), where('latitud', '<', -34)))));
  await t('sin cuenta: no lee perfiles', no(getDoc(doc(anon, 'one_perfiles/ana'))));
  await t('sin cuenta: no crea partidos', no(setDoc(doc(anon, 'one_partidos/anonp'), { ...base, organizadorId: 'anon1' })));
  await t('sin cuenta: no pide lugar', no(setDoc(doc(anon, 'one_solicitudes/publico_anon1'), { partidoId: 'publico', organizadorId: 'ana', jugadorId: 'anon1', jugadorNombre: 'X', posicion: 'ala', estado: 'pendiente' })));
  await t('sin cuenta: no guarda perfil', no(setDoc(doc(anon, 'one_perfiles/anon1'), perfil)));
  await t('sin cuenta: no lee el chat', no(getDocs(collection(anon, 'one_partidos/publico/mensajes'))));
  await t('con cuenta: no ve el privado ajeno', no(getDoc(doc(beto, 'one_partidos/privado1'))));

  // Nivel, quiénes juegan, alias y lista de espera automática al crear y editar.
  const conNivel = { ...partido, nivel: 'competitivo', tipo: 'femenino', alias: 'ana.futbol.mp', esperaAutomatica: true };
  await t('crear con nivel y alias', si(setDoc(doc(ana, 'one_partidos/connivel'), conNivel)));
  await t('nivel inventado', no(setDoc(doc(ana, 'one_partidos/connivel2'), { ...conNivel, nivel: 'pro' })));
  await t('tipo inventado', no(setDoc(doc(ana, 'one_partidos/connivel3'), { ...conNivel, tipo: 'veteranos' })));
  await t('alias muy largo', no(setDoc(doc(ana, 'one_partidos/connivel4'), { ...conNivel, alias: 'x'.repeat(61) })));
  await t('espera que no es sí o no', no(setDoc(doc(ana, 'one_partidos/connivel5'), { ...conNivel, esperaAutomatica: 'si' })));
  await t('editar nivel y alias', si(updateDoc(doc(ana, 'one_partidos/connivel'), { nivel: 'tranqui', alias: 'otro.alias', esperaAutomatica: false })));
  await t('otro no cambia el alias', no(updateDoc(doc(beto, 'one_partidos/connivel'), { alias: 'robo.alias' })));

  // Partido gratis: solo en true y sin precio.
  await t('crear un partido gratis', si(setDoc(doc(ana, 'one_partidos/gratis1'), { ...conNivel, gratis: true })));
  await t('gratis en false no se guarda', no(setDoc(doc(ana, 'one_partidos/gratis2'), { ...conNivel, gratis: false })));
  await t('gratis con precio', no(setDoc(doc(ana, 'one_partidos/gratis3'), { ...conNivel, gratis: true, precio: 3000 })));
  await t('editar: deja de ser gratis', si(updateDoc(doc(ana, 'one_partidos/gratis1'), { gratis: deleteField(), precio: 2500 })));
  await t('editar: pasa a gratis', si(updateDoc(doc(ana, 'one_partidos/gratis1'), { gratis: true, precio: 0 })));
  await t('otro no lo hace gratis', no(updateDoc(doc(beto, 'one_partidos/connivel'), { gratis: true })));

  // Reemplazo pago: un entero positivo, solo quien organiza.
  await t('ofrecer pago al reemplazo', si(updateDoc(doc(ana, 'one_partidos/gratis1'), { pagoJugador: 3000 })));
  await t('pago al reemplazo en 0 no se guarda', no(updateDoc(doc(ana, 'one_partidos/gratis1'), { pagoJugador: 0 })));
  await t('pago al reemplazo con texto', no(updateDoc(doc(ana, 'one_partidos/gratis1'), { pagoJugador: '3000' })));
  await t('sacar el pago al reemplazo', si(updateDoc(doc(ana, 'one_partidos/gratis1'), { pagoJugador: deleteField() })));
  await t('otro no ofrece pago', no(updateDoc(doc(beto, 'one_partidos/connivel'), { pagoJugador: 3000 })));
  // Alquilar jugador: el pedido marcado solo vale si quien organiza ofrece pagar.
  await t('volver a ofrecer pago', si(updateDoc(doc(ana, 'one_partidos/gratis1'), { pagoJugador: 3000 })));
  const posAlquiler = 'ala';
  await t('pedir como alquilado', si(setDoc(doc(beto, 'one_solicitudes/gratis1_beto'), { partidoId: 'gratis1', organizadorId: 'ana', jugadorId: 'beto', jugadorNombre: 'Beto', posicion: posAlquiler, estado: 'pendiente', alquilado: true })));
  await t('alquilado en false no se guarda', no(setDoc(doc(caro, 'one_solicitudes/gratis1_caro'), { partidoId: 'gratis1', organizadorId: 'ana', jugadorId: 'caro', jugadorNombre: 'Caro', posicion: posAlquiler, estado: 'pendiente', alquilado: false })));
  await t('alias para cobrar en pedido de alquiler', si(setDoc(doc(caro, 'one_solicitudes/gratis1_caro'), { partidoId: 'gratis1', organizadorId: 'ana', jugadorId: 'caro', jugadorNombre: 'Caro', posicion: posAlquiler, estado: 'pendiente', alquilado: true, aliasCobro: 'caro.mp' })));
  await t('alias sin ser alquiler', no(setDoc(doc(daniDb, 'one_solicitudes/gratis1_dani'), { partidoId: 'gratis1', organizadorId: 'ana', jugadorId: 'dani', jugadorNombre: 'Dani', posicion: posAlquiler, estado: 'pendiente', aliasCobro: 'dani.mp' })));
  await t('alquilado sin pago ofrecido', no(setDoc(doc(caro, 'one_solicitudes/connivel_caro'), { partidoId: 'connivel', organizadorId: 'ana', jugadorId: 'caro', jugadorNombre: 'Caro', posicion: posAlquiler, estado: 'pendiente', alquilado: true })));

  // Problemas reportados desde Configurar.
  const problema = { autorId: 'beto', texto: 'No carga el mapa', version: 19, plataforma: 'android', sistema: 'Android 14', fecha: ahora };
  await t('reportar un problema', si(setDoc(doc(beto, 'one_problemas/p1'), problema)));
  await t('problema a nombre de otro', no(setDoc(doc(ana, 'one_problemas/p2'), problema)));
  await t('problema vacío', no(setDoc(doc(beto, 'one_problemas/p3'), { ...problema, texto: '' })));
  await t('problema muy largo', no(setDoc(doc(beto, 'one_problemas/p4'), { ...problema, texto: 'x'.repeat(1001) })));
  await t('problema de otra plataforma', no(setDoc(doc(beto, 'one_problemas/p5'), { ...problema, plataforma: 'web' })));
  await t('problema con campo extra', no(setDoc(doc(beto, 'one_problemas/p6'), { ...problema, mail: 'x' })));
  await t('nadie lee los problemas', no(getDoc(doc(beto, 'one_problemas/p1'))));
  await t('sin cuenta no reporta', no(setDoc(doc(anon, 'one_problemas/p7'), { ...problema, autorId: 'anon1' })));
}

// --- Versión 20: partido fijo, lugares guardados y los que se anotan por el link.
{
  const fijo = { ...partido, cupos: { ala: 2, arquero: 1 }, fijo: true };
  await t('crear un partido fijo', si(setDoc(doc(ana, 'one_partidos/fijo1'), fijo)));
  await t('fijo que no es sí o no', no(setDoc(doc(ana, 'one_partidos/fijo2'), { ...fijo, fijo: 'si' })));
  await t('la app no pone la raíz del fijo', no(setDoc(doc(ana, 'one_partidos/fijo3'), { ...fijo, fijoRaiz: 'x' })));
  await t('fijo cada 3 días, 4 veces', si(setDoc(doc(ana, 'one_partidos/fijo4'), { ...fijo, cadaDias: 3, vecesFijo: 4 })));
  await t('fijo una vez por mes', si(setDoc(doc(ana, 'one_partidos/fijo5'), { ...fijo, cadaDias: 30 })));
  await t('fijo cada 5 días no existe', no(setDoc(doc(ana, 'one_partidos/fijo6'), { ...fijo, cadaDias: 5 })));
  await t('fijo con 0 o 100 veces no', no(setDoc(doc(ana, 'one_partidos/fijo7'), { ...fijo, vecesFijo: 0 })));
  await t('fijo con 100 veces no', no(setDoc(doc(ana, 'one_partidos/fijo8'), { ...fijo, vecesFijo: 100 })));
  await t('la app no marca el aviso urgente', no(setDoc(doc(ana, 'one_partidos/fijo4'), { ...fijo, urgente: ahora })));
  await t('marcar urgente a mano', no(updateDoc(doc(ana, 'one_partidos/fijo1'), { urgente: ahora })));
  await t('otro no corta el fijo', no(updateDoc(doc(beto, 'one_partidos/fijo1'), { fijo: false })));
  await t('editar y sacarle lo fijo', si(updateDoc(doc(ana, 'one_partidos/fijo1'), { nota: 'Último', fijo: false })));
  await t('volver a hacerlo fijo', si(updateDoc(doc(ana, 'one_partidos/fijo1'), { fijo: true })));
  await t('cancelar', si(updateDoc(doc(ana, 'one_partidos/fijo1'), { cancelado: true })));
  await t('cortar el fijo ya cancelado', si(updateDoc(doc(ana, 'one_partidos/fijo1'), { fijo: false })));
  await t('cancelado no vuelve a ser fijo', no(updateDoc(doc(ana, 'one_partidos/fijo1'), { fijo: true })));
  // Los que arma el servidor traen la raíz y el aviso urgente: se siguen pudiendo editar.
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_partidos/f1_20261230'), { ...fijo, fijoRaiz: 'f1', urgente: ahora - 60, reservados: { beto: 'ala' } });
  });
  await t('editar el que armó el servidor', si(updateDoc(doc(ana, 'one_partidos/f1_20261230'), { nota: 'Llevar pechera' })));

  // Lugares guardados: de a uno, solo para gente sin la app, y en un puesto del partido.
  const f = doc(ana, 'one_partidos/f1_20261230');
  await t('guardar lugar a alguien sin la app', si(updateDoc(f, { reservados: { beto: 'ala', 'ext:Juan Pérez': 'arquero' } })));
  await t('guardar lugar a alguien con la app', no(updateDoc(f, { reservados: { beto: 'ala', 'ext:Juan Pérez': 'arquero', caro: 'ala' } })));
  await t('guardar en un puesto que no se busca', no(updateDoc(f, { reservados: { beto: 'ala', 'ext:Juan Pérez': 'arquero', 'ext:Pedro': 'pivot' } })));
  await t('guardar dos de una', no(updateDoc(f, { reservados: { beto: 'ala', 'ext:Juan Pérez': 'arquero', 'ext:Pedro': 'ala', 'ext:Luis': 'ala' } })));
  await t('cambiar el puesto guardado', no(updateDoc(f, { reservados: { beto: 'arquero', 'ext:Juan Pérez': 'arquero' } })));
  await t('otro no guarda lugares', no(updateDoc(doc(beto, 'one_partidos/f1_20261230'), { reservados: { beto: 'ala', 'ext:Juan Pérez': 'arquero', 'ext:Pedro': 'ala' } })));
  await t('liberar un lugar guardado', si(updateDoc(f, { reservados: { 'ext:Juan Pérez': 'arquero' } })));
  await t('el guardado no se libera solo', no(updateDoc(doc(beto, 'one_partidos/f1_20261230'), { reservados: {} })));

  // Los que se anotaron por el link: los escribe el servidor; quien organiza los lee y los borra.
  const anotado = { partidoId: 'f1_20261230', organizadorId: 'ana', nombre: 'Pedro', posicion: 'ala', fecha: ahora };
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_anotados_web/f1_20261230_pedro'), anotado);
    await setDoc(doc(c.firestore(), 'one_anotados_web/f1_20261230_luis'), { ...anotado, nombre: 'Luis' });
  });
  await t('quien organiza ve los anotados por el link', si(getDocs(query(collection(ana, 'one_anotados_web'), where('organizadorId', '==', 'ana')))));
  await t('otro no ve los anotados', no(getDoc(doc(beto, 'one_anotados_web/f1_20261230_pedro'))));
  await t('no se listan los de otros', no(getDocs(collection(beto, 'one_anotados_web'))));
  await t('la app no crea anotados', no(setDoc(doc(beto, 'one_anotados_web/f1_20261230_beto'), { ...anotado, nombre: 'Beto' })));
  await t('la app no cambia anotados', no(updateDoc(doc(ana, 'one_anotados_web/f1_20261230_pedro'), { nombre: 'Otro' })));
  await t('otro no borra anotados', no(deleteDoc(doc(beto, 'one_anotados_web/f1_20261230_pedro'))));
  const aceptar = writeBatch(ana);
  aceptar.update(f, { reservados: { 'ext:Juan Pérez': 'arquero', 'ext:Pedro': 'ala' } });
  aceptar.delete(doc(ana, 'one_anotados_web/f1_20261230_pedro'));
  await t('aceptar al que se anotó por el link', si(aceptar.commit()));
  await t('rechazar al que se anotó por el link', si(deleteDoc(doc(ana, 'one_anotados_web/f1_20261230_luis'))));
  const anon = env.authenticatedContext('anon2', { firebase: { sign_in_provider: 'anonymous' } }).firestore();
  await t('sin cuenta no ve anotados', no(getDocs(query(collection(anon, 'one_anotados_web'), where('organizadorId', '==', 'anon2')))));
}

// "Buscar jugadores": aparecer, invitar con límite diario y sumarse.
{
  const gabi = db('gabi'), hugo = db('hugo');
  const disponible = { celda: '2349_2132', puestos: ['arquero'], desde: ahora };
  await t('aparezco en buscar jugadores', si(setDoc(doc(gabi, 'one_disponibles/gabi'), disponible)));
  await t('no aparezco por otro', no(setDoc(doc(gabi, 'one_disponibles/hugo'), disponible)));
  await t('disponible sin ubicación exacta', no(setDoc(doc(gabi, 'one_disponibles/gabi'), { ...disponible, latitud: -34.5 })));
  await t('disponible con más de 3 puestos', no(setDoc(doc(gabi, 'one_disponibles/gabi'), { ...disponible, puestos: ['a', 'b', 'c', 'd'] })));
  await t('cualquiera con cuenta ve los disponibles', si(getDocs(collection(beto, 'one_disponibles'))));
  await t('sin cuenta no los ve', no(getDocs(collection(nadie, 'one_disponibles'))));
  await env.withSecurityRulesDisabled(async (c) => {
    const f = c.firestore();
    await setDoc(doc(f, 'one_disponibles/hugo'), disponible);
    await setDoc(doc(f, 'one_privados/hugo'), { amigos: {}, bloqueados: { ana: 'Ana' } });
    for (const id of ['pc1', 'pc2', 'pc3', 'pc4', 'pcp']) {
      await setDoc(doc(f, 'one_partidos/' + id), { organizadorId: 'ana', organizadorNombre: 'Ana', direccion: 'Cancha', fecha: ahora + 86400, cupos: { arquero: 1, ala: 2 }, aceptados: {}, cancelado: false, privado: id === 'pcp', grupoId: '', invitados: {} });
    }
  });
  const hoy = 'gabi_' + Math.floor(Date.now() / 86400000);
  const invitar = (quien, partido, jugador, cuenta, puesto = 'arquero', limiteId = null) => {
    const lote = writeBatch(quien);
    lote.update(doc(quien, 'one_partidos/' + partido), { ['invitados.' + jugador]: puesto, ultimoInvitado: jugador });
    lote.set(doc(quien, 'one_limite_invitaciones/' + (limiteId ?? jugador + '_' + Math.floor(Date.now() / 86400000))), { cuenta, partidoId: partido, jugadorId: jugador });
    return lote.commit();
  };
  await t('invito sin contador no', no(updateDoc(doc(ana, 'one_partidos/pc1'), { 'invitados.gabi': 'arquero', ultimoInvitado: 'gabi' })));
  await t('invito a uno que aparece', si(invitar(ana, 'pc1', 'gabi', 1)));
  await t('invito a uno que no aparece', no(invitar(ana, 'pc2', 'caro', 1)));
  await t('invito a uno que me bloqueó', no(invitar(ana, 'pc2', 'hugo', 1)));
  await t('invito en partido ajeno', no(invitar(beto, 'pc2', 'gabi', 2)));
  await t('invito a un puesto que no existe', no(invitar(ana, 'pc2', 'gabi', 2, 'delantero')));
  await t('invito en partido privado', no(invitar(ana, 'pcp', 'gabi', 2)));
  await t('el contador no salta', no(invitar(ana, 'pc2', 'gabi', 3)));
  await t('contador de otro día no', no(invitar(ana, 'pc2', 'gabi', 1, 'arquero', 'gabi_1')));
  await t('segunda invitación del día', si(invitar(ana, 'pc2', 'gabi', 2)));
  await t('tercera invitación del día', si(invitar(ana, 'pc3', 'gabi', 3)));
  await t('cuarta invitación del día no', no(invitar(ana, 'pc4', 'gabi', 4)));
  await t('nadie lee el contador', no(getDoc(doc(ana, 'one_limite_invitaciones/' + hoy))));
  const sumarme = () => {
    const lote = writeBatch(gabi);
    lote.set(doc(gabi, 'one_solicitudes/pc1_gabi'), { partidoId: 'pc1', organizadorId: 'ana', jugadorId: 'gabi', jugadorNombre: 'Gabi', posicion: 'arquero', estado: 'aceptada' });
    lote.update(doc(gabi, 'one_partidos/pc1'), { 'aceptados.gabi': 'arquero' });
    return lote.commit();
  };
  await env.withSecurityRulesDisabled(async (c) => setDoc(doc(c.firestore(), 'one_perfiles/gabi'), { ...perfil, nombre: 'Gabi' }));
  await t('el invitado se suma solo', si(sumarme()));
}

// Votación de día y hora en un grupo.
{
  await env.withSecurityRulesDisabled(async (c) => {
    const f = c.firestore();
    await setDoc(doc(f, 'one_perfiles/vota'), { ...perfil, nombre: 'Vota' });
    await setDoc(doc(f, 'one_grupos/gv'), { nombre: 'G', duenoId: 'vota', ids: ['vota'], miembros: { vota: 'Vota' } });
  });
  const vota = db('vota');
  const base = { autorId: 'vota', autorNombre: 'Vota', pregunta: '¿Qué día jugamos?', opciones: ['jue · 21:00', 'vie · 21:00'], votos: {}, fecha: ahora };
  await t('votación de horario', si(setDoc(doc(vota, 'one_grupos/gv/encuestas/h1'), { ...base, horarios: [ahora + 86400, ahora + 172800] })));
  await t('horario en el pasado no', no(setDoc(doc(vota, 'one_grupos/gv/encuestas/h2'), { ...base, horarios: [ahora - 60, ahora + 172800] })));
  await t('horarios que no coinciden con las opciones no', no(setDoc(doc(vota, 'one_grupos/gv/encuestas/h3'), { ...base, horarios: [ahora + 86400] })));
  await t('horario que no es número no', no(setDoc(doc(vota, 'one_grupos/gv/encuestas/h4'), { ...base, horarios: ['mañana', ahora + 172800] })));
  await t('encuesta común sigue andando', si(setDoc(doc(vota, 'one_grupos/gv/encuestas/h5'), base)));
  await t('votar un horario', si(updateDoc(doc(vota, 'one_grupos/gv/encuestas/h1'), { 'votos.vota': 1 })));
  // Vencimiento y cierre.
  await env.withSecurityRulesDisabled(async (c) => {
    const f = c.firestore();
    await setDoc(doc(f, 'one_grupos/gv'), { nombre: 'G', duenoId: 'vota', ids: ['vota', 'beto'], miembros: { vota: 'Vota', beto: 'Beto' } });
    await setDoc(doc(f, 'one_grupos/gv/encuestas/v1'), { ...base, horarios: [ahora - 3600, ahora + 86400] });
  });
  await t('horario que ya pasó no se vota', no(updateDoc(doc(beto, 'one_grupos/gv/encuestas/v1'), { 'votos.beto': 0 })));
  await t('horario que viene sí', si(updateDoc(doc(beto, 'one_grupos/gv/encuestas/v1'), { 'votos.beto': 1 })));
  await t('otro no la cierra', no(updateDoc(doc(beto, 'one_grupos/gv/encuestas/h5'), { cerrada: true })));
  await t('quien la creó la cierra', si(updateDoc(doc(vota, 'one_grupos/gv/encuestas/h5'), { cerrada: true })));
  await t('cerrar y votar a la vez no', no(updateDoc(doc(vota, 'one_grupos/gv/encuestas/h1'), { cerrada: true, 'votos.vota': 0 })));
  await t('cerrada no se vota', no(updateDoc(doc(beto, 'one_grupos/gv/encuestas/h5'), { 'votos.beto': 0 })));
  await t('no se reabre', no(updateDoc(doc(vota, 'one_grupos/gv/encuestas/h5'), { cerrada: false })));
}

// Feed de amigos.
{
  await env.withSecurityRulesDisabled(async (c) => {
    const f = c.firestore();
    await setDoc(doc(f, 'one_perfiles/feli'), { ...perfil, nombre: 'Feli' });
    await setDoc(doc(f, 'one_privados/feli'), { amigos: { gus: 'Gus' }, bloqueados: {} });
  });
  const feli = db('feli'), gus = db('gus'), extra = db('extra');
  const act = { autorId: 'feli', autorNombre: 'Feli', tipo: 'partido', texto: 'armó un partido', partidoId: 'p1', fecha: ahora, para: ['gus'], reacciones: {} };
  await t('cuento algo a mis amigos', si(setDoc(doc(feli, 'one_actividad/a1'), act)));
  await t('no se lo cuento a quien no es mi amigo', no(setDoc(doc(feli, 'one_actividad/a2'), { ...act, para: ['gus', 'extra'] })));
  await t('no escribo a nombre de otro', no(setDoc(doc(gus, 'one_actividad/a3'), { ...act, para: ['feli'] })));
  await t('tipo inventado no', no(setDoc(doc(feli, 'one_actividad/a4'), { ...act, tipo: 'spam' })));
  await t('mi amigo lo lee', si(getDoc(doc(gus, 'one_actividad/a1'))));
  await t('otro no lo lee', no(getDoc(doc(extra, 'one_actividad/a1'))));
  await t('mi amigo trae su feed', si(getDocs(query(collection(gus, 'one_actividad'), where('para', 'array-contains', 'gus')))));
  await t('mi amigo reacciona', si(updateDoc(doc(gus, 'one_actividad/a1'), { 'reacciones.gus': '🔥' })));
  await t('no reacciona por otro', no(updateDoc(doc(gus, 'one_actividad/a1'), { 'reacciones.feli': '🔥' })));
  await t('no cambia el texto', no(updateDoc(doc(gus, 'one_actividad/a1'), { texto: 'otra cosa' })));
  await t('otro no lo borra', no(deleteDoc(doc(gus, 'one_actividad/a1'))));
  await t('lo borro yo', si(deleteDoc(doc(feli, 'one_actividad/a1'))));
}

// Fotos del partido.
{
  await env.withSecurityRulesDisabled(async (c) => {
    const f = c.firestore();
    await setDoc(doc(f, 'one_partidos/pf'), { organizadorId: 'ana', organizadorNombre: 'Ana', direccion: 'Cancha', fecha: ahora - 3600, cupos: { ala: 2 }, aceptados: { beto: 'ala' }, cancelado: false, privado: false, grupoId: '' });
    await setDoc(doc(f, 'one_partidos/pf/fotos/beto_1'), { autorId: 'beto', autorNombre: 'Beto', fecha: ahora, reportes: [] });
    await setDoc(doc(f, 'one_fotos_partido/beto_1'), { datos: 'x', partidoId: 'pf', fecha: ahora });
  });
  await t('el que jugó ve las fotos', si(getDocs(collection(beto, 'one_partidos/pf/fotos'))));
  await t('el organizador ve las fotos', si(getDocs(collection(ana, 'one_partidos/pf/fotos'))));
  await t('el que no jugó no las ve', no(getDocs(collection(caro, 'one_partidos/pf/fotos'))));
  await t('la app no sube fotos directo', no(setDoc(doc(beto, 'one_partidos/pf/fotos/beto_2'), { autorId: 'beto', autorNombre: 'Beto', fecha: ahora, reportes: [] })));
  await t('nadie lee los bytes', no(getDoc(doc(beto, 'one_fotos_partido/beto_1'))));
  await t('reporto una foto', si(updateDoc(doc(ana, 'one_partidos/pf/fotos/beto_1'), { reportes: ['ana'] })));
  await t('no reporto por otro', no(updateDoc(doc(beto, 'one_partidos/pf/fotos/beto_1'), { reportes: ['ana', 'caro'] })));
  await t('no borro reportes', no(updateDoc(doc(beto, 'one_partidos/pf/fotos/beto_1'), { reportes: [] })));
  await t('el que no jugó no reporta', no(updateDoc(doc(caro, 'one_partidos/pf/fotos/beto_1'), { reportes: ['ana', 'caro'] })));
}

// Datos de canchas (spec 015).
{
  const t0 = Math.floor(Date.now() / 1000);
  const cargar = (quien, cancha, datos, cuando = t0) => {
    const l = writeBatch(quien);
    l.set(doc(quien, `one_canchas_datos/${cancha}`), { nombre: 'La Canchita', telefono: '1155554444', precioHora: 30000, actualizado: cuando, ...datos });
    l.set(doc(quien, `one_canchas_datos/${cancha}/sugerencias/${datos.porUid}`), { cuando });
    return l.commit();
  };
  await t('cargo teléfono y precio', si(cargar(ana, 'la-canchita', { porUid: 'ana' })));
  await t('cualquiera los lee', si(getDoc(doc(caro, 'one_canchas_datos/la-canchita'))));
  await t('sin cuenta no los lee', no(getDoc(doc(nadie, 'one_canchas_datos/la-canchita'))));
  await t('no cargo dos veces en la semana', no(cargar(ana, 'la-canchita', { porUid: 'ana', precioHora: 1 }, t0 + 1)));
  await t('otro corrige el precio', si(cargar(beto, 'la-canchita', { porUid: 'beto', precioHora: 35000 })));
  await t('no cargo a nombre de otro', no(cargar(caro, 'la-canchita', { porUid: 'beto' })));
  await t('teléfono raro no', no(cargar(caro, 'otra', { porUid: 'caro', telefono: '11-5555' })));
  await t('precio negativo no', no(cargar(caro, 'otra', { porUid: 'caro', precioHora: -5 })));
  await t('vacío no', no(cargar(caro, 'otra', { porUid: 'caro', telefono: '', precioHora: 0 })));
  await t('id raro no', no(cargar(caro, 'Otra Cancha', { porUid: 'caro' })));
  await t('sin marcar la semana no', no(setDoc(doc(caro, 'one_canchas_datos/otra'), { nombre: 'Otra', telefono: '', precioHora: 20000, actualizado: t0, porUid: 'caro' })));
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'one_canchas_datos/la-canchita/sugerencias/caro'), { cuando: t0 - 8 * 86400 });
  });
  await t('pasada la semana cargo de nuevo', si(cargar(caro, 'la-canchita', { porUid: 'caro', precioHora: 36000 })));
  await t('no veo la marca de otro', no(getDoc(doc(ana, 'one_canchas_datos/la-canchita/sugerencias/caro'))));
  await t('un usuario no borra datos', no(deleteDoc(doc(beto, 'one_canchas_datos/la-canchita'))));
  await t('el admin borra datos malos', si(deleteDoc(doc(ana, 'one_canchas_datos/la-canchita'))));
}

console.log(`${bien} de ${bien + mal} bien`);
await env.cleanup();
process.exit(mal ? 1 : 0);
