import React from "react";
import { AbsoluteFill, Audio, Img, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion";
import { C, R, Celular, fuente, titular, useEntrada } from "./Reel";
import { Cancha, CierreVoxel, Fondo, Jugador } from "./Voxel";
import tiempos from "./tiempos-ReelFalta1.json";

// Chat de grupo genérico (no es ninguna app real): el "falta 1" que nadie contesta.
const ChatMuerto: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 150);
  const msjs: [string, string, boolean][] = [["Vos", "Falta 1 para hoy 21 h 🙏", true], ["Vos", "¿Alguien? Es en Palermo", true], ["Vos", "Pago yo la cancha 😭", true]];
  return (
    <AbsoluteFill style={{ background: "#0b1f17", alignItems: "center" }}>
      <div style={{ marginTop: 150, ...titular, fontSize: 92, color: C.blanco, textAlign: "center", lineHeight: 1.02, transform: `scale(${e})` }}>Cuando falta 1<br />y nadie contesta 💀</div>
      <div style={{ marginTop: 60, width: 900, background: "#13291f", borderRadius: 40, padding: 40, fontFamily: fuente }}>
        <div style={{ display: "flex", alignItems: "center", gap: 20, borderBottom: "2px solid #24463a", paddingBottom: 26 }}>
          <div style={{ width: 80, height: 80, borderRadius: 40, background: C.lima, display: "grid", placeItems: "center", fontSize: 44 }}>⚽</div>
          <div><div style={{ color: C.blanco, fontWeight: 800, fontSize: 40 }}>Fulbito de los jueves</div><div style={{ color: C.tenue, fontSize: 30 }}>9 participantes</div></div>
        </div>
        {msjs.map(([_, t], i) => (
          <div key={i} style={{ display: "flex", justifyContent: "flex-end", marginTop: 26, opacity: f > 10 + i * 22 ? 1 : 0, transform: `translateY(${f > 10 + i * 22 ? 0 : 30}px)` }}>
            <div style={{ background: C.lima, color: C.barra, fontSize: 40, padding: "20px 30px", borderRadius: 28, fontWeight: 600 }}>{t} <span style={{ fontSize: 26, opacity: 0.7 }}>✓✓</span></div>
          </div>
        ))}
        <div style={{ marginTop: 40, textAlign: "center", color: C.tenue, fontSize: 34, opacity: f > 90 ? 1 : 0 }}>👀 Visto por 8 · nadie responde</div>
        <div style={{ marginTop: 20, textAlign: "center", color: C.tenue, fontSize: 30, opacity: f > 110 ? (Math.sin(f / 5) > 0 ? 1 : 0.3) : 0 }}>Lucas está escribiendo...</div>
        <div style={{ marginTop: 10, textAlign: "center", color: C.tenue, fontSize: 30, opacity: f > 140 ? 1 : 0 }}>Lucas: "uh justo hoy no puedo" 🙃</div>
      </div>
    </AbsoluteFill>
  );
};

// Cancha de cubos con 9 y un lugar vacío que titila.
const FaltaUno: React.FC<{ llega?: boolean }> = ({ llega = false }) => {
  const f = useCurrentFrame();
  const e = useEntrada(4, 170);
  const pos: [number, number][] = [[2, 2.5], [2, 6.5], [4, 4.5], [5.5, 2.5], [5.5, 6.5], [9, 2.5], [9, 6.5], [10.5, 4.5], [12.5, 4.5]];
  const xNuevo = llega ? interpolate(f, [0, 45], [-4, 4], { extrapolateRight: "clamp" }) : 4;
  const lleno = llega && f > 45;
  return (
    <AbsoluteFill>
      <Fondo />
      <AbsoluteFill style={{ transform: "translateY(80px)" }}>
        <Cancha giro={interpolate(f, [0, 150], [-18, -6])} zoom={1.2} inclinacion={55}>
          {pos.map(([x, y], i) => <Jugador key={i} n={i} x={x} y={y} camiseta={i < 4 ? C.lima : "#ffffff"} festeja={lleno} salto={lleno ? Math.abs(Math.sin((f + i * 6) / 6)) * 0.8 : 0} />)}
          {llega && <Jugador n={11} x={xNuevo} y={6.8} camiseta={C.lima} salto={Math.abs(Math.sin(f / 4)) * 0.3} festeja={lleno} />}
        </Cancha>
      </AbsoluteFill>
      {!llega && <div style={{ position: "absolute", left: 330, top: 1020, fontSize: 150, opacity: Math.sin(f / 5) > 0 ? 1 : 0.2 }}>❓</div>}
      <div style={{ position: "absolute", top: 200, left: 40, right: 40, textAlign: "center", transform: `scale(${e})` }}>
        <div style={{ ...titular, fontSize: 104, color: C.blanco, lineHeight: 1.02, textShadow: "0 8px 0 rgba(0,0,0,.35)" }}>
          {llega ? (lleno ? <>Equipo <span style={{ color: C.lima }}>completo</span> ✅</> : "Llega el que faltaba...") : <>9 de 10.<br /><span style={{ color: C.lima }}>Falta 1.</span></>}
        </div>
        {lleno && <div style={{ fontFamily: fuente, fontWeight: 800, fontSize: 52, color: C.barra, background: C.lima, display: "inline-block", padding: "12px 32px", borderRadius: R, marginTop: 30 }}>En 2 minutos, sin rogar</div>}
      </div>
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
      <div style={{ ...titular, fontSize: 96, color: C.blanco, textAlign: "center", lineHeight: 1.04, marginTop: 50, transform: `scale(${e})` }}>Mandáselo al que<br />siempre falta 😂</div>
      <div style={{ marginTop: 50, background: C.lima, color: C.barra, fontFamily: fuente, fontWeight: 800, fontSize: 56, padding: "26px 52px", borderRadius: R * 2, transform: `scale(${e2 * (1 + Math.sin(f / 6) * 0.03)})` }}>Probá One · link en la bio</div>
      <div style={{ marginTop: 26, fontFamily: fuente, fontSize: 38, color: C.tenue, opacity: e2 }}>Gratis · Android</div>
    </AbsoluteFill>
  );
};

const s = (seg: number) => Math.round(seg * 30);
export const duracionFalta1 = Math.round((tiempos.fin + 1.6) * 30);

export const ReelFalta1: React.FC = () => {
  const ini = tiempos.inicios;
  const escenas = [
    <ChatMuerto />,
    <FaltaUno />,
    <Celular src="falta1.mp4" desde={9.5} titulo="1 · Armá tu partido" sub="Cancha, día y hora" />,
    <Celular src="falta1.mp4" desde={15.5} titulo="2 · Marcá lo que te falta" sub="Tocá + en el puesto: 1 arquero" />,
    <Celular src="falta1.mp4" desde={20.5} titulo="3 · Publicalo" sub="Y mandalo al grupo si querés" />,
    <Celular src="falta1.mp4" desde={29.5} titulo="4 · Avisá a la zona" sub="Le llega a los arqueros que juegan cerca" />,
    <Celular src="falta1.mp4" desde={33.5} titulo="Opcional: refuerzo" sub="Si es urgente, ofrecés unos pesos. No es obligatorio" />,
    <Celular src="falta1.mp4" desde={38} titulo="5 · Te llegan los pedidos" sub="Los refuerzos aparecen primero" />,
    <Celular src="falta1.mp4" desde={42} titulo="6 · Mirás su perfil y aceptás" sub="Puesto, reputación y si cumple" />,
    <Celular src="falta1.mp4" desde={47} titulo="¡Listo!" sub="Tu partido, con el equipo completo" />,
    <FaltaUno llega />,
    <Cierre />,
  ];
  return (
    <AbsoluteFill style={{ background: C.fondo }}>
      {escenas.map((escena, i) => {
        const desde = i === 0 ? 0 : s(ini[i]);
        const hasta = i + 1 < ini.length ? s(ini[i + 1]) : duracionFalta1;
        return <Sequence key={i} from={desde} durationInFrames={Math.max(1, hasta - desde)}>{escena}</Sequence>;
      })}
      <Audio src={staticFile("voz-falta1.mp3")} />
      <Audio src={staticFile("musica.wav")} volume={0.16} />
    </AbsoluteFill>
  );
};
