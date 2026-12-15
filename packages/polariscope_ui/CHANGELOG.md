## 0.1.1

- A section header's and a command palette group's words and an avatar's initials, printed in capitals, follow the app's
  language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop their accents. A screen reader hears
  the words as written. Asks for ui_core ^3.7.0.
- A data table's select-all box left at its default name says ui_core's word for it in a language other than English.
- `polariscopeLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it
  before `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name;
  the rest load.
- `PolariscopeAvatarGroup` with a `semanticLabel`: a screen reader hears that alone, without the avatars' names again.

## 0.1.0

- First release: Polariscope, controls moulded in clear plastic and seen between polarisers, the stress in
  interference colour, night in the dark field and day in the light field.
- One fragment program draws every part, opacity and coverage inside it, with a Michel-Lévy table of interference
  colours; on the web the first frame waits until it is compiled and drawn once.
- Loads that rise under a press or a drag, follow it and relax after it, shared by the parts on a plate; a mouse at
  rest loads the plastic softly where it is, and a press raises that same load, easing back to it on release; a drag
  carries it with the pointer wherever the part is grabbed (a slider's knob, a range's pins, a dial's figures, a
  wheel's drum over its lens), kept to the plastic when the pointer strays off it; popups
  open unloaded; keyboard focus turns the analyser, its edge band lit round a faint face (an item inside a part, which has no edge of its own, tinted over its box; a group's key over its slice of the piece);
  an error cuts a notch at the starting edge, its ring in the plastic ahead of it, clear of the words; primary actions, selections and knobs (a radio's dot, a switch's, a slider's) printed in ink inside a clear
  margin, the part's edge their one stressed boundary, the fringes running over it (a destructive action's red ink filters them: bands of deeper red, red under any
  press); corners inside corners concentric (ink in its part, a selected row in its card, a segment in its track). Labels, icons and a field's words, typed or shown, sit on annealed plastic, solid under any load; round a dark print's words the anneal comes in with a press, so a hover's soft load reaches the letters.
- `PolariscopeApp` on `WidgetsApp`, `PolariscopeTheme` with one palette by day and by night and
  `PolariscopeThemeData.from` for your own, `PolariscopeEffects` (vivid, standard, quiet, plain) and Archivo.
- Clear plastic by default; `PolariscopeDye` (amber, blue or any colour) moulds the parts that carry meaning in tinted
  resin, a press's fringes through the dye, its key ink's words at 4.5:1 by night and by day.
- Buttons, icon button, text field, select and menu, checkbox, radio, switch, slider, segmented control, tab bar, chip,
  navigation bar, card, list tile, divider, dialog, toast and progress bar, on ui_core's behaviours; right to left,
  200% text and Reduce Motion.
