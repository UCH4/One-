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

export const Cubo: React.FC<{ x: number; y: number; z: number; color: string; s?: number }> = ({ x, y, z, color, s = 1 }) => {
  const l = U * s;
  const cara = (t: string, k: number): React.CSSProperties => ({
    position: "absolute", width: l, height: l, background: aclarar(color, k), transform: t,
    boxShadow: "inset 0 0 0 2px rgba(0,0,0,.12)",
  });
  return (
    <div style={{ position: "absolute", width: l, height: l, transformStyle: "preserve-3d", transform: `translate3d(${x * U}px, ${y * U}px, ${z * U}px)` }}>
      <div style={cara(`translateZ(${l}px)`, 1.15)} />
      <div style={cara(`rotateX(90deg) translateZ(${0}px)`, 0.8)} />
      <div style={cara(`rotateX(-90deg) translateZ(${-l}px) translateY(${0}px)`, 0.8)} />
      <div style={cara(`rotateY(90deg) translateZ(${l}px) translateX(${0}px)`, 0.65)} />
      <div style={cara(`rotateY(-90deg)`, 0.65)} />
    </div>
  );
};

// Un jugador: piernas, cuerpo con la camiseta y cabeza. salto en cubos.
const Jugador: React.FC<{ x: number; y: number; camiseta: string; salto?: number }> = ({ x, y, camiseta, salto = 0 }) => (
  <>
    <Cubo x={x} y={y} z={salto} color="#2a2a2a" s={0.9} />
    <Cubo x={x} y={y} z={0.9 + salto} color={camiseta} s={0.9} />
    <Cubo x={x + 0.1} y={y + 0.1} z={1.8 + salto} color="#e8b98a" s={0.7} />
  </>
);

// La cancha: 16 x 10 cubos, con franjas, líneas y arcos.
const ANCHO = 16, LARGO = 10;
const Cancha: React.FC<{ giro: number; inclinacion?: number; zoom?: number; children?: React.ReactNode }> = ({ giro, inclinacion = 58, zoom = 1, children }) => (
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

const Fondo: React.FC = () => (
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
        {nuestros.map(([x, y], i) => <Jugador key={`n${i}`} x={x} y={y} camiseta={C.lima} />)}
        {rivales.map(([x, y], i) => <Jugador key={`r${i}`} x={x} y={y} camiseta="#e04848" salto={f > 40 ? Math.abs(Math.sin((f + i * 4) / 5)) * 0.8 : 0} />)}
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
          {nuestros.map(([x, y], i) => <Jugador key={`n${i}`} x={x + 2} y={y} camiseta={C.lima} salto={Math.abs(Math.sin((f + i * 6) / 6)) * 1.1} />)}
          {rivales.map(([x, y], i) => <Jugador key={`r${i}`} x={x - 1} y={y} camiseta="#e04848" />)}
          <Cubo x={7.6} y={4.6} z={0.1} color="#ffffff" s={0.45} />
        </Cancha>
      </AbsoluteFill>
      <Marcador texto="REVANCHA" color={C.lima} e={e} />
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
