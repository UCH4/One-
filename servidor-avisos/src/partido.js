// Página del enlace de un partido: https://.../p/ID
// Se comparte por WhatsApp: muestra qué falta y abre One en ese partido (onefutbol://partido/ID).
import { cuando, faltantes } from './avisos.js';

export { faltantes };

const NIVELES = { tranqui: 'Tranqui', intermedio: 'Intermedio', competitivo: 'Competitivo' };
const TIPOS = { femenino: 'Femenino', mixto: 'Mixto' };
/// "Intermedio" o "Tranqui · Femenino": como en la app.
export function etiqueta(p) {
  const nivel = NIVELES[p.nivel] ?? 'Intermedio';
  return TIPOS[p.tipo] ? `${nivel} · ${TIPOS[p.tipo]}` : nivel;
}

const escapar = (texto) => String(texto ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

/// La imagen de la vista previa en WhatsApp: "FALTAN 2", "COMPLETO" o la general.
export function imagenEnlace(visible, total) {
  const base = 'https://raw.githubusercontent.com/UCH4/One-/main/marketing/posts';
  if (!visible) return `${base}/enlace-partido.png`;
  if (total <= 0) return `${base}/enlace/completo.png`;
  return `${base}/enlace/faltan-${Math.min(total, 10)}.png`;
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
  // Para los que no tienen la app: dejan su nombre y quien organiza los acepta.
  const anotarse = visible && total > 0 && p.fecha > ahora
    ? `<form class="panel" method="post" action="/p/${encodeURIComponent(id)}/voy">
       <div class="tenue">¿No tenés One? Anotate con tu nombre</div>
       <input name="nombre" maxlength="30" minlength="2" required placeholder="Tu nombre" autocomplete="given-name">
       <select name="puesto" aria-label="Puesto">${faltan.map((f) => `<option value="${escapar(f.clave)}">${escapar(f.puesto)}</option>`).join('')}</select>
       <button class="boton secundario" type="submit">Anotarme</button>
       <p class="nota">Le llega a ${escapar(p.organizadorNombre)}. Si te acepta, tu nombre queda en el partido.</p>
     </form>`
    : '';
  const agendar = visible && p.fecha > ahora ? `<a class="boton secundario" href="/p/${encodeURIComponent(id)}.ics">Agregar al calendario</a>` : '';
  const descarga = descargaAndroid
    ? `<a class="boton secundario" href="${escapar(descargaAndroid)}">Bajar One de Google Play (Android)</a><p class="nota">En 3 toques: te unís a la prueba y la bajás de Play. Después volvé a este link. En iPhone sale pronto.</p>`
    : '';
  const html = `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${titulo}</title>
<meta property="og:title" content="${titulo}">
<meta property="og:description" content="${descripcion}">
<meta property="og:image" content="${imagenEnlace(visible, total)}">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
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
  /* Dentro del recuadro, el botón va más oscuro: con el mismo verde no se ve. */
  .panel .secundario { background: #0e3b2a; }
  .nota { font-size: 14px; }
  form p { margin: 8px 0 0; }
  input, select { box-sizing: border-box; width: 100%; font: inherit; color: #fff; background: #0e3b2a; border: 1px solid #3b7259;
    border-radius: 10px; padding: 12px; margin: 8px 0 4px; }
  form .boton { width: 100%; border: 0; font: inherit; font-weight: 700; cursor: pointer; margin: 8px 0 0; }
</style>
</head>
<body>
<main>
  <h1>${visible && total > 0 ? `<span class="lima">${total === 1 ? 'Falta 1' : `Faltan ${total}`}</span> para jugar` : 'Partido en <span class="lima">One</span>'}</h1>
  ${detalle}
  <a class="boton principal" href="${abrir}">Abrir en One y pedir lugar</a>
  ${anotarse}
  ${agendar}
  ${descarga}
</main>
</body>
</html>`;
  return new Response(html, { headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=60' } });
}

/// Respuesta después de anotarse por el link: listo, o qué salió mal.
export function paginaAnotado(id, resultado, descargaAndroid) {
  const volver = `/p/${encodeURIComponent(id)}`;
  const bien = resultado && !resultado.error;
  const cuerpo = bien
    ? `<h1>Listo, <span class="lima">${escapar(resultado.nombre)}</span></h1>
       <p>Le avisamos a ${escapar(resultado.partido.organizadorNombre)}. Si te acepta, tu nombre queda en el partido de ${escapar(resultado.partido.direccion)}, ${escapar(cuando(resultado.partido.fecha))}.</p>
       <a class="boton principal" href="${volver}.ics">Agregar al calendario</a>
       ${descargaAndroid ? `<a class="boton secundario" href="${escapar(descargaAndroid)}">Bajar One de Google Play (Android)</a><p class="nota">Con la app ves quién juega, chateás con el equipo y te avisamos de partidos cerca.</p>` : ''}`
    : `<h1>No pudimos <span class="lima">anotarte</span></h1>
       <p>${escapar(resultado?.error ?? 'Algo falló. Probá de nuevo en un rato.')}</p>
       <a class="boton principal" href="${volver}">Volver al partido</a>`;
  const html = `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>${bien ? 'Listo' : 'No pudimos anotarte'} · One</title>
<style>
  :root { color-scheme: dark; }
  body { margin: 0; min-height: 100vh; display: grid; place-items: center; background: #0e3b2a; color: #fff;
    font: 17px/1.45 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
  main { width: min(420px, 100% - 40px); padding: 32px 0; }
  h1 { font-size: 34px; line-height: 1.1; margin: 0 0 12px; }
  .lima { color: #d8f34e; }
  p { color: #c9ded3; margin: 0 0 20px; }
  .boton { display: block; text-align: center; text-decoration: none; font-weight: 700; padding: 16px; border-radius: 12px; margin-bottom: 12px; }
  .principal { background: #d8f34e; color: #0a2c1f; }
  .secundario { background: #15503a; color: #fff; }
  .nota { font-size: 14px; }
</style>
</head>
<body>
<main>
  ${cuerpo}
</main>
</body>
</html>`;
  return new Response(html, { status: bien ? 200 : 400, headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store' } });
}

// ---------- Calendario (.ics) ----------

/// "20261230T230000Z": la hora en UTC, como pide el formato de calendario.
const horaICS = (segundos) => new Date(segundos * 1000).toISOString().replace(/[-:]/g, '').replace(/\.\d{3}/, '');
/// En los textos del calendario, la barra, el punto y coma, la coma y los saltos de línea van con barra adelante.
const textoICS = (texto) => String(texto ?? '').replace(/\\/g, '\\\\').replace(/;/g, '\\;').replace(/,/g, '\\,').replace(/\r?\n/g, '\\n');

/// Las líneas largas se cortan en pedazos de hasta 75 bytes; los que siguen empiezan con un espacio.
function plegar(linea) {
  const codificar = new TextEncoder();
  if (codificar.encode(linea).length <= 75) return linea;
  const partes = [];
  let actual = '';
  let largo = 0;
  for (const letra of linea) {
    const bytes = codificar.encode(letra).length;
    if (largo + bytes > (partes.length ? 74 : 75)) {
      partes.push(actual);
      actual = '';
      largo = 0;
    }
    actual += letra;
    largo += bytes;
  }
  partes.push(actual);
  return partes.join('\r\n ');
}

/// El partido para agregar al calendario, o null si es privado, de un grupo, cancelado o ya pasó.
export function calendarioPartido(id, p, enlace, ahora = Date.now() / 1000) {
  if (!p || p.cancelado || p.privado || p.grupoId || !(p.fecha > ahora - 3600)) return null;
  const duracion = Number(p.formato) === 11 ? 105 * 60 : 60 * 60;
  const lugar = p.zona ? `${p.direccion}, ${p.zona}` : p.direccion;
  const lineas = [
    'BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//One//Partidos//ES', 'CALSCALE:GREGORIAN', 'METHOD:PUBLISH',
    'BEGIN:VEVENT',
    `UID:${id}@one-avisos`,
    `DTSTAMP:${horaICS(ahora)}`,
    `DTSTART:${horaICS(p.fecha)}`,
    `DTEND:${horaICS(p.fecha + duracion)}`,
    `SUMMARY:${textoICS(`Fútbol ${p.formato} · ${p.direccion}`)}`,
    `LOCATION:${textoICS(lugar)}`,
    `DESCRIPTION:${textoICS(`Partido de One${p.precio > 0 ? ` · $${p.precio} por jugador` : ''}\n${enlace}`)}`,
    `URL:${enlace}`,
    'END:VEVENT', 'END:VCALENDAR',
  ];
  return lineas.map(plegar).join('\r\n') + '\r\n';
}
