// Página del enlace de un partido: https://.../p/ID
// Se comparte por WhatsApp: muestra qué falta y abre One en ese partido (onefutbol://partido/ID).
import { POSICIONES, cuando } from './avisos.js';

const NIVELES = { tranqui: 'Tranqui', intermedio: 'Intermedio', competitivo: 'Competitivo' };
const TIPOS = { femenino: 'Femenino', mixto: 'Mixto' };
/// "Intermedio" o "Tranqui · Femenino": como en la app.
export function etiqueta(p) {
  const nivel = NIVELES[p.nivel] ?? 'Intermedio';
  return TIPOS[p.tipo] ? `${nivel} · ${TIPOS[p.tipo]}` : nivel;
}

const escapar = (texto) => String(texto ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

/// Puestos que todavía faltan: los pedidos menos los ocupados y los guardados para amigos.
export function faltantes(p) {
  const lista = [];
  const ocupados = {};
  for (const puesto of Object.values(p.aceptados ?? {})) ocupados[puesto] = (ocupados[puesto] ?? 0) + 1;
  for (const [id, puesto] of Object.entries(p.reservados ?? {})) {
    if (!(p.aceptados ?? {})[id]) ocupados[puesto] = (ocupados[puesto] ?? 0) + 1;
  }
  for (const [puesto, cantidad] of Object.entries(p.cupos ?? {})) {
    const libres = Number(cantidad) - (ocupados[puesto] ?? 0);
    if (libres > 0) lista.push({ puesto: POSICIONES[puesto] ?? puesto, libres });
  }
  return lista;
}

export function paginaPartido(id, p, descargaAndroid, ahora = Date.now() / 1000) {
  const abrir = `onefutbol://partido/${encodeURIComponent(id)}`;
  // Privados, de grupo, cancelados o viejos: no se muestran los datos.
  const visible = p && !p.cancelado && !p.privado && !p.grupoId && p.fecha > ahora - 3600;
  const faltan = visible ? faltantes(p) : [];
  const total = faltan.reduce((n, f) => n + f.libres, 0);
  const titulo = !visible ? 'Partido de One'
    : total === 0 ? `Partido completo · ${escapar(p.direccion)}`
    : `${total === 1 ? 'Falta 1' : `Faltan ${total}`} · ${escapar(p.direccion)}`;
  const descripcion = visible ? `Fútbol ${escapar(p.formato)} · ${escapar(etiqueta(p))} · ${escapar(cuando(p.fecha))}${p.precio > 0 ? ` · $${escapar(p.precio)} por jugador` : ''}` : 'Abrilo en One para verlo.';
  const filas = faltan.map((f) => `<div class="fila"><span>${escapar(f.puesto)}</span><b>${f.libres}</b></div>`).join('');
  const detalle = !visible
    ? '<p>Este partido es privado o ya no está disponible. Abrilo en One para ver si podés sumarte.</p>'
    : `<p>${escapar(p.organizadorNombre)} arma fútbol ${escapar(p.formato)} en <b>${escapar(p.direccion)}</b>${p.zona ? `, ${escapar(p.zona)}` : ''}.<br>${escapar(cuando(p.fecha))}${p.precio > 0 ? ` · $${escapar(p.precio)} por jugador` : ''}<br>Nivel: ${escapar(etiqueta(p))}</p>
       ${total > 0 ? `<div class="panel"><div class="tenue">Buscan</div>${filas}</div>` : '<p>Está completo, pero podés anotarte de suplente.</p>'}`;
  const descarga = descargaAndroid
    ? `<a class="boton secundario" href="${escapar(descargaAndroid)}">Bajar One para Android (beta)</a><p class="nota">Te anotás con tu mail y te llega para instalarla. Después volvé a este link. En iPhone sale pronto.</p>`
    : '';
  const html = `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${titulo}</title>
<meta property="og:title" content="${titulo}">
<meta property="og:description" content="${descripcion}">
<meta property="og:image" content="https://raw.githubusercontent.com/UCH4/One-/main/marketing/posts/enlace-partido.png">
<style>
  :root { color-scheme: dark; }
  body { margin: 0; min-height: 100vh; display: grid; place-items: center; background: #0e3b2a; color: #fff;
    font: 17px/1.45 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
  main { width: min(420px, 100% - 40px); padding: 32px 0; }
  h1 { font-size: 34px; line-height: 1.1; margin: 0 0 12px; }
  .lima { color: #d8f34e; }
  p { color: #c9ded3; margin: 0 0 20px; }
  .panel { background: #15503a; border-radius: 14px; padding: 14px 18px; margin-bottom: 22px; }
  .fila { display: flex; justify-content: space-between; padding: 8px 0; border-top: 1px solid #3b7259; }
  .fila b { color: #d8f34e; }
  .tenue { color: #c9ded3; font-size: 14px; margin-bottom: 4px; }
  .boton { display: block; text-align: center; text-decoration: none; font-weight: 700; padding: 16px; border-radius: 12px; margin-bottom: 12px; }
  .principal { background: #d8f34e; color: #0a2c1f; }
  .secundario { background: #15503a; color: #fff; }
  .nota { font-size: 14px; }
</style>
</head>
<body>
<main>
  <h1>${visible && total > 0 ? `<span class="lima">${total === 1 ? 'Falta 1' : `Faltan ${total}`}</span> para jugar` : 'Partido en <span class="lima">One</span>'}</h1>
  ${detalle}
  <a class="boton principal" href="${abrir}">Abrir en One y pedir lugar</a>
  ${descarga}
</main>
</body>
</html>`;
  return new Response(html, { headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=60' } });
}
