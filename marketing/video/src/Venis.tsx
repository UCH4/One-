import React from "react";
import { AbsoluteFill, Audio, Img, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion";
import { C, R, Celular, fuente, titular, useEntrada } from "./Reel";
import { Cancha, Fondo, Jugador } from "./Voxel";
import tiempos from "./tiempos-ReelVenis.json";

// Chat de grupo genérico (no es ninguna app real): 23:59 del 31, nadie contesta.
const Chat2359: React.FC<{ vistos: boolean }> = ({ vistos }) => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 150);
  const fuegos = ["🎆", "🎇", "🥂", "🎆", "🍾", "🎇"];
  return (
    <AbsoluteFill style={{ background: "#0b1f17", alignItems: "center" }}>
      {vistos && fuegos.map((x, i) => (
        <div key={i} style={{ position: "absolute", left: 80 + i * 160, top: 60 + ((i * 137) % 220), fontSize: 90, opacity: Math.abs(Math.sin((f + i * 9) / 10)), transform: `scale(${0.7 + Math.abs(Math.sin((f + i * 7) / 12)) * 0.5})` }}>{x}</div>
      ))}
      <div style={{ marginTop: 330, ...titular, fontSize: 150, color: C.lima, transform: `scale(${e})` }}>23:59</div>
      <div style={{ ...titular, fontSize: 64, color: C.blanco, textAlign: "center", opacity: e }}>31 de diciembre</div>
      <div style={{ marginTop: 60, width: 900, background: "#13291f", borderRadius: 40, padding: 40, fontFamily: fuente }}>
        <div style={{ display: "flex", alignItems: "center", gap: 20, borderBottom: "2px solid #24463a", paddingBottom: 26 }}>
          <div style={{ width: 80, height: 80, borderRadius: 40, background: C.lima, display: "grid", placeItems: "center", fontSize: 44 }}>⚽</div>
          <div><div style={{ color: C.blanco, fontWeight: 800, fontSize: 40 }}>Los Pibes</div><div style={{ color: C.tenue, fontSize: 30 }}>10 participantes</div></div>
        </div>
        <div style={{ display: "flex", justifyContent: "flex-end", marginTop: 30, opacity: f > 10 || vistos ? 1 : 0, transform: `translateY(${f > 10 || vistos ? 0 : 30}px)` }}>
          <div style={{ background: C.lima, color: C.barra, fontSize: 48, padding: "22px 32px", borderRadius: 28, fontWeight: 700 }}>
            ¿Quién juega mañana? 🍾⚽
            <div style={{ fontSize: 28, textAlign: "right", fontWeight: 600, color: vistos ? "#1b6ef3" : "#2c5a46" }}>23:59 ✓✓</div>
          </div>
        </div>
        {vistos && <div style={{ marginTop: 24, textAlign: "right", color: C.tenue, fontSize: 32 }}>Visto por {Math.min(9, 1 + Math.floor(f / 4))} · <b style={{ color: "#ff8a7e" }}>0 respuestas</b></div>}
      </div>
    </AbsoluteFill>
  );
};

// La lista del partido llenándose (como "Juegan" en la app): todos confirman.
const Confirman: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 150);
  const gente = ["Vos", "Sofi", "Nico", "Fede", "Lucía", "Martín", "Tomi", "Santi", "Leo", "Bruno"];
  const cuantos = Math.min(gente.length, Math.max(0, Math.floor((f - 10) / 6)));
  return (
    <AbsoluteFill style={{ background: "#0b1f17", alignItems: "center" }}>
      <div style={{ marginTop: 170, ...titular, fontSize: 96, color: C.blanco, textAlign: "center", lineHeight: 1.02, transform: `scale(${e})` }}>Toca <span style={{ color: C.lima }}>Voy</span><br />y vos ves quién está</div>
      <div style={{ marginTop: 50, width: 900, background: "#13291f", borderRadius: 40, padding: "30px 40px", fontFamily: fuente }}>
        <div style={{ color: C.blanco, fontWeight: 800, fontSize: 42, marginBottom: 10 }}>Juegan ({cuantos}/10)</div>
        {gente.map((n, i) => (
          <div key={n} style={{ display: "flex", justifyContent: "space-between", fontSize: 38, color: C.blanco, padding: "12px 0", borderTop: "2px solid #1d3a2e" }}>
            <span>{n}</span><span style={{ color: i < cuantos ? C.lima : "#3d5c4f", fontWeight: 800 }}>{i < cuantos ? "✅ Va" : "…"}</span>
          </div>
        ))}
      </div>
    </AbsoluteFill>
  );
};

// Se baja uno y entra solo el primero de la lista de espera.
const Suplente: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 150);
  const baja = f > 30, entra = f > 75;
  const fila = (texto: string, color: string, extra: React.CSSProperties = {}) => (
    <div style={{ display: "flex", justifyContent: "space-between", fontSize: 44, color: C.blanco, padding: "22px 0", borderTop: "2px solid #1d3a2e", ...extra }}><span>{texto}</span><span style={{ color, fontWeight: 800 }}>{color === C.lima ? "✅ Va" : "❌ No puede"}</span></div>
  );
  return (
    <AbsoluteFill style={{ background: "#0b1f17", alignItems: "center" }}>
      <div style={{ marginTop: 170, ...titular, fontSize: 92, color: C.blanco, textAlign: "center", lineHeight: 1.02, transform: `scale(${e})` }}>¿Se bajó uno?<br /><span style={{ color: C.lima }}>Entra otro solo</span></div>
      <div style={{ marginTop: 60, width: 900, background: "#13291f", borderRadius: 40, padding: "30px 40px", fontFamily: fuente }}>
        <div style={{ color: C.blanco, fontWeight: 800, fontSize: 42, marginBottom: 10 }}>Juegan ({baja && !entra ? 9 : 10}/10)</div>
        {fila("Santi", C.lima)}
        {fila("Leo", baja ? "#ff8a7e" : C.lima, { opacity: baja ? 0.5 : 1, textDecoration: baja ? "line-through" : "none" })}
        {entra && fila("Juli · de la lista de espera", C.lima, { transform: `translateX(${interpolate(f, [75, 88], [300, 0], { extrapolateRight: "clamp" })}px)` })}
      </div>
      {entra && <div style={{ marginTop: 50, background: "rgba(245,245,245,.97)", borderRadius: 36, padding: "24px 30px", display: "flex", gap: 22, alignItems: "center", fontFamily: fuente, width: 860, opacity: interpolate(f, [90, 100], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" }) }}>
        <Img src={staticFile("icono.png")} style={{ width: 80, height: 80, borderRadius: 20 }} />
        <div style={{ color: "#111" }}><div style={{ fontWeight: 800, fontSize: 34 }}>¡Entraste al partido!</div><div style={{ fontSize: 30 }}>Mañana 21:00 · Canchas Pacífico ⚽</div></div>
      </div>}
    </AbsoluteFill>
  );
};

// Festejo en la cancha de cubos: partido armado.
const Festejo: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 150);
  const pos: [number, number][] = [[2, 2.5], [2, 6.5], [4, 4.5], [5.5, 2.5], [5.5, 6.5], [9, 2.5], [9, 6.5], [10.5, 4.5], [12.5, 4.5], [4, 6.8]];
  return (
    <AbsoluteFill>
      <Fondo />
      <AbsoluteFill style={{ transform: "translateY(80px)" }}>
        <Cancha giro={interpolate(f, [0, 150], [-18, -6])} zoom={1.2} inclinacion={55}>
          {pos.map(([x, y], i) => <Jugador key={i} n={i} x={x} y={y} camiseta={i < 5 ? C.lima : "#ffffff"} festeja salto={Math.abs(Math.sin((f + i * 6) / 6)) * 0.8} />)}
        </Cancha>
      </AbsoluteFill>
      <div style={{ position: "absolute", top: 200, left: 40, right: 40, textAlign: "center", transform: `scale(${e})` }}>
        <div style={{ ...titular, fontSize: 104, color: C.blanco, lineHeight: 1.02, textShadow: "0 8px 0 rgba(0,0,0,.35)" }}>1 de enero. 10/10<br /><span style={{ color: C.lima }}>Partido armado</span> ✅</div>
        <div style={{ fontFamily: fuente, fontWeight: 800, fontSize: 52, color: C.barra, background: C.lima, display: "inline-block", padding: "12px 32px", borderRadius: R, marginTop: 30 }}>Sin perseguir a nadie</div>
      </div>
    </AbsoluteFill>
  );
};


// Círculo que marca dónde se toca la pantalla (la grabación del simulador no lo muestra).
const ConToque: React.FC<{ x: number; y: number; en: number; children: React.ReactNode }> = ({ x, y, en, children }) => {
  const f = useCurrentFrame() - Math.round(en * 30);
  const visible = f >= -8 && f < 22;
  const anillo = interpolate(f, [0, 18], [1, 2.2], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
  const apretar = f < 0 ? interpolate(f, [-8, 0], [0.6, 1], { extrapolateLeft: "clamp" }) : 1;
  return (
    <AbsoluteFill>
      {children}
      {visible && <>
        <div style={{ position: "absolute", left: x - 45, top: y - 45, width: 90, height: 90, borderRadius: 45, background: "rgba(216,243,78,.55)", border: "5px solid #fff", transform: `scale(${apretar})` }} />
        {f >= 0 && <div style={{ position: "absolute", left: x - 45, top: y - 45, width: 90, height: 90, borderRadius: 45, border: "5px solid #d8f34e", transform: `scale(${anillo})`, opacity: 1 - f / 22 }} />}
      </>}
    </AbsoluteFill>
  );
};

const Cierre: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 140);
  const e2 = useEntrada(16, 150);
  return (
    <AbsoluteFill style={{ background: C.fondo, alignItems: "center", justifyContent: "center", padding: 60 }}>
      <Img src={staticFile("icono.png")} style={{ width: 220, height: 220, borderRadius: 52, transform: `scale(${e})` }} />
      <div style={{ ...titular, fontSize: 96, color: C.blanco, textAlign: "center", lineHeight: 1.04, marginTop: 50, transform: `scale(${e})` }}>Empezá 2027<br /><span style={{ color: C.lima }}>jugando</span> ⚽</div>
      <div style={{ marginTop: 50, background: C.lima, color: C.barra, fontFamily: fuente, fontWeight: 800, fontSize: 56, padding: "26px 52px", borderRadius: R * 2, transform: `scale(${e2 * (1 + Math.sin(f / 6) * 0.03)})` }}>Probá One · link en la bio</div>
      <div style={{ marginTop: 26, fontFamily: fuente, fontSize: 38, color: C.tenue, opacity: e2 }}>Gratis · Android</div>
    </AbsoluteFill>
  );
};

const s = (seg: number) => Math.round(seg * 30);
export const duracionVenis = Math.round((tiempos.fin + 1.6) * 30);

export const ReelVenis: React.FC = () => {
  const ini = tiempos.inicios;
  const escenas = [
    <Chat2359 vistos={false} />,
    <Chat2359 vistos={true} />,
    <ConToque x={403} y={1227} en={3.6}><Celular src="venis.mp4" desde={7.6} titulo="El día del partido" sub="A cada uno le llega ¿Venís?" /></ConToque>,
    <Confirman />,
    <Suplente />,
    <Festejo />,
    <Cierre />,
  ];
  return (
    <AbsoluteFill style={{ background: C.fondo }}>
      {escenas.map((escena, i) => {
        const desde = i === 0 ? 0 : s(ini[i]);
        const hasta = i + 1 < ini.length ? s(ini[i + 1]) : duracionVenis;
        return <Sequence key={i} from={desde} durationInFrames={Math.max(1, hasta - desde)}>{escena}</Sequence>;
      })}
      <Audio src={staticFile("voz-venis.mp3")} />
      <Audio src={staticFile("musica.wav")} volume={0.16} />
    </AbsoluteFill>
  );
};
