// What the system says of itself: less motion, less transparency, more contrast.
ObjC.import('AppKit');
const w = $.NSWorkspace.sharedWorkspace;
[
  w.accessibilityDisplayShouldReduceMotion,
  w.accessibilityDisplayShouldReduceTransparency,
  w.accessibilityDisplayShouldIncreaseContrast,
].join(' ');
