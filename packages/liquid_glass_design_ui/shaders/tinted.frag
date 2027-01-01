#include <flutter/runtime_effect.glsl>
precision highp float;

// One pane of tinted glass that nobody touches: still.frag with the tint, which plain glass would pay for in every frame.
#define STILL
#define TINTED
#include "pane.glsl"

void main() { frag = pane(FlutterFragCoord().xy); }
