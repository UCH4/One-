// Votaciones de grupo que vencieron solas (spec 013). La misma cuenta que la app (Modelo/Grupos.swift).
import { ganadoraEncuesta } from './avisos.js';

export const DIAS = 7;
const segundos = (f) => (typeof f === 'number' ? f : Date.parse(f ?? '') / 1000);

/// Venció sin que nadie la cerrara y todavía no se avisó.
export function vencioSola(e, ahora) {
  if (!e || e.cerrada === true || e.avisadaVencida === true) return false;
  const opciones = e.opciones ?? [];
  const horarios = (e.horarios ?? []).map(segundos);
  if (ahora > segundos(e.fecha) + DIAS * 86400) return true;
  return horarios.length > 0 && horarios.length === opciones.length && horarios.every((h) => h <= ahora);
}

/// Título y texto del aviso.
export function avisoVencida(e, nombreGrupo) {
  const gana = ganadoraEncuesta(e);
  const pregunta = String(e.pregunta ?? '').slice(0, 80);
  let texto;
  if (gana === null) texto = `"${pregunta}" terminó sin votos.`;
  else if ((e.horarios ?? []).length) texto = `Ganó ${e.opciones[gana]}. ${e.autorNombre ?? 'El organizador'} puede armar el partido.`;
  else texto = `Ganó "${e.opciones[gana]}" en "${pregunta}".`;
  return { titulo: `${String(nombreGrupo ?? 'Tu grupo').slice(0, 40)}: terminó la votación`, texto };
}
