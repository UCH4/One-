import React from "react";
import { AbsoluteFill, Audio, Img, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion";
import { C, R, Celular, fuente, titular, useEntrada } from "./Reel";
import { Cancha, Fondo, Jugador } from "./Voxel";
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


// Chat de grupo genérico: llega el link y van entrando todos.
const LinkGrupo: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 150);
  const entran = ["Nico", "Bruno", "Lucía", "Sofi", "Tomi", "Fede", "Juli", "Santi", "Lucas"];
  const cuantos = Math.min(entran.length, Math.max(0, Math.floor((f - 35) / 9)));
  return (
    <AbsoluteFill style={{ background: "#0b1f17", alignItems: "center" }}>
      <div style={{ marginTop: 150, ...titular, fontSize: 92, color: C.blanco, textAlign: "center", lineHeight: 1.02, transform: `scale(${e})` }}>Un link<br /><span style={{ color: C.lima }}>y entran solos</span></div>
      <div style={{ marginTop: 60, width: 900, background: "#13291f", borderRadius: 40, padding: 40, fontFamily: fuente }}>
        <div style={{ display: "flex", justifyContent: "flex-end", opacity: f > 8 ? 1 : 0, transform: `translateY(${f > 8 ? 0 : 30}px)` }}>
          <div style={{ background: C.lima, color: C.barra, fontSize: 40, padding: "22px 30px", borderRadius: 28, fontWeight: 600, maxWidth: 700 }}>
            Sumate a <b>Los Pibes</b> en One 👇<br /><span style={{ textDecoration: "underline", fontSize: 34, wordBreak: "break-all" }}>uchalabs.pages.dev/g/K7QW2M9XPA</span>
          </div>
        </div>
        <div style={{ marginTop: 30, display: "flex", flexWrap: "wrap", gap: 14 }}>
          {entran.slice(0, cuantos).map((n) => (
            <div key={n} style={{ background: "#1d3a2e", color: C.blanco, fontSize: 32, padding: "12px 22px", borderRadius: 99 }}>✅ {n} entró</div>
          ))}
        </div>
      </div>
    </AbsoluteFill>
  );
};

// Aviso del celular que cae encima de la app cuando se cierra la votación.
const ConAviso: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const f = useCurrentFrame();
  const y = interpolate(f, [70, 85], [-300, 0], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
  return (
    <AbsoluteFill>
      {children}
      <div style={{ position: "absolute", top: 330, left: 120, right: 120, transform: `translateY(${y}px)`, opacity: f > 70 ? 1 : 0,
        background: "rgba(245,245,245,.97)", borderRadius: 36, padding: "26px 30px", display: "flex", gap: 22, alignItems: "center", boxShadow: "0 20px 60px rgba(0,0,0,.5)", fontFamily: fuente }}>
        <Img src={staticFile("icono.png")} style={{ width: 84, height: 84, borderRadius: 20 }} />
        <div style={{ color: "#111" }}>
          <div style={{ fontWeight: 800, fontSize: 34 }}>Los Pibes: terminó la votación</div>
          <div style={{ fontSize: 32 }}>Ganó jueves 21:00 · 4 votos ⚽</div>
        </div>
      </div>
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
        <div style={{ ...titular, fontSize: 104, color: C.blanco, lineHeight: 1.02, textShadow: "0 8px 0 rgba(0,0,0,.35)" }}>Jueves 21 h.<br /><span style={{ color: C.lima }}>Partido armado</span> ✅</div>
        <div style={{ fontFamily: fuente, fontWeight: 800, fontSize: 52, color: C.barra, background: C.lima, display: "inline-block", padding: "12px 32px", borderRadius: R, marginTop: 30 }}>Sin 40 mensajes</div>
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
    <LinkGrupo />,
    <ConToque x={540} y={545} en={2.1}><Celular src="indeciso2.mp4" desde={11.5} titulo="La votación, fija en el chat" sub="La tocás y se abre" /></ConToque>,
    <ConToque x={420} y={690} en={2.5}><Celular src="indeciso2.mp4" desde={15} titulo="Cada uno vota" sub="Un toque en el día que le sirve" /></ConToque>,
    <ConAviso><Celular src="indeciso2.mp4" desde={23} titulo="Se cierra" sub="Y les llega el aviso a todos" /></ConAviso>,
    <Festejo />,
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
