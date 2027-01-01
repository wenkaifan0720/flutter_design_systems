#include <flutter/runtime_effect.glsl>
precision highp float;
#define SPANLOOP

// One pane of glass.
#include "pane.glsl"

void main() { frag = pane(FlutterFragCoord().xy); }
