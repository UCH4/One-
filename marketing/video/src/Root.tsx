import React from "react";
import { Composition } from "remotion";
import { Reel, ReelTorneo, duracionTorneo } from "./Reel";
import { ReelRevancha, duracionRevancha } from "./Revancha";
import { ReelTester, duracionTester } from "./Tester";
import { ReelFalta1, duracionFalta1 } from "./Falta1";
import { ReelNovedades, duracionNovedades } from "./Novedades";
import { ReelIndeciso, duracionIndeciso } from "./Indeciso";
import { ReelVenis, duracionVenis } from "./Venis";
import { PostPais, PostChat, PostMas } from "./Post40";
import { Still } from "remotion";

export const Root: React.FC = () => (
  <>
    <Composition id="Reel" component={Reel} durationInFrames={30 * 22} fps={30} width={1080} height={1920} />
    <Composition id="ReelTorneo" component={ReelTorneo} durationInFrames={duracionTorneo} fps={30} width={1080} height={1920} />
    <Composition id="ReelRevancha" component={ReelRevancha} durationInFrames={duracionRevancha} fps={30} width={1080} height={1920} />
    <Composition id="ReelTester" component={ReelTester} durationInFrames={duracionTester} fps={30} width={1080} height={1920} />
    <Composition id="ReelFalta1" component={ReelFalta1} durationInFrames={duracionFalta1} fps={30} width={1080} height={1920} />
    <Composition id="ReelNovedades" component={ReelNovedades} durationInFrames={duracionNovedades} fps={30} width={1080} height={1920} />
    <Composition id="ReelIndeciso" component={ReelIndeciso} durationInFrames={duracionIndeciso} fps={30} width={1080} height={1920} />
    <Composition id="ReelVenis" component={ReelVenis} durationInFrames={duracionVenis} fps={30} width={1080} height={1920} />
    <Still id="PostPais" component={PostPais} width={1080} height={1350} />
    <Still id="PostChat" component={PostChat} width={1080} height={1350} />
    <Still id="PostMas" component={PostMas} width={1080} height={1350} />
  </>
);
