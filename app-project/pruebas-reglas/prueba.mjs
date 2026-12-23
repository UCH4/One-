// Pruebas de firestore.rules contra el emulador local. Nunca tocan los datos reales.
// Uso: npm test (levanta el emulador, corre esto y lo apaga).
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { doc, setDoc, getDoc, getDocs, updateDoc, deleteDoc, deleteField, collection, writeBatch } from 'firebase/firestore';

const env = await initializeTestEnvironment({ projectId: 'demo-reglas', firestore: { rules: readFileSync(process.argv[2] ?? '../firestore.rules', 'utf8') } });
let bien = 0, mal = 0;
async function t(nombre, promesa) {
  try { await promesa; bien++; } catch (e) { mal++; console.log('FALLA', nombre, e.message.split('\n')[0]); }
}
const si = (p) => assertSucceeds(p), no = (p) => assertFails(p);
const db = (uid) => env.authenticatedContext(uid).firestore();
const ana = db('ana'), beto = db('beto'), caro = db('caro'), nadie = env.unauthenticatedContext().firestore();
const ahora = Date.now() / 1000;

// --- Perfiles
const perfil = { nombre: 'Ana', puestos: { '5': 'ala' }, zona: 'Palermo', latitud: -34.58, longitud: -58.43, radioKm: 5, appMapas: 'sistema', presentacion: '' };
await t('perfil propio', si(setDoc(doc(ana, 'one_perfiles/ana'), perfil)));
await t('perfil ajeno', no(setDoc(doc(ana, 'one_perfiles/beto'), perfil)));
await t('perfil con amigos', si(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, amigos: ['beto', 'caro'] })));
await t('amigos no lista', no(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, amigos: 'beto' })));
await t('demasiados amigos', no(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, amigos: Array.from({ length: 301 }, (_, i) => 'u' + i) })));
await t('campo extra', no(setDoc(doc(ana, 'one_perfiles/ana'), { ...perfil, email: 'a@b.c' })));
await t('perfil sin cuenta', no(getDoc(doc(nadie, 'one_perfiles/ana'))));
await t('leer perfiles', si(getDocs(collection(beto, 'one_perfiles'))));
await setDoc(doc(beto, 'one_perfiles/beto'), { ...perfil, nombre: 'Beto' });

// --- Partidos (lo esencial)
const partido = { formato: 5, direccion: 'Cancha', zona: 'Palermo', latitud: -34.58, longitud: -58.43, fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', cupos: { ala: 1 }, aceptados: {}, cancelado: false };
await t('crear partido', si(setDoc(doc(ana, 'one_partidos/p'), partido)));
await t('partido a nombre de otro', no(setDoc(doc(beto, 'one_partidos/q'), partido)));
await t('anotar sin pedido', no(updateDoc(doc(ana, 'one_partidos/p'), { 'aceptados.beto': 'ala' })));
await t('pedir lugar', si(setDoc(doc(beto, 'one_solicitudes/p_beto'), { partidoId: 'p', organizadorId: 'ana', jugadorId: 'beto', jugadorNombre: 'Beto', posicion: 'ala', estado: 'pendiente' })));
const b = writeBatch(ana); b.update(doc(ana, 'one_solicitudes/p_beto'), { estado: 'aceptada' }); b.update(doc(ana, 'one_partidos/p'), { 'aceptados.beto': 'ala' });
await t('aceptar', si(b.commit()));
await t('vieja cerrada', no(getDocs(collection(ana, 'Jugadores'))));

// --- Torneos
const torneo = { nombre: 'Copa', formato: 5, zona: 'Palermo', latitud: -34.58, longitud: -58.43, fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', maxEquipos: 4, estado: 'inscripcion', partidos: {} };
await t('crear torneo', si(setDoc(doc(ana, 'one_torneos/t'), torneo)));
await t('torneo a nombre de otro', no(setDoc(doc(beto, 'one_torneos/x'), torneo)));
await t('torneo jugando de entrada', no(setDoc(doc(ana, 'one_torneos/x'), { ...torneo, estado: 'jugando' })));
await t('torneo de 20 equipos', no(setDoc(doc(ana, 'one_torneos/x'), { ...torneo, maxEquipos: 20 })));
await t('torneo viejo', no(setDoc(doc(ana, 'one_torneos/x'), { ...torneo, fecha: 1 })));
await t('leer torneo sin cuenta', no(getDoc(doc(nadie, 'one_torneos/t'))));

// Equipo: se crea junto con el capitán anotado.
const eq = (yo, nombre) => { const l = writeBatch(yo.db); l.set(doc(yo.db, `one_torneos/t/equipos/${yo.id}`), { nombre }); l.set(doc(yo.db, `one_torneos/t/inscriptos/${yo.id}`), { nombre: yo.id, equipo: yo.id }); return l.commit(); };
await t('anotar equipo', si(eq({ db: beto, id: 'beto' }, 'Los Pibes')));
await t('equipo con id ajeno', no(setDoc(doc(caro, 'one_torneos/t/equipos/zoe'), { nombre: 'X' })));
await t('equipo sin capitán', no(setDoc(doc(caro, 'one_torneos/t/equipos/caro'), { nombre: 'X' })));
await t('sumarse a equipo', si(setDoc(doc(caro, 'one_torneos/t/inscriptos/caro'), { nombre: 'Caro', equipo: 'beto' })));
await t('anotar a otro', no(setDoc(doc(caro, 'one_torneos/t/inscriptos/zoe'), { nombre: 'Zoe', equipo: '' })));
await t('equipo inexistente', no(setDoc(doc(caro, 'one_torneos/t/inscriptos/caro'), { nombre: 'Caro', equipo: 'nada' })));
await t('pasar a suelto', si(setDoc(doc(caro, 'one_torneos/t/inscriptos/caro'), { nombre: 'Caro', equipo: '' })));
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
await t('jugador carga resultado', no(updateDoc(doc(beto, 'one_torneos/t'), { 'partidos.f1-1.golesLocal': 9 })));
await t('org cambia de dueño', no(updateDoc(doc(ana, 'one_torneos/t'), { organizadorId: 'beto' })));
await t('org termina', si(updateDoc(doc(ana, 'one_torneos/t'), { estado: 'terminado' })));
await t('terminado no cambia', no(updateDoc(doc(ana, 'one_torneos/t'), { estado: 'jugando' })));
await t('saca su nombre al borrar cuenta', si(updateDoc(doc(ana, 'one_torneos/t'), { organizadorNombre: 'Cuenta eliminada' })));
await t('borrar torneo', no(deleteDoc(doc(ana, 'one_torneos/t'))));

console.log(`${bien} de ${bien + mal} bien`);
await env.cleanup();
process.exit(mal ? 1 : 0);
