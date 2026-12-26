// Promedios de las calificaciones entre compañeros (one_calificaciones -> one_notas).
// Cada nota viene en medios puntos (2 a 20); el promedio se guarda de 1 a 10.
export const ASPECTOS = ['ataque', 'defensa', 'pase', 'fisico', 'actitud'];

// Con 5 o más notas, en cada aspecto se descartan la más alta y la más baja: así uno solo con bronca no hunde a nadie.
export function promediar(lista) {
  const resultado = { cantidad: lista.length, etiquetas: {} };
  for (const aspecto of ASPECTOS) {
    const valores = lista.map((c) => c[aspecto]).filter((v) => Number.isInteger(v) && v >= 2 && v <= 20).sort((a, b) => a - b);
    const usados = valores.length >= 5 ? valores.slice(1, -1) : valores;
    if (usados.length === 0) continue;
    const medio = usados.reduce((s, v) => s + v, 0) / usados.length / 2;
    resultado[aspecto] = Math.round(medio * 10) / 10;
  }
  for (const c of lista) {
    for (const etiqueta of Array.isArray(c.etiquetas) ? c.etiquetas.slice(0, 3) : []) {
      if (typeof etiqueta === 'string') resultado.etiquetas[etiqueta] = (resultado.etiquetas[etiqueta] ?? 0) + 1;
    }
  }
  return resultado;
}

// El documento de one_notas en el formato de Firestore.
export function camposNotas(notas) {
  const fields = { cantidad: { integerValue: String(notas.cantidad) } };
  for (const aspecto of ASPECTOS) if (typeof notas[aspecto] === 'number') fields[aspecto] = { doubleValue: notas[aspecto] };
  fields.etiquetas = { mapValue: { fields: Object.fromEntries(Object.entries(notas.etiquetas).map(([k, n]) => [k, { integerValue: String(n) }])) } };
  return fields;
}
