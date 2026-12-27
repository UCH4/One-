import React from "react";
import {
  AbsoluteFill, Audio, Img, OffthreadVideo, Sequence, interpolate, spring, staticFile,
  useCurrentFrame, useVideoConfig,
} from "remotion";
import palabras from "./palabras.json";
import tiempos from "./tiempos-ReelTorneo.json";

// Colores exactos de la app (Tema en Estilo.swift)
export const C = {
  fondo: "#0e3b2a", panel: "#15503a", barra: "#0a2c1f", linea: "#3b7259",
  cesped: "#1c6b4a", cespedClaro: "#207653",
  lima: "#d8f34e", tenue: "#c9ded3", naranja: "#ff9e40", blanco: "#ffffff",
};
// Cuerpo: letra del sistema. Títulos: heavy y angosta, como Tema.titular en iPhone.
export const fuente = "-apple-system, 'SF Pro Text', 'Helvetica Neue', Arial, sans-serif";
export const titular: React.CSSProperties = {
  fontFamily: "'Helvetica Neue', -apple-system, sans-serif", fontWeight: 900, fontStretch: "condensed",
  letterSpacing: -1,
};
// Escala: 1 punto de iPhone = 2 px en este celular dibujado.
export const R = 20; // RoundedRectangle(cornerRadius: 10)

export const useEntrada = (retraso = 0, rigidez = 140) => {
  const f = useCurrentFrame();
  const { fps } = useVideoConfig();
  return spring({ frame: f - retraso, fps, config: { damping: 14, stiffness: rigidez } });
};

// Fondo del video: el pasto de la cancha, con franjas como CanchaView.
export const Pasto: React.FC = () => {
  const f = useCurrentFrame();
  const mover = (f * 1.5) % 320;
  return (
    <AbsoluteFill style={{ overflow: "hidden" }}>
      <div style={{ position: "absolute", top: -320 + mover, left: 0, right: 0 }}>
        {Array.from({ length: 9 }).map((_, i) => (
          <div key={i} style={{ height: 320, background: i % 2 === 0 ? C.cesped : C.cespedClaro }} />
        ))}
      </div>
      <AbsoluteFill style={{ background: "radial-gradient(circle at 50% 50%, rgba(10,44,31,0) 30%, rgba(10,44,31,.75) 100%)" }} />
    </AbsoluteFill>
  );
};

// ---------- Celular con la grabación real del simulador ----------
// public/app.mp4 sale de marketing/grabar-app.sh (la app de verdad, en modo demo).
export const Celular: React.FC<{ desde: number; inclinar?: number; titulo: string; src?: string; sub?: string }> = ({ desde, inclinar = 0, titulo, src = "app.mp4", sub }) => {
  const e = useEntrada(0, 120);
  const e2 = useEntrada(6, 180);
  const f = useCurrentFrame();
  const y = interpolate(e, [0, 1], [600, 0]);
  const flotar = Math.sin(f / 18) * 6;
  const W = 640, H = Math.round(640 * 2622 / 1206);
  return (
    <AbsoluteFill>
      <Pasto />
      <div style={{
        position: "absolute", top: 120, width: "100%", textAlign: "center",
        transform: `scale(${e2})`,
      }}>
        <span style={{ ...titular, fontSize: 84, color: C.barra, background: C.lima, padding: "10px 34px", borderRadius: R, boxShadow: "0 10px 0 rgba(10,44,31,.5)" }}>{titulo}</span>
      </div>
      <div style={{
        position: "absolute", left: (1080 - W - 36) / 2, top: 300, width: W + 36, height: H + 36,
        transform: `translateY(${y + flotar}px) rotate(${inclinar}deg)`,
        borderRadius: 96, background: "#050505", padding: 18,
        boxShadow: "0 60px 120px rgba(0,0,0,.6), 0 0 0 4px #2a2a2a",
      }}>
        <div style={{ width: W, height: H, borderRadius: 80, overflow: "hidden" }}>
          <OffthreadVideo src={staticFile(src)} startFrom={Math.round(desde * 30)} muted style={{ width: W, height: H }} />
        </div>
      </div>
      {sub ? (
        <div style={{ position: "absolute", bottom: 90, width: "100%", textAlign: "center", transform: `scale(${e2})` }}>
          <div style={{ display: "inline-block", maxWidth: 940, fontFamily: fuente, fontWeight: 800, fontSize: 48, lineHeight: 1.22, color: C.blanco, background: "rgba(10,44,31,.92)", padding: "18px 34px", borderRadius: R, border: `3px solid ${C.lima}` }}>{sub}</div>
        </div>
      ) : null}
    </AbsoluteFill>
  );
};

// 1. Gancho
const Gancho: React.FC = () => {
  const f = useCurrentFrame();
  const msjs = [
    { t: "Che, mañana no llego 😩", d: 0 },
    { t: "Yo tampoco, perdón", d: 14 },
    { t: "¿Alguien conoce a uno?", d: 28 },
  ];
  const temblor = f > 50 ? Math.sin(f * 2.2) * 10 : 0;
  return (
    <AbsoluteFill>
      <Pasto />
      <div style={{ position: "absolute", top: 360, left: 100, right: 100 }}>
        {msjs.map((m, i) => {
          const e = spring({ frame: f - m.d, fps: 30, config: { damping: 12, stiffness: 180 } });
          return (
            <div key={i} style={{
              background: i % 2 ? C.panel : C.fondo, color: C.blanco, fontFamily: fuente,
              fontSize: 46, padding: "26px 34px", borderRadius: R * 1.5, marginBottom: 26,
              width: "fit-content", marginLeft: i % 2 ? 140 : 0, border: `3px solid ${C.linea}`,
              transform: `scale(${e})`, transformOrigin: i % 2 ? "right" : "left",
              boxShadow: "0 12px 30px rgba(0,0,0,.35)",
            }}>{m.t}</div>
          );
        })}
      </div>
      <div style={{
        position: "absolute", top: 960, width: "100%", textAlign: "center",
        transform: `translateX(${temblor}px)`, opacity: interpolate(f, [40, 50], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" }),
      }}>
        <div style={{ ...titular, fontSize: 300, color: C.lima, lineHeight: 1, textShadow: "0 12px 0 rgba(0,0,0,.35)" }}>9/10</div>
        <div style={{ fontFamily: fuente, fontSize: 52, color: C.blanco, fontWeight: 700 }}>jugadores</div>
      </div>
    </AbsoluteFill>
  );
};

// 6. Cierre
const Cierre: React.FC = () => {
  const e = useEntrada(0, 110);
  const e2 = useEntrada(30, 140);
  const f = useCurrentFrame();
  return (
    <AbsoluteFill style={{ alignItems: "center", justifyContent: "center" }}>
      <Pasto />
      <Img src={staticFile("icono.png")} style={{ width: 340, height: 340, borderRadius: 80, transform: `scale(${e}) rotate(${interpolate(e, [0, 1], [-20, 0])}deg)`, boxShadow: "0 40px 90px rgba(0,0,0,.5)" }} />
      <div style={{ ...titular, fontSize: 200, color: C.blanco, marginTop: 30, opacity: e, textShadow: "0 10px 0 rgba(0,0,0,.3)" }}>One</div>
      <div style={{
        marginTop: 40, background: C.lima, color: C.barra, fontFamily: fuente, fontWeight: 800, fontSize: 56,
        padding: "34px 70px", borderRadius: R * 2, transform: `scale(${e2 * (1 + Math.sin(f / 6) * 0.03)})`,
      }}>Bajala en Google Play</div>
      <div style={{ marginTop: 34, fontFamily: fuente, fontSize: 40, color: C.blanco, opacity: e2 }}>Link en la bio · @ucha.lab</div>
    </AbsoluteFill>
  );
};

// ---------- Subtítulos palabra por palabra ----------
const Subtitulos: React.FC = () => {
  const f = useCurrentFrame();
  const t = f / 30;
  const grupos: (typeof palabras)[] = [];
  let g: typeof palabras = [];
  for (const p of palabras) {
    g.push(p);
    if (g.length === 3 || /[.,?!]$/.test(p.t)) { grupos.push(g); g = []; }
  }
  if (g.length) grupos.push(g);
  const actual = grupos.find((gr) => t >= gr[0].ini - 0.05 && t <= gr[gr.length - 1].fin + 0.25);
  if (!actual) return null;
  const pop = spring({ frame: f - actual[0].ini * 30, fps: 30, config: { damping: 10, stiffness: 260 } });
  return (
    <div style={{
      position: "absolute", bottom: 130, width: "100%", textAlign: "center",
      transform: `scale(${interpolate(pop, [0, 1], [0.7, 1])})`, padding: "0 50px",
    }}>
      {actual.map((p, i) => {
        const activa = t >= p.ini && t <= p.fin + 0.1;
        return (
          <span key={i} style={{
            ...titular, fontSize: 110, margin: "0 12px", textTransform: "uppercase",
            color: activa ? C.lima : C.blanco,
            WebkitTextStroke: `4px ${C.barra}`, paintOrder: "stroke fill", textShadow: "0 8px 0 rgba(10,44,31,.8)",
          }}>{p.t.replace(/[¿?.,]/g, "")}</span>
        );
      })}
    </div>
  );
};

// ---------- Reel ----------
const s = (seg: number) => Math.round(seg * 30);
// En qué segundo de public/app.mp4 arranca cada pantalla (el recorrido de guionDemo, más ~3,5 s de arranque).
const T = { mapa: 8.5, crear: 12, refuerzo: 17, calificar: 23.3 };

export const Reel: React.FC = () => (
  <AbsoluteFill style={{ background: C.fondo }}>
    <Sequence durationInFrames={s(2.7)}><Gancho /></Sequence>
    <Sequence from={s(2.7)} durationInFrames={s(3.5)}><Celular desde={T.crear} inclinar={-1.5} titulo="Armá el partido" /></Sequence>
    <Sequence from={s(6.2)} durationInFrames={s(2)}><Celular desde={T.mapa} inclinar={1.5} titulo="Sumate cerca" /></Sequence>
    <Sequence from={s(8.2)} durationInFrames={s(4.3)}><Celular desde={T.refuerzo} inclinar={-1} titulo="Pedí un refuerzo" /></Sequence>
    <Sequence from={s(12.5)} durationInFrames={s(3.4)}><Celular desde={T.calificar} inclinar={1} titulo="Calificá" /></Sequence>
    <Sequence from={s(15.9)}><Cierre /></Sequence>
    <Subtitulos />
    <Audio src={staticFile("voz.mp3")} />
    <Audio src={staticFile("musica.wav")} volume={0.22} />
  </AbsoluteFill>
);

// ---------- Reel de torneos (versión 34) ----------
// public/torneo.mp4 sale de `marketing/grabar-app.sh torneo` (app real, torneos inventados).
const GanchoTorneo: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 200);
  const e2 = useEntrada(12, 200);
  return (
    <AbsoluteFill style={{ alignItems: "center", justifyContent: "center" }}>
      <Pasto />
      <div style={{ ...titular, fontSize: 120, color: C.blanco, textAlign: "center", lineHeight: 1.02, transform: `scale(${e})`, textShadow: "0 10px 0 rgba(0,0,0,.3)" }}>
        ¿Querés jugar<br />un torneo y
      </div>
      <div style={{ ...titular, fontSize: 116, color: C.barra, background: C.lima, padding: "6px 36px", borderRadius: R, marginTop: 26, whiteSpace: "nowrap", transform: `scale(${e2}) rotate(${Math.sin(f / 5) * 1.5}deg)` }}>
        no tenés equipo?
      </div>
    </AbsoluteFill>
  );
};

const CierreTorneo: React.FC = () => {
  const e = useEntrada(0, 120);
  const e2 = useEntrada(20, 140);
  const f = useCurrentFrame();
  return (
    <AbsoluteFill style={{ alignItems: "center", justifyContent: "center" }}>
      <Pasto />
      <div style={{ ...titular, fontSize: 96, color: C.blanco, textAlign: "center", lineHeight: 1.05, padding: "0 60px", transform: `scale(${e})`, textShadow: "0 8px 0 rgba(0,0,0,.3)" }}>
        Mandáselo al que<br />siempre arma<br />el fulbito 👇
      </div>
      <Img src={staticFile("icono.png")} style={{ width: 200, height: 200, borderRadius: 48, marginTop: 60, transform: `scale(${e2})` }} />
      <div style={{
        marginTop: 36, background: C.lima, color: C.barra, fontFamily: fuente, fontWeight: 800, fontSize: 52,
        padding: "28px 60px", borderRadius: R * 2, transform: `scale(${e2 * (1 + Math.sin(f / 6) * 0.03)})`,
      }}>Gratis en Google Play</div>
      <div style={{ marginTop: 28, fontFamily: fuente, fontSize: 38, color: C.blanco, opacity: e2 }}>Link en la bio · @ucha.lab</div>
    </AbsoluteFill>
  );
};

// Segundo de public/torneo.mp4 donde arranca cada pantalla.
const TT = { lista: 12.2, abierto: 15.2, invitacion: 17.8, semis: 27.6, campeon: 34 };
// Cuándo arranca cada frase de la voz (lo escribe armar-reel.mjs). Una escena por frase.
export const duracionTorneo = Math.round((tiempos.fin + 1.6) * 30);

export const ReelTorneo: React.FC = () => {
  const ini = tiempos.inicios;
  const escenas = [
    <GanchoTorneo />,
    <Celular src="torneo.mp4" desde={TT.lista} inclinar={-1.5} titulo="Buscá un torneo" sub="De 3 a 8 equipos, cerca tuyo" />,
    <Celular src="torneo.mp4" desde={TT.abierto} inclinar={1.5} titulo="Anotate solo" sub="Aunque no tengas equipo" />,
    <Celular src="torneo.mp4" desde={TT.invitacion} inclinar={-1} titulo="Te invitan" sub="Al equipo que le falta uno" />,
    <Celular src="torneo.mp4" desde={TT.semis} inclinar={1} titulo="Todos contra todos" sub="Los 4 mejores, a semis" />,
    <Celular src="torneo.mp4" desde={TT.campeon} inclinar={-1} titulo="¡Y hay campeón!" sub="Final con penales si empatan" />,
    <CierreTorneo />,
  ];
  return (
    <AbsoluteFill style={{ background: C.fondo }}>
      {escenas.map((escena, i) => {
        const desde = i === 0 ? 0 : s(ini[i]);
        const hasta = i + 1 < ini.length ? s(ini[i + 1]) : duracionTorneo;
        return <Sequence key={i} from={desde} durationInFrames={Math.max(1, hasta - desde)}>{escena}</Sequence>;
      })}
      <Audio src={staticFile("voz.mp3")} />
      <Audio src={staticFile("musica.wav")} volume={0.16} />
    </AbsoluteFill>
  );
};
