// Une la voz (public/voz.mp3, hecha en ElevenLabs) con un reel de Remotion.
// Busca las pausas del audio y hace que cada escena arranque cuando empieza su frase del guion.
// Uso: node marketing/video/armar-reel.mjs <Composición> <guion.txt> <salida.mp4 relativa a marketing/>
import { execFileSync, spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const aca = path.dirname(fileURLToPath(import.meta.url));
const marketing = path.resolve(aca, "..");
const [comp, guionArg, salidaArg] = process.argv.slice(2);
if (!comp || !guionArg || !salidaArg) { console.error("Uso: node armar-reel.mjs <Composición> <guion.txt> <salida.mp4>"); process.exit(1); }
// Voz: 4.º argumento opcional (por ejemplo public/voz-indeciso.mp3); si no, public/voz.mp3.
const voz = path.join(aca, process.argv[5] ?? "public/voz.mp3");

// 1. Frases del guion, sin etiquetas [así]. Cuántas letras tiene cada una = cuánto dura más o menos.
const frases = fs.readFileSync(path.resolve(guionArg), "utf8").split("\n")
  .map((l) => l.trim()).filter((l) => l && !l.startsWith("#"))
  .map((l) => l.replace(/\[[^\]]*\]/g, "").trim());
const pesos = frases.map((f) => f.replace(/[^\p{L}\p{N}]/gu, "").length);

// 2. Duración y pausas del audio.
const texto = spawnSync("ffmpeg", ["-i", voz, "-af", "silencedetect=noise=-35dB:d=0.15", "-f", "null", "-"], { encoding: "utf8" }).stderr;
const dur = parseFloat(execFileSync("ffprobe", ["-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", voz], { encoding: "utf8" }));
const inicios = [...texto.matchAll(/silence_start: ([\d.]+)/g)].map((m) => +m[1]);
const finales = [...texto.matchAll(/silence_end: ([\d.]+)/g)].map((m) => +m[1]);
const pausas = inicios.map((a, i) => ({ a, b: finales[i] ?? dur })).filter((p) => p.a > 0.3 && p.b < dur - 0.1);
const habla = inicios.length && inicios[inicios.length - 1] > dur - 0.6 ? inicios[inicios.length - 1] : dur;

// 3. Corte ideal de cada frase según sus letras, pegado a la pausa más cercana (sin repetir pausas).
const total = pesos.reduce((x, y) => x + y, 0);
const cortes = [0];
let acum = 0, usadas = new Set();
for (let i = 0; i < frases.length - 1; i++) {
  acum += pesos[i];
  const ideal = (acum / total) * habla;
  let mejor = null;
  pausas.forEach((p, j) => {
    if (usadas.has(j) || p.b <= cortes[cortes.length - 1] + 0.4) return;
    const d = Math.abs((p.a + p.b) / 2 - ideal) - (p.b - p.a) * 1.5; // prefiere pausas largas
    if (!mejor || d < mejor.d) mejor = { d, j };
  });
  if (mejor) { usadas.add(mejor.j); cortes.push(pausas[mejor.j].b - 0.05); } else cortes.push(ideal);
}
const tiempos = { inicios: cortes.map((t) => +t.toFixed(2)), fin: +habla.toFixed(2) };
// Cada reel guarda sus tiempos aparte (src/tiempos-ReelTorneo.json, src/tiempos-ReelRevancha.json…).
fs.writeFileSync(path.join(aca, `src/tiempos-${process.argv[2]}.json`), JSON.stringify(tiempos));
frases.forEach((f, i) => console.log(`${tiempos.inicios[i].toFixed(2).padStart(6)} s  ${f}`));

// 4. Render, volumen parejo (-14 LUFS, el de Instagram) y listo.
const crudo = path.join(aca, "out/crudo.mp4");
execFileSync("npx", ["remotion", "render", "src/index.ts", comp, crudo, "--log=error"], { cwd: aca, stdio: "inherit" });
const salida = path.resolve(marketing, salidaArg);
execFileSync("ffmpeg", ["-y", "-loglevel", "error", "-i", crudo, "-c:v", "copy", "-af", "loudnorm=I=-14:TP=-1.5:LRA=11", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", salida]);
console.log("Listo:", salida);
