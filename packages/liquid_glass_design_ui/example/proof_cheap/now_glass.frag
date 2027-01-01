#include <flutter/runtime_effect.glsl>
precision highp float;

// One pane of glass.
#include "pane.glsl"

void main() { frag = pane(FlutterFragCoord().xy); }
