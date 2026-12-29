// Invitar a un grupo por link: https://uchalabs.pages.dev/g/CODIGO
// Quien creó el grupo genera el código (campo "codigo" del grupo, de 10 letras y números al azar).
// Con el link, cualquiera con cuenta entra solo (POST /unirse-grupo). Si el dueño lo bloqueó, no entra.

export const MAXIMO_GRUPO = 40;
export const codigoValido = (c) => typeof c === 'string' && /^[A-Z0-9]{10}$/.test(c);

/// Cómo queda el grupo con uid adentro. null si no puede entrar (con el motivo en .error).
export function sumarAlGrupo(grupo, uid, nombre) {
  if (!grupo) return { error: 'Ese link ya no sirve.' };
  const miembros = { ...(grupo.miembros ?? {}) };
  if (miembros[uid]) return { yaEstaba: true };
  const invitados = { ...(grupo.invitados ?? {}) };
  delete invitados[uid];
  if (Object.keys(miembros).length + Object.keys(invitados).length >= MAXIMO_GRUPO) return { error: `El grupo ya tiene ${MAXIMO_GRUPO} personas.` };
  const limpio = String(nombre ?? '').trim().slice(0, 40);
  if (!limpio) return { error: 'Completá tu nombre en el perfil.' };
  miembros[uid] = limpio;
  return { miembros, ids: Object.keys(miembros), invitados, invitadosIds: Object.keys(invitados) };
}

const escapar = (t) => String(t ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

export function paginaGrupo(codigoCrudo, nombreGrupo, descargaAndroid) {
  const codigo = String(codigoCrudo ?? '').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 10);
  const titulo = nombreGrupo ? `Sumate a "${escapar(nombreGrupo)}" en One` : 'Sumate al grupo en One';
  const descarga = descargaAndroid
    ? `<a class="boton secundario" href="${escapar(descargaAndroid)}">Bajar One de Google Play (Android)</a><p class="nota">En 3 toques: te unís a la prueba y la bajás de Play. En iPhone sale pronto.</p>`
    : '';
  const html = `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${titulo}</title>
<meta property="og:title" content="${titulo}">
<meta property="og:description" content="Partidos, votaciones y chat del grupo, todo en un lugar.">
<meta property="og:image" content="https://raw.githubusercontent.com/UCH4/One-/main/marketing/posts/enlace-partido.png">
<style>
  :root { color-scheme: dark; }
  body { margin: 0; min-height: 100vh; display: grid; place-items: center; background: #0e3b2a; color: #fff;
    font: 17px/1.45 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
  main { width: min(420px, 100% - 40px); padding: 32px 0; }
  h1 { font-size: 32px; line-height: 1.1; margin: 0 0 10px; }
  .lima { color: #d8f34e; }
  p { color: #c9ded3; margin: 0 0 22px; }
  .boton { display: block; text-align: center; text-decoration: none; font-weight: 700; padding: 16px; border-radius: 12px; margin-bottom: 12px; }
  .principal { background: #d8f34e; color: #0a2c1f; }
  .secundario { background: #15503a; color: #fff; }
  .nota { font-size: 14px; }
  ol { color: #c9ded3; padding-left: 20px; margin: 22px 0 0; }
</style>
</head>
<body>
<main>
  <h1>Te invitaron a ${nombreGrupo ? `<span class="lima">${escapar(nombreGrupo)}</span>` : 'un grupo'} en One</h1>
  <p>El grupo de fútbol, ordenado: partidos, votación del día y chat.</p>
  <a class="boton principal" href="onefutbol://grupo/${codigo}">Abrir One y entrar al grupo</a>
  ${descarga}
  <ol>
    <li>Si todavía no tenés la app, bajala y creá tu cuenta.</li>
    <li>Volvé a este mensaje y tocá <b>Abrir One y entrar al grupo</b>.</li>
  </ol>
</main>
</body>
</html>`;
  return new Response(html, { headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=300' } });
}
