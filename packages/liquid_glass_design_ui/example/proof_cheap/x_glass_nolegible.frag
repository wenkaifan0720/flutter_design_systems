#include <flutter/runtime_effect.glsl>
precision highp float;
#define NOLEGIBLE

// One pane of glass.
#include "pane.glsl"

void main() { frag = pane(FlutterFragCoord().xy); }
