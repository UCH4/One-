import React from "react";
import {
  AbsoluteFill, Audio, Img, Sequence, interpolate, spring, staticFile,
  useCurrentFrame, useVideoConfig,
} from "remotion";
import palabras from "./palabras.json";

// Colores de la app (Estilo.swift)
const C = {
  fondo: "#0e3b2a", panel: "#15503a", barra: "#0a2c1f", linea: "#3b7259",
  lima: "#d8f34e", tenue: "#c9ded3", naranja: "#ff9e40", blanco: "#ffffff",
};
const fuente = "-apple-system, 'SF Pro Display', 'Helvetica Neue', Arial, sans-serif";

const useEntrada = (retraso = 0, rigidez = 140) => {
  const f = useCurrentFrame();
  const { fps } = useVideoConfig();
  return spring({ frame: f - retraso, fps, config: { damping: 14, stiffness: rigidez } });
};

// ---------- Celular ----------
const Celular: React.FC<{ children: React.ReactNode; inclinar?: number }> = ({ children, inclinar = 0 }) => {
  const e = useEntrada(0, 120);
  const f = useCurrentFrame();
  const y = interpolate(e, [0, 1], [500, 0]);
  const flotar = Math.sin(f / 18) * 8;
  return (
    <div style={{
      position: "absolute", left: 190, top: 330, width: 700, height: 1420,
      transform: `translateY(${y + flotar}px) rotate(${inclinar}deg)`,
      borderRadius: 90, background: "#050505", padding: 22,
      boxShadow: "0 60px 120px rgba(0,0,0,.55), 0 0 0 4px #2a2a2a",
    }}>
      <div style={{
        width: "100%", height: "100%", borderRadius: 70, overflow: "hidden",
        background: C.fondo, position: "relative", fontFamily: fuente, color: C.blanco,
      }}>
        <div style={{ position: "absolute", top: 18, left: "50%", marginLeft: -90, width: 180, height: 50, borderRadius: 30, background: "#000", zIndex: 5 }} />
        <div style={{ padding: "100px 36px 0" }}>{children}</div>
      </div>
    </div>
  );
};

const Tarjeta: React.FC<{ children: React.ReactNode; retraso?: number; borde?: string; style?: React.CSSProperties }> =
  ({ children, retraso = 0, borde, style }) => {
    const e = useEntrada(retraso);
    return (
      <div style={{
        background: C.panel, borderRadius: 34, padding: 30, marginBottom: 24,
        border: `3px solid ${borde ?? C.linea}`,
        opacity: e, transform: `translateY(${interpolate(e, [0, 1], [60, 0])}px) scale(${interpolate(e, [0, 1], [0.92, 1])})`,
        ...style,
      }}>{children}</div>
    );
  };

const Boton: React.FC<{ texto: string; color?: string; tocar?: number }> = ({ texto, color = C.lima, tocar }) => {
  const f = useCurrentFrame();
  const apretado = tocar !== undefined && f >= tocar && f < tocar + 6;
  return (
    <div style={{
      background: color, color: "#0a2c1f", fontWeight: 800, fontSize: 38, textAlign: "center",
      padding: "24px 0", borderRadius: 26, transform: `scale(${apretado ? 0.92 : 1})`,
    }}>{texto}</div>
  );
};

// Dedo que toca
const Toque: React.FC<{ x: number; y: number; en: number }> = ({ x, y, en }) => {
  const f = useCurrentFrame();
  const vis = interpolate(f, [en - 12, en - 4, en + 10, en + 18], [0, 1, 1, 0], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
  const onda = interpolate(f, [en, en + 14], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
  return (
    <div style={{ position: "absolute", left: x, top: y, opacity: vis, zIndex: 20 }}>
      <div style={{ position: "absolute", left: -60 * onda, top: -60 * onda, width: 120 * onda, height: 120 * onda, borderRadius: "50%", border: "6px solid rgba(255,255,255,.7)", opacity: 1 - onda }} />
      <div style={{ width: 70, height: 70, marginLeft: -35, marginTop: -35, borderRadius: "50%", background: "rgba(255,255,255,.85)", boxShadow: "0 8px 20px rgba(0,0,0,.4)" }} />
    </div>
  );
};

const Fila: React.FC<{ a: string; b: string; color?: string }> = ({ a, b, color = C.tenue }) => (
  <div style={{ display: "flex", justifyContent: "space-between", fontSize: 32, color, marginTop: 10 }}>
    <span>{a}</span><span style={{ fontWeight: 700, color: C.blanco }}>{b}</span>
  </div>
);

const Etiqueta: React.FC<{ texto: string; color: string; retraso?: number }> = ({ texto, color, retraso = 0 }) => {
  const e = useEntrada(retraso, 200);
  return (
    <span style={{
      display: "inline-block", background: color, color: "#0a2c1f", fontWeight: 800, fontSize: 28,
      padding: "10px 22px", borderRadius: 40, marginRight: 12, marginTop: 12, transform: `scale(${e})`,
    }}>{texto}</span>
  );
};

// ---------- Escenas ----------

// 1. Gancho: el grupo de WhatsApp de siempre
const Gancho: React.FC = () => {
  const f = useCurrentFrame();
  const msjs = [
    { t: "Che, mañana no llego 😩", d: 0 },
    { t: "Yo tampoco, perdón", d: 14 },
    { t: "¿Alguien conoce a uno?", d: 28 },
  ];
  const temblor = f > 50 ? Math.sin(f * 2.2) * 10 : 0;
  return (
    <AbsoluteFill style={{ background: `radial-gradient(circle at 50% 35%, #1a5a40, ${C.barra})` }}>
      <div style={{ position: "absolute", top: 380, left: 110, right: 110 }}>
        {msjs.map((m, i) => {
          const e = spring({ frame: f - m.d, fps: 30, config: { damping: 12, stiffness: 180 } });
          return (
            <div key={i} style={{
              background: i % 2 ? "#ffffff" : "#e2f8c8", color: "#111", fontFamily: fuente,
              fontSize: 44, padding: "26px 34px", borderRadius: 34, marginBottom: 26,
              alignSelf: "flex-start", width: "fit-content", marginLeft: i % 2 ? 120 : 0,
              transform: `scale(${e})`, transformOrigin: i % 2 ? "right" : "left",
              boxShadow: "0 12px 30px rgba(0,0,0,.3)",
            }}>{m.t}</div>
          );
        })}
      </div>
      <div style={{
        position: "absolute", top: 1000, width: "100%", textAlign: "center", fontFamily: fuente,
        transform: `translateX(${temblor}px)`, opacity: interpolate(f, [40, 50], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" }),
      }}>
        <div style={{ fontSize: 260, fontWeight: 900, color: C.naranja, lineHeight: 1 }}>9/10</div>
        <div style={{ fontSize: 50, color: C.tenue, fontWeight: 600 }}>jugadores</div>
      </div>
    </AbsoluteFill>
  );
};

// 2. Armar partido
const Armar: React.FC = () => (
  <AbsoluteFill style={{ background: C.barra }}>
    <Celular inclinar={-2}>
      <div style={{ fontSize: 56, fontWeight: 900, marginBottom: 30 }}>Nuevo partido</div>
      <Tarjeta retraso={6}><Fila a="Día" b="Jueves" /><Fila a="Hora" b="21:00" /><Fila a="Cancha" b="Fútbol 5" /></Tarjeta>
      <Tarjeta retraso={14}><Fila a="Jugadores" b="10" /><Fila a="Precio" b="$4500 c/u" /></Tarjeta>
      <div style={{ marginTop: 20 }}><Boton texto="Crear partido" tocar={52} /></div>
      <Sequence from={60}>
        <Tarjeta borde={C.lima} style={{ marginTop: 30 }}>
          <div style={{ fontSize: 40, fontWeight: 800, color: C.lima }}>✓ Partido creado</div>
          <div style={{ fontSize: 30, color: C.tenue, marginTop: 8 }}>Compartí el link con tus amigos</div>
        </Tarjeta>
      </Sequence>
    </Celular>
    <Toque x={540} y={1140} en={52} />
  </AbsoluteFill>
);

// 3. Sumarte a uno cerca
const Sumarte: React.FC = () => (
  <AbsoluteFill style={{ background: C.barra }}>
    <Celular inclinar={2}>
      <div style={{ fontSize: 56, fontWeight: 900, marginBottom: 30 }}>Cerca tuyo</div>
      {[
        { l: "Palermo · Hoy 20:00", d: "800 m", c: "8/10", r: 0 },
        { l: "Belgrano · Hoy 21:30", d: "1,2 km", c: "9/10", r: 6 },
        { l: "Caballito · Mañana", d: "2,5 km", c: "6/10", r: 12 },
      ].map((p, i) => (
        <Tarjeta key={i} retraso={p.r} borde={i === 1 ? C.lima : undefined}>
          <div style={{ fontSize: 36, fontWeight: 800 }}>{p.l}</div>
          <Fila a={p.d} b={p.c} />
          {i === 1 && <div style={{ marginTop: 18 }}><Boton texto="Unirme" tocar={40} /></div>}
        </Tarjeta>
      ))}
    </Celular>
    <Toque x={540} y={1010} en={40} />
  </AbsoluteFill>
);

// 4. Refuerzo pago
const Refuerzo: React.FC = () => {
  const f = useCurrentFrame();
  const noti = spring({ frame: f - 70, fps: 30, config: { damping: 13, stiffness: 160 } });
  return (
    <AbsoluteFill style={{ background: C.barra }}>
      <Celular inclinar={-1.5}>
        <div style={{ fontSize: 56, fontWeight: 900, marginBottom: 30 }}>Jueves 21:00</div>
        <Tarjeta borde={C.naranja}>
          <div style={{ fontSize: 34, color: C.tenue }}>Falta 1 jugador · empieza en 3 h</div>
          <Etiqueta texto="Refuerzo $3000" color={C.naranja} retraso={20} />
          <div style={{ marginTop: 24 }}><Boton texto="Pedir refuerzo" color={C.naranja} tocar={44} /></div>
        </Tarjeta>
        <Sequence from={95}>
          <Tarjeta borde={C.lima}>
            <div style={{ fontSize: 36, fontWeight: 800 }}>Martín viene como refuerzo</div>
            <Fila a="Le pagás directo" b="$3000" />
          </Tarjeta>
        </Sequence>
      </Celular>
      <Toque x={540} y={760} en={44} />
      <div style={{
        position: "absolute", top: 120, left: 80, right: 80, background: "rgba(245,245,245,.96)",
        borderRadius: 40, padding: "28px 34px", fontFamily: fuente, color: "#111",
        transform: `translateY(${interpolate(noti, [0, 1], [-300, 0])}px)`, boxShadow: "0 20px 50px rgba(0,0,0,.4)",
        display: "flex", gap: 24, alignItems: "center",
      }}>
        <Img src={staticFile("icono.png")} style={{ width: 90, height: 90, borderRadius: 22 }} />
        <div>
          <div style={{ fontSize: 34, fontWeight: 800 }}>Buscan refuerzo cerca: pagan $3000</div>
          <div style={{ fontSize: 28, color: "#555" }}>Belgrano · Hoy 21:00</div>
        </div>
      </div>
    </AbsoluteFill>
  );
};

// 5. Calificar
const Calificar: React.FC = () => {
  const f = useCurrentFrame();
  const aspectos = [["Ataque", 8.5], ["Defensa", 7], ["Pase", 9], ["Físico", 7.5], ["Actitud", 10]] as const;
  return (
    <AbsoluteFill style={{ background: C.barra }}>
      <Celular inclinar={1.5}>
        <div style={{ fontSize: 52, fontWeight: 900, marginBottom: 26 }}>Calificá a Martín</div>
        <Tarjeta>
          {aspectos.map(([n, v], i) => {
            const p = interpolate(f, [8 + i * 6, 30 + i * 6], [0, v / 10], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
            return (
              <div key={n} style={{ marginBottom: 18 }}>
                <div style={{ display: "flex", justifyContent: "space-between", fontSize: 32 }}>
                  <span style={{ color: C.tenue }}>{n}</span>
                  <span style={{ fontWeight: 800 }}>{(Math.round(p * 20) / 2).toString().replace(".", ",")}</span>
                </div>
                <div style={{ height: 18, background: C.barra, borderRadius: 10, marginTop: 8 }}>
                  <div style={{ width: `${p * 100}%`, height: "100%", background: C.lima, borderRadius: 10 }} />
                </div>
              </div>
            );
          })}
        </Tarjeta>
        <div>
          <Etiqueta texto="Re buena onda" color={C.lima} retraso={50} />
          <Etiqueta texto="Crack" color={C.lima} retraso={58} />
          <Etiqueta texto="Siempre puntual" color={C.lima} retraso={66} />
        </div>
      </Celular>
    </AbsoluteFill>
  );
};

// 6. Cierre
const Cierre: React.FC = () => {
  const e = useEntrada(0, 110);
  const e2 = useEntrada(30, 140);
  const f = useCurrentFrame();
  return (
    <AbsoluteFill style={{ background: `radial-gradient(circle at 50% 40%, #1d6b4a, ${C.barra})`, alignItems: "center", justifyContent: "center", fontFamily: fuente }}>
      <Img src={staticFile("icono.png")} style={{ width: 340, height: 340, borderRadius: 80, transform: `scale(${e}) rotate(${interpolate(e, [0, 1], [-20, 0])}deg)`, boxShadow: "0 40px 90px rgba(0,0,0,.5)" }} />
      <div style={{ fontSize: 170, fontWeight: 900, color: C.blanco, marginTop: 40, opacity: e }}>One</div>
      <div style={{
        marginTop: 50, background: C.lima, color: "#0a2c1f", fontWeight: 900, fontSize: 56,
        padding: "34px 70px", borderRadius: 60, transform: `scale(${e2 * (1 + Math.sin(f / 6) * 0.03)})`,
      }}>Bajala en Google Play</div>
      <div style={{ marginTop: 34, fontSize: 40, color: C.tenue, opacity: e2 }}>Link en la bio · @ucha.lab</div>
    </AbsoluteFill>
  );
};

// ---------- Subtítulos palabra por palabra ----------
const Subtitulos: React.FC = () => {
  const f = useCurrentFrame();
  const t = f / 30;
  // grupos de hasta 3 palabras, cortando en puntuación
  const grupos: (typeof palabras)[] = [];
  let g: typeof palabras = [];
  for (const p of palabras) {
    g.push(p);
    if (g.length === 3 || /[.,?!]$/.test(p.t)) { grupos.push(g); g = []; }
  }
  if (g.length) grupos.push(g);
  const actual = grupos.find((gr) => t >= gr[0].ini - 0.05 && t <= gr[gr.length - 1].fin + 0.25);
  if (!actual) return null;
  const inicio = actual[0].ini * 30;
  const pop = spring({ frame: f - inicio, fps: 30, config: { damping: 10, stiffness: 260 } });
  return (
    <div style={{
      position: "absolute", bottom: 150, width: "100%", textAlign: "center", fontFamily: fuente,
      transform: `scale(${interpolate(pop, [0, 1], [0.7, 1])})`, padding: "0 60px",
    }}>
      {actual.map((p, i) => {
        const activa = t >= p.ini && t <= p.fin + 0.1;
        return (
          <span key={i} style={{
            fontSize: 92, fontWeight: 900, margin: "0 12px", textTransform: "uppercase",
            color: activa ? C.lima : C.blanco,
            WebkitTextStroke: "3px #000", textShadow: "0 8px 0 rgba(0,0,0,.6)",
          }}>{p.t.replace(/[¿?.,]/g, "")}</span>
        );
      })}
    </div>
  );
};

// ---------- Reel ----------
const s = (seg: number) => Math.round(seg * 30);

export const Reel: React.FC = () => (
  <AbsoluteFill style={{ background: C.barra }}>
    <Sequence durationInFrames={s(2.7)}><Gancho /></Sequence>
    <Sequence from={s(2.7)} durationInFrames={s(3.5)}><Armar /></Sequence>
    <Sequence from={s(6.2)} durationInFrames={s(2)}><Sumarte /></Sequence>
    <Sequence from={s(8.2)} durationInFrames={s(4.3)}><Refuerzo /></Sequence>
    <Sequence from={s(12.5)} durationInFrames={s(3.4)}><Calificar /></Sequence>
    <Sequence from={s(15.9)}><Cierre /></Sequence>
    <Subtitulos />
    <Audio src={staticFile("voz.mp3")} />
    <Audio src={staticFile("musica.wav")} volume={0.22} />
  </AbsoluteFill>
);
