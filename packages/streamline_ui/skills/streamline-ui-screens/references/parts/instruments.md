# Instruments

## `StreamlineReadout`

A value behind glass, its figures lit from behind: a time, a count.

`StreamlineReadout(…)`

- `required Widget child`: The value, usually a `Text`.
- `bool lit = true`: Whether the numbers are lit.
- `EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(20, 12, 20, 12)`: The space between the edge and `child`.

## `StreamlineSocket`

A small seat holding an icon, before a row.

`StreamlineSocket(icon, …)`

- `Widget icon`: The icon, usually a `StreamlineIcon`.
- `Color? color`: The icon's colour; null uses the text colour.

## `StreamlineIcon`

An icon in even strokes with round ends.

`StreamlineIcon(icon, …)`

- `StreamlineIconData icon`: The icon.
- `double? size`: Its size; null uses the `IconTheme`'s.
- `Color? color`: Its colour; null uses the `IconTheme`'s.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; null uses the `IconTheme`'s, which is true in a `StreamlineApp`.

## Its pieces

`StreamlineIconData(path, …)`: An icon of Streamline: one outline on a 24 by 24 grid.

- `String path`: The outline as SVG path data, on a 24 by 24 grid.
- `bool directional = false`: Whether it points in the reading direction, so that it is mirrored where text runs from right to left.
