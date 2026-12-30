import React from "react";
import { AbsoluteFill, Audio, Img, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion";
import { C, R, Celular, fuente, titular, useEntrada } from "./Reel";
import tiempos from "./tiempos-ReelIndeciso.json";

// Chat de grupo genérico (no es ninguna app real): la semana entera preguntando.
const msjsSemana: [string, string, string][] = [
  ["Lunes", "Nico", "¿Jugamos esta semana? ⚽"],
  ["Martes", "Bruno", "Yo el jueves no puedo"],
  ["Miércoles", "Lucía", "¿Y el viernes?"],
  ["Jueves", "Nico", "¿Al final qué onda? 🤔"],
];
const ChatSemana: React.FC<{ hasta: number }> = ({ hasta }) => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 150);
  return (
    <AbsoluteFill style={{ background: "#0b1f17", alignItems: "center" }}>
      <div style={{ marginTop: 160, ...titular, fontSize: 96, color: C.blanco, textAlign: "center", lineHeight: 1.02, transform: `scale(${e})` }}>
        El grupo<br /><span style={{ color: C.lima }}>indeciso</span> 🙃
      </div>
      <div style={{ marginTop: 60, width: 900, background: "#13291f", borderRadius: 40, padding: 40, fontFamily: fuente }}>
        <div style={{ display: "flex", alignItems: "center", gap: 20, borderBottom: "2px solid #24463a", paddingBottom: 26 }}>
          <div style={{ width: 80, height: 80, borderRadius: 40, background: C.lima, display: "grid", placeItems: "center", fontSize: 44 }}>⚽</div>
          <div><div style={{ color: C.blanco, fontWeight: 800, fontSize: 40 }}>Los Pibes</div><div style={{ color: C.tenue, fontSize: 30 }}>10 participantes</div></div>
        </div>
        {msjsSemana.slice(0, hasta).map(([dia, quien, t], i) => {
          const visible = hasta === 1 || i === 0 || f > (i - 1) * 40 + 8;
          return (
            <div key={i} style={{ marginTop: 26, opacity: visible ? 1 : 0, transform: `translateY(${visible ? 0 : 30}px)` }}>
              <div style={{ textAlign: "center", color: C.tenue, fontSize: 26, fontWeight: 700, marginBottom: 12 }}>{dia.toUpperCase()}</div>
              <div style={{ background: "#1d3a2e", color: C.blanco, fontSize: 40, padding: "20px 30px", borderRadius: 28, display: "inline-block" }}>
                <div style={{ color: C.lima, fontSize: 28, fontWeight: 800 }}>{quien}</div>{t}
              </div>
            </div>
          );
        })}
      </div>
    </AbsoluteFill>
  );
};

// La semana tachada: nadie jugó.
const NadieJugo: React.FC = () => {
  const f = useCurrentFrame();
  const dias = ["L", "M", "M", "J", "V", "S", "D"];
  const sello = useEntrada(22, 160);
  return (
    <AbsoluteFill style={{ background: C.fondo, alignItems: "center", justifyContent: "center" }}>
      <div style={{ display: "flex", gap: 18 }}>
        {dias.map((d, i) => {
          const tache = interpolate(f, [i * 4, i * 4 + 5], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
          return (
            <div key={i} style={{ position: "relative", width: 120, height: 150, background: "#15503a", borderRadius: 24, display: "grid", placeItems: "center", ...titular, fontSize: 70, color: C.blanco }}>
              {d}
              <div style={{ position: "absolute", left: 10, right: 10, top: 70, height: 10, background: "#ff5a4e", borderRadius: 5, transform: `rotate(-28deg) scaleX(${tache})` }} />
            </div>
          );
        })}
      </div>
      <div style={{ marginTop: 90, ...titular, fontSize: 150, color: C.blanco, transform: `scale(${sello}) rotate(-6deg)`, border: `10px solid ${C.lima}`, padding: "10px 50px", borderRadius: 30 }}>
        NADIE <span style={{ color: C.lima }}>JUGÓ</span>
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
      <div style={{ ...titular, fontSize: 90, color: C.blanco, textAlign: "center", lineHeight: 1.04, marginTop: 50, transform: `scale(${e})` }}>Pasáselo al grupo<br />que vota desde marzo 😂</div>
      <div style={{ marginTop: 50, background: C.lima, color: C.barra, fontFamily: fuente, fontWeight: 800, fontSize: 56, padding: "26px 52px", borderRadius: R * 2, transform: `scale(${e2 * (1 + Math.sin(f / 6) * 0.03)})` }}>Probá One · link en la bio</div>
      <div style={{ marginTop: 26, fontFamily: fuente, fontSize: 38, color: C.tenue, opacity: e2 }}>Gratis · Android</div>
    </AbsoluteFill>
  );
};

const s = (seg: number) => Math.round(seg * 30);
export const duracionIndeciso = Math.round((tiempos.fin + 1.6) * 30);

export const ReelIndeciso: React.FC = () => {
  const ini = tiempos.inicios;
  const escenas = [
    <ChatSemana hasta={1} />,
    <ChatSemana hasta={4} />,
    <NadieJugo />,
    <Celular src="indeciso.mp4" desde={6} titulo="1 · Un link al WhatsApp" sub="Entran todos solos al grupo" />,
    <Celular src="indeciso.mp4" desde={8} titulo="2 · Votación de día y hora" sub="Queda fija, no se pierde en el chat" />,
    <Celular src="indeciso.mp4" desde={10.5} titulo="3 · Cada uno vota" sub="Lo que le sirve, con un toque" />,
    <Celular src="indeciso.mp4" desde={14} titulo="4 · Se cierra" sub="Y les llega el aviso a todos" />,
    <Celular src="indeciso.mp4" desde={16.5} titulo="Gana el jueves 21 h ✅" sub="Partido armado, sin 40 mensajes" />,
    <Cierre />,
  ];
  return (
    <AbsoluteFill style={{ background: C.fondo }}>
      {escenas.map((escena, i) => {
        const desde = i === 0 ? 0 : s(ini[i]);
        const hasta = i + 1 < ini.length ? s(ini[i + 1]) : duracionIndeciso;
        return <Sequence key={i} from={desde} durationInFrames={Math.max(1, hasta - desde)}>{escena}</Sequence>;
      })}
      <Audio src={staticFile("voz-indeciso.mp3")} />
      <Audio src={staticFile("musica.wav")} volume={0.16} />
    </AbsoluteFill>
  );
};
