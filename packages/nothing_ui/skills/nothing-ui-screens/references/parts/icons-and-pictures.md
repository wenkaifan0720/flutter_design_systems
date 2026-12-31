# Icons and pictures

## `NothingIcon`

An icon of Nothing OS.

`NothingIcon(icon, …)`

- `NothingIconData icon`: The icon.
- `double? size`: Its size; null takes that of the `IconTheme`.
- `Color? color`: Its colour; null takes that of the `IconTheme`.
- `double weight = 1.5`: How thick its lines are, for an icon 24 wide.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the text size; null takes the setting of the `IconTheme`, which is yes in Nothing OS.

## `NothingDotPicture`

A small picture made of dots, for an empty page.

`NothingDotPicture(rows, …)`

- `List<String> rows`: The rows, from the top.
- `double dot = 5`: The width of a dot.
- `double? gap`: The space between two dots; null is almost half a dot.
- `Color? color`: The colour of the dots; null takes that of the text around it.
- `String? semanticLabel`: What it shows, for a screen reader; null for a picture beside a text that says the same.

## Its pieces

`NothingIconData(path, …)`: An icon of Nothing OS, made of lines in a box of 24 by 24 or of the shape of a Material Symbol.

- `String path`: The path, as in the `d` of an SVG path.
- `bool directional = false`: Whether it is mirrored where the text runs from right to left.

`NothingIconData.symbol(…)`: The shape of a Material Symbol, with the path of its SVG file.
