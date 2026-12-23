// Las mismas palabras que no acepta la app (Moderacion.swift), para los nombres que llegan por el link.
// Va por palabra entera, sin acentos y con los números que se usan como letras pasados a letras.
const PROHIBIDAS = new Set([
  'puto', 'puta', 'trolo', 'trola', 'maricon', 'marica', 'pelotudo', 'pelotuda',
  'forro', 'forra', 'mogolico', 'mogolica', 'sorete', 'conchudo', 'conchuda',
  'hdp', 'hijodeputa', 'chupala', 'chupame', 'pija', 'verga', 'garcha',
  'retrasado', 'retrasada', 'sudaca', 'villero', 'villera', 'nazi', 'pajero', 'pajera',
]);

/// Minúsculas y sin acentos: "José" -> "jose".
export const simple = (texto) => String(texto ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

export function ofensivo(texto) {
  const letras = simple(texto).replace(/0/g, 'o').replace(/1/g, 'i').replace(/3/g, 'e').replace(/4/g, 'a');
  for (const palabra of letras.split(/[^a-z]+/).filter(Boolean)) {
    const singular = palabra.endsWith('s') ? palabra.slice(0, -1) : palabra;
    if (PROHIBIDAS.has(palabra) || PROHIBIDAS.has(singular)) return true;
  }
  return false;
}
