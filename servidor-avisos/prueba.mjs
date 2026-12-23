// Pruebas de qué se avisa y a quién, con una Firestore de mentira. Uso: node prueba.mjs
import assert from 'node:assert/strict';
import { armarAviso, cuando } from './src/avisos.js';
import { valor, campos } from './src/index.js';

const ahora = 1_800_000_000;
const docs = {
  'one_solicitudes/p_beto': { partidoId: 'p', organizadorId: 'ana', jugadorId: 'beto', jugadorNombre: 'Beto', posicion: 'ala', estado: 'pendiente' },
  'one_solicitudes/p_caro': { partidoId: 'p', organizadorId: 'ana', jugadorId: 'caro', jugadorNombre: 'Caro', posicion: 'arquero', estado: 'aceptada' },
  'one_partidos/p': { direccion: 'Cancha del Parque', fecha: ahora + 86400, organizadorId: 'ana', aceptados: { caro: 'arquero' }, cancelado: false },
  'one_partidos/p/mensajes/m1': { autorId: 'caro', autorNombre: 'Caro', texto: 'Llego 10 min antes', fecha: ahora - 5 },
  'one_partidos/p/mensajes/viejo': { autorId: 'caro', autorNombre: 'Caro', texto: 'Hola', fecha: ahora - 3600 },
  'one_charlas/ana_beto/mensajes/m3': { autorId: 'beto', autorNombre: 'Beto', texto: '¿Jugás el jueves?', fecha: ahora },
  'one_privados/ana': { amigos: { beto: 'Beto', caro: 'Caro' } },
  'one_partidos/pr': { direccion: 'Cancha 2', fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', aceptados: {}, cancelado: false, reservados: { beto: 'arquero' }, invitados: { caro: 'ala' } },
  'one_partidos/pg': { direccion: 'Cancha 3', fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', aceptados: {}, cancelado: false, grupoId: 'g1' },
  'one_grupos/g1': { nombre: 'Los del martes', duenoId: 'ana', ids: ['ana', 'dani'], miembros: { ana: 'Ana', dani: 'Dani' } },
  'one_grupos/g1/mensajes/mg': { autorId: 'dani', autorNombre: 'Dani', texto: '¿Quién trae pelota?', fecha: ahora },
  'one_partidos/mio': { direccion: 'Cancha 4', fecha: ahora + 86400, organizadorId: 'ana', equipo: 'Los Pibes', vsId: 'suyo', aceptados: {}, cancelado: false },
  'one_partidos/suyo': { direccion: 'Cancha 4', fecha: ahora + 86400, organizadorId: 'beto', equipo: 'Los del Barrio', vsId: '', aceptados: {}, cancelado: false },
  'one_torneos/t': { nombre: 'Copa', organizadorId: 'ana' },
  'one_torneos/t/invitaciones/beto_caro': { equipo: 'beto', jugador: 'caro', nombreEquipo: 'Los Pibes' },
  'one_torneos/t/mensajes/m2': { autorId: 'beto', autorNombre: 'Beto', texto: '¿Quién juega?', fecha: ahora },
};
const leer = async (camino) => docs[camino] ?? null;
const listar = async () => ['beto', 'caro'];
const aviso = (evento, uid) => armarAviso(evento, uid, leer, listar, ahora);

let bien = 0;
async function t(nombre, prueba) {
  try { await prueba(); bien++; } catch (e) { console.log('FALLA', nombre, e.message); process.exitCode = 1; }
}

await t('pedido avisa al organizador', async () => {
  const a = await aviso({ tipo: 'pedido', solicitudId: 'p_beto' }, 'beto');
  assert.deepEqual(a.para, ['ana']);
  assert.match(a.texto, /De ala en Cancha del Parque/);
});
await t('pedido ajeno no avisa', async () => assert.equal(await aviso({ tipo: 'pedido', solicitudId: 'p_beto' }, 'caro'), null));
await t('aceptado avisa al jugador', async () => {
  const a = await aviso({ tipo: 'respuesta', solicitudId: 'p_caro' }, 'ana');
  assert.deepEqual(a.para, ['caro']);
  assert.equal(a.titulo, '¡Te aceptaron!');
});
await t('solo el organizador responde', async () => assert.equal(await aviso({ tipo: 'respuesta', solicitudId: 'p_caro' }, 'caro'), null));
await t('mensaje avisa a todos menos al autor', async () => {
  const a = await aviso({ tipo: 'mensaje', partidoId: 'p', mensajeId: 'm1' }, 'caro');
  assert.deepEqual(a.para, ['ana']);
  assert.equal(a.texto, 'Caro: Llego 10 min antes');
});
await t('mensaje viejo no se repite', async () => assert.equal(await aviso({ tipo: 'mensaje', partidoId: 'p', mensajeId: 'viejo' }, 'caro'), null));
await t('mensaje ajeno no avisa', async () => assert.equal(await aviso({ tipo: 'mensaje', partidoId: 'p', mensajeId: 'm1' }, 'beto'), null));
await t('edición avisa a los aceptados', async () => assert.deepEqual((await aviso({ tipo: 'edicion', partidoId: 'p' }, 'ana')).para, ['caro']));
await t('solo el organizador edita', async () => assert.equal(await aviso({ tipo: 'edicion', partidoId: 'p' }, 'caro'), null));
await t('cancelación exige que esté cancelado', async () => assert.equal(await aviso({ tipo: 'cancelacion', partidoId: 'p' }, 'ana'), null));
await t('invitación avisa al invitado', async () => {
  const a = await aviso({ tipo: 'invitacion', torneoId: 't', invitacionId: 'beto_caro' }, 'beto');
  assert.deepEqual(a.para, ['caro']);
  assert.equal(a.titulo, 'Te invitaron a Los Pibes');
});
await t('chat de torneo avisa a organizador y anotados', async () => {
  const a = await aviso({ tipo: 'mensajeTorneo', torneoId: 't', mensajeId: 'm2' }, 'beto');
  assert.deepEqual(a.para.sort(), ['ana', 'caro']);
});
await t('ids raros no pasan', async () => assert.equal(await aviso({ tipo: 'edicion', partidoId: '../one_perfiles/x' }, 'ana'), null));
await t('tipo inventado', async () => assert.equal(await aviso({ tipo: 'spam' }, 'ana'), null));
await t('lee valores de Firestore', async () => {
  assert.deepEqual(campos({ a: { integerValue: '3' }, b: { mapValue: { fields: { c: { stringValue: 'x' } } } }, d: { arrayValue: { values: [{ booleanValue: true }] } } }), { a: 3, b: { c: 'x' }, d: [true] });
  assert.equal(valor({ doubleValue: 1.5 }), 1.5);
});
await t('fecha en hora argentina', async () => assert.match(cuando(1_798_146_000), /24\/12 18:00/));

await t('mensaje de amigo avisa al otro', async () => {
  const a = await aviso({ tipo: 'mensajeAmigo', charlaId: 'ana_beto', mensajeId: 'm3' }, 'beto');
  assert.deepEqual(a.para, ['ana']);
  assert.equal(a.titulo, 'Beto');
});
await t('mensaje de amigo ajeno', async () => assert.equal(await aviso({ tipo: 'mensajeAmigo', charlaId: 'ana_beto', mensajeId: 'm3' }, 'caro'), null));
await t('partido nuevo avisa a los amigos', async () => {
  const [a] = await aviso({ tipo: 'partidoNuevo', partidoId: 'p' }, 'ana');
  assert.deepEqual(a.para, ['beto', 'caro']);
  assert.equal(a.unaVez, 'partido-ana');
});
await t('partido nuevo ajeno', async () => assert.equal(await aviso({ tipo: 'partidoNuevo', partidoId: 'p' }, 'beto'), null));
await t('página de invitación', async () => {
  const { paginaInvitacion } = await import('./src/invitar.js');
  const html = await paginaInvitacion('k7p2qx<script>', '').text();
  assert.match(html, /onefutbol:\/\/amigo\/K7P2QXSC/);
  assert.doesNotMatch(html, /<script>/);
});

await t('reservados e invitados reciben su aviso y los amigos el general', async () => {
  const lista = await aviso({ tipo: 'partidoNuevo', partidoId: 'pr' }, 'ana');
  assert.equal(lista[0].titulo, 'Ana te sumó a su partido');
  assert.deepEqual(lista[0].para, ['beto']);
  assert.equal(lista[1].titulo, 'Ana te quiere de ala');
  // beto y caro ya recibieron el suyo: no les llega el general.
  assert.equal(lista.length, 2);
});
await t('partido de grupo avisa al grupo', async () => {
  const lista = await aviso({ tipo: 'partidoNuevo', partidoId: 'pg' }, 'ana');
  assert.deepEqual(lista[0].para, ['dani']);
  assert.equal(lista[0].titulo, 'Los del martes: nuevo partido');
});
await t('mensaje de grupo', async () => {
  const a = await aviso({ tipo: 'mensajeGrupo', grupoId: 'g1', mensajeId: 'mg' }, 'dani');
  assert.deepEqual(a.para, ['ana']);
});
await t('mensaje de grupo ajeno', async () => assert.equal(await aviso({ tipo: 'mensajeGrupo', grupoId: 'g1', mensajeId: 'mg' }, 'beto'), null));
await t('desafío llega al otro organizador', async () => {
  const a = await aviso({ tipo: 'desafio', partidoId: 'mio', rivalId: 'suyo' }, 'ana');
  assert.deepEqual(a.para, ['beto']);
  assert.equal(a.titulo, 'Los Pibes desafía a tu partido');
});
await t('desafío ajeno', async () => assert.equal(await aviso({ tipo: 'desafio', partidoId: 'mio', rivalId: 'suyo' }, 'beto'), null));

const { paginaPartido, faltantes } = await import('./src/partido.js');
await t('faltantes descuenta aceptados y guardados', async () => {
  const f = faltantes({ cupos: { ala: 3, arquero: 1 }, aceptados: { a: 'ala' }, reservados: { b: 'ala', c: 'arquero' } });
  assert.deepEqual(f, [{ puesto: 'ala', libres: 1 }]);
});
await t('página de partido público muestra lo que falta', async () => {
  const html = await paginaPartido('p1', { direccion: 'Cancha <b>', formato: 5, fecha: ahora + 3600, organizadorNombre: 'Ana', cupos: { ala: 2 }, aceptados: {} }, '').text();
  assert.ok(html.includes('Faltan 2'));
  assert.ok(html.includes('Cancha &lt;b&gt;'));
  assert.ok(html.includes('onefutbol://partido/p1'));
});
await t('página de partido privado no muestra datos', async () => {
  const html = await paginaPartido('p2', { direccion: 'Secreta', formato: 5, fecha: ahora + 3600, privado: true, cupos: { ala: 2 }, aceptados: {} }, '').text();
  assert.ok(!html.includes('Secreta'));
});

console.log(`${bien} de 30 bien`);
