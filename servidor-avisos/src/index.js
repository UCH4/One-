// Servidor de avisos de One, en Cloudflare Workers (plan gratis).
//
// La app le pide "avisá que pasó tal cosa" y el servidor:
// 1. comprueba quién es, con el token de Firebase Auth de la persona;
// 2. lee en Firestore que eso pasó de verdad y que lo hizo esa persona;
// 3. manda la notificación por Firebase Cloud Messaging a quienes corresponde.
// Nadie puede usarlo para mandar avisos inventados: el texto lo arma el servidor con lo que hay en Firestore.

import { armarRanking, guardarRanking } from './ranking.js';
import { armarAviso, condiciones } from './avisos.js';
import { paginaInvitacion } from './invitar.js';
import { paginaPartido, paginaAnotado, calendarioPartido } from './partido.js';
import { avanzarEspera } from './espera.js';
import { anotarDesdeLink } from './web.js';
import { siguienteFijo, avisosDelFijo } from './fijo.js';
import { promediar, camposNotas } from './notas.js';
import { valor, campos } from './valores.js';
import { paginaLegal } from './legal.js';
import { paginaEstudio, imagenEstudio, paginaProbar } from './estudio.js';
import { vencioSola, avisoVencida } from './encuestas.js';
import { codigoValido, sumarAlGrupo, paginaGrupo } from './grupoLink.js';
import { esJpeg, revisarFoto, TAMANO_MAXIMO, problemaParaSubir, puedeBorrar } from './fotos.js';

export { valor, campos };

// Cabeceras de seguridad para las páginas: no se pueden meter en un iframe ajeno,
// el navegador no adivina tipos y solo se cargan cosas de este mismo sitio.
const SEGURIDAD = {
  'X-Content-Type-Options': 'nosniff',
  'X-Frame-Options': 'DENY',
  'Referrer-Policy': 'strict-origin-when-cross-origin',
  'Strict-Transport-Security': 'max-age=31536000',
  'Permissions-Policy': 'camera=(), microphone=(), geolocation=()',
};
const CSP = "default-src 'self'; img-src 'self' data: https:; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'";

function conSeguridad(respuesta) {
  const r = new Response(respuesta.body, respuesta);
  for (const [k, v] of Object.entries(SEGURIDAD)) r.headers.set(k, v);
  if ((r.headers.get('Content-Type') ?? '').includes('text/html')) r.headers.set('Content-Security-Policy', CSP);
  return r;
}

// Cuántas veces pasó algo en una ventana de tiempo (caché de Cloudflare). true si todavía se puede.
async function dentroDelLimite(clave, maximo, segundos) {
  const pedido = new Request(`https://avisos.one/limite/${clave}`);
  const previa = await caches.default.match(pedido);
  const veces = previa ? Number(await previa.text()) || 0 : 0;
  if (veces >= maximo) return false;
  await caches.default.put(pedido, new Response(String(veces + 1), { headers: { 'Cache-Control': `max-age=${segundos}` } }));
  return true;
}

// Corta textos largos de error antes de anotarlos en el registro.
const resumen = async (r) => (await r.text()).slice(0, 200);

async function atender(pedido, entorno) {
    // Página que abre el enlace de invitación a amigos.
    const camino = new URL(pedido.url).pathname;
    if (pedido.method === 'GET' && camino.startsWith('/g/')) return verPaginaGrupo(entorno, camino.slice('/g/'.length));
    if (pedido.method === 'POST' && camino === '/unirse-grupo') return unirseGrupo(pedido, entorno);
    if (pedido.method === 'GET' && camino.startsWith('/amigo/')) {
      return paginaInvitacion(camino.slice('/amigo/'.length), entorno.DESCARGA_ANDROID ?? '');
    }
    // Para que Android abra los links de One directo en la app (App Links), sin pasar por el navegador.
    if (pedido.method === 'GET' && camino === '/.well-known/assetlinks.json') {
      const huellas = (entorno.HUELLAS_ANDROID ?? '').split(',').map((h) => h.trim()).filter(Boolean);
      return Response.json([{
        relation: ['delegate_permission/common.handle_all_urls'],
        target: { namespace: 'android_app', package_name: 'com.uch4.OneMore', sha256_cert_fingerprints: huellas },
      }], { headers: { 'Cache-Control': 'public, max-age=3600' } });
    }
    // Términos, privacidad y cómo borrar la cuenta, y la web del estudio con sus imágenes.
    if (pedido.method === 'GET') {
      const legal = paginaLegal(camino);
      if (legal) return legal;
      if (camino === '/') return paginaEstudio();
      if (camino === '/probar') return paginaProbar(entorno);
      const imagen = imagenEstudio(camino);
      if (imagen) return imagen;
    }
    // Los enlaces viejos de la beta ahora llevan a la prueba de Google Play.
    if (pedido.method === 'GET' && (camino === '/bajar' || camino === '/beta')) {
      return Response.redirect(new URL('/probar', pedido.url).toString(), 302);
    }
    // Enlace de un partido para compartir por WhatsApp: /p/ID, su calendario (/p/ID.ics)
    // y el formulario para anotarse sin la app (/p/ID/voy).
    if (camino.startsWith('/p/')) {
      const partes = camino.match(/^\/p\/([A-Za-z0-9_-]{1,160})(\.ics|\/voy)?$/);
      if (!partes) return new Response('No existe', { status: 404 });
      const [, id, extra] = partes;
      if (extra === '/voy') {
        if (pedido.method !== 'POST') return Response.redirect(new URL(`/p/${id}`, pedido.url).toString(), 303);
        // Solo desde la página del partido: otra web no puede anotar a sus visitantes.
        const origen = pedido.headers.get('Origin');
        const propios = [new URL(pedido.url).origin, 'https://uchalabs.pages.dev', 'https://uchalabs.com', 'https://www.uchalabs.com'];
        if (origen && !propios.includes(origen)) return new Response('Sin permiso', { status: 403 });
        return anotarse(pedido, entorno, id);
      }
      if (pedido.method !== 'GET') return new Response('No existe', { status: 404 });
      if (extra === '.ics') return calendario(pedido, entorno, id);
      // La página se guarda un minuto: muchas visitas al mismo link no leen la base cada vez.
      // La clave es solo el camino: agregarle ?algo no esquiva la caché.
      const claveCache = new Request(new URL(`/p/${id}`, pedido.url).toString());
      const guardada = await caches.default.match(claveCache);
      if (guardada) return guardada;
      try {
        const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
        const partido = await leerDocumento(entorno.PROYECTO, acceso, `one_partidos/${id}`);
        const respuesta = paginaPartido(id, partido, entorno.DESCARGA_ANDROID ?? '');
        await caches.default.put(claveCache, respuesta.clone());
        return respuesta;
      } catch (error) {
        console.error('Falló la página del partido', error);
        return paginaPartido(id, null, entorno.DESCARGA_ANDROID ?? '');
      }
    }
    // Fotos de perfil: subir o borrar la mía (con mi sesión) y ver la de cualquiera.
    if (camino === '/foto' && (pedido.method === 'POST' || pedido.method === 'DELETE')) return cambiarFoto(pedido, entorno);
    if (camino.startsWith('/foto-partido/') && (pedido.method === 'POST' || pedido.method === 'DELETE')) return fotoDePartido(pedido, entorno, camino.slice('/foto-partido/'.length));
    if (pedido.method === 'GET' && camino.startsWith('/ver-foto-partido/')) return verFotoDePartido(entorno, camino.slice('/ver-foto-partido/'.length));
    if (pedido.method === 'GET' && camino.startsWith('/foto/')) return verFoto(pedido, entorno, camino.slice('/foto/'.length));
    if (pedido.method !== 'POST' || new URL(pedido.url).pathname !== '/avisar') {
      return new Response('No existe', { status: 404 });
    }
    try {
      const uid = await verificarToken(pedido.headers.get('Authorization'), entorno.PROYECTO);
      if (!uid) return new Response('Sin permiso', { status: 401 });
      const evento = await pedido.json();
      // Límites por cuenta: nadie puede usar la app para llenar de avisos a otros.
      const tipo = String(evento?.tipo ?? '').slice(0, 20);
      const porTipo = { partidoNuevo: [10, 3600], urgente: [5, 3600], desafio: [10, 3600], invitacionCerca: [10, 3600] }[tipo] ?? [120, 3600];
      if (!(await dentroDelLimite(`${uid}-${tipo}`, porTipo[0], porTipo[1]))) return new Response('Demasiados avisos', { status: 429 });
      const cuenta = JSON.parse(entorno.CUENTA_SERVICIO);
      const acceso = await tokenDeGoogle(cuenta);
      const leer = (camino) => leerDocumento(entorno.PROYECTO, acceso, camino);
      const listar = (camino) => listarDocumentos(entorno.PROYECTO, acceso, camino);
      // Resultado de un vs entre grupos: si los dos lados coinciden, suma al ranking.
      if (evento?.tipo === 'resultadoVs') {
        const cambios = await armarRanking(evento, uid, leer, Date.now() / 1000);
        if (!cambios) return new Response('No cuenta todavía', { status: 200 });
        const ok = await guardarRanking(entorno.PROYECTO, acceso, cambios);
        return new Response(ok ? 'Ranking actualizado' : 'No se pudo', { status: ok ? 200 : 500 });
      }
      // Se liberó un lugar: el único caso en que el servidor escribe (hace entrar al primero de la lista de espera).
      const resultado = evento?.tipo === 'lugarLibre'
        ? await avanzarEspera(evento, {
          leerConHora: (camino) => leerConHora(entorno.PROYECTO, acceso, camino),
          pendientes: (partidoId, puesto) => pendientes(entorno.PROYECTO, acceso, partidoId, puesto),
          confirmar: (partidoId, actualizado, pedido) => confirmar(entorno.PROYECTO, acceso, partidoId, actualizado, pedido),
        }, Date.now() / 1000)
        : await armarAviso(evento, uid, leer, listar, Date.now() / 1000);
      if (!resultado) return new Response('Nada para avisar', { status: 200 });
      // Puede haber varios avisos distintos (por ejemplo, los invitados y los amigos).
      const avisos = Array.isArray(resultado) ? resultado : [resultado];
      let enviados = 0;
      // Cloudflare gratis permite 50 pedidos a internet por llamada: hasta 15 personas en total y 2 teléfonos cada una.
      let personas = 0;
      for (const aviso of avisos) {
        // Algunos avisos se mandan una sola vez cada 30 minutos (se anota en la caché de Cloudflare).
        if (aviso.unaVez) {
          const clave = new Request(`https://avisos.one/una-vez/${aviso.unaVez}`);
          if (await caches.default.match(clave)) continue;
          await caches.default.put(clave, new Response('1', { headers: { 'Cache-Control': 'max-age=1800' } }));
        }
        // Alertas guardadas: un aviso por cada grupo de hasta 5 temas (cada alerta coincide con un solo tema).
        if (aviso.temas) {
          for (const condition of condiciones(aviso.temas)) {
            if (await enviar(entorno.PROYECTO, acceso, { condition }, aviso.titulo, aviso.texto, aviso.partidoId)) enviados++;
          }
          continue;
        }
        // "Falta uno cerca": un solo aviso al tema de la zona. Antes se anota en el partido, así sale una sola vez.
        if (aviso.tema) {
          if (aviso.marcarUrgente && !(await marcarUrgente(entorno.PROYECTO, acceso, aviso.marcarUrgente))) continue;
          if (await enviar(entorno.PROYECTO, acceso, { topic: aviso.tema }, aviso.titulo, aviso.texto, aviso.partidoId)) enviados++;
          for (const condition of condiciones(aviso.temasExtra ?? [])) {
            if (await enviar(entorno.PROYECTO, acceso, { condition }, aviso.titulo, aviso.texto, aviso.partidoId)) enviados++;
          }
          continue;
        }
        for (const destino of aviso.para) {
          if (personas >= 15) break;
          personas++;
          // A una misma persona, como mucho 30 avisos por hora de la misma cuenta.
          if (!(await dentroDelLimite(`${uid}-a-${destino}`, 30, 3600))) continue;
          const tokens = (await leer(`one_tokens/${destino}`))?.tokens ?? [];
          for (const token of tokens.slice(-2)) {
            if (await enviar(entorno.PROYECTO, acceso, { token }, aviso.titulo, aviso.texto, aviso.partidoId)) enviados++;
          }
        }
      }
      return Response.json({ enviados });
    } catch (error) {
      console.error('Falló un aviso', error);
      return new Response('Error', { status: 500 });
    }
}

export default {
  async fetch(pedido, entorno) {
    return conSeguridad(await atender(pedido, entorno));
  },

  // Cada hora (ver wrangler.toml): arma la semana siguiente de los partidos fijos que ya se jugaron.
  // A los 47: los promedios de las calificaciones. Van en otra corrida por el límite de pedidos de cada una.
  async scheduled(evento, entorno, contexto) {
    if (evento.cron === '32 * * * *') {
      contexto.waitUntil(avisarVencidas(entorno).catch((error) => console.error('Fallaron las votaciones vencidas', error)));
      return;
    }
    if (evento.cron === '47 * * * *') {
      contexto.waitUntil(actualizarNotas(entorno).catch((error) => console.error('Fallaron los promedios', error)));
      return;
    }
    contexto.waitUntil(armarFijos(entorno).catch((error) => console.error('Fallaron los partidos fijos', error)));
  },
};

// ---------- Página del partido: calendario y anotarse sin la app ----------

async function calendario(pedido, entorno, id) {
  const claveCache = new Request(new URL(`/p/${id}.ics`, pedido.url).toString());
  const guardada = await caches.default.match(claveCache);
  if (guardada) return guardada;
  const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
  const partido = await leerDocumento(entorno.PROYECTO, acceso, `one_partidos/${id}`);
  const enlace = new URL(`/p/${id}`, pedido.url).toString();
  const texto = calendarioPartido(id, partido, enlace);
  if (!texto) return new Response('Este partido no está disponible', { status: 404 });
  const respuesta = new Response(texto, { headers: {
    'Content-Type': 'text/calendar; charset=utf-8',
    'Content-Disposition': 'inline; filename="partido-one.ics"',
    'Cache-Control': 'public, max-age=300',
  } });
  await caches.default.put(claveCache, respuesta.clone());
  return respuesta;
}

// Un resumen de la IP: sirve para frenar a quien se anota muchas veces, sin guardar la IP.
async function huella(texto) {
  const bytes = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(`one-web:${texto}`));
  return [...new Uint8Array(bytes)].slice(0, 12).map((b) => b.toString(16).padStart(2, '0')).join('');
}

async function anotarse(pedido, entorno, id) {
  const descarga = entorno.DESCARGA_ANDROID ?? '';
  let formulario;
  try {
    formulario = await pedido.formData();
  } catch {
    return paginaAnotado(id, { error: 'No entendimos el formulario. Volvé a intentarlo.' }, descarga);
  }
  // Como mucho 5 por hora desde la misma conexión (se anota en la caché de Cloudflare).
  const clave = new Request(`https://avisos.one/web/${await huella(pedido.headers.get('CF-Connecting-IP') ?? '')}`);
  const previa = await caches.default.match(clave);
  const veces = previa ? Number(await previa.text()) || 0 : 0;
  if (veces >= 5) return paginaAnotado(id, { error: 'Ya te anotaste varias veces. Probá en un rato.' }, descarga);
  await caches.default.put(clave, new Response(String(veces + 1), { headers: { 'Cache-Control': 'max-age=3600' } }));
  try {
    const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
    const resultado = await anotarDesdeLink(id, { nombre: formulario.get('nombre'), puesto: formulario.get('puesto') }, {
      leer: (camino) => leerDocumento(entorno.PROYECTO, acceso, camino),
      contarAnotados: (partidoId) => contarAnotados(entorno.PROYECTO, acceso, partidoId),
      crearAnotado: (docId, datos) => crearAnotado(entorno.PROYECTO, acceso, docId, datos),
    }, Date.now() / 1000);
    // A quien organiza le llega el aviso para aceptarlo.
    if (resultado.aviso) {
      const tokens = (await leerDocumento(entorno.PROYECTO, acceso, `one_tokens/${resultado.aviso.para[0]}`))?.tokens ?? [];
      for (const token of tokens.slice(-2)) {
        await enviar(entorno.PROYECTO, acceso, { token }, resultado.aviso.titulo, resultado.aviso.texto, resultado.aviso.partidoId);
      }
    }
    return paginaAnotado(id, resultado, descarga);
  } catch (error) {
    console.error('Falló anotarse por el link', error);
    return paginaAnotado(id, { error: 'Algo falló. Probá de nuevo en un rato.' }, descarga);
  }
}

// ---------- Partidos fijos ----------

async function armarFijos(entorno) {
  const proyecto = entorno.PROYECTO;
  const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
  const ahora = Date.now() / 1000;
  // Cloudflare gratis permite 50 pedidos a internet por corrida: se cuentan y lo que no entra queda para la próxima hora.
  let quedan = 46;
  const fijos = await partidosFijosTerminados(proyecto, acceso, ahora);
  quedan -= 1;
  const raiz = `projects/${proyecto}/databases/(default)/documents`;
  for (const documento of fijos) {
    if (quedan < 26) break;
    const plan = siguienteFijo(documento.id, documento.campos, ahora);
    if (!plan) continue;
    // Las dos cosas juntas: el partido nuevo (si no existe) y el viejo deja de ser fijo (si nadie lo tocó mientras tanto).
    const escrituras = [];
    if (!plan.cortar) {
      escrituras.push({ update: { name: `${raiz}/one_partidos/${plan.nuevoId}`, fields: plan.campos }, currentDocument: { exists: false } });
    }
    escrituras.push({
      update: { name: `${raiz}/one_partidos/${documento.id}`, fields: { fijo: { booleanValue: false } } },
      updateMask: { fieldPaths: ['fijo'] },
      currentDocument: { updateTime: documento.actualizado },
    });
    const r = await fetch(`https://firestore.googleapis.com/v1/${raiz}:commit`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ writes: escrituras }),
    });
    quedan -= 1;
    if (!r.ok) {
      console.error('No se pudo armar el partido fijo', documento.id, r.status, await resumen(r));
      continue;
    }
    if (plan.cortar) continue;
    const avisos = avisosDelFijo(plan);
    const tokens = await tokensDe(proyecto, acceso, [...new Set(avisos.flatMap((a) => a.para))]);
    quedan -= 1;
    for (const aviso of avisos) {
      for (const uid of aviso.para) {
        for (const token of (tokens[uid] ?? []).slice(-2)) {
          if (quedan <= 0) break;
          quedan -= 1;
          await enviar(proyecto, acceso, { token }, aviso.titulo, aviso.texto, aviso.partidoId);
        }
      }
    }
  }
}

// Partidos fijos que ya terminaron (dos horas después de empezar), los más viejos primero.
// Recalcula los promedios de quienes recibieron calificaciones nuevas desde la última corrida.
// La marca de hasta dónde se contó queda en one_sistema/notas.
async function actualizarNotas(entorno) {
  const proyecto = entorno.PROYECTO;
  const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
  const raiz = `projects/${proyecto}/databases/(default)/documents`;
  const marca = await leerDocumento(proyecto, acceso, 'one_sistema/notas');
  const desde = typeof marca?.hasta === 'number' ? marca.hasta : 0;
  const nuevas = await consultar(proyecto, acceso, {
    from: [{ collectionId: 'one_calificaciones' }],
    where: { fieldFilter: { field: { fieldPath: 'fecha' }, op: 'GREATER_THAN', value: { doubleValue: desde } } },
    orderBy: [{ field: { fieldPath: 'fecha' }, direction: 'ASCENDING' }],
    limit: 100,
  });
  if (nuevas.length === 0) return;
  // Hasta 20 jugadores por corrida (dos pedidos cada uno); los demás, en la próxima.
  const elegidos = [];
  let hasta = desde;
  for (const c of nuevas) {
    if (!elegidos.includes(c.elegido)) {
      if (elegidos.length >= 20) break;
      elegidos.push(c.elegido);
    }
    hasta = Math.max(hasta, c.fecha);
  }
  for (const uid of elegidos) {
    if (typeof uid !== 'string' || !/^[A-Za-z0-9_-]{1,128}$/.test(uid)) continue;
    const todas = await consultar(proyecto, acceso, {
      from: [{ collectionId: 'one_calificaciones' }],
      where: { fieldFilter: { field: { fieldPath: 'elegido' }, op: 'EQUAL', value: { stringValue: uid } } },
      limit: 500,
    });
    const r = await fetch(`https://firestore.googleapis.com/v1/${raiz}/one_notas/${uid}`, {
      method: 'PATCH',
      headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ fields: camposNotas(promediar(todas)) }),
    });
    if (!r.ok) console.error('No se pudieron guardar los promedios', r.status, await resumen(r));
  }
  await fetch(`https://firestore.googleapis.com/v1/${raiz}/one_sistema/notas`, {
    method: 'PATCH',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ fields: { hasta: { doubleValue: hasta } } }),
  });
}

// Una consulta a Firestore; devuelve los documentos como JavaScript común.
async function consultar(proyecto, acceso, structuredQuery) {
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${proyecto}/databases/(default)/documents:runQuery`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ structuredQuery }),
  });
  if (!r.ok) {
    console.error('Falló una consulta', r.status, await resumen(r));
    return [];
  }
  return (await r.json()).filter((x) => x.document).map((x) => campos(x.document.fields));
}

async function partidosFijosTerminados(proyecto, acceso, ahora) {
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${proyecto}/databases/(default)/documents:runQuery`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId: 'one_partidos' }],
      where: { compositeFilter: { op: 'AND', filters: [
        { fieldFilter: { field: { fieldPath: 'fijo' }, op: 'EQUAL', value: { booleanValue: true } } },
        { fieldFilter: { field: { fieldPath: 'fecha' }, op: 'LESS_THAN', value: { doubleValue: ahora - 2 * 3600 } } },
      ] } },
      orderBy: [{ field: { fieldPath: 'fecha' }, direction: 'ASCENDING' }],
      limit: 10,
    } }),
  });
  if (!r.ok) {
    console.error('No se pudieron buscar los partidos fijos', r.status, await resumen(r));
    return [];
  }
  return (await r.json()).filter((x) => x.document).map((x) => ({
    id: x.document.name.split('/').pop(), campos: x.document.fields ?? {}, actualizado: x.document.updateTime,
  }));
}

// Los teléfonos de varias personas, en un solo pedido: uid -> tokens.
async function tokensDe(proyecto, acceso, uids) {
  const raiz = `projects/${proyecto}/databases/(default)/documents`;
  const validos = uids.filter((uid) => /^[A-Za-z0-9_-]{1,128}$/.test(uid));
  if (!validos.length) return {};
  const r = await fetch(`https://firestore.googleapis.com/v1/${raiz}:batchGet`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ documents: validos.map((uid) => `${raiz}/one_tokens/${uid}`) }),
  });
  if (!r.ok) return {};
  const tokens = {};
  for (const x of await r.json()) {
    if (x.found) tokens[x.found.name.split('/').pop()] = campos(x.found.fields).tokens ?? [];
  }
  return tokens;
}

// ---------- Quién llama: token de Firebase Auth ----------

let llaves = null;
let llavesHasta = 0;

// Llaves públicas con las que Google firma los tokens de Firebase Auth.
async function llavesDeFirebase() {
  if (llaves && Date.now() < llavesHasta) return llaves;
  const r = await fetch('https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com');
  const { keys } = await r.json();
  llaves = keys;
  llavesHasta = Date.now() + 3600 * 1000;
  return llaves;
}

const base64url = (texto) => Uint8Array.from(atob(texto.replace(/-/g, '+').replace(/_/g, '/').padEnd(Math.ceil(texto.length / 4) * 4, '=')), (c) => c.charCodeAt(0));
const leerParte = (parte) => JSON.parse(new TextDecoder().decode(base64url(parte)));

// Devuelve el uid si el token es válido, de este proyecto y no venció.
async function verificarToken(cabecera, proyecto) {
  const token = (cabecera ?? '').replace(/^Bearer /, '');
  const partes = token.split('.');
  if (partes.length !== 3) return null;
  const encabezado = leerParte(partes[0]);
  const datos = leerParte(partes[1]);
  const ahora = Date.now() / 1000;
  if (encabezado.alg !== 'RS256') return null;
  if (datos.aud !== proyecto || datos.iss !== `https://securetoken.google.com/${proyecto}`) return null;
  if (!(datos.exp > ahora) || !(datos.iat <= ahora + 60) || !datos.sub) return null;
  // Quien mira sin cuenta (anónimo) no puede mandar avisos.
  if (datos.firebase?.sign_in_provider === 'anonymous') return null;
  let llave = (await llavesDeFirebase()).find((k) => k.kid === encabezado.kid);
  // Google cambia las llaves cada tanto: si no está, se piden de nuevo una vez.
  if (!llave) {
    llavesHasta = 0;
    llave = (await llavesDeFirebase()).find((k) => k.kid === encabezado.kid);
  }
  if (!llave) return null;
  const publica = await crypto.subtle.importKey('jwk', llave, { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['verify']);
  const firmado = new TextEncoder().encode(`${partes[0]}.${partes[1]}`);
  const valido = await crypto.subtle.verify('RSASSA-PKCS1-v1_5', publica, base64url(partes[2]), firmado);
  return valido ? datos.sub : null;
}

// ---------- Acceso a Google con la cuenta de servicio ----------

let acceso = null;
let accesoHasta = 0;

const aBase64url = (bytes) => btoa(String.fromCharCode(...new Uint8Array(bytes))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
const textoABase64url = (texto) => aBase64url(new TextEncoder().encode(texto));

// Firma un pedido con la clave privada y lo cambia por un permiso de una hora. Se reusa mientras dura.
async function tokenDeGoogle(cuenta) {
  if (acceso && Date.now() < accesoHasta) return acceso;
  const ahora = Math.floor(Date.now() / 1000);
  const encabezado = textoABase64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const datos = textoABase64url(JSON.stringify({
    iss: cuenta.client_email,
    scope: 'https://www.googleapis.com/auth/datastore https://www.googleapis.com/auth/firebase.messaging',
    aud: 'https://oauth2.googleapis.com/token',
    iat: ahora,
    exp: ahora + 3600,
  }));
  const pem = cuenta.private_key.replace(/-----[^-]+-----/g, '').replace(/\s/g, '');
  const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const privada = await crypto.subtle.importKey('pkcs8', der, { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['sign']);
  const firma = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', privada, new TextEncoder().encode(`${encabezado}.${datos}`));
  const r = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: `grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=${encabezado}.${datos}.${aBase64url(firma)}`,
  });
  const respuesta = await r.json();
  if (!respuesta.access_token) throw new Error('Google no dio permiso: ' + JSON.stringify(respuesta));
  acceso = respuesta.access_token;
  accesoHasta = Date.now() + 50 * 60 * 1000;
  return acceso;
}

// ---------- Firestore por REST ----------

async function leerDocumento(proyecto, acceso, camino) {
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${proyecto}/databases/(default)/documents/${camino}`, {
    headers: { Authorization: `Bearer ${acceso}` },
  });
  if (r.status === 404) return null;
  if (!r.ok) throw new Error(`Firestore ${r.status}`);
  return campos((await r.json()).fields);
}

// Un documento con la hora de su último cambio: para escribir solo si nadie lo tocó mientras tanto.
async function leerConHora(proyecto, acceso, camino) {
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${proyecto}/databases/(default)/documents/${camino}`, {
    headers: { Authorization: `Bearer ${acceso}` },
  });
  if (r.status === 404) return null;
  if (!r.ok) throw new Error(`Firestore ${r.status}`);
  const documento = await r.json();
  return { datos: campos(documento.fields), actualizado: documento.updateTime };
}

// Pedidos que esperan en un puesto de un partido, con la hora en que se hicieron (hasta 50).
async function pendientes(proyecto, acceso, partidoId, puesto) {
  const igual = (campo, texto) => ({ fieldFilter: { field: { fieldPath: campo }, op: 'EQUAL', value: { stringValue: texto } } });
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${proyecto}/databases/(default)/documents:runQuery`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId: 'one_solicitudes' }],
      where: { compositeFilter: { op: 'AND', filters: [igual('partidoId', partidoId), igual('posicion', puesto), igual('estado', 'pendiente')] } },
      limit: 50,
    } }),
  });
  if (!r.ok) return [];
  return (await r.json()).filter((x) => x.document).map((x) => ({
    id: x.document.name.split('/').pop(), datos: campos(x.document.fields), creado: x.document.createTime, actualizado: x.document.updateTime,
  }));
}

// Acepta el pedido y anota a la persona en el partido, las dos cosas juntas.
// Si alguno de los dos cambió desde que se leyó, Firestore no hace nada.
async function confirmar(proyecto, acceso, partidoId, actualizadoPartido, pedido) {
  const uid = pedido.datos.jugadorId;
  if (!/^[A-Za-z0-9_-]{1,128}$/.test(uid) || !/^[A-Za-z0-9_-]{1,300}$/.test(pedido.id)) return false;
  const raiz = `projects/${proyecto}/databases/(default)/documents`;
  const r = await fetch(`https://firestore.googleapis.com/v1/${raiz}:commit`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ writes: [
      {
        update: { name: `${raiz}/one_solicitudes/${pedido.id}`, fields: { estado: { stringValue: 'aceptada' } } },
        updateMask: { fieldPaths: ['estado'] },
        currentDocument: { updateTime: pedido.actualizado },
      },
      {
        update: { name: `${raiz}/one_partidos/${partidoId}`, fields: { aceptados: { mapValue: { fields: { [uid]: { stringValue: pedido.datos.posicion } } } } } },
        updateMask: { fieldPaths: [`aceptados.\`${uid}\``] },
        currentDocument: { updateTime: actualizadoPartido },
      },
    ] }),
  });
  if (!r.ok) console.error('No se pudo hacer entrar al de la lista de espera', r.status, await resumen(r));
  return r.ok;
}

// Anota en el partido que ya se pidió ayuda a la zona, solo si nadie lo hizo antes y nadie lo tocó mientras tanto.
async function marcarUrgente(proyecto, acceso, partidoId) {
  const documento = await leerConHora(proyecto, acceso, `one_partidos/${partidoId}`);
  if (!documento || documento.datos.urgente) return false;
  const raiz = `projects/${proyecto}/databases/(default)/documents`;
  const r = await fetch(`https://firestore.googleapis.com/v1/${raiz}:commit`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ writes: [{
      update: { name: `${raiz}/one_partidos/${partidoId}`, fields: { urgente: { doubleValue: Date.now() / 1000 } } },
      updateMask: { fieldPaths: ['urgente'] },
      currentDocument: { updateTime: documento.actualizado },
    }] }),
  });
  if (!r.ok) console.error('No se pudo anotar el aviso urgente', r.status, await resumen(r));
  return r.ok;
}

// Cuántos se anotaron por el link en un partido y esperan respuesta (se cuentan hasta 10).
async function contarAnotados(proyecto, acceso, partidoId) {
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${proyecto}/databases/(default)/documents:runQuery`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId: 'one_anotados_web' }],
      where: { fieldFilter: { field: { fieldPath: 'partidoId' }, op: 'EQUAL', value: { stringValue: partidoId } } },
      select: { fields: [{ fieldPath: '__name__' }] },
      limit: 10,
    } }),
  });
  if (!r.ok) throw new Error(`Firestore ${r.status}`);
  return (await r.json()).filter((x) => x.document).length;
}

// Guarda a quien se anotó por el link. false si ya estaba anotado con ese nombre.
async function crearAnotado(proyecto, acceso, docId, datos) {
  if (!/^[A-Za-z0-9_-]{1,200}$/.test(docId)) return false;
  const raiz = `projects/${proyecto}/databases/(default)/documents`;
  const r = await fetch(`https://firestore.googleapis.com/v1/${raiz}:commit`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ writes: [{
      update: { name: `${raiz}/one_anotados_web/${docId}`, fields: {
        partidoId: { stringValue: datos.partidoId },
        organizadorId: { stringValue: datos.organizadorId },
        nombre: { stringValue: datos.nombre },
        posicion: { stringValue: datos.posicion },
        fecha: { doubleValue: datos.fecha },
      } },
      currentDocument: { exists: false },
    }] }),
  });
  if (r.ok) return true;
  // Ya existía: la misma persona se anotó dos veces.
  if (r.status === 409 || r.status === 400) return false;
  throw new Error(`Firestore ${r.status}`);
}

// ---------- Fotos de perfil (src/fotos.js) ----------

const respuestaJson = (datos, estado = 200) => Response.json(datos, { status: estado, headers: { 'Cache-Control': 'no-store' } });
const direccionFoto = (uid) => `https://one-avisos.almacena-gemini.workers.dev/foto/${uid}`;

async function cambiarFoto(pedido, entorno) {
  const uid = await verificarToken(pedido.headers.get('Authorization'), entorno.PROYECTO);
  if (!uid) return respuestaJson({ error: 'Tenés que entrar con tu cuenta.' }, 401);
  const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
  const doc = `https://firestore.googleapis.com/v1/projects/${entorno.PROYECTO}/databases/(default)/documents/one_fotos/${uid}`;
  if (pedido.method === 'DELETE') {
    const r = await fetch(doc, { method: 'DELETE', headers: { Authorization: `Bearer ${acceso}` } });
    if (!r.ok && r.status !== 404) return respuestaJson({ error: 'No se pudo borrar la foto.' }, 502);
    await caches.default.delete(new Request(direccionFoto(uid)));
    return respuestaJson({ ok: true });
  }
  // Una foto por minuto como mucho, para que nadie gaste la revisión gratis.
  const ip = await huella(pedido.headers.get('CF-Connecting-IP') ?? '');
  if (!(await dentroDelLimite(`foto-ip-${ip}`, 10, 3600))) return respuestaJson({ error: 'Subiste muchas fotos. Probá en un rato.' }, 429);
  const freno = new Request(`https://avisos.one/foto-subida/${uid}`);
  if (await caches.default.match(freno)) return respuestaJson({ error: 'Esperá un minuto antes de subir otra foto.' }, 429);
  const bytes = new Uint8Array(await pedido.arrayBuffer());
  if (bytes.length === 0 || bytes.length > TAMANO_MAXIMO || !esJpeg(bytes)) return respuestaJson({ error: 'La foto tiene que ser una imagen de menos de 400 KB.' }, 400);
  await caches.default.put(freno, new Response('1', { headers: { 'Cache-Control': 'max-age=60' } }));
  let veredicto;
  try {
    veredicto = await revisarFoto(entorno.AI, bytes);
  } catch (error) {
    console.error('Falló la revisión de la foto', error);
    return respuestaJson({ error: 'No pudimos revisar la foto. Probá de nuevo en un rato.' }, 503);
  }
  if (!veredicto.ok) return respuestaJson({ error: veredicto.motivo }, 422);
  let binario = '';
  for (let i = 0; i < bytes.length; i += 0x8000) binario += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  const r = await fetch(doc, {
    method: 'PATCH',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ fields: { datos: { bytesValue: btoa(binario) }, fecha: { doubleValue: Date.now() / 1000 } } }),
  });
  if (!r.ok) return respuestaJson({ error: 'No se pudo guardar la foto.' }, 502);
  await caches.default.delete(new Request(direccionFoto(uid)));
  return respuestaJson({ ok: true });
}

// ---------- Fotos del partido ----------
// POST /foto-partido/PARTIDO (bytes JPEG) sube; DELETE /foto-partido/PARTIDO/FOTO borra.
async function fotoDePartido(pedido, entorno, resto) {
  const uid = await verificarToken(pedido.headers.get('Authorization'), entorno.PROYECTO);
  if (!uid) return respuestaJson({ error: 'Tenés que entrar con tu cuenta.' }, 401);
  const [partidoId, fotoId] = resto.split('/');
  const base0 = `https://firestore.googleapis.com/v1/projects/${entorno.PROYECTO}/databases/(default)/documents`;
  // DELETE /foto-partido/mias: al borrar la cuenta, se van todas sus fotos de partidos.
  if (partidoId === 'mias' && pedido.method === 'DELETE') {
    const acceso0 = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
    const cab = { Authorization: `Bearer ${acceso0}`, 'Content-Type': 'application/json' };
    const r = await fetch(`${base0}:runQuery`, { method: 'POST', headers: cab, body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId: 'one_fotos_partido' }],
      where: { fieldFilter: { field: { fieldPath: 'autorId' }, op: 'EQUAL', value: { stringValue: uid } } },
      select: { fields: [{ fieldPath: 'partidoId' }] },
      limit: 200,
    } }) });
    const filas = r.ok ? await r.json() : [];
    let borradas = 0;
    for (const fila of filas) {
      const d = fila.document;
      if (!d) continue;
      const id = d.name.split('/').pop();
      const p = d.fields?.partidoId?.stringValue ?? '';
      if (!id.startsWith(uid + '_')) continue;
      if (/^[A-Za-z0-9_-]{1,128}$/.test(p)) await fetch(`${base0}/one_partidos/${p}/fotos/${id}`, { method: 'DELETE', headers: cab });
      await fetch(`${base0}/one_fotos_partido/${id}`, { method: 'DELETE', headers: cab });
      await caches.default.delete(new Request(`https://avisos.one/ver-foto-partido/${id}`));
      borradas++;
    }
    return respuestaJson({ ok: true, borradas });
  }
  if (!/^[A-Za-z0-9_-]{1,128}$/.test(partidoId ?? '')) return respuestaJson({ error: 'Ese partido no existe.' }, 404);
  const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
  const leer = (camino) => leerDocumento(entorno.PROYECTO, acceso, camino);
  const partido = await leer(`one_partidos/${partidoId}`);
  const base = `https://firestore.googleapis.com/v1/projects/${entorno.PROYECTO}/databases/(default)/documents`;
  const cabecera = { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' };
  if (pedido.method === 'DELETE') {
    if (!/^[A-Za-z0-9_-]{1,160}$/.test(fotoId ?? '') || !puedeBorrar(partido, uid, fotoId)) return respuestaJson({ error: 'No podés borrar esa foto.' }, 403);
    await fetch(`${base}/one_partidos/${partidoId}/fotos/${fotoId}`, { method: 'DELETE', headers: cabecera });
    await fetch(`${base}/one_fotos_partido/${fotoId}`, { method: 'DELETE', headers: cabecera });
    await caches.default.delete(new Request(`https://avisos.one/ver-foto-partido/${fotoId}`));
    return respuestaJson({ ok: true });
  }
  const ip = await huella(pedido.headers.get('CF-Connecting-IP') ?? '');
  if (!(await dentroDelLimite(`fotop-ip-${ip}`, 20, 3600))) return respuestaJson({ error: 'Subiste muchas fotos. Probá en un rato.' }, 429);
  const ids = await listarDocumentos(entorno.PROYECTO, acceso, `one_partidos/${partidoId}/fotos`);
  const problema = problemaParaSubir(partido, uid, ids, Date.now() / 1000);
  if (problema) return respuestaJson({ error: problema }, 403);
  const bytes = new Uint8Array(await pedido.arrayBuffer());
  if (bytes.length === 0 || bytes.length > TAMANO_MAXIMO || !esJpeg(bytes)) return respuestaJson({ error: 'La foto tiene que ser una imagen de menos de 400 KB.' }, 400);
  let veredicto;
  try {
    veredicto = await revisarFoto(entorno.AI, bytes);
  } catch (error) {
    console.error('Falló la revisión de la foto del partido', error);
    return respuestaJson({ error: 'No pudimos revisar la foto. Probá de nuevo en un rato.' }, 503);
  }
  if (!veredicto.ok) return respuestaJson({ error: veredicto.motivo }, 422);
  const nueva = `${uid}_${crypto.randomUUID().replaceAll('-', '')}`;
  let binario = '';
  for (let i = 0; i < bytes.length; i += 0x8000) binario += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  const ahora = Date.now() / 1000;
  const r1 = await fetch(`${base}/one_fotos_partido/${nueva}`, { method: 'PATCH', headers: cabecera,
    body: JSON.stringify({ fields: { datos: { bytesValue: btoa(binario) }, partidoId: { stringValue: partidoId }, autorId: { stringValue: uid }, fecha: { doubleValue: ahora } } }) });
  if (!r1.ok) return respuestaJson({ error: 'No se pudo guardar la foto.' }, 502);
  const perfil = await leer(`one_perfiles/${uid}`);
  const r2 = await fetch(`${base}/one_partidos/${partidoId}/fotos/${nueva}`, { method: 'PATCH', headers: cabecera,
    body: JSON.stringify({ fields: { autorId: { stringValue: uid }, autorNombre: { stringValue: String(perfil?.nombre ?? '').slice(0, 40) }, fecha: { doubleValue: ahora }, reportes: { arrayValue: { values: [] } } } }) });
  if (!r2.ok) return respuestaJson({ error: 'No se pudo guardar la foto.' }, 502);
  return respuestaJson({ ok: true, id: nueva });
}

// ---------- Votaciones que vencieron solas (src/encuestas.js) ----------

async function avisarVencidas(entorno) {
  const proyecto = entorno.PROYECTO;
  const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
  const ahora = Date.now() / 1000;
  const raiz = `projects/${proyecto}/databases/(default)/documents`;
  // Límite gratis: 50 pedidos por corrida. 1 consulta + por votación: grupo, marca y hasta 15 personas × 2.
  let quedan = 47;
  const r = await fetch(`https://firestore.googleapis.com/v1/${raiz}:runQuery`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId: 'encuestas', allDescendants: true }],
      where: { fieldFilter: { field: { fieldPath: 'fecha' }, op: 'GREATER_THAN_OR_EQUAL', value: { doubleValue: ahora - 9 * 86400 } } },
      limit: 200,
    } }),
  });
  quedan--;
  if (!r.ok) { console.error('Consulta de votaciones', r.status, await resumen(r)); return; }
  const filas = (await r.json()).filter((x) => x.document);
  for (const fila of filas) {
    if (quedan < 34) break;
    const e = campos(fila.document.fields);
    if (!vencioSola(e, ahora)) continue;
    const partes = fila.document.name.split('/');
    const grupoId = partes[partes.length - 3];
    // Primero se marca (solo si nadie la tocó): así el aviso sale una sola vez.
    const marca = await fetch(`https://firestore.googleapis.com/v1/${raiz}:commit`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ writes: [{
        update: { name: fila.document.name, fields: { avisadaVencida: { booleanValue: true } } },
        updateMask: { fieldPaths: ['avisadaVencida'] },
        currentDocument: { updateTime: fila.document.updateTime },
      }] }),
    });
    quedan--;
    if (!marca.ok) continue;
    const g = await leerDocumento(proyecto, acceso, `one_grupos/${grupoId}`);
    quedan--;
    if (!g) continue;
    const { titulo, texto } = avisoVencida(e, g.nombre);
    for (const destino of (g.ids ?? []).slice(0, 15)) {
      const tokens = (await leerDocumento(proyecto, acceso, `one_tokens/${destino}`))?.tokens ?? [];
      quedan--;
      const token = tokens[tokens.length - 1];
      if (token) { await enviar(proyecto, acceso, { token }, titulo, texto); quedan--; }
    }
  }
}

// ---------- Grupo por link (src/grupoLink.js) ----------

// El grupo con ese código (id, datos y hora del último cambio), o null.
async function grupoPorCodigo(proyecto, acceso, codigo) {
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${proyecto}/databases/(default)/documents:runQuery`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId: 'one_grupos' }],
      where: { fieldFilter: { field: { fieldPath: 'codigo' }, op: 'EQUAL', value: { stringValue: codigo } } },
      limit: 1,
    } }),
  });
  if (!r.ok) return null;
  const fila = (await r.json()).find((x) => x.document);
  return fila ? { id: fila.document.name.split('/').pop(), datos: campos(fila.document.fields), actualizado: fila.document.updateTime } : null;
}

async function verPaginaGrupo(entorno, crudo) {
  const codigo = String(crudo).toUpperCase();
  let nombre = '';
  if (codigoValido(codigo)) {
    const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
    nombre = (await grupoPorCodigo(entorno.PROYECTO, acceso, codigo))?.datos?.nombre ?? '';
  }
  return paginaGrupo(codigo, nombre, entorno.DESCARGA_ANDROID ?? '');
}

async function unirseGrupo(pedido, entorno) {
  const uid = await verificarToken(pedido.headers.get('Authorization'), entorno.PROYECTO);
  if (!uid) return respuestaJson({ error: 'Tenés que entrar con tu cuenta.' }, 401);
  if (!(await dentroDelLimite(`grupo-link-${uid}`, 20, 3600))) return respuestaJson({ error: 'Probaste muchas veces. Esperá un rato.' }, 429);
  const cuerpo = await pedido.json().catch(() => ({}));
  const codigo = String(cuerpo.codigo ?? '').toUpperCase();
  if (!codigoValido(codigo)) return respuestaJson({ error: 'Ese link no es válido.' }, 400);
  const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
  const g = await grupoPorCodigo(entorno.PROYECTO, acceso, codigo);
  if (!g) return respuestaJson({ error: 'Ese link ya no sirve. Pedile uno nuevo a quien armó el grupo.' }, 404);
  // Si el dueño me bloqueó, no entro.
  const privadoDueno = await leerDocumento(entorno.PROYECTO, acceso, `one_privados/${g.datos.duenoId}`);
  if ((privadoDueno?.bloqueados ?? {})[uid]) return respuestaJson({ error: 'No podés entrar a este grupo.' }, 403);
  const perfil = await leerDocumento(entorno.PROYECTO, acceso, `one_perfiles/${uid}`);
  const nuevo = sumarAlGrupo(g.datos, uid, perfil?.nombre);
  if (nuevo.error) return respuestaJson({ error: nuevo.error }, 409);
  if (nuevo.yaEstaba) return respuestaJson({ ok: true, grupoId: g.id, nombre: g.datos.nombre });
  const mapa = (o) => ({ mapValue: { fields: Object.fromEntries(Object.entries(o).map(([k, v]) => [k, { stringValue: v }])) } });
  const lista = (a) => ({ arrayValue: { values: a.map((v) => ({ stringValue: v })) } });
  const raiz = `projects/${entorno.PROYECTO}/databases/(default)/documents`;
  const r = await fetch(`https://firestore.googleapis.com/v1/${raiz}:commit`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ writes: [{
      update: { name: `${raiz}/one_grupos/${g.id}`, fields: { miembros: mapa(nuevo.miembros), ids: lista(nuevo.ids), invitados: mapa(nuevo.invitados), invitadosIds: lista(nuevo.invitadosIds) } },
      updateMask: { fieldPaths: ['miembros', 'ids', 'invitados', 'invitadosIds'] },
      currentDocument: { updateTime: g.actualizado },
    }] }),
  });
  if (!r.ok) return respuestaJson({ error: 'No se pudo. Probá de nuevo.' }, 409);
  return respuestaJson({ ok: true, grupoId: g.id, nombre: g.datos.nombre });
}

async function verFotoDePartido(entorno, fotoId) {
  if (!/^[A-Za-z0-9_-]{1,160}$/.test(fotoId)) return new Response('No existe', { status: 404 });
  const clave = new Request(`https://avisos.one/ver-foto-partido/${fotoId}`);
  const guardada = await caches.default.match(clave);
  if (guardada) return guardada;
  const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${entorno.PROYECTO}/databases/(default)/documents/one_fotos_partido/${fotoId}`, {
    headers: { Authorization: `Bearer ${acceso}` },
  });
  const datos = r.ok ? (await r.json()).fields?.datos?.bytesValue : null;
  const respuesta = datos
    ? new Response(Uint8Array.from(atob(datos), (c) => c.charCodeAt(0)), { headers: { 'Content-Type': 'image/jpeg', 'Cache-Control': 'private, max-age=86400' } })
    : new Response('Sin foto', { status: 404 });
  if (datos) await caches.default.put(clave, respuesta.clone());
  return respuesta;
}

async function verFoto(pedido, entorno, uid) {
  if (!/^[A-Za-z0-9_-]{1,128}$/.test(uid)) return new Response('No existe', { status: 404 });
  // Se guarda una hora en la caché sin el ?v=, así muchas visitas no leen la base cada vez.
  const clave = new Request(direccionFoto(uid));
  const guardada = await caches.default.match(clave);
  if (guardada) return guardada;
  const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${entorno.PROYECTO}/databases/(default)/documents/one_fotos/${uid}`, {
    headers: { Authorization: `Bearer ${acceso}` },
  });
  const datos = r.ok ? (await r.json()).fields?.datos?.bytesValue : null;
  const respuesta = datos
    ? new Response(Uint8Array.from(atob(datos), (c) => c.charCodeAt(0)), { headers: { 'Content-Type': 'image/jpeg', 'Cache-Control': 'public, max-age=3600' } })
    : new Response('Sin foto', { status: 404, headers: { 'Cache-Control': 'public, max-age=120' } });
  await caches.default.put(clave, respuesta.clone());
  return respuesta;
}

// Ids de los documentos de una colección (hasta 300).
async function listarDocumentos(proyecto, acceso, camino) {
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${proyecto}/databases/(default)/documents/${camino}?pageSize=300&mask.fieldPaths=nombre`, {
    headers: { Authorization: `Bearer ${acceso}` },
  });
  if (!r.ok) return [];
  return ((await r.json()).documents ?? []).map((d) => d.name.split('/').pop());
}

// ---------- Mandar la notificación ----------

// destino: { token } para un teléfono, { topic } para todos los anotados en una zona ("falta uno cerca")
// o { condition } para los temas de las alertas guardadas.
async function enviar(proyecto, acceso, destino, titulo, texto, partidoId) {
  if (destino.topic && !/^cerca_\d{1,5}_\d{1,5}$/.test(destino.topic)) return false;
  if (destino.condition && !/^'al_[A-Za-z0-9_]{1,80}' in topics( \|\| 'al_[A-Za-z0-9_]{1,80}' in topics){0,4}$/.test(destino.condition)) return false;
  const r = await fetch(`https://fcm.googleapis.com/v1/projects/${proyecto}/messages:send`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    // Canal "avisos" de importancia alta (lo crea la app): suena, vibra y se ve con la pantalla bloqueada.
    // Si el aviso es de un partido, lleva su id: al tocarlo, la app abre ese partido.
    body: JSON.stringify({ message: { ...destino, notification: { title: titulo, body: texto }, ...(partidoId ? { data: { partidoId } } : {}), android: {
      priority: 'high',
      notification: { channel_id: 'avisos', default_sound: true, default_vibrate_timings: true, notification_priority: 'PRIORITY_HIGH', visibility: 'PUBLIC' },
    } } }),
  });
  return r.ok;
}
