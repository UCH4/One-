// Base musical propia (sin copyright): 120 bpm, bombo, hi-hat, bajo y acorde. Sale public/musica.wav
import fs from "node:fs";
const sr = 44100, dur = 22, n = sr * dur, bpm = 120, beat = 60 / bpm;
const out = new Float32Array(n);
const bajo = [55, 55, 65.41, 49]; // La, La, Do, Sol (por compás)
const acorde = [[220, 261.6, 329.6], [220, 261.6, 329.6], [261.6, 329.6, 392], [196, 246.9, 293.7]];
for (let i = 0; i < n; i++) {
  const t = i / sr, b = t / beat, enBeat = (b % 1) * beat, compas = Math.floor(b / 4) % 4;
  let s = 0;
  // bombo en cada tiempo
  s += Math.sin(2 * Math.PI * (50 + 90 * Math.exp(-enBeat * 30)) * enBeat) * Math.exp(-enBeat * 9) * 0.9;
  // hi-hat en contratiempo
  const medio = ((b + 0.5) % 1) * beat;
  s += (Math.random() * 2 - 1) * Math.exp(-medio * 60) * 0.18;
  // clap en 2 y 4
  if (Math.floor(b) % 2 === 1) s += (Math.random() * 2 - 1) * Math.exp(-enBeat * 25) * 0.25;
  // bajo en corcheas
  const corchea = ((b * 2) % 1) * beat / 2;
  s += Math.sign(Math.sin(2 * Math.PI * bajo[compas] * t)) * Math.exp(-corchea * 6) * 0.12;
  // acorde suave
  for (const f of acorde[compas]) s += Math.sin(2 * Math.PI * f * t) * 0.035;
  // intro sin bombo los primeros 2 s, y fade final
  const env = Math.min(1, t / 0.3) * Math.min(1, (dur - t) / 1.5);
  out[i] = Math.tanh(s) * env * 0.7;
}
const buf = Buffer.alloc(44 + n * 2);
buf.write("RIFF", 0); buf.writeUInt32LE(36 + n * 2, 4); buf.write("WAVEfmt ", 8);
buf.writeUInt32LE(16, 16); buf.writeUInt16LE(1, 20); buf.writeUInt16LE(1, 22);
buf.writeUInt32LE(sr, 24); buf.writeUInt32LE(sr * 2, 28); buf.writeUInt16LE(2, 32); buf.writeUInt16LE(16, 34);
buf.write("data", 36); buf.writeUInt32LE(n * 2, 40);
for (let i = 0; i < n; i++) buf.writeInt16LE(Math.round(Math.max(-1, Math.min(1, out[i])) * 32767), 44 + i * 2);
fs.writeFileSync("public/musica.wav", buf);
console.log("public/musica.wav listo");
