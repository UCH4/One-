import React from "react";
import { AbsoluteFill, Audio, Sequence, staticFile } from "remotion";
import { C, Celular } from "./Reel";
import { GanchoVoxel, CierreVoxel, RevanchaVoxel, DesempateVoxel } from "./Voxel";
import tiempos from "./tiempos-ReelRevancha.json";

// Segundo de public/revancha.mp4 (./grabar-app.sh revancha) donde arranca cada pantalla.
const TR = { grupo: 5.2, vs: 10.8, resultado: 16.6, boton: 18.4, nuevo: 20.8, desafio: 24.6, ranking: 28.2 };
const s = (seg: number) => Math.round(seg * 30);
export const duracionRevancha = Math.round((tiempos.fin + 1.6) * 30);

export const ReelRevancha: React.FC = () => {
  const ini = tiempos.inicios;
  const escenas = [
    <GanchoVoxel />,
    <Celular src="revancha.mp4" desde={TR.grupo} inclinar={-1.5} titulo="Tu grupo fijo" sub="Los de siempre, en One" />,
    <Celular src="revancha.mp4" desde={TR.vs} inclinar={1.5} titulo="Grupo vs grupo" sub="Cada uno arma su equipo" />,
    <Celular src="revancha.mp4" desde={TR.resultado} inclinar={-1} titulo="Los dos cargan" sub="El resultado, sin discusión" />,
    <Celular src="revancha.mp4" desde={TR.boton} inclinar={1} titulo="Un toque" sub="Armar la revancha" />,
    <Celular src="revancha.mp4" desde={TR.nuevo} inclinar={-1.5} titulo="Mismo partido" sub="Tu equipo, con el lugar guardado" />,
    <RevanchaVoxel />,
    <DesempateVoxel />,
    <Celular src="revancha.mp4" desde={TR.desafio} inclinar={1.5} titulo="Al mejor de 3" sub="Desafialos otra vez" />,
    <Celular src="revancha.mp4" desde={TR.ranking} inclinar={-1} titulo="Ranking de grupos" sub="Ganarle a uno de arriba suma más" />,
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
