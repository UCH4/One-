// Web de Ucha Labs, el estudio que hace One. Hoy vive en la raíz del servidor;
// cuando esté el dominio, va en uchalabs.com.
import { ICONO_ONE, CAPTURA_MAPA, ICONO_ALACENA, CAPTURA_ALACENA } from './imagenes.js';

const IMAGENES = {
  '/img/one.png': [ICONO_ONE, 'image/png'],
  '/img/mapa.jpg': [CAPTURA_MAPA, 'image/jpeg'],
  '/img/alacena.png': [ICONO_ALACENA, 'image/png'],
  '/img/heladera.jpg': [CAPTURA_ALACENA, 'image/jpeg'],
};

/// Las imágenes de la web, o null si el camino no es una.
export function imagenEstudio(camino) {
  const imagen = IMAGENES[camino];
  if (!imagen) return null;
  const [datos, tipo] = imagen;
  const bytes = Uint8Array.from(atob(datos), (c) => c.charCodeAt(0));
  return new Response(bytes, { headers: { 'Content-Type': tipo, 'Cache-Control': 'public, max-age=86400' } });
}

export function paginaEstudio() {
  const html = `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Ucha Labs · Apps simples para cosas de todos los días</title>
<meta name="description" content="Ucha Labs es un estudio independiente de Argentina. Hacemos One, la app para encontrar un partido de fútbol cerca o los jugadores que te faltan, y AlacenaApp, para ordenar las compras de la casa.">
<meta property="og:title" content="Ucha Labs">
<meta property="og:description" content="Apps simples para cosas de todos los días. Hacemos One: encontrá un partido cerca o los jugadores que te faltan.">
<meta property="og:image" content="/img/one.png">
<link rel="icon" href="/img/one.png">
<style>
  :root { color-scheme: dark; --fondo: #0b0f0d; --texto: #f2f5f3; --tenue: #9aa8a1; --lima: #d8f34e; --verde: #0e3b2a; --verde2: #15503a; --linea: #1f2a25; }
  * { box-sizing: border-box; }
  body { margin: 0; background: var(--fondo); color: var(--texto); font: 17px/1.5 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
  .ancho { width: min(1040px, 100% - 40px); margin: 0 auto; }
  header { padding: 28px 0; display: flex; align-items: center; justify-content: space-between; }
  .marca { font-weight: 900; font-size: 20px; letter-spacing: 0.5px; }
  .marca span { color: var(--lima); }
  header a { color: var(--tenue); text-decoration: none; font-weight: 600; font-size: 15px; }
  header a:hover { color: var(--texto); }
  .portada { padding: 72px 0 88px; }
  h1 { font-size: clamp(44px, 8vw, 88px); line-height: 0.98; letter-spacing: -2px; margin: 0 0 22px; font-weight: 900; }
  h1 em { font-style: normal; color: var(--lima); }
  .bajada { font-size: clamp(18px, 2.4vw, 22px); color: var(--tenue); max-width: 620px; margin: 0; }
  h2 { font-size: 14px; letter-spacing: 2px; text-transform: uppercase; color: var(--tenue); margin: 0 0 18px; font-weight: 700; }
  .proyecto { background: var(--verde); border-radius: 28px; display: grid; grid-template-columns: 1.1fr 0.9fr; overflow: hidden; }
  .proyecto .texto { padding: 48px; display: flex; flex-direction: column; justify-content: center; }
  .app { display: flex; align-items: center; gap: 16px; margin-bottom: 22px; }
  .app img { width: 64px; height: 64px; border-radius: 16px; }
  .app strong { font-size: 32px; font-weight: 900; display: block; line-height: 1; }
  .app small { color: #c9ded3; font-size: 14px; }
  .proyecto h3 { font-size: clamp(28px, 4vw, 40px); line-height: 1.05; margin: 0 0 14px; letter-spacing: -0.5px; }
  .proyecto h3 em { font-style: normal; color: var(--lima); }
  .proyecto p { color: #c9ded3; margin: 0 0 26px; }
  .puntos { list-style: none; padding: 0; margin: 0 0 30px; display: grid; gap: 10px; }
  .puntos li { padding-left: 26px; position: relative; color: #e4efe9; }
  .puntos li::before { content: ""; position: absolute; left: 0; top: 9px; width: 10px; height: 10px; border-radius: 50%; background: var(--lima); }
  .botones { display: flex; gap: 12px; flex-wrap: wrap; }
  .boton { display: inline-block; text-decoration: none; font-weight: 700; padding: 15px 22px; border-radius: 12px; }
  .principal { background: var(--lima); color: #0a2c1f; }
  .secundario { background: var(--verde2); color: #fff; }
  .captura { background: var(--verde2); display: flex; align-items: flex-end; justify-content: center; padding: 40px 40px 0; }
  .captura img { width: min(300px, 100%); border-radius: 26px 26px 0 0; display: block; box-shadow: 0 -10px 40px rgba(0,0,0,0.35); }
  /* Cada proyecto: fondo oscuro, panel medio y un solo color fuerte. AlacenaApp: madera y menta de la heladera. */
  .alacena { margin-top: 28px; background: #3b2619; }
  .alacena .captura, .alacena .secundario { background: #563a27; }
  .alacena h3 em { color: #8fe3d0; }
  .alacena .app small, .alacena p { color: #e3d3c3; }
  .alacena .puntos li { color: #f3e9de; }
  .alacena .principal { background: #8fe3d0; color: #0d332b; }
  .alacena .puntos li::before { background: #8fe3d0; }
  .seccion { padding: 72px 0 0; }
  .pronto { border: 1px dashed var(--linea); border-radius: 20px; padding: 28px; color: var(--tenue); }
  .pronto strong { color: var(--texto); }
  footer { margin-top: 88px; padding: 28px 0 44px; border-top: 1px solid var(--linea); display: flex; justify-content: space-between; flex-wrap: wrap; gap: 12px; color: var(--tenue); font-size: 14px; }
  footer a { color: var(--tenue); margin-left: 18px; }
  footer a:hover { color: var(--texto); }
  @media (max-width: 760px) {
    .proyecto { grid-template-columns: 1fr; }
    .proyecto .texto { padding: 32px 24px; }
    .portada { padding: 40px 0 56px; }
    footer a { margin: 0 18px 0 0; }
  }
</style>
</head>
<body>
<div class="ancho">
  <header>
    <div class="marca">Ucha<span>Labs</span></div>
    <a href="https://instagram.com/ucha.lab">Instagram</a>
  </header>

  <section class="portada">
    <h1>Apps simples para <em>cosas de todos los días.</em></h1>
    <p class="bajada">Somos un estudio independiente de Argentina. Hacemos apps chicas, rápidas y sin vueltas, probadas con gente real desde el primer día.</p>
  </section>

  <h2>Proyectos</h2>
  <section class="proyecto">
    <div class="texto">
      <div class="app">
        <img src="/img/one.png" alt="Ícono de One">
        <div><strong>One</strong><small>Android · prueba en Google Play</small></div>
      </div>
      <h3>Encontrá un partido cerca o <em>los jugadores que te faltan.</em></h3>
      <p>Para los que juegan al fútbol y siempre les falta uno.</p>
      <ul class="puntos">
        <li>Partidos de 5, 7 y 11 en el mapa, cerca tuyo.</li>
        <li>Pedís sumarte y quien organiza te acepta.</li>
        <li>Lo mandás al grupo de WhatsApp y se anotan sin la app.</li>
        <li>Partido fijo semanal, equipos parejos y reputación.</li>
      </ul>
      <div class="botones">
        <a class="boton principal" href="/probar">Probar en Google Play</a>
        <a class="boton secundario" href="https://instagram.com/ucha.lab">Seguir novedades</a>
      </div>
    </div>
    <div class="captura"><img src="/img/mapa.jpg" alt="El mapa de One con partidos en Buenos Aires"></div>
  </section>

  <section class="proyecto alacena">
    <div class="texto">
      <div class="app">
        <img src="/img/alacena.png" alt="Ícono de AlacenaApp">
        <div><strong>AlacenaApp</strong><small>Web · en prueba</small></div>
      </div>
      <h3>Subís el ticket del súper y <em>la casa se ordena.</em></h3>
      <p>Para los que comparten casa y nunca saben quién pagó qué.</p>
      <ul class="puntos">
        <li>Subís varios tickets juntos: foto o PDF.</li>
        <li>Te dice quién le debe a quién.</li>
        <li>Ves tu heladera y lo que está por vencer.</li>
        <li>Recetas con lo que ya tenés, también para semanas sin tiempo.</li>
      </ul>
      <div class="botones">
        <a class="boton principal" href="https://almacena-38e31.web.app">Probarla sin cuenta</a>
        <a class="boton secundario" href="https://almacena-38e31.web.app/privacidad.html">Privacidad</a>
      </div>
    </div>
    <div class="captura"><img src="/img/heladera.jpg" alt="La heladera de AlacenaApp con los productos de la casa"></div>
  </section>

  <section class="seccion">
    <h2>Lo que viene</h2>
    <div class="pronto"><strong>Más proyectos en camino.</strong> Seguinos en Instagram para enterarte primero y probar lo nuevo.</div>
  </section>

  <footer>
    <span>© 2026 Ucha Labs · Argentina</span>
    <span><a href="/terminos">Términos de One</a><a href="/privacidad">Privacidad</a><a href="https://instagram.com/ucha.lab">@ucha.lab</a></span>
  </footer>
</div>
</body>
</html>`;
  return new Response(html, { headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=600' } });
}

/// /probar: la página para las historias de Instagram. Tres pasos para ser tester de One en Google Play:
/// unirse al grupo (GRUPO_TESTERS), aceptar la prueba y bajarla. Sin el grupo cargado, avisa que falta poco.
export function paginaProbar(entorno = {}) {
  const PAQUETE = 'com.uch4.OneMore';
  const grupo = typeof entorno.GRUPO_TESTERS === 'string' && entorno.GRUPO_TESTERS.startsWith('https://groups.google.com/') ? entorno.GRUPO_TESTERS : '';
  const pasos = grupo ? `
    <ol class="pasos">
      <li><span class="n">1</span><div><strong>Unite al grupo de testers</strong><p>Tocá "Unirse al grupo" con la cuenta de Google de tu celular. Nadie ve tu mail.</p>
        <a class="boton principal" href="${grupo}">Unirme al grupo</a></div></li>
      <li><span class="n">2</span><div><strong>Aceptá la prueba</strong><p>Tocá "Convertirme en verificador". Si dice que no tenés acceso, esperá un minuto y volvé a entrar.</p>
        <a class="boton principal" href="https://play.google.com/apps/testing/${PAQUETE}">Aceptar la prueba</a></div></li>
      <li><span class="n">3</span><div><strong>Bajala de Google Play</strong><p>Instalala como cualquier app. Usala unos días: cada partido que armes nos ayuda.</p>
        <a class="boton secundario" href="https://play.google.com/store/apps/details?id=${PAQUETE}">Abrir en Google Play</a></div></li>
    </ol>` : `
    <div class="pronto"><strong>Se abre muy pronto.</strong> Seguinos en Instagram y te avisamos.<br><br>
      <a class="boton principal" href="https://instagram.com/ucha.lab">Enterate en Instagram</a></div>`;
  const html = `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Probá One · Ucha Labs</title>
<meta name="description" content="Sumate a la prueba de One en Google Play: encontrá un partido de fútbol cerca o los jugadores que te faltan.">
<meta property="og:title" content="Probá One antes que nadie">
<meta property="og:description" content="Sumate a la prueba en Google Play. Es gratis y tarda un minuto.">
<meta property="og:image" content="/img/one.png">
<link rel="icon" href="/img/one.png">
<style>
  :root { color-scheme: dark; --fondo: #0e3b2a; --texto: #f2f5f3; --tenue: #c9ded3; --lima: #d8f34e; --panel: #15503a; }
  * { box-sizing: border-box; }
  body { margin: 0; background: var(--fondo); color: var(--texto); font: 17px/1.45 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
  main { width: min(560px, 100% - 36px); margin: 0 auto; padding: 36px 0 48px; }
  .app { display: flex; align-items: center; gap: 14px; font-weight: 900; font-size: 26px; }
  .app img { width: 56px; height: 56px; border-radius: 14px; }
  h1 { font-size: clamp(38px, 10vw, 56px); line-height: 1; letter-spacing: -1px; margin: 28px 0 12px; font-weight: 900; }
  h1 em { font-style: normal; color: var(--lima); }
  .bajada { color: var(--tenue); margin: 0 0 28px; }
  .pasos { list-style: none; padding: 0; margin: 0; display: grid; gap: 14px; }
  .pasos li { background: var(--panel); border-radius: 20px; padding: 20px; display: flex; gap: 14px; }
  .n { flex: none; width: 34px; height: 34px; border-radius: 50%; background: var(--lima); color: #0a2c1f; font-weight: 900; display: grid; place-items: center; }
  .pasos strong { font-size: 19px; }
  .pasos p { color: var(--tenue); margin: 4px 0 14px; font-size: 15px; }
  .boton { display: inline-block; text-decoration: none; font-weight: 800; padding: 13px 20px; border-radius: 12px; }
  .principal { background: var(--lima); color: #0a2c1f; }
  .secundario { background: #0e3b2a; color: #fff; }
  .pronto { background: var(--panel); border-radius: 20px; padding: 24px; color: var(--tenue); }
  .pronto strong { color: var(--texto); }
  .nota { color: var(--tenue); font-size: 14px; margin-top: 24px; }
  .nota a { color: var(--tenue); }
</style>
</head>
<body>
<main>
  <div class="app"><img src="/img/one.png" alt="">One</div>
  <h1>Probala antes <em>que nadie</em></h1>
  <p class="bajada">Encontrá un partido de fútbol cerca o los jugadores que te faltan. Gratis, en Android.</p>
  ${pasos}
  <p class="nota">Por ahora solo para Android. Si tenías la beta de antes, desinstalala primero: tu cuenta y tus partidos quedan.<br>
    <a href="/terminos">Términos</a> · <a href="/privacidad">Privacidad</a> · <a href="https://instagram.com/ucha.lab">@ucha.lab</a></p>
</main>
</body>
</html>`;
  return new Response(html, { headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=300' } });
}
