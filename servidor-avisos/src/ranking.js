// Ranking de grupos: cuando dos grupos juegan un partido vs y los dos organizadores cargan el mismo resultado
// (cada uno desde su lado), el servidor suma los puntos. Nadie puede escribir el ranking desde la app.
// Puntos estilo ELO: todos arrancan en 1000; ganarle a uno con más puntos suma más.

export const PUNTOS_INICIALES = 1000;
const K = 32;

// Lo que gana (o pierde) A contra B. resultado: 1 gana A, 0.5 empate, 0 gana B.
export function elo(puntosA, puntosB, resultado) {
  const esperado = 1 / (1 + Math.pow(10, (puntosB - puntosA) / 400));
  return Math.round(K * (resultado - esperado));
}

const idValido = (id) => typeof id === 'string' && /^[A-Za-z0-9_-]{1,64}$/.test(id);

// Arma lo que hay que guardar, o null si el partido no cuenta (todavía).
// leer(camino) devuelve los campos del documento o null.
export async function armarRanking(evento, uid, leer, ahora) {
  if (!idValido(evento?.partidoId)) return null;
  const p = await leer(`one_partidos/${evento.partidoId}`);
  if (!p || p.organizadorId !== uid || !idValido(p.vsId) || !idValido(p.grupoId) || p.cancelado) return null;
  const q = await leer(`one_partidos/${p.vsId}`);
  if (!q || q.vsId !== evento.partidoId || !idValido(q.grupoId) || q.grupoId === p.grupoId || q.cancelado) return null;
  // Ya se jugó, hace menos de una semana.
  if (!(p.fecha < ahora) || p.fecha < ahora - 7 * 86400) return null;
  const r1 = await leer(`one_resultados/${evento.partidoId}`);
  const r2 = await leer(`one_resultados/${p.vsId}`);
  if (!r1 || !r2) return null;
  // Cada uno carga "mis goles - los del rival": tienen que coincidir cruzados.
  if (!Number.isInteger(r1.golesA) || !Number.isInteger(r1.golesB) || r1.golesA !== r2.golesB || r1.golesB !== r2.golesA) return null;
  const clave = [evento.partidoId, p.vsId].sort().join('_');
  if (await leer(`one_ranking_partidos/${clave}`)) return null;
  const grupoA = await leer(`one_grupos/${p.grupoId}`);
  const grupoB = await leer(`one_grupos/${q.grupoId}`);
  if (!grupoA || !grupoB) return null;
  const a = (await leer(`one_ranking/${p.grupoId}`)) ?? {};
  const b = (await leer(`one_ranking/${q.grupoId}`)) ?? {};
  const pa = Number.isFinite(a.puntos) ? a.puntos : PUNTOS_INICIALES;
  const pb = Number.isFinite(b.puntos) ? b.puntos : PUNTOS_INICIALES;
  const resultado = r1.golesA > r1.golesB ? 1 : (r1.golesA === r1.golesB ? 0.5 : 0);
  const cambio = elo(pa, pb, resultado);
  const fila = (anterior, grupo, puntos, gano, empato, zona) => ({
    nombre: String(grupo.nombre ?? '').slice(0, 40),
    zona: String(zona ?? '').slice(0, 60),
    puntos,
    jugados: (anterior.jugados ?? 0) + 1,
    ganados: (anterior.ganados ?? 0) + (gano ? 1 : 0),
    empatados: (anterior.empatados ?? 0) + (empato ? 1 : 0),
    perdidos: (anterior.perdidos ?? 0) + (!gano && !empato ? 1 : 0),
    actualizado: ahora,
  });
  return {
    clave,
    filas: {
      [p.grupoId]: fila(a, grupoA, pa + cambio, resultado === 1, resultado === 0.5, p.zona),
      [q.grupoId]: fila(b, grupoB, pb - cambio, resultado === 0, resultado === 0.5, q.zona),
    },
  };
}

// Valor de Firestore REST para números y textos.
const valor = (v) => (typeof v === 'string' ? { stringValue: v } : Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v });

// Guarda todo junto. El documento del partido se crea solo si no existía: así no se cuenta dos veces.
export async function guardarRanking(proyecto, acceso, cambios) {
  const raiz = `projects/${proyecto}/databases/(default)/documents`;
  const writes = [{ update: { name: `${raiz}/one_ranking_partidos/${cambios.clave}`, fields: { fecha: { doubleValue: Date.now() / 1000 } } }, currentDocument: { exists: false } }];
  for (const [id, fila] of Object.entries(cambios.filas)) {
    const fields = {};
    for (const [k, v] of Object.entries(fila)) fields[k] = valor(v);
    writes.push({ update: { name: `${raiz}/one_ranking/${id}`, fields } });
  }
  const r = await fetch(`https://firestore.googleapis.com/v1/${raiz}:commit`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${acceso}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ writes }),
  });
  return r.ok;
}
