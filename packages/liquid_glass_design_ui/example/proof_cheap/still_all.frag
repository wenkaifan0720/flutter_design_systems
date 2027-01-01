#include <flutter/runtime_effect.glsl>
precision highp float;
#define DYE
#define ONESHADE
#define ONEFINE

// One pane of glass that is neither touched nor tinted, which most glass is most of the time. It looks as glass.frag draws it, for less.
#define STILL
#include "pane.glsl"

void main() { frag = pane(FlutterFragCoord().xy); }
