// Página del enlace de invitación: https://.../amigo/CODIGO
// Si la app ya está instalada, el botón la abre y agrega al amigo (onefutbol://amigo/CODIGO).
// Si no, lleva a bajarla; después se vuelve a tocar el enlace.

const escapar = (texto) => texto.replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

export function paginaInvitacion(codigoCrudo, descargaAndroid) {
  const codigo = (codigoCrudo || '').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 8);
  const abrir = `onefutbol://amigo/${codigo}`;
  const descarga = descargaAndroid
    ? `<a class="boton secundario" href="${escapar(descargaAndroid)}">Bajar One para Android (beta)</a><p class="nota">Es la versión de prueba: te anotás con tu mail y te llega para instalarla. En iPhone sale pronto.</p>`
    : '<p class="nota">La descarga para Android abre pronto.</p>';
  const html = `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sumate a One</title>
<meta property="og:title" content="Sumate a One">
<meta property="og:description" content="Armá partidos de fútbol con tus amigos.">
<style>
  :root { color-scheme: dark; }
  body { margin: 0; min-height: 100vh; display: grid; place-items: center; background: #0e3b2a; color: #fff;
    font: 17px/1.45 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
  main { width: min(420px, 100% - 40px); padding: 32px 0; }
  h1 { font-size: 34px; line-height: 1.1; margin: 0 0 10px; }
  .lima { color: #d8f34e; }
  p { color: #c9ded3; margin: 0 0 22px; }
  .codigo { font-size: 40px; font-weight: 800; letter-spacing: 4px; color: #d8f34e; margin: 4px 0 24px; }
  .boton { display: block; text-align: center; text-decoration: none; font-weight: 700; padding: 16px; border-radius: 12px; margin-bottom: 12px; }
  .principal { background: #d8f34e; color: #0a2c1f; }
  .secundario { background: #15503a; color: #fff; }
  .nota { font-size: 14px; }
  ol { color: #c9ded3; padding-left: 20px; margin: 22px 0 0; }
</style>
</head>
<body>
<main>
  <h1>Te invitaron a <span class="lima">One</span></h1>
  <p>Armá partidos de fútbol, encontrá jugadores cerca y chateá con tus amigos.</p>
  <a class="boton principal" href="${abrir}">Abrir One y agregar amigo</a>
  ${descarga}
  <ol>
    <li>Si todavía no tenés la app, bajala y creá tu cuenta.</li>
    <li>Volvé a este mensaje y tocá <b>Abrir One y agregar amigo</b>.</li>
  </ol>
  <p class="nota" style="margin-top:22px">O agregalo a mano en Perfil → Amigos con el código:</p>
  <div class="codigo">${escapar(codigo)}</div>
</main>
</body>
</html>`;
  return new Response(html, { headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=3600' } });
}
