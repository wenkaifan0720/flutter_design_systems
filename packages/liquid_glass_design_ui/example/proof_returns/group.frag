#include <flutter/runtime_effect.glsl>
precision highp float;

// Panes of glass that flow into each other.
#define GROUP
#include "pane.glsl"

void main() { frag = pane(FlutterFragCoord().xy); }
