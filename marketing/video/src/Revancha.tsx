import React from "react";
import { AbsoluteFill, Audio, Sequence, staticFile } from "remotion";
import { C, Celular } from "./Reel";
import { GanchoVoxel, CierreVoxel } from "./Voxel";
import tiempos from "./tiempos-ReelRevancha.json";

// Segundo de public/revancha.mp4 (./grabar-app.sh revancha) donde arranca cada pantalla.
const TR = { resultado: 9.2, boton: 11.2, nuevo: 14.6, desafio: 15.8 };
const s = (seg: number) => Math.round(seg * 30);
export const duracionRevancha = Math.round((tiempos.fin + 1.6) * 30);

export const ReelRevancha: React.FC = () => {
  const ini = tiempos.inicios;
  const escenas = [
    <GanchoVoxel />,
    <Celular src="revancha.mp4" desde={TR.resultado} inclinar={-1.5} titulo="Perdieron 2 a 3" sub="El resultado queda en la app" />,
    <Celular src="revancha.mp4" desde={TR.boton} inclinar={1.5} titulo="Un toque" sub="Armar la revancha" />,
    <Celular src="revancha.mp4" desde={TR.nuevo} inclinar={-1} titulo="Mismo partido" sub="Misma cancha, hora y equipo" />,
    <Celular src="revancha.mp4" desde={TR.desafio} inclinar={1} titulo="Desafialos" sub="Y suman al ranking de grupos" />,
    <CierreVoxel />,
  ];
  return (
    <AbsoluteFill style={{ background: C.fondo }}>
      {escenas.map((escena, i) => {
        const desde = i === 0 ? 0 : s(ini[i]);
        const hasta = i + 1 < ini.length ? s(ini[i + 1]) : duracionRevancha;
        return <Sequence key={i} from={desde} durationInFrames={Math.max(1, hasta - desde)}>{escena}</Sequence>;
      })}
      <Audio src={staticFile("voz.mp3")} />
      <Audio src={staticFile("musica.wav")} volume={0.16} />
    </AbsoluteFill>
  );
};
