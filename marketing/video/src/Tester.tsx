import React from "react";
import { AbsoluteFill, Audio, Img, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion";
import { C, R, fuente, titular, useEntrada } from "./Reel";
import { Cancha, Fondo, Jugador } from "./Voxel";
import tiempos from "./tiempos-ReelTester.json";

// La página real del link de la bio (public/probar.png, captura de uchalabs.pages.dev/probar a 1120 px de ancho).
// Dónde está cada parte, en píxeles de la captura.
const ZONAS = { arriba: [0, 620], paso1: [620, 1010], paso2: [1020, 1395], paso3: [1400, 1785] } as const;
type Zona = keyof typeof ZONAS;

const ANCHO_CEL = 760;
const escala = ANCHO_CEL / 1120;

// Celular con la página, centrado en una zona y con un marco lima que late sobre ella.
const Pagina: React.FC<{ zona: Zona; titulo: string; sub: string; marcar?: boolean }> = ({ zona, titulo, sub, marcar = true }) => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 120);
  const e2 = useEntrada(8, 170);
  const [y0, y1] = ZONAS[zona];
  const alto = 1080;
  const centro = ((y0 + y1) / 2) * escala;
  const mover = Math.max(0, Math.min(2600 * escala - alto, centro - alto / 2));
  const late = 1 + Math.sin(f / 6) * 0.015;
  return (
    <AbsoluteFill style={{ background: C.fondo, alignItems: "center" }}>
      <div style={{ marginTop: 150, textAlign: "center", transform: `scale(${e2})` }}>
        <div style={{ ...titular, fontSize: 92, color: C.blanco, lineHeight: 1 }}>{titulo}</div>
        <div style={{ fontFamily: fuente, fontSize: 44, color: C.lima, marginTop: 18, fontWeight: 700 }}>{sub}</div>
      </div>
      <div style={{
        marginTop: 60, width: ANCHO_CEL + 36, height: alto + 36, borderRadius: 70, background: "#050505", padding: 18,
        boxShadow: "0 40px 80px rgba(0,0,0,.45)", transform: `translateY(${(1 - e) * 500}px)`,
      }}>
        <div style={{ position: "relative", width: ANCHO_CEL, height: alto, borderRadius: 54, overflow: "hidden", background: C.fondo }}>
          <Img src={staticFile("probar.png")} style={{ position: "absolute", left: 0, top: -mover, width: ANCHO_CEL }} />
          {marcar && (
            <div style={{
              position: "absolute", left: 12, width: ANCHO_CEL - 24, top: y0 * escala - mover - 6, height: (y1 - y0) * escala + 12,
              border: `8px solid ${C.lima}`, borderRadius: 34, transform: `scale(${late})`, boxShadow: `0 0 40px ${C.lima}`,
            }} />
          )}
        </div>
      </div>
    </AbsoluteFill>
  );
};

// Cartel de consejo, sin pantalla.
const Consejo: React.FC<{ arriba: string; texto: string; icono: string }> = ({ arriba, texto, icono }) => {
  const e = useEntrada(0, 150);
  const e2 = useEntrada(10, 150);
  return (
    <AbsoluteFill style={{ background: C.fondo, alignItems: "center", justifyContent: "center", padding: 80 }}>
      <div style={{ fontSize: 170, transform: `scale(${e})` }}>{icono}</div>
      <div style={{ ...titular, fontSize: 96, color: C.blanco, textAlign: "center", lineHeight: 1.05, marginTop: 30, transform: `scale(${e})` }}>{arriba}</div>
      <div style={{ fontFamily: fuente, fontSize: 54, color: C.barra, background: C.lima, textAlign: "center", padding: "26px 40px", borderRadius: R * 2, marginTop: 50, fontWeight: 800, transform: `scale(${e2})` }}>{texto}</div>
    </AbsoluteFill>
  );
};

// Gancho en cubos: un equipo de 4 esperando, le falta gente.
const GanchoTester: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(4, 180);
  const e2 = useEntrada(18, 180);
  return (
    <AbsoluteFill>
      <Fondo />
      <AbsoluteFill style={{ transform: "translateY(60px)" }}>
        <Cancha giro={interpolate(f, [0, 120], [-24, -8])} zoom={1.25} inclinacion={55}>
          {[[3, 3], [3, 6], [5.5, 4.5], [8, 3.2]].map(([x, y], i) => (
            <Jugador key={i} n={i} x={x} y={y} camiseta={C.lima} salto={Math.abs(Math.sin((f + i * 7) / 8)) * 0.4} />
          ))}
        </Cancha>
      </AbsoluteFill>
      <div style={{ position: "absolute", top: 220, left: 0, right: 0, textAlign: "center", transform: `scale(${e})` }}>
        <div style={{ ...titular, fontSize: 112, color: C.blanco, lineHeight: 1.02, textShadow: "0 8px 0 rgba(0,0,0,.35)" }}>¿Querés probar One<br />antes que nadie?</div>
      </div>
      <div style={{ position: "absolute", bottom: 260, left: 0, right: 0, textAlign: "center", transform: `scale(${e2})` }}>
        <span style={{ ...titular, fontSize: 84, color: C.barra, background: C.lima, padding: "8px 34px", borderRadius: R, whiteSpace: "nowrap" }}>3 pasos, 1 minuto</span>
      </div>
    </AbsoluteFill>
  );
};

// Por qué tantos pasos: Google pide 12 testers durante 14 días. Aparecen 12 jugadores de cubos.
const PorQue: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 160);
  const cuantos = Math.min(12, Math.floor(f / 4));
  return (
    <AbsoluteFill>
      <Fondo />
      <AbsoluteFill style={{ transform: "translateY(80px)" }}>
        <Cancha giro={interpolate(f, [0, 150], [8, -8])} zoom={1.2} inclinacion={55}>
          {Array.from({ length: cuantos }).map((_, i) => (
            <Jugador key={i} n={i} x={2 + (i % 6) * 2.1} y={2.5 + Math.floor(i / 6) * 3.5} camiseta={i % 2 ? C.lima : "#ffffff"} festeja={cuantos === 12} salto={cuantos === 12 ? Math.abs(Math.sin((f + i * 5) / 6)) * 0.8 : 0} />
          ))}
        </Cancha>
      </AbsoluteFill>
      <div style={{ position: "absolute", top: 190, left: 60, right: 60, textAlign: "center", transform: `scale(${e})` }}>
        <div style={{ ...titular, fontSize: 96, color: C.blanco, lineHeight: 1.03, textShadow: "0 8px 0 rgba(0,0,0,.35)" }}>Google pide<br /><span style={{ color: C.lima }}>{cuantos} de 12</span> testers</div>
        <div style={{ fontFamily: fuente, fontSize: 48, color: C.tenue, marginTop: 20, fontWeight: 700 }}>durante 14 días para publicarla para todos</div>
      </div>
    </AbsoluteFill>
  );
};

const Cierre: React.FC = () => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 140);
  const e2 = useEntrada(16, 150);
  return (
    <AbsoluteFill style={{ background: C.fondo, alignItems: "center", justifyContent: "center" }}>
      <Img src={staticFile("icono.png")} style={{ width: 220, height: 220, borderRadius: 52, transform: `scale(${e})` }} />
      <div style={{ ...titular, fontSize: 100, color: C.blanco, textAlign: "center", lineHeight: 1.04, marginTop: 50, transform: `scale(${e})` }}>Sumate y<br />jugá antes que nadie</div>
      <div style={{ marginTop: 50, background: C.lima, color: C.barra, fontFamily: fuente, fontWeight: 800, fontSize: 58, padding: "28px 56px", borderRadius: R * 2, transform: `scale(${e2 * (1 + Math.sin(f / 6) * 0.03)})` }}>Link en la bio 👆</div>
      <div style={{ marginTop: 28, fontFamily: fuente, fontSize: 40, color: C.tenue, opacity: e2 }}>uchalabs.pages.dev/probar</div>
    </AbsoluteFill>
  );
};

const s = (seg: number) => Math.round(seg * 30);
export const duracionTester = Math.round((tiempos.fin + 1.6) * 30);

export const ReelTester: React.FC = () => {
  const ini = tiempos.inicios;
  const escenas = [
    <GanchoTester />,
    <Pagina zona="arriba" titulo="Entrá al link de la bio" sub="uchalabs.pages.dev/probar" marcar={false} />,
    <Pagina zona="paso1" titulo="1 · Unite al grupo" sub="Con la cuenta de Google de tu celu" />,
    <Pagina zona="paso2" titulo="2 · Aceptá la prueba" sub="Tocá «Convertirme en verificador»" />,
    <Consejo icono="⏳" arriba="¿Dice que no tenés acceso?" texto="Esperá un minuto y volvé a entrar" />,
    <Pagina zona="paso3" titulo="3 · Bajala de Google Play" sub="Como cualquier app" />,
    <PorQue />,
    <Consejo icono="📲" arriba="Usala estos días" texto="Armá o sumate a un partido: así nos ayudás" />,
    <Cierre />,
  ];
  return (
    <AbsoluteFill style={{ background: C.fondo }}>
      {escenas.map((escena, i) => {
        const desde = i === 0 ? 0 : s(ini[i]);
        const hasta = i + 1 < ini.length ? s(ini[i + 1]) : duracionTester;
        return <Sequence key={i} from={desde} durationInFrames={Math.max(1, hasta - desde)}>{escena}</Sequence>;
      })}
      <Audio src={staticFile("voz.mp3")} />
      <Audio src={staticFile("musica.wav")} volume={0.16} />
    </AbsoluteFill>
  );
};
