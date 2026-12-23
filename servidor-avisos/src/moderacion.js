// Las mismas palabras que no acepta la app (Moderacion.swift), para los nombres que llegan por el link.
// Va por palabra entera, sin acentos y con los números que se usan como letras pasados a letras.
const PROHIBIDAS = new Set([
  'puto', 'puta', 'trolo', 'trola', 'maricon', 'marica', 'pelotudo', 'pelotuda',
  'forro', 'forra', 'mogolico', 'mogolica', 'sorete', 'conchudo', 'conchuda',
  'hdp', 'hijodeputa', 'chupala', 'chupame', 'pija', 'verga', 'garcha',
  'retrasado', 'retrasada', 'sudaca', 'villero', 'villera', 'nazi', 'pajero', 'pajera',
  // Glosario argentino, igual que en la app.
  'putito', 'putita', 'putazo', 'trolazo', 'trolito', 'maricona', 'tortillera', 'tortillero', 'mongolico',
  'mongolica', 'cornudo', 'cornuda', 'culiado', 'culiada', 'culeado', 'culeada', 'culiao', 'mierda',
  'orto', 'ojete', 'poronga', 'choto', 'chota', 'petera', 'petero', 'chupapija', 'chupaverga',
  'hijueputa', 'hijaputa', 'garca', 'turro', 'turra', 'cagon', 'cagona', 'sidoso', 'sidosa',
  'cogete', 'cogeme', 'lpm', 'lptm', 'lpmqtp', 'lcdtm', 'ctm', 'ptm',
]);
// Frases que palabra por palabra pasarían.
const FRASES = ['la concha de', 'concha de tu', 'concha de su', 'andate a cagar', 'chupame la', 'chupala'];

/// Minúsculas y sin acentos: "José" -> "jose".
export const simple = (texto) => String(texto ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

export function ofensivo(texto) {
  const letras = simple(texto).replace(/0/g, 'o').replace(/1/g, 'i').replace(/3/g, 'e').replace(/4/g, 'a');
  const palabras = letras.split(/[^a-z]+/).filter(Boolean);
  for (const palabra of palabras) {
    const singular = palabra.endsWith('s') ? palabra.slice(0, -1) : palabra;
    if (PROHIBIDAS.has(palabra) || PROHIBIDAS.has(singular)) return true;
  }
  const unido = ` ${palabras.join(' ')} `;
  return FRASES.some((frase) => unido.includes(` ${frase} `));
}
