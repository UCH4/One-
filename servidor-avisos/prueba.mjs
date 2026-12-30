// Pruebas de qué se avisa y a quién, con una Firestore de mentira. Uso: node prueba.mjs
import assert from 'node:assert/strict';
import { armarAviso, cuando } from './src/avisos.js';
import { promediar } from './src/notas.js';
import { valor, campos } from './src/index.js';

const ahora = 1_800_000_000;
const docs = {
  'one_solicitudes/p_beto': { partidoId: 'p', organizadorId: 'ana', jugadorId: 'beto', jugadorNombre: 'Beto', posicion: 'ala', estado: 'pendiente' },
  'one_solicitudes/p_caro': { partidoId: 'p', organizadorId: 'ana', jugadorId: 'caro', jugadorNombre: 'Caro', posicion: 'arquero', estado: 'aceptada' },
  'one_partidos/p': { direccion: 'Cancha del Parque', fecha: ahora + 86400, organizadorId: 'ana', aceptados: { caro: 'arquero' }, cancelado: false },
  'one_partidos/p/mensajes/m1': { autorId: 'caro', autorNombre: 'Caro', texto: 'Llego 10 min antes', fecha: ahora - 5 },
  'one_partidos/p/mensajes/viejo': { autorId: 'caro', autorNombre: 'Caro', texto: 'Hola', fecha: ahora - 3600 },
  'one_charlas/ana_beto/mensajes/m3': { autorId: 'beto', autorNombre: 'Beto', texto: '¿Jugás el jueves?', fecha: ahora },
  'one_privados/ana': { amigos: { beto: 'Beto', caro: 'Caro', eva: 'Eva', fede: 'Fede' } },
  'one_privados/beto': { amigos: { ana: 'Ana' } },
  'one_privados/caro': { amigos: ['ana'] },
  // eva no aceptó a ana; fede la aceptó pero la bloqueó.
  'one_privados/eva': { amigos: {} },
  'one_privados/fede': { amigos: { ana: 'Ana' }, bloqueados: { ana: 'Ana' } },
  'one_partidos/pr': { direccion: 'Cancha 2', fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', aceptados: {}, cancelado: false, reservados: { beto: 'arquero' }, invitados: { caro: 'ala' } },
  'one_partidos/pg': { direccion: 'Cancha 3', fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', aceptados: {}, cancelado: false, grupoId: 'g1' },
  'one_grupos/g1': { nombre: 'Los del martes', duenoId: 'ana', ids: ['ana', 'dani'], miembros: { ana: 'Ana', dani: 'Dani' } },
  'one_grupos/g1/mensajes/mg': { autorId: 'dani', autorNombre: 'Dani', texto: '¿Quién trae pelota?', fecha: ahora },
  'one_partidos/mio': { direccion: 'Cancha 4', fecha: ahora + 86400, organizadorId: 'ana', equipo: 'Los Pibes', vsId: 'suyo', aceptados: {}, cancelado: false },
  'one_partidos/suyo': { direccion: 'Cancha 4', fecha: ahora + 86400, organizadorId: 'beto', equipo: 'Los del Barrio', vsId: '', aceptados: {}, cancelado: false },
  'one_partidos/pc': { direccion: 'Cancha 5', fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', aceptados: {}, cancelado: false, invitados: { gabi: 'arquero', hugo: 'ala' } },
  'one_disponibles/gabi': { celda: '2349_2132', puestos: ['arquero'] },
  'one_disponibles/hugo': { celda: '2349_2132', puestos: ['ala'] },
  'one_privados/hugo': { bloqueados: { ana: 'Ana' } },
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
await t('partido nuevo: sin amistad de los dos lados no hay aviso', async () => {
  const [a] = await aviso({ tipo: 'partidoNuevo', partidoId: 'p' }, 'ana');
  assert.ok(!a.para.includes('eva') && !a.para.includes('fede'));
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
await t('invitación de jugadores cerca llega al invitado', async () => {
  const a = await aviso({ tipo: 'invitacionCerca', partidoId: 'pc', jugadorId: 'gabi' }, 'ana');
  assert.deepEqual(a.para, ['gabi']);
  assert.equal(a.titulo, 'Ana te invita a jugar de arquero');
});
await t('invitación cerca: no si no es el organizador', async () => assert.equal(await aviso({ tipo: 'invitacionCerca', partidoId: 'pc', jugadorId: 'gabi' }, 'beto'), null));
await t('invitación cerca: no si no está invitado', async () => assert.equal(await aviso({ tipo: 'invitacionCerca', partidoId: 'pc', jugadorId: 'caro' }, 'ana'), null));
await t('invitación cerca: no si me bloqueó', async () => assert.equal(await aviso({ tipo: 'invitacionCerca', partidoId: 'pc', jugadorId: 'hugo' }, 'ana'), null));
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

const { sumarAlGrupo, codigoValido } = await import('./src/grupoLink.js');
await t('grupo por link: entra y deja de estar invitado', () => {
  const r = sumarAlGrupo({ miembros: { ana: 'Ana' }, invitados: { beto: 'Beto' } }, 'beto', 'Beto');
  assert.deepEqual(r.ids.sort(), ['ana', 'beto']);
  assert.deepEqual(r.invitadosIds, []);
});
await t('grupo por link: ya estaba', () => assert.ok(sumarAlGrupo({ miembros: { ana: 'Ana' } }, 'ana', 'Ana').yaEstaba));
await t('grupo por link: lleno', () => {
  const miembros = Object.fromEntries(Array.from({ length: 40 }, (_, i) => [`u${i}`, 'X']));
  assert.match(sumarAlGrupo({ miembros }, 'nuevo', 'N').error, /40/);
});
await t('grupo por link: sin nombre no', () => assert.ok(sumarAlGrupo({ miembros: { ana: 'Ana' } }, 'x', ' ').error));
await t('grupo por link: código', () => { assert.ok(codigoValido('ABCDE12345')); assert.ok(!codigoValido('abc')); assert.ok(!codigoValido('ABCDE1234$')); });
const { vencioSola, avisoVencida } = await import('./src/encuestas.js');
const ahoraV = 1_800_000_000;
const base = { opciones: ['Jue', 'Vie'], horarios: [ahoraV - 100, ahoraV - 50], votos: { a: 0, b: 0, c: 1 }, fecha: ahoraV - 86400, pregunta: '¿Cuándo?', autorNombre: 'Juan' };
await t('vencida: pasaron todos los horarios', () => assert.ok(vencioSola(base, ahoraV)));
await t('vencida: queda un horario por delante', () => assert.ok(!vencioSola({ ...base, horarios: [ahoraV - 100, ahoraV + 100] }, ahoraV)));
await t('vencida: cerrada a mano o ya avisada no', () => { assert.ok(!vencioSola({ ...base, cerrada: true }, ahoraV)); assert.ok(!vencioSola({ ...base, avisadaVencida: true }, ahoraV)); });
await t('vencida: sin horarios, a los 7 días', () => {
  const comun = { opciones: ['Sí', 'No'], votos: {}, fecha: ahoraV - 6 * 86400 };
  assert.ok(!vencioSola(comun, ahoraV)); assert.ok(vencioSola({ ...comun, fecha: ahoraV - 8 * 86400 }, ahoraV));
});
await t('vencida: texto con ganador y sin votos', () => {
  assert.match(avisoVencida(base, 'Los Pibes').texto, /Ganó Jue/);
  assert.match(avisoVencida({ ...base, votos: {} }, 'Los Pibes').texto, /sin votos/);
  assert.match(avisoVencida(base, 'Los Pibes').titulo, /Los Pibes/);
});
const { ganadoraEncuesta } = await import('./src/avisos.js');
await t('encuesta: ganadora', () => {
  assert.equal(ganadoraEncuesta({ opciones: ['a', 'b'], votos: { x: 1, y: 1, z: 0 } }), 1);
  assert.equal(ganadoraEncuesta({ opciones: ['a', 'b'], votos: {} }), null);
  assert.equal(ganadoraEncuesta({ opciones: ['a', 'b'], votos: { x: 0, y: 1 }, horarios: [200, 100] }), 1);
});
const { imagenEnlace } = await import('./src/partido.js');
await t('enlace: imagen según lo que falta', () => {
  assert.match(imagenEnlace(true, 2), /faltan-2\.png$/);
  assert.match(imagenEnlace(true, 14), /faltan-10\.png$/);
  assert.match(imagenEnlace(true, 0), /completo\.png$/);
  assert.match(imagenEnlace(false, 3), /enlace-partido\.png$/);
});
const { problemaParaSubir, puedeBorrar } = await import('./src/fotos.js');
await t('fotos: el que jugó sube después de empezar', () => assert.equal(problemaParaSubir({ organizadorId: 'ana', aceptados: { beto: 'ala' }, fecha: ahora - 3600 }, 'beto', [], ahora), null));
await t('fotos: el que no jugó no', () => assert.match(problemaParaSubir({ organizadorId: 'ana', aceptados: {}, fecha: ahora - 3600 }, 'caro', [], ahora), /jugaron/));
await t('fotos: antes de empezar no', () => assert.match(problemaParaSubir({ organizadorId: 'ana', aceptados: {}, fecha: ahora + 7200 }, 'ana', [], ahora), /empieza/));
await t('fotos: después de 7 días no', () => assert.match(problemaParaSubir({ organizadorId: 'ana', aceptados: {}, fecha: ahora - 8 * 86400 }, 'ana', [], ahora), /7 días/));
await t('fotos: 5 por persona', () => assert.match(problemaParaSubir({ organizadorId: 'ana', aceptados: {}, fecha: ahora - 60 }, 'ana', ['ana_1', 'ana_2', 'ana_3', 'ana_4', 'ana_5'], ahora), /hasta 5/));
await t('fotos: 30 por partido', () => assert.match(problemaParaSubir({ organizadorId: 'ana', aceptados: {}, fecha: ahora - 60 }, 'ana', Array.from({ length: 30 }, (_, i) => `x_${i}`), ahora), /30/));
await t('fotos: borra el autor o el organizador', () => {
  assert.ok(puedeBorrar({ organizadorId: 'ana' }, 'beto', 'beto_1'));
  assert.ok(puedeBorrar({ organizadorId: 'ana' }, 'ana', 'beto_1'));
  assert.ok(!puedeBorrar({ organizadorId: 'ana' }, 'caro', 'beto_1'));
});
const { paginaPartido, faltantes } = await import('./src/partido.js');
await t('faltantes descuenta aceptados y guardados', async () => {
  const f = faltantes({ cupos: { ala: 3, arquero: 1 }, aceptados: { a: 'ala' }, reservados: { b: 'ala', c: 'arquero' } });
  assert.deepEqual(f, [{ clave: 'ala', puesto: 'ala', libres: 1 }]);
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

// --- Versión 19: "ya le pagué", lista de espera automática y datos para abrir el partido al tocar el aviso.
docs['one_partidos/pago'] = { direccion: 'Cancha 5', fecha: ahora + 86400, organizadorId: 'ana', aceptados: { beto: 'ala' }, precio: 3000, pagaron: {}, cancelado: false };
docs['one_solicitudes/pago_beto'] = { partidoId: 'pago', organizadorId: 'ana', jugadorId: 'beto', jugadorNombre: 'Beto', posicion: 'ala', estado: 'aceptada' };
await t('ya le pagué avisa al organizador', async () => {
  const a = await aviso({ tipo: 'yaPague', partidoId: 'pago' }, 'beto');
  assert.deepEqual(a.para, ['ana']);
  assert.equal(a.titulo, 'Beto dice que ya te pagó');
  assert.equal(a.partidoId, 'pago');
  assert.equal(a.unaVez, 'pago-pago-beto');
});
await t('ya le pagué de quien no juega', async () => assert.equal(await aviso({ tipo: 'yaPague', partidoId: 'pago' }, 'caro'), null));
await t('ya le pagué si ya figura pago', async () => {
  docs['one_partidos/pago'].pagaron = { beto: true };
  assert.equal(await aviso({ tipo: 'yaPague', partidoId: 'pago' }, 'beto'), null);
});
await t('los avisos de partido llevan su id', async () => {
  assert.equal((await aviso({ tipo: 'pedido', solicitudId: 'p_beto' }, 'beto')).partidoId, 'p');
  assert.equal((await aviso({ tipo: 'mensaje', partidoId: 'p', mensajeId: 'm1' }, 'caro')).partidoId, 'p');
});

const { avanzarEspera, libresDe } = await import('./src/espera.js');
// Una base de mentira: el partido, la fila de pedidos y si el "commit" de Firestore sale bien.
function baseDeEspera(partido, fila, sale = true) {
  const hechos = [];
  return {
    hechos,
    leerConHora: async () => (partido ? { datos: partido, actualizado: 't1' } : null),
    pendientes: async () => fila,
    confirmar: async (partidoId, actualizado, pedido) => { hechos.push([partidoId, actualizado, pedido.id]); return sale; },
  };
}
const lleno = { direccion: 'Cancha 6', fecha: ahora + 86400, organizadorId: 'ana', esperaAutomatica: true, cancelado: false, cupos: { ala: 2 }, aceptados: { caro: 'ala' } };
const pedido = (quien, creado) => ({ id: `e_${quien}`, creado, actualizado: 'u', datos: { partidoId: 'e', organizadorId: 'ana', jugadorId: quien, jugadorNombre: quien.toUpperCase(), posicion: 'ala', estado: 'pendiente' } });
await t('libres como en la app', async () => {
  assert.equal(libresDe({ cupos: { ala: 3 }, aceptados: { a: 'ala' }, reservados: { b: 'ala', a: 'ala' } }, 'ala'), 1);
  assert.equal(libresDe({ cupos: { ala: 1 }, aceptados: { a: 'ala' } }, 'ala'), 0);
});
await t('entra el primero que esperaba', async () => {
  const base = baseDeEspera(lleno, [pedido('dani', '2026-12-23T10:00:05Z'), pedido('beto', '2026-12-23T10:00:01.5Z')]);
  const avisos = await avanzarEspera({ partidoId: 'e', posicion: 'ala' }, base, ahora);
  assert.deepEqual(base.hechos, [['e', 't1', 'e_beto']]);
  assert.deepEqual(avisos[0].para, ['beto']);
  assert.equal(avisos[0].titulo, '¡Entraste al partido!');
  assert.deepEqual(avisos[1].para, ['ana']);
  assert.equal(avisos[1].partidoId, 'e');
});
await t('sin la lista automática no entra nadie', async () => {
  const base = baseDeEspera({ ...lleno, esperaAutomatica: false }, [pedido('beto', '2026-12-23T10:00:01Z')]);
  assert.equal(await avanzarEspera({ partidoId: 'e', posicion: 'ala' }, base, ahora), null);
  assert.equal(base.hechos.length, 0);
});
await t('sin lugar libre no entra nadie', async () => {
  const base = baseDeEspera({ ...lleno, aceptados: { caro: 'ala', dani: 'ala' } }, [pedido('beto', '2026-12-23T10:00:01Z')]);
  assert.equal(await avanzarEspera({ partidoId: 'e', posicion: 'ala' }, base, ahora), null);
});
await t('partido cancelado o pasado no avanza', async () => {
  assert.equal(await avanzarEspera({ partidoId: 'e', posicion: 'ala' }, baseDeEspera({ ...lleno, cancelado: true }, [pedido('beto', 'x')]), ahora), null);
  assert.equal(await avanzarEspera({ partidoId: 'e', posicion: 'ala' }, baseDeEspera({ ...lleno, fecha: ahora - 10 }, [pedido('beto', 'x')]), ahora), null);
});
await t('pedidos raros no entran', async () => {
  const otroPartido = { ...pedido('beto', '2026-12-23T10:00:01Z'), id: 'x_beto' };
  const yaAdentro = pedido('caro', '2026-12-23T10:00:00Z');
  const base = baseDeEspera(lleno, [otroPartido, yaAdentro]);
  assert.equal(await avanzarEspera({ partidoId: 'e', posicion: 'ala' }, base, ahora), null);
});
await t('si otro cambió el partido, no avisa', async () => {
  const base = baseDeEspera(lleno, [pedido('beto', '2026-12-23T10:00:01Z')], false);
  assert.equal(await avanzarEspera({ partidoId: 'e', posicion: 'ala' }, base, ahora), null);
});
await t('ids y puestos raros no pasan', async () => {
  assert.equal(await avanzarEspera({ partidoId: '../x', posicion: 'ala' }, baseDeEspera(lleno, []), ahora), null);
  assert.equal(await avanzarEspera({ partidoId: 'e', posicion: 'ala/../x' }, baseDeEspera(lleno, []), ahora), null);
});
await t('la página del partido muestra el nivel', async () => {
  const html = await paginaPartido('p3', { direccion: 'Cancha', formato: 5, fecha: ahora + 3600, organizadorNombre: 'Ana', cupos: { ala: 1 }, aceptados: {}, nivel: 'tranqui', tipo: 'femenino' }, '', ahora).text();
  assert.ok(html.includes('Nivel: Tranqui · Femenino'));
});

// ---------- Versión 20: falta uno cerca, partido fijo, anotarse por el link y calendario ----------
const { temaCerca } = await import('./src/avisos.js');
const urgentes = {
  'one_partidos/u': { direccion: 'La Canchita', formato: 5, fecha: ahora + 5 * 3600, organizadorId: 'ana', latitud: -34.6037, longitud: -58.3816, cupos: { arquero: 1, ala: 2 }, aceptados: { beto: 'ala' }, cancelado: false },
  'one_partidos/ulleno': { direccion: 'Llena', formato: 5, fecha: ahora + 5 * 3600, organizadorId: 'ana', latitud: -34.6, longitud: -58.4, cupos: { ala: 1 }, aceptados: { beto: 'ala' }, cancelado: false },
  'one_partidos/ulejos': { direccion: 'Lejos', formato: 5, fecha: ahora + 5 * 86400, organizadorId: 'ana', latitud: -34.6, longitud: -58.4, cupos: { ala: 1 }, aceptados: {}, cancelado: false },
  'one_partidos/upriv': { direccion: 'Privada', formato: 5, fecha: ahora + 3600, organizadorId: 'ana', latitud: -34.6, longitud: -58.4, cupos: { ala: 1 }, aceptados: {}, cancelado: false, privado: true },
  'one_partidos/uya': { direccion: 'Ya avisó', formato: 5, fecha: ahora + 3600, organizadorId: 'ana', latitud: -34.6, longitud: -58.4, cupos: { ala: 1 }, aceptados: {}, cancelado: false, urgente: ahora - 60 },
  'one_partidos/uuno': { direccion: 'Falta arquero', formato: 5, fecha: ahora + 3600, organizadorId: 'ana', latitud: -34.6, longitud: -58.4, cupos: { arquero: 1 }, aceptados: {}, cancelado: false },
};
const avisoUrgente = (id, uid) => armarAviso({ tipo: 'urgente', partidoId: id }, uid, async (c) => urgentes[c] ?? null, listar, ahora);
// ---------- Versión 24: alertas guardadas ----------
const { temasAlerta, condiciones } = await import('./src/avisos.js');
// Martes 29/12/2026 21:00 en Buenos Aires = miércoles 00:00 UTC.
const martesNoche = Date.UTC(2026, 11, 30, 0, 0, 0) / 1000;
const conAlerta = { direccion: 'La Canchita', formato: 5, fecha: martesNoche, organizadorId: 'ana', organizadorNombre: 'Ana', latitud: -34.6037, longitud: -58.3816, cupos: { arquero: 1, ala: 2 }, aceptados: { beto: 'ala' }, cancelado: false };
await t('los temas de alerta dan igual que en la app', async () => {
  const temas = temasAlerta(conAlerta);
  // Formato (2) × día (2) × franja (2) × puesto (arquero, ala o cualquiera).
  assert.equal(temas.length, 24);
  assert.ok(temas.includes('al_1107_2432_5_2_n_arquero'));
  assert.ok(temas.includes('al_1107_2432_x_x_x_x'));
  assert.ok(temas.includes('al_1107_2432_5_2_n_ala'));
});
await t('condiciones de a 5 temas', async () => {
  const lista = condiciones(temasAlerta(conAlerta));
  assert.equal(lista.length, 5);
  assert.equal(lista[0].split(' || ').length, 5);
  assert.match(lista[0], /^'al_1107_2432_5_2_n_arquero' in topics \|\| /);
});
await t('partido nuevo con lugares avisa a las alertas', async () => {
  const lista = await armarAviso({ tipo: 'partidoNuevo', partidoId: 'pa' }, 'ana', async (c) => (c === 'one_partidos/pa' ? { ...conAlerta, fecha: ahora + 86400 } : null), listar, ahora);
  const a = lista.find((x) => x.temas);
  assert.equal(a.titulo, 'Hay un partido para tu alerta');
  assert.match(a.texto, /Faltan 2 jugadores/);
  assert.equal(a.unaVez, 'alerta-pa');
});
await t('partido privado o lleno no avisa a las alertas', async () => {
  const leer = (p) => async (c) => (c === 'one_partidos/pa' ? p : null);
  const privado = await armarAviso({ tipo: 'partidoNuevo', partidoId: 'pa' }, 'ana', leer({ ...conAlerta, fecha: ahora + 86400, privado: true }), listar, ahora);
  assert.ok(!(privado ?? []).some((x) => x.temas));
  const lleno = await armarAviso({ tipo: 'partidoNuevo', partidoId: 'pa' }, 'ana', leer({ ...conAlerta, fecha: ahora + 86400, cupos: { ala: 1 } }), listar, ahora);
  assert.ok(!(lleno ?? []).some((x) => x.temas));
});
await t('la casilla de la zona da igual que en la app', async () => {
  assert.equal(temaCerca(-34.6037, -58.3816), 'cerca_1107_2432');
});
await t('urgente va al tema de la zona de la cancha', async () => {
  const a = await avisoUrgente('u', 'ana');
  assert.equal(a.tema, 'cerca_1107_2432');
  assert.equal(a.marcarUrgente, 'u');
  assert.equal(a.titulo, 'Faltan 2 jugadores cerca');
  assert.match(a.texto, /Fútbol 5 en La Canchita/);
  assert.equal(a.partidoId, 'u');
  assert.equal((await avisoUrgente('uuno', 'ana')).titulo, 'Falta 1 arquero cerca');
  // Los que eligieron puestos: solo el tema del puesto que falta.
  const uno = await avisoUrgente('uuno', 'ana');
  assert.deepEqual(uno.temasExtra, [uno.tema + '_arquero']);
});
await t('urgente solo de quien organiza, abierto, cerca en el tiempo, con lugar y una vez', async () => {
  assert.equal(await avisoUrgente('u', 'beto'), null);
  assert.equal(await avisoUrgente('ulleno', 'ana'), null);
  assert.equal(await avisoUrgente('ulejos', 'ana'), null);
  assert.equal(await avisoUrgente('upriv', 'ana'), null);
  assert.equal(await avisoUrgente('uya', 'ana'), null);
  assert.equal(await avisoUrgente('../x', 'ana'), null);
});

const { siguienteFijo, avisosDelFijo, diaDe, SEMANA } = await import('./src/fijo.js');
const crudo = (fecha, extra = {}) => ({
  fijo: { booleanValue: true }, fecha: { doubleValue: fecha }, direccion: { stringValue: 'Los Martes' }, formato: { integerValue: '5' },
  organizadorId: { stringValue: 'ana' }, organizadorNombre: { stringValue: 'Ana' }, precio: { integerValue: '4000' },
  latitud: { doubleValue: -34.6 }, longitud: { doubleValue: -58.4 }, cupos: { mapValue: { fields: { ala: { integerValue: '3' } } } },
  aceptados: { mapValue: { fields: { beto: { stringValue: 'ala' }, ana: { stringValue: 'ala' } } } },
  reservados: { mapValue: { fields: { 'ext:Juan': { stringValue: 'ala' } } } },
  vsId: { stringValue: '' }, ...extra,
});
await t('el día del id va en hora argentina', async () => assert.equal(diaDe(1_798_146_000), '20261224'));
await t('el fijo espera a que termine', async () => {
  assert.equal(siguienteFijo('f1', crudo(ahora - 3600), ahora), null);
  assert.equal(siguienteFijo('f1', crudo(ahora - 3 * 3600, { fijo: { booleanValue: false } }), ahora), null);
});
await t('el fijo arma la semana siguiente con los lugares guardados', async () => {
  const fecha = ahora - 3 * 3600;
  const plan = siguienteFijo('f1', crudo(fecha), ahora);
  assert.equal(plan.fecha, fecha + SEMANA);
  assert.equal(plan.nuevoId, `f1_${diaDe(fecha + SEMANA)}`);
  assert.deepEqual(plan.guardados, { beto: 'ala', 'ext:Juan': 'ala' });
  // Se copia con su tipo: el precio sigue siendo entero.
  assert.deepEqual(plan.campos.precio, { integerValue: '4000' });
  assert.deepEqual(plan.campos.aceptados, { mapValue: {} });
  assert.equal(plan.campos.fijo.booleanValue, true);
  assert.equal(plan.campos.fijoRaiz.stringValue, 'f1');
  assert.equal(plan.campos.cancelado.booleanValue, false);
  // El siguiente de la cadena conserva la raíz.
  const otro = siguienteFijo(plan.nuevoId, { ...plan.campos, fecha: { doubleValue: fecha + SEMANA } }, ahora + SEMANA);
  assert.equal(otro.nuevoId, `f1_${diaDe(fecha + 2 * SEMANA)}`);
});
await t('si el servidor estuvo parado, salta a la primera semana que no pasó', async () => {
  const plan = siguienteFijo('f1', crudo(ahora - 3 * SEMANA), ahora);
  assert.ok(plan.fecha > ahora && plan.fecha <= ahora + SEMANA + 3600);
});
await t('el fijo respeta cada cuántos días y cuántas veces', async () => {
  const fecha = ahora - 3 * 3600;
  const cada3 = siguienteFijo('f1', crudo(fecha, { cadaDias: { integerValue: '3' }, vecesFijo: { integerValue: '4' } }), ahora);
  assert.equal(cada3.fecha, fecha + 3 * 86400);
  assert.deepEqual(cada3.campos.cadaDias, { integerValue: '3' });
  assert.deepEqual(cada3.campos.vecesFijo, { integerValue: '3' });
  // Con 1, era el último: no se arma otro.
  assert.deepEqual(siguienteFijo('f1', crudo(fecha, { vecesFijo: { integerValue: '1' } }), ahora), { cortar: true });
  // Sin cantidad, sigue sin fin y no agrega el campo.
  assert.equal(siguienteFijo('f1', crudo(fecha), ahora).campos.vecesFijo, undefined);
});
await t('el fijo mensual cae el mismo día del mes siguiente', async () => {
  const { siguienteFecha } = await import('./src/fijo.js');
  // 31 de enero a las 22 en Argentina (1 de febrero 01:00 UTC) → 28 de febrero a las 22.
  const enero31 = Date.UTC(2027, 1, 1, 1, 0) / 1000;
  assert.equal(new Date(siguienteFecha(enero31, 30) * 1000).toISOString(), '2027-03-01T01:00:00.000Z');
  const marzo10 = Date.UTC(2027, 2, 10, 22, 30) / 1000;
  assert.equal(new Date(siguienteFecha(marzo10, 30) * 1000).toISOString(), '2027-04-10T22:30:00.000Z');
});
await t('el fijo se corta si borró la cuenta o es vs', async () => {
  assert.deepEqual(siguienteFijo('f1', crudo(ahora - 3 * 3600, { organizadorNombre: { stringValue: 'Cuenta eliminada' } }), ahora), { cortar: true });
  assert.deepEqual(siguienteFijo('f1', crudo(ahora - 3 * 3600, { vsId: { stringValue: 'otro' } }), ahora), { cortar: true });
});
await t('avisos del fijo: los guardados con la app y quien organiza', async () => {
  const avisos = avisosDelFijo(siguienteFijo('f1', crudo(ahora - 3 * 3600), ahora));
  assert.deepEqual(avisos.map((a) => a.para[0]), ['beto', 'ana']);
  assert.match(avisos[0].texto, /Tu lugar de ala está guardado/);
});

const { anotarDesdeLink, limpiarNombre, claveDeNombre, MAXIMO_ESPERANDO } = await import('./src/web.js');
const baseWeb = (partido, esperando = 0, existe = false) => {
  const creados = [];
  return {
    creados,
    leer: async () => partido,
    contarAnotados: async () => esperando,
    crearAnotado: async (id, datos) => { creados.push({ id, datos }); return !existe; },
  };
};
const abierto = { direccion: 'La Canchita', formato: 5, fecha: ahora + 86400, organizadorId: 'ana', organizadorNombre: 'Ana', cupos: { arquero: 1, ala: 1 }, aceptados: { beto: 'ala' }, cancelado: false };
await t('nombres del link', async () => {
  assert.equal(limpiarNombre('  José   Pérez '), 'José Pérez');
  assert.equal(limpiarNombre('A'), '');
  assert.equal(limpiarNombre('<script>'), '');
  assert.equal(limpiarNombre('x'.repeat(31)), '');
  assert.equal(claveDeNombre('José Pérez'), 'joseperez');
});
await t('anotarse por el link avisa a quien organiza', async () => {
  const base = baseWeb(abierto);
  const r = await anotarDesdeLink('p9', { nombre: 'Juan', puesto: 'arquero' }, base, ahora);
  assert.equal(r.error, undefined);
  assert.deepEqual(r.aviso.para, ['ana']);
  assert.equal(r.aviso.titulo, 'Juan se anotó por el link');
  assert.equal(base.creados[0].id, 'p9_juan');
  assert.deepEqual(base.creados[0].datos, { partidoId: 'p9', organizadorId: 'ana', nombre: 'Juan', posicion: 'arquero', fecha: ahora });
});
await t('anotarse por el link: lo que no se acepta', async () => {
  assert.ok((await anotarDesdeLink('p9', { nombre: 'Juan', puesto: 'ala' }, baseWeb(abierto), ahora)).error);
  assert.ok((await anotarDesdeLink('p9', { nombre: 'Puto', puesto: 'arquero' }, baseWeb(abierto), ahora)).error);
  assert.ok((await anotarDesdeLink('p9', { nombre: '', puesto: 'arquero' }, baseWeb(abierto), ahora)).error);
  assert.ok((await anotarDesdeLink('p9', { nombre: 'Juan', puesto: '../x' }, baseWeb(abierto), ahora)).error);
  assert.ok((await anotarDesdeLink('p9', { nombre: 'Juan', puesto: 'arquero' }, baseWeb({ ...abierto, privado: true }), ahora)).error);
  assert.ok((await anotarDesdeLink('p9', { nombre: 'Juan', puesto: 'arquero' }, baseWeb({ ...abierto, fecha: ahora - 60 }), ahora)).error);
  assert.ok((await anotarDesdeLink('p9', { nombre: 'Juan', puesto: 'arquero' }, baseWeb(abierto, MAXIMO_ESPERANDO), ahora)).error);
  assert.match((await anotarDesdeLink('p9', { nombre: 'Juan', puesto: 'arquero' }, baseWeb(abierto, 0, true), ahora)).error, /Ya te anotaste/);
  assert.ok((await anotarDesdeLink('../x', { nombre: 'Juan', puesto: 'arquero' }, baseWeb(abierto), ahora)).error);
});
await t('la página del partido trae el formulario y el calendario', async () => {
  const html = await paginaPartido('p9', abierto, '', ahora).text();
  assert.ok(html.includes('action="/p/p9/voy"'));
  assert.ok(html.includes('<option value="arquero">arquero</option>'));
  assert.ok(!html.includes('<option value="ala">'));
  assert.ok(html.includes('href="/p/p9.ics"'));
  const lleno = await paginaPartido('p9', { ...abierto, cupos: { ala: 1 } }, '', ahora).text();
  assert.ok(!lleno.includes('/voy'));
});
const { calendarioPartido, paginaAnotado } = await import('./src/partido.js');
await t('calendario del partido', async () => {
  const ics = calendarioPartido('p9', { ...abierto, direccion: 'Cancha, la de; siempre', zona: 'Palermo', fecha: 1_798_146_000 }, 'https://x.dev/p/p9', 1_798_000_000);
  assert.ok(ics.startsWith('BEGIN:VCALENDAR\r\n'));
  assert.ok(ics.includes('DTSTART:20261224T210000Z\r\n'));
  assert.ok(ics.includes('DTEND:20261224T220000Z\r\n'));
  assert.ok(ics.includes('LOCATION:Cancha\\, la de\\; siempre\\, Palermo'));
  assert.ok(ics.split('\r\n').every((l) => new TextEncoder().encode(l).length <= 75));
  assert.equal(calendarioPartido('p9', { ...abierto, privado: true }, '', ahora), null);
  assert.equal(calendarioPartido('p9', null, '', ahora), null);
});
await t('página después de anotarse', async () => {
  const bien = await paginaAnotado('p9', { nombre: 'Juan <b>', partido: abierto }, '').text();
  assert.ok(bien.includes('Listo, <span class="lima">Juan &lt;b&gt;</span>'));
  assert.ok(bien.includes('/p/p9.ics'));
  const mal = paginaAnotado('p9', { error: 'No hay lugar' }, '');
  assert.equal(mal.status, 400);
  assert.ok((await mal.text()).includes('No hay lugar'));
});

const { esJpeg, leerVeredicto, revisarFoto } = await import('./src/fotos.js');
await t('revisión de fotos de perfil', async () => {
  assert.ok(esJpeg(new Uint8Array([0xff, 0xd8, 0xff, 0xe0])));
  assert.ok(!esJpeg(new Uint8Array([0x89, 0x50, 0x4e, 0x47])));
  assert.deepEqual(leerVeredicto('{"ok": true}'), { ok: true });
  assert.deepEqual(leerVeredicto('Claro: {"ok": false, "motivo": "Muestra un arma"}'), { ok: false, motivo: 'Muestra un arma' });
  // Si no se entiende la respuesta, la foto no pasa.
  assert.equal(leerVeredicto('no sé').ok, false);
  assert.equal(leerVeredicto({ ok: true }).ok, true);
  assert.equal(leerVeredicto('{"ok": "true"}').ok, false);
  let pedido = null;
  const ia = { run: async (modelo, datos) => { pedido = datos; return { response: '{"ok": true}' }; } };
  assert.deepEqual(await revisarFoto(ia, new Uint8Array([0xff, 0xd8, 0xff, 1, 2, 3])), { ok: true });
  assert.ok(pedido.messages[1].content[1].image_url.url.startsWith('data:image/jpeg;base64,/9j/'));
});

await t('la página /probar: con el grupo da los tres pasos; sin el grupo, avisa que falta poco', async () => {
  const { paginaProbar } = await import('./src/estudio.js');
  const con = await paginaProbar({ GRUPO_TESTERS: 'https://groups.google.com/g/one-testers' }).text();
  assert.ok(con.includes('href="https://groups.google.com/g/one-testers"'));
  assert.ok(con.includes('https://play.google.com/apps/testing/com.uch4.OneMore'));
  const sin = await paginaProbar({}).text();
  assert.ok(sin.includes('Se abre muy pronto'));
  // Un enlace que no es de Google Groups no se usa.
  const otro = await paginaProbar({ GRUPO_TESTERS: 'https://malo.com/x' }).text();
  assert.ok(!otro.includes('malo.com'));
});


await t('promedio de calificaciones, sin la más alta ni la más baja', () => {
  const n = (ataque, etiquetas = []) => ({ ataque, defensa: 12, pase: 12, fisico: 12, actitud: 20, etiquetas });
  const r = promediar([n(2, ['Crack']), n(14, ['Crack']), n(14), n(16, ['Re buena onda']), n(20)]);
  assert.equal(r.cantidad, 5);
  assert.equal(r.ataque, 7.3);
  assert.equal(r.actitud, 10);
  assert.equal(r.etiquetas.Crack, 2);
  assert.equal(promediar([n(15)]).ataque, 7.5);
});

// ---------- Ranking de grupos ----------
{
  const { armarRanking, elo } = await import('./src/ranking.js');
  const base = (extra = {}) => ({
    'one_partidos/pa': { organizadorId: 'ana', vsId: 'pb', grupoId: 'ga', fecha: ahora - 3600, zona: 'Palermo', cancelado: false },
    'one_partidos/pb': { organizadorId: 'beto', vsId: 'pa', grupoId: 'gb', fecha: ahora - 3600, zona: 'Palermo', cancelado: false },
    'one_resultados/pa': { golesA: 3, golesB: 1 },
    'one_resultados/pb': { golesA: 1, golesB: 3 },
    'one_grupos/ga': { nombre: 'Los Pibes' },
    'one_grupos/gb': { nombre: 'Atlético Martes' },
    ...extra,
  });
  const correr = (docs, uid = 'ana', id = 'pa') => armarRanking({ partidoId: id }, uid, async (c) => docs[c] ?? null, ahora);
  await t('ranking: ganar a uno igual suma 16', async () => {
    const r = await correr(base());
    assert.equal(r.clave, 'pa_pb');
    assert.equal(r.filas.ga.puntos, 1016);
    assert.equal(r.filas.gb.puntos, 984);
    assert.equal(r.filas.ga.ganados, 1);
    assert.equal(r.filas.gb.perdidos, 1);
    assert.equal(r.filas.ga.nombre, 'Los Pibes');
  });
  await t('ranking: ganarle a uno mejor suma más', async () => {
    assert.ok(elo(1000, 1200, 1) > elo(1000, 1000, 1));
    assert.equal(elo(1000, 1000, 0.5), 0);
  });
  await t('ranking: si no coinciden los resultados no cuenta', async () => {
    assert.equal(await correr(base({ 'one_resultados/pb': { golesA: 2, golesB: 2 } })), null);
  });
  await t('ranking: falta el resultado del rival', async () => {
    const d = base(); delete d['one_resultados/pb'];
    assert.equal(await correr(d), null);
  });
  await t('ranking: solo quien organiza lo pide', async () => {
    assert.equal(await correr(base(), 'caro'), null);
  });
  await t('ranking: no se cuenta dos veces', async () => {
    assert.equal(await correr(base({ 'one_ranking_partidos/pa_pb': { fecha: 1 } })), null);
  });
  await t('ranking: sin grupo de los dos lados no cuenta', async () => {
    assert.equal(await correr(base({ 'one_partidos/pb': { organizadorId: 'beto', vsId: 'pa', grupoId: '', fecha: ahora - 3600 } })), null);
  });
  await t('ranking: contra el mismo grupo no cuenta', async () => {
    assert.equal(await correr(base({ 'one_partidos/pb': { organizadorId: 'beto', vsId: 'pa', grupoId: 'ga', fecha: ahora - 3600 } })), null);
  });
  await t('ranking: partido que no se jugó todavía', async () => {
    assert.equal(await correr(base({ 'one_partidos/pa': { organizadorId: 'ana', vsId: 'pb', grupoId: 'ga', fecha: ahora + 3600 } })), null);
  });
  await t('ranking: suma a lo que ya tenía', async () => {
    const r = await correr(base({ 'one_ranking/ga': { puntos: 1100, jugados: 4, ganados: 3 } }));
    assert.equal(r.filas.ga.jugados, 5);
    assert.equal(r.filas.ga.ganados, 4);
    assert.ok(r.filas.ga.puntos > 1100 && r.filas.ga.puntos < 1116);
  });
}

console.log(process.exitCode ? 'Hay pruebas que fallan' : `${bien} de ${bien} bien`);
