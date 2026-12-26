import React from "react";
import { Composition } from "remotion";
import { Reel, ReelTorneo, duracionTorneo } from "./Reel";
import { ReelRevancha, duracionRevancha } from "./Revancha";
import { ReelTester, duracionTester } from "./Tester";

export const Root: React.FC = () => (
  <>
    <Composition id="Reel" component={Reel} durationInFrames={30 * 22} fps={30} width={1080} height={1920} />
    <Composition id="ReelTorneo" component={ReelTorneo} durationInFrames={duracionTorneo} fps={30} width={1080} height={1920} />
    <Composition id="ReelRevancha" component={ReelRevancha} durationInFrames={duracionRevancha} fps={30} width={1080} height={1920} />
    <Composition id="ReelTester" component={ReelTester} durationInFrames={duracionTester} fps={30} width={1080} height={1920} />
  </>
);
