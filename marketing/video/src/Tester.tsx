import React from "react";
import { AbsoluteFill, Audio, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion";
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


// Pantalla simplificada de a dónde te lleva el link (Grupos de Google o Play), con un dedo que toca el botón.
const Destino: React.FC<{ titulo: string; sub: string; sitio: string; encabezado: string; texto: string; boton: string; listo: string; colorBoton: string; despues?: string }> = ({ titulo, sub, sitio, encabezado, texto, boton, listo, colorBoton, despues = "¡Listo! Seguí al próximo paso" }) => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 120);
  const e2 = useEntrada(8, 170);
  const toque = 45;
  const dedoY = interpolate(f, [10, toque - 4, toque, toque + 6], [420, 0, 12, 0], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
  const tocado = f >= toque;
  const ok = useEntrada(toque + 6, 160);
  return (
    <AbsoluteFill style={{ background: C.fondo, alignItems: "center" }}>
      <div style={{ marginTop: 150, textAlign: "center", transform: `scale(${e2})` }}>
        <div style={{ ...titular, fontSize: 88, color: C.blanco, lineHeight: 1 }}>{titulo}</div>
        <div style={{ fontFamily: fuente, fontSize: 44, color: C.lima, marginTop: 18, fontWeight: 700 }}>{sub}</div>
      </div>
      <div style={{ marginTop: 60, width: ANCHO_CEL + 36, height: 1116, borderRadius: 70, background: "#050505", padding: 18, transform: `translateY(${(1 - e) * 500}px)` }}>
        <div style={{ position: "relative", width: ANCHO_CEL, height: 1080, borderRadius: 54, overflow: "hidden", background: "#ffffff", fontFamily: fuente }}>
          <div style={{ background: "#f1f3f4", padding: "60px 30px 24px", fontSize: 30, color: "#5f6368", textAlign: "center" }}>🔒 {sitio}</div>
          <div style={{ padding: 50 }}>
            <div style={{ fontSize: 54, fontWeight: 800, color: "#202124" }}>{encabezado}</div>
            <div style={{ fontSize: 34, color: "#5f6368", marginTop: 20, lineHeight: 1.35 }}>{texto}</div>
            <div style={{ position: "relative", marginTop: 60, display: "inline-block" }}>
              <div style={{ background: tocado ? "#188038" : colorBoton, color: "#fff", fontSize: 40, fontWeight: 700, padding: "26px 44px", borderRadius: 40, transform: `scale(${tocado && f < toque + 6 ? 0.94 : 1})` }}>{tocado ? "✓ " + listo : boton}</div>
              {!tocado || f < toque + 20 ? <div style={{ position: "absolute", left: 120, top: 40 + dedoY, fontSize: 120, opacity: f < toque + 20 ? 1 : 0 }}>👆</div> : null}
            </div>
            {tocado && <div style={{ marginTop: 60, fontSize: 36, color: "#188038", fontWeight: 700, transform: `scale(${ok})` }}>{despues}</div>}
          </div>
        </div>
      </div>
    </AbsoluteFill>
  );
};


// Tramo de la grabación real (navegador con una cuenta de prueba), con zoom suave.
const Real: React.FC<{ titulo: string; sub: string; desde: number; velocidad?: number; foco?: string; aumento?: number; foto?: string; marcas?: { x: number; y: number; w: number; h: number; desde: number; hasta: number }[] }> = ({ marcas = [], titulo, sub, desde, velocidad = 1, foco = "top center", aumento = 1.6, foto }) => {
  const f = useCurrentFrame();
  const e = useEntrada(0, 120);
  const e2 = useEntrada(8, 170);
  const zoom = interpolate(f, [0, 300], [aumento, aumento]);
  return (
    <AbsoluteFill style={{ background: C.fondo, alignItems: "center" }}>
      <div style={{ marginTop: 130, textAlign: "center", padding: "0 40px", transform: `scale(${e2})` }}>
        <div style={{ ...titular, fontSize: 84, color: C.blanco, lineHeight: 1 }}>{titulo}</div>
        <div style={{ fontFamily: fuente, fontSize: 44, color: C.lima, marginTop: 18, fontWeight: 700 }}>{sub}</div>
      </div>
      <div style={{ marginTop: 50, width: 1000, height: 1130, borderRadius: 40, overflow: "visible", border: `6px solid ${C.lima}`, position: "relative", boxShadow: "0 40px 80px rgba(0,0,0,.45)", transform: `translateY(${(1 - e) * 500}px)` }}>
        {foto ? <div style={{ position: "absolute", inset: 0, overflow: "hidden", borderRadius: 34, background: "#fff" }}><Img src={staticFile(foto)} style={{ width: 1000, height: 1130, display: "block" }} /></div> : <div style={{ position: "absolute", inset: 0, overflow: "hidden", borderRadius: 34 }}><OffthreadVideo src={staticFile("tester-real.mp4")} startFrom={Math.round(desde * 30)} playbackRate={velocidad} muted style={{ width: 1000, height: 1130, objectFit: "contain", background: "#fff", objectPosition: "top", transform: `scale(${zoom})`, transformOrigin: foco }} /></div>}
        {marcas.filter((m) => f >= m.desde && f < m.hasta).map((m, i) => {
          const late = 1 + Math.sin((f - m.desde) / 5) * 0.08;
          return (
            <div key={i} style={{ position: "absolute", left: m.x - m.w / 2, top: m.y - m.h / 2, width: m.w, height: m.h }}>
              <div style={{ position: "absolute", inset: -14, border: `8px solid ${C.lima}`, borderRadius: 22, transform: `scale(${late})`, boxShadow: `0 0 40px ${C.lima}` }} />
              <div style={{ position: "absolute", left: "50%", top: -110, transform: "translateX(-50%)", whiteSpace: "nowrap", background: C.lima, color: C.barra, fontFamily: fuente, fontWeight: 900, fontSize: 44, padding: "8px 24px", borderRadius: 16 }}>Tocá acá 👇</div>
            </div>
          );
        })}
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
    <Pagina zona="paso1" titulo="1 · Unite al grupo" sub="Tocá «Unirme al grupo»" />,
    <Real titulo="Se abre Grupos de Google" sub="Tocá «Unirse al grupo» y confirmá" desde={5.5} foco="50% 0%" aumento={1} marcas={[{ x: 293, y: 200, w: 190, h: 50, desde: 10, hasta: 80 }, { x: 645, y: 815, w: 190, h: 50, desde: 110, hasta: 230 }]} />,
    <Consejo icono="⚠️" arriba="Misma cuenta de Google" texto="La del grupo tiene que ser la misma que usás en Google Play. Si no, la app no te aparece" />,
    <Pagina zona="paso2" titulo="2 · Aceptá la prueba" sub="Volvé a la página y tocá" />,
    <Real titulo="Se abre Google Play" sub="Tocá «Become a tester» (Convertirme en verificador)" desde={19.5} foco="50% 0%" aumento={1} marcas={[{ x: 500, y: 565, w: 220, h: 60, desde: 20, hasta: 150 }]} />,
    <Consejo icono="⏳" arriba="¿Dice que no tenés acceso?" texto="Esperá un minuto y volvé a entrar" />,
    <Pagina zona="paso3" titulo="3 · Bajala de Google Play" sub="Tocá «Abrir en Google Play»" />,
    <Real titulo="Instalala" sub="Tocá «Instalar», como cualquier app" desde={0} foto="tester-tienda.png" foco="0% 0%" aumento={1} marcas={[{ x: 143, y: 467, w: 170, h: 55, desde: 15, hasta: 999 }]} aumento={1.8} />,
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
