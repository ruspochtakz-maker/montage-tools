import React from 'react';
import {registerRoot, Composition, AbsoluteFill, useCurrentFrame, interpolate} from 'remotion';
const Test = () => {
  const f = useCurrentFrame();
  return <AbsoluteFill style={{background: '#101828', color: 'white', alignItems: 'center', justifyContent: 'center', fontSize: 90, fontFamily: 'sans-serif'}}>
    <div style={{opacity: interpolate(f, [0, 20], [0, 1], {extrapolateRight: 'clamp'})}}>Remotion OK</div>
  </AbsoluteFill>;
};
registerRoot(() => <Composition id="Test" component={Test} width={1280} height={720} fps={30} durationInFrames={60} />);
