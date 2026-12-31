# Drawing

## `TermBracketSet`

The brackets around buttons, checkboxes and chips, for the whole app.

`TermBracketSet(…)`

- `TermBrackets button = TermBrackets.square`: Those of buttons, also of icon buttons, split buttons and toggle groups.
- `TermBrackets checkbox = TermBrackets.square`: Those of checkboxes.
- `TermBrackets radio = TermBrackets.round`: Those of radio buttons.
- `TermBrackets chip = TermBrackets.round`: Those of chips.
- `TermBrackets toggle = TermBrackets.square`: Those of switches.
- `TermBrackets cell = TermBrackets.square`: Those inside a control, such as around a day of a calendar or a digit of a code.

## `TermSpinnerFrames`

The characters of the loading animation.

`TermSpinnerFrames(frames, …)`

- `List<String> frames`: The characters; at least one.
- `Duration interval = const Duration(milliseconds: 80)`: How long each one is shown.

## `TermBarGlyphs`

The characters of progress bars and meters.

`TermBarGlyphs(…)`

- `required String full`: The character for what is done; null for drawn blocks.
- `required String empty`: The character for what is left; null for drawn blocks.
- `List<String> partials = const []`: The characters for a cell that is partly done, from the least to the most.

## `TermCrt`

The effects of an old screen; none by default.

`TermCrt(…)`

- `double glow = 0`: How strong the glow of light text and backgrounds is, from 0 to 1.
- `double glowRadius = 3`: How far the glow reaches.
- `double scanlines = 0`: How dark the lines across the screen are, from 0 to 1.
- `double scanlinePitch = 3`: The distance from one line to the next.
- `Color? tint`: The one colour of the screen, in shades; null keeps the app's colours.
- `double vignette = 0`: How dark the corners of the screen are, from 0 to 1.

## `TermPagePattern`

Bars across the background of the page; none by default.

`TermPagePattern(…)`

- `required Color color`: The colour of the bars.
- `double lines = 1`: The height of a bar, in lines of the grid.
- `double gap = 2`: The space between two bars, in lines of the grid.

Has to be true: `lines > 0`; `gap >= 0`.

## `TermPageGround`

The background of a page with its bars, for a page that is no TermScreen or TermScaffold.

`TermPageGround(…)`

- `required Widget child`: What is on the page.

## Its pieces

`TermBrackets.glyphs(open, close)`: The brackets around a control, such as `[ ]`.

- `String open`: The character at the start; null for one of the pairs above.
- `String close`: The character at the end; null for one of the pairs above.
