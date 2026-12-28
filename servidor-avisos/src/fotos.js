// Fotos de perfil. La app manda una foto chica (JPEG de hasta 512 px); el servidor la revisa con la IA
// de Cloudflare y, si es apropiada, la guarda en Firestore (one_fotos/UID, que la app no puede leer ni escribir).
// Se ve en /foto/UID. Si alguien la reporta, se borra a mano desde la consola.

export const TAMANO_MAXIMO = 400 * 1024;
const MODELO = '@cf/meta/llama-4-scout-17b-16e-instruct';

const CONSIGNA = `Sos el moderador de fotos de perfil de una app de fútbol amateur para personas de 13 años o más.
Respondé solo con JSON: {"ok": true} si la foto es apropiada, o {"ok": false, "motivo": "..."} si no.
Rechazá: desnudos o ropa interior, contenido sexual o sugerente, violencia, sangre, armas, drogas, alcohol en primer plano,
símbolos de odio o nazis, gestos obscenos, texto ofensivo, capturas con datos personales (DNI, tarjetas).
Aceptá: personas o caras, fotos jugando, escudos de clubes, camisetas, mascotas, dibujos, paisajes, logos comunes.
El motivo va en español rioplatense, corto, sin insultos, por ejemplo "La foto muestra un arma".`;

/// true si los bytes son un JPEG (empiezan con FF D8 FF).
export function esJpeg(bytes) {
  return bytes.length > 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff;
}

/// Lee la respuesta del modelo. Si no se entiende, la foto no pasa: ante la duda, no.
export function leerVeredicto(respuesta) {
  const texto = typeof respuesta === 'string' ? respuesta : JSON.stringify(respuesta ?? '');
  const json = texto.match(/\{[\s\S]*\}/);
  if (!json) return { ok: false, motivo: 'No pudimos revisar la foto. Probá con otra.' };
  try {
    const datos = JSON.parse(json[0]);
    if (datos.ok === true) return { ok: true };
    const motivo = String(datos.motivo ?? '').slice(0, 120).trim();
    return { ok: false, motivo: motivo || 'La foto no es apropiada para One.' };
  } catch {
    return { ok: false, motivo: 'No pudimos revisar la foto. Probá con otra.' };
  }
}

/// Le pregunta a la IA si la foto es apropiada.
export async function revisarFoto(ia, bytes) {
  let binario = '';
  for (let i = 0; i < bytes.length; i += 0x8000) binario += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  const resultado = await ia.run(MODELO, {
    messages: [
      { role: 'system', content: CONSIGNA },
      { role: 'user', content: [
        { type: 'text', text: '¿Esta foto de perfil es apropiada?' },
        { type: 'image_url', image_url: { url: `data:image/jpeg;base64,${btoa(binario)}` } },
      ] },
    ],
    max_tokens: 80,
    temperature: 0,
  });
  return leerVeredicto(resultado?.response ?? resultado);
}

// ---------- Fotos del partido ----------
// Las suben los que jugaron (y quien organizó), desde que empieza hasta 7 días después.
// Los bytes van a one_fotos_partido/ID (solo el servidor); la ficha (autor, fecha, reportes) a one_partidos/P/fotos/ID,
// que leen solo los que jugaron. La dirección de cada foto tiene un id al azar: solo la conoce quien ve la ficha.

export const MAXIMO_POR_PARTIDO = 30;
export const MAXIMO_POR_PERSONA = 5;
export const DIAS_PARA_SUBIR = 7;

/// Jugó el partido (o lo organizó).
export function jugo(partido, uid) {
  return !!partido && (partido.organizadorId === uid || !!(partido.aceptados ?? {})[uid]);
}

/// Motivo por el que no puede subir, o null si puede. ids: los ids de las fotos que ya hay ("UID_algo").
export function problemaParaSubir(partido, uid, ids, ahora) {
  if (!partido || partido.cancelado) return 'Ese partido no existe.';
  if (!jugo(partido, uid)) return 'Solo los que jugaron pueden subir fotos.';
  if (ahora < partido.fecha - 1800) return 'Las fotos se suben cuando empieza el partido.';
  if (ahora > partido.fecha + DIAS_PARA_SUBIR * 86400) return 'Ya pasaron 7 días: no se pueden subir más fotos.';
  if (ids.length >= MAXIMO_POR_PARTIDO) return `El partido ya tiene ${MAXIMO_POR_PARTIDO} fotos.`;
  if (ids.filter((id) => id.startsWith(uid + '_')).length >= MAXIMO_POR_PERSONA) return `Podés subir hasta ${MAXIMO_POR_PERSONA} fotos por partido.`;
  return null;
}

/// Puede borrarla: es suya o es quien organizó.
export function puedeBorrar(partido, uid, fotoId) {
  return !!partido && (fotoId.startsWith(uid + '_') || partido.organizadorId === uid);
}
