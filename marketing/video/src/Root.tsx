import React from "react";
import { Composition } from "remotion";
import { Reel, ReelTorneo } from "./Reel";

export const Root: React.FC = () => (
  <>
    <Composition id="Reel" component={Reel} durationInFrames={30 * 22} fps={30} width={1080} height={1920} />
    <Composition id="ReelTorneo" component={ReelTorneo} durationInFrames={30 * 18} fps={30} width={1080} height={1920} />
  </>
);
