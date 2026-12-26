// Sube una versión de One a la prueba cerrada de Google Play, con la API oficial (Google Play Developer API).
// Uso:
//   node publicar-play.mjs --probar                      -> solo revisa que la llave y los permisos anden
//   node publicar-play.mjs ~/Desktop/One-31.aab "Notas"  -> sube el .aab a la prueba cerrada y la manda a revisión
// La llave de la cuenta de servicio vive fuera del repo: ~/Developer/One-firma/play-publicar.json.
import { readFileSync } from 'node:fs';
import { createSign } from 'node:crypto';
import { homedir } from 'node:os';

const PAQUETE = 'com.uch4.OneMore';
const PISTA = 'alpha'; // la prueba cerrada
const API = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PAQUETE}`;
const llave = JSON.parse(readFileSync(`${homedir()}/Developer/One-firma/play-publicar.json`, 'utf8'));

const b64 = (x) => Buffer.from(x).toString('base64url');

async function token() {
  const ahora = Math.floor(Date.now() / 1000);
  const cuerpo = b64(JSON.stringify({ alg: 'RS256', typ: 'JWT' })) + '.' + b64(JSON.stringify({
    iss: llave.client_email, scope: 'https://www.googleapis.com/auth/androidpublisher',
    aud: 'https://oauth2.googleapis.com/token', iat: ahora, exp: ahora + 3600,
  }));
  const firma = createSign('RSA-SHA256').update(cuerpo).sign(llave.private_key, 'base64url');
  const r = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion: `${cuerpo}.${firma}` }),
  });
  if (!r.ok) throw new Error(`No se pudo entrar: ${r.status} ${await r.text()}`);
  return (await r.json()).access_token;
}

async function pedir(acceso, metodo, url, cuerpo, tipo = 'application/json') {
  const r = await fetch(url, { method: metodo, headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': tipo }, body: cuerpo });
  const texto = await r.text();
  if (!r.ok) throw new Error(`${metodo} ${url.split('?')[0].replace(API, '')}: ${r.status} ${texto}`);
  return texto ? JSON.parse(texto) : {};
}

const [archivo, notas] = process.argv.slice(2);
const acceso = await token();
const edicion = await pedir(acceso, 'POST', `${API}/edits`, '{}');
if (archivo === '--probar' || !archivo) {
  const pista = await pedir(acceso, 'GET', `${API}/edits/${edicion.id}/tracks/${PISTA}`);
  console.log('Anda. Prueba cerrada ahora:', JSON.stringify(pista.releases?.map((v) => ({ versiones: v.versionCodes, estado: v.status })) ?? []));
  await pedir(acceso, 'DELETE', `${API}/edits/${edicion.id}`);
  process.exit(0);
}
if (!notas) throw new Error('Faltan las notas de la versión.');
const subido = await pedir(acceso, 'POST',
  `https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/${PAQUETE}/edits/${edicion.id}/bundles?uploadType=media`,
  readFileSync(archivo.replace(/^~/, homedir())), 'application/octet-stream');
console.log('Subida la versión', subido.versionCode);
await pedir(acceso, 'PUT', `${API}/edits/${edicion.id}/tracks/${PISTA}`, JSON.stringify({
  track: PISTA,
  releases: [{ versionCodes: [String(subido.versionCode)], status: 'completed', releaseNotes: [{ language: 'es-419', text: notas.slice(0, 500) }] }],
}));
await pedir(acceso, 'POST', `${API}/edits/${edicion.id}:commit`, '');
console.log('Listo: enviada a revisión en la prueba cerrada.');
