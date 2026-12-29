import React from "react";
import { AbsoluteFill, Audio, Img, Sequence, staticFile, useCurrentFrame } from "remotion";
import { C, R, Celular, fuente, titular, useEntrada } from "./Reel";
import tiempos from "./tiempos-ReelNovedades.json";

// Gancho: un grupo de chat genérico (no es ninguna app real), con nombres inventados.
const GrupoCaos: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 150);
  const msjs: [string, string][] = [["Mati", "¿Quién va el martes?"], ["Fede", "Yo capaz 🤔"], ["Tomi", "Yo si llego"], ["Caro", "¿A qué hora era?"], ["Gonza", "Che me bajo, perdón 🙏"]];
  const cuenta = Math.min(140, Math.round(f * 1.6));
  return (
    <AbsoluteFill style={{ background: "#0b1f17", alignItems: "center" }}>
      <div style={{ marginTop: 140, ...titular, fontSize: 96, color: C.blanco, textAlign: "center", lineHeight: 1.02, transform: `scale(${e})` }}>
        Martes, 19 h.<br /><span style={{ color: C.lima }}>{cuenta} mensajes</span> 😵
      </div>
      <div style={{ marginTop: 60, width: 900, background: "#13291f", borderRadius: 40, padding: 40, fontFamily: fuente }}>
        <div style={{ display: "flex", alignItems: "center", gap: 20, borderBottom: "2px solid #24463a", paddingBottom: 26 }}>
          <div style={{ width: 80, height: 80, borderRadius: 40, background: C.lima, display: "grid", placeItems: "center", fontSize: 44 }}>⚽</div>
          <div><div style={{ color: C.blanco, fontWeight: 800, fontSize: 40 }}>Fútbol 🔥🔥</div><div style={{ color: C.tenue, fontSize: 30 }}>12 participantes</div></div>
        </div>
        {msjs.map(([quien, t], i) => {
          const ve = f > 15 + i * 28;
          const ultimo = i === msjs.length - 1;
          return (
            <div key={i} style={{ marginTop: 24, opacity: ve ? 1 : 0, transform: `translateY(${ve ? 0 : 30}px)` }}>
              <div style={{ display: "inline-block", background: ultimo ? "#5a1d1d" : "#1d3a2e", color: C.blanco, fontSize: 40, padding: "18px 28px", borderRadius: 28 }}>
                <div style={{ color: ultimo ? "#ff8a8a" : C.lima, fontSize: 28, fontWeight: 800 }}>{quien}</div>{t}
              </div>
            </div>
          );
        })}
      </div>
    </AbsoluteFill>
  );
};

const Basta: React.FC = () => {
  const e = useEntrada(0, 140);
  const e2 = useEntrada(10, 160);
  return (
    <AbsoluteFill style={{ background: C.fondo, alignItems: "center", justifyContent: "center" }}>
      <div style={{ ...titular, fontSize: 130, color: C.blanco, transform: `scale(${e})` }}>Bueno, basta.</div>
      <Img src={staticFile("icono.png")} style={{ width: 240, height: 240, borderRadius: 56, marginTop: 60, transform: `scale(${e2})` }} />
      <div style={{ ...titular, fontSize: 90, color: C.lima, marginTop: 40, transform: `scale(${e2})` }}>Para eso está One</div>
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
      <div style={{ marginTop: 30, fontFamily: fuente, fontWeight: 900, fontSize: 40, color: C.barra, background: C.lima, padding: "6px 24px", borderRadius: R, transform: `scale(${e})` }}>BETA</div>
      <div style={{ ...titular, fontSize: 92, color: C.blanco, textAlign: "center", lineHeight: 1.04, marginTop: 40, transform: `scale(${e})` }}>Mandáselo al que<br />siempre se baja 😂</div>
      <div style={{ marginTop: 50, background: C.lima, color: C.barra, fontFamily: fuente, fontWeight: 800, fontSize: 56, padding: "26px 52px", borderRadius: R * 2, transform: `scale(${e2 * (1 + Math.sin(f / 6) * 0.03)})` }}>Probá One · link en la bio</div>
      <div style={{ marginTop: 26, fontFamily: fuente, fontSize: 38, color: C.tenue, opacity: e2 }}>Gratis · Android</div>
    </AbsoluteFill>
  );
};

const s = (seg: number) => Math.round(seg * 30);
export const duracionNovedades = Math.round((tiempos.fin + 1.6) * 30);

export const ReelNovedades: React.FC = () => {
  const ini = tiempos.inicios;
  const v = "novedades.mp4";
  const escenas = [
    <GrupoCaos />,
    <Basta />,
    <Celular src={v} desde={3} titulo="Tus amigos" sub="Ves qué está pasando, en vivo" />,
    <Celular src={v} desde={4.5} titulo="Partido nuevo" sub="Nico armó para el jueves: faltan 2" />,
    <Celular src={v} desde={6} titulo="Logros y rachas" sub="Y reaccionás con un emoji" />,
    <Celular src={v} desde={6.5} titulo="Pedís lugar" sub="Tocás el partido y listo, adentro" />,
    <Celular src={v} desde={12.5} titulo="Votá el día" sub="La votación queda fija arriba del chat del grupo" />,
    <Celular src={v} desde={16} titulo="Sin vueltas" sub="Cuando pasa el horario, se cierra sola" />,
    <Celular src={v} desde={25.5} titulo="Fotos del partido" sub="Todas en el mismo álbum, para los que jugaron" />,
    <Celular src={v} desde={33} titulo="¿Falta uno?" sub="Buscá jugadores cerca" />,
    <Celular src={v} desde={36.5} titulo="Invitá" sub="Juegan de lo que te falta y están cerca" />,
    <Cierre />,
  ];
  return (
    <AbsoluteFill style={{ background: C.fondo }}>
      {escenas.map((escena, i) => {
        const desde = i === 0 ? 0 : s(ini[i]);
        const hasta = i + 1 < ini.length ? s(ini[i + 1]) : duracionNovedades;
        return <Sequence key={i} from={desde} durationInFrames={Math.max(1, hasta - desde)}>{escena}</Sequence>;
      })}
      <Audio src={staticFile("voz.mp3")} />
      <Audio src={staticFile("musica.wav")} volume={0.14} />
    </AbsoluteFill>
  );
};
