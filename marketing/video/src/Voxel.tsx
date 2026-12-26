import React from "react";
import { AbsoluteFill, Img, interpolate, spring, staticFile, useCurrentFrame, useVideoConfig } from "remotion";
import { C, R, fuente, titular, useEntrada } from "./Reel";

// ---------- Mundo de cubos (voxel) hecho con CSS 3D ----------
// Cada cubo son 6 caras; arriba más claro y los costados más oscuros, como pixel art en 3D.
const U = 46; // lado de un cubo, en px

const aclarar = (hex: string, k: number) => {
  const n = parseInt(hex.slice(1), 16);
  const c = (v: number) => Math.max(0, Math.min(255, Math.round(v * k)));
  return `rgb(${c(n >> 16)}, ${c((n >> 8) & 255)}, ${c(n & 255)})`;
};

// Bloque de w x d x h cubos (no hace falta que sea cúbico): sirve para piernas, brazos, pelo.
export const Bloque: React.FC<{ x: number; y: number; z: number; color: string; w?: number; d?: number; h?: number }> = ({ x, y, z, color, w = 1, d = 1, h = 1 }) => {
  const W = w * U, D = d * U, H = h * U;
  const cara = (ancho: number, alto: number, t: string, k: number): React.CSSProperties => ({
    position: "absolute", left: 0, top: 0, width: ancho, height: alto, background: aclarar(color, k), transform: t,
    transformOrigin: "0 0", boxShadow: "inset 0 0 0 1.5px rgba(0,0,0,.14)",
  });
  return (
    <div style={{ position: "absolute", left: 0, top: 0, transformStyle: "preserve-3d", transform: `translate3d(${x * U}px, ${y * U}px, ${z * U}px)` }}>
      {/* arriba */}
      <div style={cara(W, D, `translateZ(${H}px)`, 1.18)} />
      {/* frente (mira a la cámara) y atrás */}
      <div style={cara(W, H, `translateY(${D}px) rotateX(90deg)`, 0.9)} />
      <div style={cara(W, H, `rotateX(90deg)`, 0.7)} />
      {/* costados */}
      <div style={cara(H, D, `translateX(${W}px) rotateY(-90deg)`, 0.75)} />
      <div style={cara(H, D, `rotateY(-90deg)`, 0.6)} />
    </div>
  );
};

export const Cubo: React.FC<{ x: number; y: number; z: number; color: string; s?: number }> = ({ x, y, z, color, s = 1 }) => (
  <Bloque x={x} y={y} z={z} color={color} w={s} d={s} h={s} />
);

// Un jugador de bloques: botines, piernas, short, camiseta con número, brazos, cara y pelo.
// salto: cuánto se eleva; brazos arriba al festejar.
const PIEL = ["#e8b98a", "#c98d5e", "#f1cba5", "#8d5a3b"];
const PELO = ["#2b1d12", "#5a3a1e", "#111111", "#c9a24a"];
export const Jugador: React.FC<{ x: number; y: number; camiseta: string; short?: string; salto?: number; festeja?: boolean; n?: number }> = ({ x, y, camiseta, short = "#1b1b1b", salto = 0, festeja = false, n = 0 }) => {
  const z = salto;
  const piel = PIEL[n % PIEL.length];
  const pelo = PELO[(n * 3) % PELO.length];
  return (
    <>
      {/* sombra en el pasto */}
      <div style={{ position: "absolute", left: (x - 0.1) * U, top: (y - 0.1) * U, width: 0.9 * U, height: 0.7 * U, borderRadius: "50%", background: `rgba(0,0,0,${0.3 - salto * 0.15})`, transform: "translateZ(1px)" }} />
      <Bloque x={x} y={y} z={z} color="#f4f4f4" w={0.3} d={0.45} h={0.15} />
      <Bloque x={x + 0.4} y={y} z={z} color="#f4f4f4" w={0.3} d={0.45} h={0.15} />
      <Bloque x={x} y={y + 0.05} z={z + 0.15} color={piel} w={0.3} d={0.3} h={0.5} />
      <Bloque x={x + 0.4} y={y + 0.05} z={z + 0.15} color={piel} w={0.3} d={0.3} h={0.5} />
      <Bloque x={x - 0.02} y={y} z={z + 0.6} color={short} w={0.74} d={0.42} h={0.3} />
      <Bloque x={x - 0.02} y={y} z={z + 0.9} color={camiseta} w={0.74} d={0.42} h={0.6} />
      {/* brazos: al costado, o arriba si festeja */}
      <Bloque x={x - 0.27} y={y + 0.06} z={z + (festeja ? 1.3 : 0.85)} color={festeja ? piel : camiseta} w={0.25} d={0.3} h={festeja ? 0.65 : 0.6} />
      <Bloque x={x + 0.74} y={y + 0.06} z={z + (festeja ? 1.3 : 0.85)} color={festeja ? piel : camiseta} w={0.25} d={0.3} h={festeja ? 0.65 : 0.6} />
      <Bloque x={x + 0.07} y={y + 0.0} z={z + 1.5} color={piel} w={0.6} d={0.5} h={0.5} />
      <Bloque x={x + 0.05} y={y - 0.02} z={z + 1.92} color={pelo} w={0.64} d={0.54} h={0.16} />
      {/* ojos */}
      <Bloque x={x + 0.2} y={y + 0.48} z={z + 1.72} color="#111111" w={0.08} d={0.04} h={0.08} />
      <Bloque x={x + 0.45} y={y + 0.48} z={z + 1.72} color="#111111" w={0.08} d={0.04} h={0.08} />
    </>
  );
};

// La cancha: 16 x 10 cubos, con franjas, líneas y arcos.
const ANCHO = 16, LARGO = 10;
export const Cancha: React.FC<{ giro: number; inclinacion?: number; zoom?: number; children?: React.ReactNode }> = ({ giro, inclinacion = 58, zoom = 1, children }) => (
  <AbsoluteFill style={{ perspective: 2400, alignItems: "center", justifyContent: "center" }}>
    <div style={{
      position: "relative", width: ANCHO * U, height: LARGO * U, transformStyle: "preserve-3d",
      transform: `scale(${zoom}) rotateX(${inclinacion}deg) rotateZ(${giro}deg)`,
    }}>
      {/* Pasto a franjas, con el borde de tierra abajo */}
      {Array.from({ length: ANCHO }).map((_, i) => (
        <div key={i} style={{ position: "absolute", left: i * U, top: 0, width: U, height: LARGO * U, background: i % 2 ? C.cesped : C.cespedClaro, boxShadow: "inset 0 0 0 1px rgba(0,0,0,.05)" }} />
      ))}
      {/* Líneas */}
      <div style={{ position: "absolute", left: (ANCHO / 2) * U - 3, top: 0, width: 6, height: LARGO * U, background: "rgba(255,255,255,.85)", transform: "translateZ(1px)" }} />
      <div style={{ position: "absolute", left: (ANCHO / 2 - 1.5) * U, top: (LARGO / 2 - 1.5) * U, width: 3 * U, height: 3 * U, border: "6px solid rgba(255,255,255,.85)", borderRadius: "50%", boxSizing: "border-box", transform: "translateZ(1px)" }} />
      <div style={{ position: "absolute", inset: 0, border: "6px solid rgba(255,255,255,.85)", transform: "translateZ(1px)" }} />
      {/* Costado de tierra */}
      <div style={{ position: "absolute", left: 0, top: LARGO * U, width: ANCHO * U, height: U, background: "#5a3d24", transformOrigin: "top", transform: "rotateX(-90deg)" }} />
      <div style={{ position: "absolute", left: ANCHO * U, top: 0, width: U, height: LARGO * U, background: "#4a321d", transformOrigin: "left", transform: "rotateY(90deg)" }} />
      {/* Arcos */}
      {[-1, ANCHO].map((gx) => (
        <React.Fragment key={gx}>
          {[3, 6].map((gy) => [0, 1].map((gz) => <Cubo key={`${gy}${gz}`} x={gx} y={gy} z={gz} color="#f4f4f4" s={1} />))}
          {[3, 4, 5, 6].map((gy) => <Cubo key={gy} x={gx} y={gy} z={2} color="#f4f4f4" s={1} />)}
        </React.Fragment>
      ))}
      {children}
    </div>
  </AbsoluteFill>
);

// Formación: 5 de cada lado. Lima somos nosotros, blanco y rojo el rival.
const nuestros: [number, number][] = [[1.5, 4.5], [4, 2.5], [4, 6.5], [6.5, 3.5], [6.5, 5.8]];
const rivales: [number, number][] = [[13.5, 4.5], [11, 2.5], [11, 6.5], [9, 3.2], [8.6, 6]];

// Marcador flotante de cubos.
const Marcador: React.FC<{ texto: string; color: string; e: number }> = ({ texto, color, e }) => (
  <div style={{
    ...titular, position: "absolute", top: 230, left: 0, right: 0, textAlign: "center", fontSize: 150, color,
    transform: `scale(${e})`, letterSpacing: 6, fontFamily: "'Courier New', monospace", fontWeight: 900,
    textShadow: `8px 8px 0 ${C.barra}, 16px 16px 0 rgba(0,0,0,.25)`,
  }}>{texto}</div>
);

export const Fondo: React.FC = () => (
  <AbsoluteFill style={{ background: `radial-gradient(circle at 50% 45%, ${C.panel} 0%, ${C.barra} 75%)` }} />
);

// ---------- Gancho: el gol que nos ganó, en cubos ----------
export const GanchoVoxel: React.FC = () => {
  const f = useCurrentFrame();
  const { fps } = useVideoConfig();
  const giro = interpolate(f, [0, 130], [-28, -10]);
  // La pelota sale del rival y entra en nuestro arco (x = -1) en el cuadro 40.
  const t = Math.min(1, f / 40);
  const bx = interpolate(t, [0, 1], [9, -0.6]);
  const by = interpolate(t, [0, 1], [3.2, 4.6]);
  const bz = Math.sin(t * Math.PI) * 2.2 + 0.2;
  const gol = spring({ frame: f - 40, fps, config: { damping: 10, stiffness: 160 } });
  const e2 = useEntrada(52, 180);
  return (
    <AbsoluteFill>
      <Fondo />
      <Cancha giro={giro} zoom={1.3} inclinacion={55}>
        {nuestros.map(([x, y], i) => <Jugador key={`n${i}`} n={i} x={x} y={y} camiseta={C.lima} />)}
        {rivales.map(([x, y], i) => <Jugador key={`r${i}`} n={i + 2} x={x} y={y} camiseta="#e04848" short="#f4f4f4" festeja={f > 40} salto={f > 40 ? Math.abs(Math.sin((f + i * 4) / 5)) * 0.8 : 0} />)}
        <Cubo x={bx} y={by} z={bz} color="#ffffff" s={0.45} />
      </Cancha>
      <Marcador texto="2 - 3" color={C.blanco} e={gol} />
      <div style={{ position: "absolute", bottom: 300, left: 0, right: 0, textAlign: "center", transform: `scale(${e2})` }}>
        <span style={{ ...titular, fontSize: 104, color: C.barra, background: C.lima, padding: "6px 34px", borderRadius: R, whiteSpace: "nowrap" }}>¿Te ganaron?</span>
      </div>
    </AbsoluteFill>
  );
};

// ---------- Cierre: la revancha, todos festejando ----------
export const CierreVoxel: React.FC = () => {
  const f = useCurrentFrame();
  const giro = interpolate(f, [0, 150], [10, 26]);
  const e = useEntrada(0, 160);
  const e2 = useEntrada(18, 140);
  return (
    <AbsoluteFill>
      <Fondo />
      <AbsoluteFill style={{ transform: "translateY(-120px)" }}>
        <Cancha giro={giro} zoom={1.35} inclinacion={55}>
          {nuestros.map(([x, y], i) => <Jugador key={`n${i}`} n={i} x={x + 2} y={y} camiseta={C.lima} festeja salto={Math.abs(Math.sin((f + i * 6) / 6)) * 1.1} />)}
          {rivales.map(([x, y], i) => <Jugador key={`r${i}`} n={i + 2} x={x - 1} y={y} camiseta="#e04848" short="#f4f4f4" />)}
          <Cubo x={7.6} y={4.6} z={0.1} color="#ffffff" s={0.45} />
        </Cancha>
      </AbsoluteFill>
      <Marcador texto="SERIE 2-1" color={C.lima} e={e} />
      <div style={{ position: "absolute", bottom: 170, left: 0, right: 0, display: "flex", flexDirection: "column", alignItems: "center", transform: `scale(${e2})` }}>
        <div style={{ ...titular, fontSize: 78, color: C.blanco, textAlign: "center", lineHeight: 1.05, textShadow: "0 6px 0 rgba(0,0,0,.3)" }}>Mandáselo al que<br />te ganó 👇</div>
        <div style={{ display: "flex", alignItems: "center", gap: 28, marginTop: 34 }}>
          <Img src={staticFile("icono.png")} style={{ width: 130, height: 130, borderRadius: 32 }} />
          <div style={{ background: C.lima, color: C.barra, fontFamily: fuente, fontWeight: 800, fontSize: 46, padding: "24px 44px", borderRadius: R * 2, transform: `scale(${1 + Math.sin(f / 6) * 0.03})` }}>Gratis en Google Play</div>
        </div>
      </div>
    </AbsoluteFill>
  );
};

// Texto de abajo, en la franja lima o blanco.
const Cartel: React.FC<{ texto: string; e: number; lima?: boolean }> = ({ texto, e, lima = true }) => (
  <div style={{ position: "absolute", bottom: 300, left: 0, right: 0, textAlign: "center", transform: `scale(${e})` }}>
    <span style={{ ...titular, fontSize: 96, color: lima ? C.barra : C.blanco, background: lima ? C.lima : "transparent", padding: "6px 34px", borderRadius: R, whiteSpace: "nowrap", textShadow: lima ? "none" : "0 6px 0 rgba(0,0,0,.35)" }}>{texto}</span>
  </div>
);

// ---------- La revancha jugada: ahora el gol es nuestro ----------
export const RevanchaVoxel: React.FC = () => {
  const f = useCurrentFrame();
  const { fps } = useVideoConfig();
  const giro = interpolate(f, [0, 150], [12, -6]);
  const t = Math.min(1, Math.max(0, (f - 8) / 36));
  const bx = interpolate(t, [0, 1], [6.8, 16.4]);
  const by = interpolate(t, [0, 1], [3.9, 4.4]);
  const bz = Math.sin(t * Math.PI) * 2.4 + 0.2;
  const gol = f > 44;
  const e = spring({ frame: f - 44, fps, config: { damping: 10, stiffness: 160 } });
  const e2 = useEntrada(56, 180);
  return (
    <AbsoluteFill>
      <Fondo />
      <Cancha giro={giro} zoom={1.3} inclinacion={55}>
        {nuestros.map(([x, y], i) => <Jugador key={`n${i}`} n={i} x={x + (gol ? 3 : 0)} y={y} camiseta={C.lima} festeja={gol} salto={gol ? Math.abs(Math.sin((f + i * 5) / 5)) * 1 : 0} />)}
        {rivales.map(([x, y], i) => <Jugador key={`r${i}`} n={i + 2} x={x} y={y} camiseta="#e04848" short="#f4f4f4" />)}
        <Cubo x={bx} y={by} z={bz} color="#ffffff" s={0.45} />
      </Cancha>
      <Marcador texto={gol ? "3 - 1" : "2 - 1"} color={gol ? C.lima : C.blanco} e={gol ? e : 1} />
      <Cartel texto="¡Revancha ganada!" e={e2} />
    </AbsoluteFill>
  );
};

// ---------- El desempate: serie 1 a 1, al mejor de 3 ----------
export const DesempateVoxel: React.FC = () => {
  const f = useCurrentFrame();
  const giro = interpolate(f, [0, 150], [-20, -4]);
  const e = useEntrada(0, 160);
  const e2 = useEntrada(22, 170);
  // Los dos equipos frente a frente en el medio, mirándose.
  return (
    <AbsoluteFill>
      <Fondo />
      <Cancha giro={giro} zoom={1.3} inclinacion={55}>
        {nuestros.map(([x, y], i) => <Jugador key={`n${i}`} n={i} x={5.4 + (i % 2) * 0.9} y={1.6 + i * 1.5} camiseta={C.lima} salto={Math.abs(Math.sin((f + i * 7) / 9)) * 0.25} />)}
        {rivales.map(([x, y], i) => <Jugador key={`r${i}`} n={i + 2} x={9.4 - (i % 2) * 0.9} y={1.6 + i * 1.5} camiseta="#e04848" short="#f4f4f4" salto={Math.abs(Math.sin((f + i * 5) / 9)) * 0.25} />)}
        <Cubo x={7.75} y={4.7} z={0.1 + Math.abs(Math.sin(f / 6)) * 1.2} color="#ffffff" s={0.45} />
      </Cancha>
      <Marcador texto="SERIE 1-1" color={C.blanco} e={e} />
      <Cartel texto="¿Y el desempate?" e={e2} />
    </AbsoluteFill>
  );
};
