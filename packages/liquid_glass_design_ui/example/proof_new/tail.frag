#include <flutter/runtime_effect.glsl>
precision highp float;

// One pane of glass with a tail that points at what it belongs to.
#define TAIL
#include "pane.glsl"

void main() { frag = pane(FlutterFragCoord().xy); }
