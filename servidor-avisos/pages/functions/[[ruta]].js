// uchalabs.pages.dev: dirección gratis del estudio. Todo se reenvía tal cual al servidor de One
// (la web, los partidos, los términos, anotarse por el link y los App Links de Android).
const SERVIDOR = 'https://one-avisos.almacena-gemini.workers.dev';

export async function onRequest({ request }) {
  const url = new URL(request.url);
  const destino = SERVIDOR + url.pathname + url.search;
  const pedido = new Request(destino, request);
  // Las redirecciones (por ejemplo /beta) vuelven tal cual, para que el navegador las siga.
  const respuesta = await fetch(pedido, { redirect: 'manual' });
  const encabezados = new Headers(respuesta.headers);
  // Si el servidor redirige a sí mismo, que la dirección siga siendo la del estudio.
  const ir = encabezados.get('Location');
  if (ir && ir.startsWith(SERVIDOR)) encabezados.set('Location', ir.slice(SERVIDOR.length) || '/');
  return new Response(respuesta.body, { status: respuesta.status, headers: encabezados });
}
