# Surfaces

## `NeumorphicSlab`

A slab raised out of the wall, for whatever you give it.

`NeumorphicSlab(…)`

- `required Widget child`: The content.
- `EdgeInsetsGeometry? padding`: The space round `child`; null uses `inset`.
- `NeumorphicMerge? merge`: How it is drawn on another surface: as one piece with it, or as on the page.

## `NeumorphicWell`

A well pressed in: a chart's bed, a list of times.

`NeumorphicWell(…)`

- `required Widget child`: The content.
- `EdgeInsetsGeometry padding = const EdgeInsets.all(14)`: The space round `child`.
- `bool small = false`: Whether it has smaller corners, for a small one, such as for a single number.
- `NeumorphicMerge? merge`: How it is drawn on another surface: as one piece with it, or as on the page.

## `NeumorphicIconWell`

An icon in a small pressed round.

`NeumorphicIconWell(icon, …)`

- `Widget icon`: The icon.
- `bool live = false`: Whether it is on, so that the icon has the accent colour.
- `double size = 44`: The width and height.
- `bool square = false`: Whether it is a square with round corners, such as for music or a kind of file.

Has to be true: `size > 0`.

## Its pieces

`NeumorphicMerge`: `merge`, `separate`
