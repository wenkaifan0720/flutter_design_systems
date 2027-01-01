# Colours, text styles, distances, icons

`theme` is `context.termTheme`.

## `TermThemeData`: `theme.accent`

- `brightness`: Whether it is a light or a dark theme.
- `palette`: The sixteen colours, for text of your own such as a log.
- `background`: The background of a page.
- `surface`: The background of what is over the page, such as a dialog, a menu or a toast.
- `foreground`: The text.
- `dim`: Secondary text.
- `rule`: Borders, lines and brackets.
- `accent`: The accent colour: the main button, links, the cursor and the focus.
- `onAccent`: Text on `accent`.
- `dimOnShade`: Secondary text on a row that is selected; `dim` if you give none.
- `dimOnFill`: The label of a disabled filled button; `dim` if you give none.
- `tapTargets`: The least size of what can be pressed; null takes Terminal's, which is two lines for a finger and one for a mouse.
- `device`: The device that the components are made for: `TermDevice.desktop` or `TermDevice.mobile`.
- `success`: Success.
- `danger`: An error, or an action that deletes something.
- `warning`: A warning, or something that is going on.
- `info`: Information.
- `grid`: The grid at the normal text size.
- `font`: The font of all text.
- `box`: How borders and lines are drawn.
- `strokeWidth`: How thick a line is at the normal text size.
- `brackets`: The brackets around controls.
- `cursor`: The cursor.
- `cursorColor`: The colour of the cursor.
- `spinner`: The characters of a `TermSpinner`.
- `bars`: The characters of progress bars and meters.
- `crt`: The effects of an old screen over the whole app; none by default.
- `pagePattern`: Bars across the background of a page; none by default.
- `glyphs`: The characters that stand for icons.
- `motion`: The animations.
- `extensions`: Values of your own, which you read by their type with `extension`.
- `components`: The styles of all components.
- `textStyle`: The text style of everything; the others only change its weight, colour or size.
- `boldStyle`: Bold text, such as a title.
- `dimStyle`: Secondary text.
- `displayStyle`: Text of twice the size, for the main number or title of a page.

## `TermGrid`: `context.termGrid.cellWidth`

- `fontSize`: The font size of all text.
- `lineHeight`: The height of a line.
- `advance`: The width of a character, as a share of `fontSize`.
- `cellWidth`: The width of a cell, which is one character.
- `cell`: The size of a cell.
- `heightFactor`: The `height` of a `TextStyle` whose lines are as high as the grid's.
- `cols(n)`: The width of `n` cells.
- `lines(n)`: The height of `n` lines.
- `colsIn(width)`: How many whole cells fit into `width`.
- `linesIn(height)`: How many whole lines fit into `height`.
- `ceilToCols(width)`: `width`, rounded up to whole cells.
- `ceilToLines(height)`: `height`, rounded up to whole lines.

## `TermTone`: `TermTone.success`

- `neutral`: Nothing special, `·`.
- `info`: Information, `i`.
- `success`: Success, `✓`.
- `warning`: A warning, `!`.
- `error`: An error, `✗`.

## `TermGlyphs`: `context.termGlyphs.check`

- `check`: Done or chosen.
- `checkbox`: The mark of a checked checkbox.
- `checkboxMixed`: The mark of a partly checked checkbox.
- `cross`: Failed or wrong.
- `close`: To remove something, such as a tag.
- `more`: That something is left out, such as pages between two others.
- `dropdown`: That a control opens a list.
- `expanded`: A section or a row of a tree that is open.
- `collapsed`: A section or a row of a tree that is closed.
- `collapsedRtl`: `collapsed` from right to left.
- `chevronStart`: To the previous page or month.
- `chevronEnd`: To the next page or month, and for what opens a submenu.
- `back`: To the previous screen, in a top bar.
- `forward`: `back` from right to left.
- `up`: Up.
- `down`: Down.
- `sortAscending`: A column sorted from the least value.
- `sortDescending`: A column sorted from the greatest value.
- `filled`: The current step or page.
- `hollow`: A step that is still to come, or another page.
- `dot`: A message without a special meaning.
- `info`: Information.
- `warning`: A warning.
