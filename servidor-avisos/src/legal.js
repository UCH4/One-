// Términos, privacidad y cómo borrar la cuenta: las tiendas piden que estén en la web.
// Al cambiar algo importante, actualizar la fecha.

const ACTUALIZADO = '24 de diciembre de 2026';
const CONTACTO = '<a href="mailto:uchalabs@gmail.com">uchalabs@gmail.com</a> o a <a href="https://instagram.com/uchalabs">@uchalabs en Instagram</a>';

const TERMINOS = `
<h1>Términos y <span class="lima">condiciones</span></h1>
<p class="nota">Actualizados el ${ACTUALIZADO}.</p>
<p>One es una app para encontrar partidos de fútbol cerca y sumar a los jugadores que faltan. La hace Ucha Labs, un estudio independiente de Argentina. Al usar One aceptás estos términos.</p>

<h2>Quién puede usarla</h2>
<p>Tenés que tener 13 años o más. Si tenés menos de 18, usala con permiso de tu madre, padre o tutor, y no vayas solo a un partido con gente que no conocés.</p>

<h2>Qué es y qué no es One</h2>
<p>One conecta personas. Los partidos los organizan los propios usuarios: One no organiza los partidos, no es dueña de las canchas y no está en el lugar. Cada persona juega bajo su propia responsabilidad. One no responde por lesiones, daños, objetos perdidos ni por lo que pase antes, durante o después de un partido.</p>

<h2>Plata</h2>
<p>Si un partido tiene precio, es para pagar la cancha y se arregla entre los jugadores y quien organiza (por ejemplo, con su alias). One no cobra, no recibe ni guarda esa plata, y no interviene si hay un problema con un pago. En One no se permiten apuestas.</p>

<h2>Reglas de convivencia</h2>
<ul>
<li>Nada de insultos, acoso, amenazas, discriminación ni contenido sexual u ofensivo.</li>
<li>No publiques partidos falsos ni intentes engañar a nadie.</li>
<li>Si te anotás, andá. Si no podés, bajate con tiempo: las faltas quedan en tu reputación.</li>
<li>Usá un nombre, apodo y foto que no se hagan pasar por otra persona. Nada de fotos con desnudos, violencia, armas, drogas o contenido ofensivo.</li>
</ul>
<p>Podés reportar o bloquear a cualquiera desde la app. Revisamos los reportes en menos de 24 horas y podemos borrar contenido o cuentas que no cumplan, sin aviso.</p>

<h2>Canchas patrocinadas</h2>
<p>Algunas canchas pagan para aparecer en su zona. Siempre se marcan como "Patrocinado". One no garantiza sus precios ni su servicio.</p>

<h2>Cambios</h2>
<p>La app puede cambiar, tener errores o dejar de funcionar. Si cambiamos estos términos, lo avisamos en la app. Se rigen por las leyes de la República Argentina.</p>

<h2>Contacto</h2>
<p>Escribinos a ${CONTACTO}, o desde la app en Avisos → Ideas.</p>
<p><a href="/privacidad">Política de privacidad</a> · <a href="/borrar-cuenta">Borrar tu cuenta</a></p>
`;

const PRIVACIDAD = `
<h1>Política de <span class="lima">privacidad</span></h1>
<p class="nota">Actualizada el ${ACTUALIZADO}.</p>
<p>Esta política explica qué datos usa One, para qué y cómo los borrás. One la hace Ucha Labs, un estudio independiente de Argentina.</p>

<h2>Qué datos guardamos</h2>
<ul>
<li><strong>Tu cuenta:</strong> tu mail, o tu cuenta de Google si entrás con Google.</li>
<li><strong>Tu perfil:</strong> nombre o apodo, foto (si subís una), puestos, presentación, la zona donde jugás y hasta qué distancia buscar. Esto lo ven los demás usuarios.</li>
<li><strong>Tu foto de perfil:</strong> antes de mostrarse, la revisa automáticamente un sistema de inteligencia artificial de Cloudflare para frenar contenido inapropiado. No se usa para nada más ni para reconocer caras.</li>
<li><strong>Lo que hacés en la app:</strong> partidos que creás (con la dirección de la cancha), pedidos para sumarte, amigos, grupos, mensajes de chat, resultados, reportes e ideas.</li>
<li><strong>Tu ubicación:</strong> solo si la permitís, para proponerte tu zona o marcar una cancha. No seguimos tu ubicación en tiempo real ni la guardamos.</li>
<li><strong>Avisos:</strong> un código del teléfono para mandarte notificaciones.</li>
<li><strong>Datos técnicos:</strong> errores y cierres de la app, modelo del teléfono, versión del sistema y uso general de las pantallas, para arreglar problemas y mejorar One.</li>
<li><strong>Quien se anota por el link de un partido sin la app:</strong> solo el nombre que escribe.</li>
</ul>

<h2>Para qué los usamos</h2>
<p>Para que funcione la app (mostrarte partidos cerca, que te acepten, avisarte), para cuidar la convivencia (reportes y bloqueos) y para arreglar errores. No vendemos tus datos ni los usamos para publicidad personalizada.</p>

<h2>Con quién se comparten</h2>
<p>Los datos se guardan en servicios de Google (Firebase: cuentas, base de datos, notificaciones, Crashlytics y Analytics) y de Cloudflare (la página de los partidos y los avisos). Ellos los procesan por nosotros. No los compartimos con nadie más, salvo que una ley o un juez lo pida.</p>

<h2>Cuánto tiempo</h2>
<p>Mientras tengas la cuenta. Al borrarla se borran tu perfil, tu foto, tus pedidos, amigos, mensajes y avisos. Los partidos que organizaste quedan cancelados y sin tu nombre ("Cuenta eliminada"). Las faltas registradas se borran.</p>

<h2>Tus derechos</h2>
<p>Podés ver y cambiar tus datos desde tu perfil, y borrarlos borrando la cuenta. También podés pedirnos acceso, corrección o borrado escribiendo a ${CONTACTO}. Según la Ley 25.326 de Protección de Datos Personales, podés reclamar ante la Agencia de Acceso a la Información Pública si no te respondemos.</p>

<h2>Menores</h2>
<p>One es para personas de 13 años o más. Si sabemos que una cuenta es de alguien menor, la borramos.</p>

<p><a href="/terminos">Términos y condiciones</a> · <a href="/borrar-cuenta">Borrar tu cuenta</a></p>
`;

const BORRAR = `
<h1>Borrar tu <span class="lima">cuenta</span></h1>
<p>Cómo borrar tu cuenta de <strong>One</strong>, la app de Ucha Labs, y qué pasa con tus datos.</p>
<h2>Desde la app</h2>
<p>Abrí One, andá a <strong>Perfil → Configurar → Borrar mi cuenta</strong> y confirmá. Se borra en el momento.</p>
<h2>Sin la app</h2>
<p>Escribinos a ${CONTACTO} con el mail de tu cuenta y la borramos en menos de 7 días.</p>
<h2>Qué se borra</h2>
<p>Tu perfil, tu foto, tus pedidos, amigos, mensajes, faltas y avisos. Los partidos que organizaste quedan cancelados y sin tu nombre.</p>
<h2>Qué se conserva y por cuánto</h2>
<p>Los resultados y goles de los partidos ya jugados quedan para los demás, pero sin tu nombre. Los registros de fallas de la app (Crashlytics) y las estadísticas de uso (Analytics) no llevan tu nombre ni tu mail: Google borra los de fallas a los 90 días y las estadísticas con el tiempo, hasta 14 meses como máximo. No guardamos otras copias de tu cuenta.</p>
<p><a href="/privacidad">Política de privacidad</a> · <a href="/terminos">Términos</a></p>
`;

const PAGINAS = {
  '/terminos': ['Términos y condiciones', TERMINOS],
  '/privacidad': ['Política de privacidad', PRIVACIDAD],
  '/borrar-cuenta': ['Borrar tu cuenta', BORRAR],
};

/// La página legal de ese camino, o null si no es una.
export function paginaLegal(camino) {
  const pagina = PAGINAS[camino];
  if (!pagina) return null;
  const [titulo, cuerpo] = pagina;
  const html = `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${titulo} · One</title>
<style>
  :root { color-scheme: dark; }
  body { margin: 0; background: #0e3b2a; color: #fff; font: 17px/1.5 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
  main { width: min(680px, 100% - 40px); margin: 0 auto; padding: 40px 0 60px; }
  h1 { font-size: 36px; line-height: 1.1; margin: 0 0 8px; }
  h2 { font-size: 20px; margin: 28px 0 8px; }
  .lima { color: #d8f34e; }
  p, li { color: #c9ded3; }
  a { color: #d8f34e; }
  .nota { font-size: 14px; }
</style>
</head>
<body>
<main>
${cuerpo}
</main>
</body>
</html>`;
  return new Response(html, { headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=3600' } });
}
