// Publica en Instagram, con la API oficial de Meta (Instagram Graph API).
// Uso:
//   node marketing/publicar.mjs post 2-testers            -> una imagen
//   node marketing/publicar.mjs carrusel 1-que-es          -> todas las que empiezan así, en orden
//   node marketing/publicar.mjs ... --probar               -> muestra lo que haría, sin publicar
// El texto sale de marketing/textos/<nombre>.txt.
// Las credenciales van en marketing/.env (no se sube al git): IG_USUARIO=... e IG_TOKEN=...
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const aqui = dirname(fileURLToPath(import.meta.url));
// Instagram baja las imágenes desde internet: las toma del repositorio público.
const RAW = 'https://raw.githubusercontent.com/UCH4/One-/main/marketing/posts/';
const API = 'https://graph.facebook.com/v23.0';

const [tipo, nombre, ...resto] = process.argv.slice(2);
const probar = resto.includes('--probar');
if (!['post', 'carrusel'].includes(tipo) || !nombre) {
  console.log('Uso: node marketing/publicar.mjs post|carrusel <nombre> [--probar]');
  process.exit(1);
}

// Lee marketing/.env sin librerías.
const env = {};
const archivoEnv = join(aqui, '.env');
if (existsSync(archivoEnv)) {
  for (const linea of readFileSync(archivoEnv, 'utf8').split('\n')) {
    const m = linea.match(/^\s*([A-Z_]+)\s*=\s*(.*)\s*$/);
    if (m) env[m[1]] = m[2];
  }
}
const usuario = env.IG_USUARIO, token = env.IG_TOKEN;

const imagenes = tipo === 'post'
  ? [`${nombre}.png`]
  : readdirSync(join(aqui, 'posts')).filter((f) => f.startsWith(nombre) && f.endsWith('.png')).sort();
if (imagenes.length === 0 || (tipo === 'carrusel' && imagenes.length < 2)) {
  console.log('No encontré las imágenes en marketing/posts/.'); process.exit(1);
}
const archivoTexto = join(aqui, 'textos', `${nombre}.txt`);
if (!existsSync(archivoTexto)) { console.log(`Falta el texto: marketing/textos/${nombre}.txt`); process.exit(1); }
const texto = readFileSync(archivoTexto, 'utf8').trim();

console.log(`${tipo} con ${imagenes.length} imagen(es):\n  ${imagenes.join('\n  ')}\n\nTexto:\n${texto}\n`);
if (probar) process.exit(0);
if (!usuario || !token) { console.log('Faltan IG_USUARIO e IG_TOKEN en marketing/.env (ver marketing/README.md).'); process.exit(1); }

async function llamar(camino, datos) {
  const r = await fetch(`${API}/${camino}`, { method: 'POST', body: new URLSearchParams({ ...datos, access_token: token }) });
  const j = await r.json();
  if (j.error) throw new Error(j.error.message);
  return j;
}
// Instagram procesa cada imagen un rato antes de poder publicarla.
async function esperar(id) {
  for (let i = 0; i < 30; i++) {
    const r = await fetch(`${API}/${id}?fields=status_code&access_token=${token}`);
    const j = await r.json();
    if (j.status_code === 'FINISHED') return;
    if (j.status_code === 'ERROR') throw new Error('Instagram no pudo procesar la imagen.');
    await new Promise((s) => setTimeout(s, 2000));
  }
  throw new Error('Instagram tardó demasiado en procesar.');
}

let contenedor;
if (tipo === 'post') {
  contenedor = (await llamar(`${usuario}/media`, { image_url: RAW + imagenes[0], caption: texto })).id;
} else {
  const hijos = [];
  for (const imagen of imagenes) {
    const id = (await llamar(`${usuario}/media`, { image_url: RAW + imagen, is_carousel_item: 'true' })).id;
    await esperar(id);
    hijos.push(id);
  }
  contenedor = (await llamar(`${usuario}/media`, { media_type: 'CAROUSEL', children: hijos.join(','), caption: texto })).id;
}
await esperar(contenedor);
const publicado = await llamar(`${usuario}/media_publish`, { creation_id: contenedor });
console.log(`Publicado: ${publicado.id}`);
