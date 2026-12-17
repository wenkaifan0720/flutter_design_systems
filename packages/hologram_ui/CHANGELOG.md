## 0.2.0

- A dialog's or a command palette's route materialises the piece of light it opens:
  `HologramMaterialize.maybeOf(context)` gives how far it has built, null outside one. An app's own route wraps what it
  shows in a `HologramMaterialize` of its animation, and a dialog inside builds with it.
- Building with the route is a choice, `HologramMerge`: `separate` stands the part whole from its first frame. Choose it
  with a `HologramMergeScope` over a subtree or one part, or by kind in `HologramThemeData.merges` (`HologramMerges`:
  `HologramDialog`, `HologramCommandPalette`). The nearest choice wins. Every default is as in 0.1.2, and nothing draws
  differently.

## 0.1.2

- `HologramLocalizations`: Hologram's own words an app gives in its language, for now a carousel's play and pause keys,
  which a carousel left at its default names reads.
- `loadHologramFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load. Asks for ui_core ^3.7.0.
- The weeks of two months side by side stand level when one of them has no key to turn by (the first and last months).

## 0.1.1

- A part's emitter is its own bottom edge. Nothing is drawn under a card, a field or a key but a few pixels of light
  pooled there, so cards stacked on cards show no line between them, and keyboard focus burns the bottom edge into a
  bar across its straight width (it was a shorter bar a few pixels under the part).
- By day a part's light stays in its shape but for its lit rim: an error's red haze no longer lies over the field's
  label, nor shows square corners where a scroll view clips it.
- Before the shader has loaded (and in widget tests) the plain stand-in paint draws the focus bar too.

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
