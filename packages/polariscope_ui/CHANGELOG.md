## 5.1.1

- `PolariscopeFloatingActionButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.1.0

- `PolariscopeTextField.semanticLabel`: the field's name for a screen reader when it has no `label`, said on the entry's
  own node before its hint. `PolariscopeSearchField` names its entry with it, so it is one text node. Its name was on a
  node round the field that said it was a text field too: a second one, which on the web was a disabled input over the
  field.
- `PolariscopeChatBubble` sets its sender's name and its time on the bubble text's edge; set 6 in, they lined up with
  neither the bubble nor its words.
- PolariscopeChatBubble writes a sent message's receipt as "15:41 · Read", as the other looks do; it was joined by
  commas ("15:41, Read"). A screen reader still hears the bubble's label.
- PolariscopePageDots keep one even gap round every dot: where the dots take a tap, the current page's longer dot had
  less room either side than the others, and the row stood off its centre.
- A flat `PolariscopeIconButton` on a printed part (a chosen row's menu key) draws its glyph in the print's ink, as the
  part's words are, at rest, under a load and pressed. In the plastic's own ink it was dark on the dark print, about
  1:1.
- `PolariscopeIcons.image` and `PolariscopeIcons.document`: a picture (a frame round a sun over hills) and a page of
  text, for a file that is a photo or a document where `PolariscopeIcons.file` would say only "a file".
- `PolariscopeTab.badge`: a count or dot at the end of a tab's words, inside the tab, so it reads as that tab's rather
  than the whole bar's; a screen reader hears it after the tab's name.
- `PolariscopeFileUpload`: its glyph, message and key stand in the middle of the well's least height rather than at its
  top over an empty band.
- `PolariscopeDialog.maxWidth` (400 by default): a dialog that shows a picture or a wide form takes more; the window
  still bounds it.
- `PolariscopeFileUpload.dragging`: an app that takes drops sets it while a file is over the box, and its window takes a
  focused field's light.
- `PolariscopeListTile`: a control at the end of a row that presses (its menu key, a switch) keeps a node of its own, so
  a screen reader reaches it apart from the row and its press runs it, not the row. It was merged into the row's node.
- `PolariscopeScaffold`: the name at a sidebar's head stands in a band as tall as the app bar, on its middle as the
  bar's title is, so it reads on one line with the title of the page beside it. It stood at the column's top padding,
  out of line with the title.

## 5.0.1

### Fixed

- An unchecked checkbox, a radio and a switch at off show their edge. At rest each is known by its outline alone, and
  Polariscope drew that outline in the plastic's own colour: where the material's shader is not running (before it is
  ready, or on a platform that can't run it) an empty box on a card drew nothing at all, and with it the moulded edge
  read 2.1 to 2.8:1. The line just inside the outline now reads about 3.5:1 against the plastic and the background
  beside it, darker by day and lighter by night, shader or not, past WCAG 2's 3:1 for a control (1.4.11). A checked
  box and a switch turning on hand their edge over to the ink as before; a turned-off control keeps its annealed look.

## 5.0.0

Polariscope joins the family's numbering: polariscope_ui goes from 0.2.0 to 5.0.0, the major every look of the family
takes, so a Polariscope app moves with the others from here on, and a change that breaks one waits for the family's next
major.

### Moving from 0.2.x

Run `dart fix --apply` first: it renames `PolariscopeSegmented` to `PolariscopeSegmentedButton`, and `FieldFrame` to
`PolariscopeField` with its `label` and `window` as `labelText` and `child`. The old names stay, deprecated, until the
family's next major. Then:

- **A control's frame has the family's name.** `PolariscopeField` frames a control of an app's own, or one with no label
  of its own, as `PixelField`, `HologramField` and `StreamlineField` do: `labelText`, `helperText`, `errorText`,
  `required` (a star, and said), `enabled`, `focusNode` and `mergeSemantics`. `FieldWindow`, `kFieldNotchRoom`,
  `kFieldWindowRim` and `iconRoom` were the fields' insides, exported by mistake, and are no longer exported.
- **Controls take a finger's reach, at Polariscope's own size.** Polariscope declares its tap targets round the app
  (`PolariscopeTheme.tapTargets`, which `PolariscopeHost` puts there): 32 by 32 for a finger, the height of its small
  button and its chips, and 24 by 24 for a pointer, unless the app puts its own `RawTapTargetScope` round it
  (`RawTapTargets.material` for Android's 48, `RawTapTargets.cupertino` for Apple's 44). A control drawn under that
  takes a tap over the whole of it, through ui_core's `RawTapTargetPadding`: the faces are drawn as before, and only the
  layout round them grows, where a control needs the room. A field's key, a link, a page dot, a date and time segment
  and a file's delete key take the floor; a chip's delete key and a tag input's words line reach it inside the chip's
  and the field's own room, so neither grows. A control drawn at least that size keeps its size and spacing. A carousel
  keeps the room its keys and dots need under its frame. A layout that counted on a control's old size (a row of fixed
  height, a stack placed by hand) may need the room now.

### Fixed

- A carousel at a fixed height no longer overflows by its keys' 4 px.
- A one-time code field takes a tap on the whole of its row, as a screen reader outlines it, not on its cells alone.
- A timeline entry's time goes under its title where the two do not fit on one line (a long time, large text, a phone),
  where it ran past the entry's edge. Beside the title, it stays on the title's baseline.

## 0.2.0

- Each piece of plastic holds bands of colour at rest, the stress it was moulded with, like oil on water.
  `PolariscopeBands` sets their `strength`, `cover`, `width`, `colors`, `shift` (how far they move as the pointer
  moves, the page scrolls or a window opens) and `drift` (how fast they wander by themselves) in
  `PolariscopeEffects.bands`, and a card takes its own with `bands`. Standard shows them at strength 0.55 over 60% of
  a piece, its middle clear for the words; Vivid fills each piece and lets its bands wander slowly; Quiet calms them
  (`PolariscopeBands.calm`); Plain has none. What is read closely (charts, tables, fields, long lists) stays still, and
  so does everything under Reduce Motion. Words keep 4.5:1 at every setting: the palettes' softer inks are a step
  deeper by day and paler by night to stand on the bands.
- Hover and press blend with the bands: a load adds its stress to the stress cast in the piece, so the bands already
  there bend, crowd and part round the pointer, and a press grows new orders out of them. Hover stays soft. Plain
  plastic keeps its press as it was.
- A filled part (a primary key's ink, a chosen segment, a body of dye) carries the bands in its own shades and keeps
  to its words' side of the light. A pressed danger or dyed key deepens in its own hue, never to grey.
- Parts inside a piece share its bands: a key in a dialog, a field on a card or a card on a sheet is cut from the
  piece and shows its bands running on across its outline, and a press on it loads the piece. A filled part takes the
  piece's flow at its own strength, so it keeps its colour in the piece's quiet middle. A `PolariscopeMergeScope` round
  a part or a subtree, or `PolariscopeThemeData.merges` (`PolariscopeMerges`, by kind of part), makes parts pieces of
  their own instead (`PolariscopeMerge.separate`). `PolariscopePlastic.maybeOf` finds the piece a widget lies in.
- Keyboard focus calms the bands under the tint plate into its colour and lights the edge, so a focused row or key on
  banded plastic is easy to find.
- Words take relief from a press near them, and a lone item keeps its plastic as a press starts. A press's first step
  slows with the app's animations.
- A segmented control stretched by its parent keeps its ink under the chosen segment's label.
- On the web the first visit compiles the material's program once instead of twice and builds its colour table
  faster: the first frame comes about 0.2 s sooner than in 0.1.1.
- `PolariscopeEffects.residual` is removed. It set the moulding skin along each edge, which no longer showed once the
  pieces held bands.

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
