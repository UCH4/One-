import React from "react";
import { AbsoluteFill, Img, staticFile } from "remotion";
import { C, R, fuente, titular } from "./Reel";

const PROV = ["CABA", "Buenos Aires", "Catamarca", "Chaco", "Chubut", "Córdoba", "Corrientes", "Entre Ríos", "Formosa", "Jujuy", "La Pampa", "La Rioja", "Mendoza", "Misiones", "Neuquén", "Río Negro", "Salta", "San Juan", "San Luis", "Santa Cruz", "Santa Fe", "Sgo. del Estero", "Tierra del Fuego", "Tucumán"];

const Marca: React.FC = () => (
  <div style={{ position: "absolute", top: 60, left: 70, display: "flex", alignItems: "center", gap: 20 }}>
    <Img src={staticFile("icono.png")} style={{ width: 84, height: 84, borderRadius: 20 }} />
    <div style={{ fontFamily: fuente, fontWeight: 900, fontSize: 44, color: C.blanco }}>One · versión 40</div>
  </div>
);

export const PostPais: React.FC = () => (
  <AbsoluteFill style={{ background: C.fondo, padding: 70 }}>
    <Marca />
    <div style={{ marginTop: 150, ...titular, fontSize: 120, color: C.blanco, lineHeight: 0.98 }}>Ahora en<br /><span style={{ color: C.lima }}>toda la Argentina</span></div>
    <div style={{ fontFamily: fuente, fontSize: 40, color: C.tenue, marginTop: 24, fontWeight: 700 }}>Elegí provincia, partido y localidad. +3900 localidades.</div>
    <div style={{ display: "flex", flexWrap: "wrap", gap: 14, marginTop: 50 }}>
      {PROV.map((p) => (
        <div key={p} style={{ fontFamily: fuente, fontWeight: 800, fontSize: 32, color: C.barra, background: C.lima, padding: "10px 22px", borderRadius: R }}>{p}</div>
      ))}
    </div>
  </AbsoluteFill>
);

const Burbuja: React.FC<{ mio?: boolean; quien?: string; texto: string; reac?: string }> = ({ mio, quien, texto, reac }) => (
  <div style={{ display: "flex", justifyContent: mio ? "flex-end" : "flex-start", marginTop: 26 }}>
    <div style={{ maxWidth: 720, background: mio ? C.lima : "#1d4a37", color: mio ? C.barra : C.blanco, borderRadius: 30, padding: "24px 32px", fontFamily: fuente, fontSize: 40 }}>
      {quien && <div style={{ fontWeight: 800, fontSize: 30, color: C.lima, marginBottom: 6 }}>{quien}</div>}
      {texto}
      {reac && <div style={{ fontSize: 34, marginTop: 10 }}>{reac}</div>}
    </div>
  </div>
);

export const PostChat: React.FC = () => (
  <AbsoluteFill style={{ background: C.fondo, padding: 70 }}>
    <Marca />
    <div style={{ marginTop: 150, ...titular, fontSize: 104, color: C.blanco, lineHeight: 1 }}>Reaccioná en<br /><span style={{ color: C.lima }}>el chat</span></div>
    <div style={{ fontFamily: fuente, fontSize: 40, color: C.tenue, marginTop: 20, fontWeight: 700 }}>Mantené apretado un mensaje para reaccionar o copiarlo.</div>
    <div style={{ marginTop: 40 }}>
      <Burbuja quien="Nico" texto="¿Jueves 21 h en la de siempre?" reac="👍 4  ⚽ 2" />
      <Burbuja mio texto="Confirmado, llevo pelota" reac="🔥 3" />
      <Burbuja quien="Lucía" texto="Me sumo! Falta 1 nomás" reac="❤️ 2  👏 1" />
    </div>
  </AbsoluteFill>
);

export const PostMas: React.FC = () => (
  <AbsoluteFill style={{ background: C.fondo, padding: 70 }}>
    <Marca />
    <div style={{ marginTop: 150, ...titular, fontSize: 104, color: C.blanco, lineHeight: 1 }}>Y además</div>
    {[["⚡", "Más fluida en Android", "El perfil, el historial y los chats largos andan más rápido."], ["🔎", "Buscá tu localidad", "Escribí el nombre y la encuentra en cualquier provincia."], ["📲", "Sumate a la prueba", "Link en la bio: 3 pasos y 1 minuto."]].map(([i, t, d]) => (
      <div key={t} style={{ display: "flex", gap: 30, alignItems: "center", background: "#1d4a37", borderRadius: 30, padding: 36, marginTop: 34 }}>
        <div style={{ fontSize: 90 }}>{i}</div>
        <div>
          <div style={{ fontFamily: fuente, fontWeight: 900, fontSize: 50, color: C.lima }}>{t}</div>
          <div style={{ fontFamily: fuente, fontSize: 36, color: C.blanco, marginTop: 6 }}>{d}</div>
        </div>
      </div>
    ))}
  </AbsoluteFill>
);
