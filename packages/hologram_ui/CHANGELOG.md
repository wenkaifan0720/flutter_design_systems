## 0.1.0

- First release: Hologram, controls drawn as projected light from one fragment shader (Impeller, Skwasm and CanvasKit),
  compiled before the first frame.
- `HologramApp` on `WidgetsApp`, `HologramTheme` with one palette by night and by day (or a hue and chroma of your own,
  and by day a vivid or a Classic deep-ink drawing of dense light: `HologramDayStyle`), `HologramEffects` (full
  projection, calm, plain) with five dials, and Sora for every word.
- Buttons, icon button, text field, checkbox, radio group, switch, slider, select, menu, tabs, chip, card, list row,
  dialog, toast and progress bar on ui_core's behaviours. States draw in the light: hover lifts the edge, a press
  pulses, focus lights a beam under the control, an error turns the light red.
- Dialogs, menus and toasts build up from their emitter line and lean with the pointer (depth). Reduce Motion stops
  every motion; at rest nothing draws a frame.
