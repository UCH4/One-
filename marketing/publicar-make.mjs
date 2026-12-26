// Publica en Instagram a través del escenario de Make.
// Uso:
//   node publicar-make.mjs feed     textos/x.txt  https://.../foto.jpg
//   node publicar-make.mjs carrusel textos/x.txt  https://.../1.jpg https://.../2.jpg
//   node publicar-make.mjs reel     textos/x.txt  https://.../video.mp4
//   node publicar-make.mjs historia -             https://.../historia.jpg
// La URL del webhook se lee de marketing/.env (MAKE_WEBHOOK_IG), que no se sube al repo.
import fs from "node:fs";
import path from "node:path";

const aqui = path.dirname(new URL(import.meta.url).pathname);
const env = fs.readFileSync(path.join(aqui, ".env"), "utf8");
const webhook = (env.match(/^MAKE_WEBHOOK_IG=(.+)$/m) || [])[1]?.trim();
if (!webhook) throw new Error("Falta MAKE_WEBHOOK_IG en marketing/.env");
// Clave secreta que Make exige (filtro en el escenario). Sin ella, quien tenga la URL no puede publicar.
const secreto = (env.match(/^MAKE_SECRETO=(.+)$/m) || [])[1]?.trim() ?? "";

const [tipo, archivoTexto, ...urls] = process.argv.slice(2);
const tipos = ["feed", "carrusel", "reel", "historia"];
if (!tipos.includes(tipo) || !urls.length) {
  console.log("Uso: node publicar-make.mjs <feed|carrusel|reel|historia> <texto.txt|-> <url...>");
  process.exit(1);
}
if (tipo === "carrusel" && (urls.length < 2 || urls.length > 10)) throw new Error("El carrusel lleva de 2 a 10 fotos");

const caption = archivoTexto === "-" ? "" : fs.readFileSync(path.resolve(archivoTexto), "utf8").trim();
const cuerpo = { tipo, caption };
if (tipo === "reel") cuerpo.video_url = urls[0];
else if (tipo === "carrusel") cuerpo.imagenes = urls.map((u) => ({ media_type: "IMAGE", image_url: u }));
else cuerpo.image_url = urls[0];

// Que cada link se pueda abrir antes de mandarlo
for (const u of urls) {
  const r = await fetch(u, { method: "HEAD" });
  if (!r.ok) throw new Error(`No se puede abrir ${u} (${r.status})`);
}

const r = await fetch(webhook, {
  method: "POST",
  headers: { "Content-Type": "application/json", ...(secreto ? { "x-clave": secreto } : {}) },
  body: JSON.stringify(cuerpo),
});
const texto = await r.text();
console.log(`Make respondió ${r.status}: ${texto}`);
if (texto.trim() === "Accepted") {
  console.log("Ojo: 'Accepted' solo significa que Make lo recibió, no que Instagram lo publicó.");
}
if (!r.ok) process.exit(1);
