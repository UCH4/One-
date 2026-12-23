// Servidor de avisos de One, en Cloudflare Workers (plan gratis).
//
// La app le pide "avisá que pasó tal cosa" y el servidor:
// 1. comprueba quién es, con el token de Firebase Auth de la persona;
// 2. lee en Firestore que eso pasó de verdad y que lo hizo esa persona;
// 3. manda la notificación por Firebase Cloud Messaging a quienes corresponde.
// Nadie puede usarlo para mandar avisos inventados: el texto lo arma el servidor con lo que hay en Firestore.

import { armarAviso } from './avisos.js';
import { paginaInvitacion } from './invitar.js';
import { paginaPartido } from './partido.js';

export default {
  async fetch(pedido, entorno) {
    // Página que abre el enlace de invitación a amigos.
    const camino = new URL(pedido.url).pathname;
    if (pedido.method === 'GET' && camino.startsWith('/amigo/')) {
      return paginaInvitacion(camino.slice('/amigo/'.length), entorno.DESCARGA_ANDROID ?? '');
    }
    // Enlace corto para la bio de Instagram: lleva a anotarse en la beta.
    if (pedido.method === 'GET' && (camino === '/bajar' || camino === '/beta') && entorno.DESCARGA_ANDROID) {
      return Response.redirect(entorno.DESCARGA_ANDROID, 302);
    }
    // Enlace de un partido para compartir por WhatsApp.
    if (pedido.method === 'GET' && camino.startsWith('/p/')) {
      const id = decodeURIComponent(camino.slice(3));
      if (!/^[A-Za-z0-9_-]{1,160}$/.test(id)) return new Response('No existe', { status: 404 });
      // La página se guarda un minuto: muchas visitas al mismo link no leen la base cada vez.
      const guardada = await caches.default.match(pedido);
      if (guardada) return guardada;
      try {
        const acceso = await tokenDeGoogle(JSON.parse(entorno.CUENTA_SERVICIO));
        const partido = await leerDocumento(entorno.PROYECTO, acceso, `one_partidos/${id}`);
        const respuesta = paginaPartido(id, partido, entorno.DESCARGA_ANDROID ?? '');
        await caches.default.put(pedido, respuesta.clone());
        return respuesta;
      } catch (error) {
        console.error('Falló la página del partido', error);
        return paginaPartido(id, null, entorno.DESCARGA_ANDROID ?? '');
      }
    }
    if (pedido.method !== 'POST' || new URL(pedido.url).pathname !== '/avisar') {
      return new Response('No existe', { status: 404 });
    }
    try {
      const uid = await verificarToken(pedido.headers.get('Authorization'), entorno.PROYECTO);
      if (!uid) return new Response('Sin permiso', { status: 401 });
      const evento = await pedido.json();
      const cuenta = JSON.parse(entorno.CUENTA_SERVICIO);
      const acceso = await tokenDeGoogle(cuenta);
      const leer = (camino) => leerDocumento(entorno.PROYECTO, acceso, camino);
      const listar = (camino) => listarDocumentos(entorno.PROYECTO, acceso, camino);
      const resultado = await armarAviso(evento, uid, leer, listar, Date.now() / 1000);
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
        for (const destino of aviso.para) {
          if (personas >= 15) break;
          personas++;
          const tokens = (await leer(`one_tokens/${destino}`))?.tokens ?? [];
          for (const token of tokens.slice(-2)) {
            if (await enviar(entorno.PROYECTO, acceso, token, aviso.titulo, aviso.texto)) enviados++;
          }
        }
      }
      return Response.json({ enviados });
    } catch (error) {
      console.error('Falló un aviso', error);
      return new Response('Error', { status: 500 });
    }
  },
};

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
  const llave = (await llavesDeFirebase()).find((k) => k.kid === encabezado.kid);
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

// Firestore manda cada valor con su tipo: { stringValue: "x" }. Esto lo pasa a JavaScript común.
export function valor(v) {
  if (v === undefined || v === null) return null;
  if ('stringValue' in v) return v.stringValue;
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return v.doubleValue;
  if ('booleanValue' in v) return v.booleanValue;
  if ('nullValue' in v) return null;
  if ('timestampValue' in v) return v.timestampValue;
  if ('arrayValue' in v) return (v.arrayValue.values ?? []).map(valor);
  if ('mapValue' in v) return campos(v.mapValue.fields);
  return null;
}

export const campos = (fields) => Object.fromEntries(Object.entries(fields ?? {}).map(([k, v]) => [k, valor(v)]));

async function leerDocumento(proyecto, acceso, camino) {
  const r = await fetch(`https://firestore.googleapis.com/v1/projects/${proyecto}/databases/(default)/documents/${camino}`, {
    headers: { Authorization: `Bearer ${acceso}` },
  });
  if (r.status === 404) return null;
  if (!r.ok) throw new Error(`Firestore ${r.status}`);
  return campos((await r.json()).fields);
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

async function enviar(proyecto, acceso, token, titulo, texto) {
  const r = await fetch(`https://fcm.googleapis.com/v1/projects/${proyecto}/messages:send`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    // Canal "avisos" de importancia alta (lo crea la app): suena, vibra y se ve con la pantalla bloqueada.
    body: JSON.stringify({ message: { token, notification: { title: titulo, body: texto }, android: {
      priority: 'high',
      notification: { channel_id: 'avisos', default_sound: true, default_vibrate_timings: true, notification_priority: 'PRIORITY_HIGH', visibility: 'PUBLIC' },
    } } }),
  });
  return r.ok;
}
