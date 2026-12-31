# Drawn by hand

## `SketchIcon`

An icon drawn in pencil.

`SketchIcon(icon, …)`

- `IconData? icon`: The icon to display.
- `double? size`: The size of the icon in logical pixels.
- `Color? color`: The color to use when drawing the icon.
- `String? semanticLabel`: Semantic label for the icon.
- `TextDirection? textDirection`: The text direction to use for rendering the icon.
- `bool? applyTextScaling`: Whether to scale the size of this widget using the ambient `MediaQuery`'s `TextScaler`.

## `SketchFrame`

A pencil frame round something of your own.

`SketchFrame(…)`

- `required SketchDecoration decoration`: How the surface looks.
- `Widget? child`: What is inside.
- `Color? foreground`: The colour of the text and icons that `builder` builds.
- `Widget Function(BuildContext, Color)? builder`: Builds the content in place of `child`, with the current text colour.
- `int? seed`: The number that decides how the lines wobble; null gives each surface its own.
- `({double dampingRatio, double stiffness})? spring`: The spring of a change; null uses `SketchMotion.state`.
- `double extendBelow = 0`: How far it is drawn on below its box, 0 by default.

Has to be true: `child == null || builder == null`; `(foreground == null) == (builder == null)`; `extendBelow >= 0`.

## `SketchDecoration`

What a SketchFrame draws: its paper, its line, its hatching.

`SketchDecoration(…)`

- `Color? fill`: The background colour; null draws none.
- `Color? edge`: The colour of the outline; null draws none.
- `double stroke = 1.5`: The width of the outline.
- `double emphasis = 0`: How strong the second line is, from 0 for none to 1.
- `Color? emphasisColor`: The colour of the second line; null uses `edge`.
- `Color? overlay`: A colour over the background, such as while it is hovered or pressed.
- `Color? hatch`: The colour of the lines that fill it; null draws none.
- `double? hatchBand`: The width of a band at the start that the lines fill; null fills the whole surface.
- `Color? focus`: The colour of the lines that show the keyboard focus on a small control; null draws none.
- `bool round = false`: Whether it is a circle, or a pill when it isn't square.
- `BorderRadiusGeometry radii = BorderRadiusDirectional.zero`: The radius of each corner.
- `double wobbleScale = 1`: How much the outline wobbles, relative to other surfaces.
- `ShapeBorder? shape`: Any other outline, such as a bevel, in place of `radii` and `round`.
- `List<BoxShadow>? shadows`: Shadows below the surface, such as blurred ones.
- `SketchShadow? drawnShadow`: A second outline below the surface, as `SketchThemeData.shadow`; null draws none.

## `SketchHatch`

How hatching fills a patch.

`SketchHatch(…)`

- `SketchHatchPattern pattern = SketchHatchPattern.hachure`: What the surface is filled with.
- `double spacing = 1`: How far apart the lines are: 1 is the default, and 2 is twice as far.
- `double angle = 45`: The angle of the lines in degrees: 0 is along the text, 45 is the default, and 90 is upright.
- `double weight = 1`: How thick the lines are: 1 is the default, and 2 is twice as thick.

## `SketchRule`

One pencil line along a side.

`SketchRule(…)`

- `required Color color`: The colour.
- `AxisDirection side = AxisDirection.down`: The side it is on.
- `double width = 1.2`: The width of the line.
- `int? seed`: The number that decides how the line wobbles; null uses the same one for each `side`.
- `Widget? child`: What it is on.

## Its pieces

`SketchHatchPattern`: `hachure`, `crossHatch`, `zigzag`, `dots`, `dashed`, `solid`

`SketchShadow(…)`: The shadow of cards, dialogs, sheets, menus and toasts: their outline again, moved by `offset` and filled with `color` or with the lines of `hatch`.

- `Offset offset = const Offset(4, 4)`: How far the shadow is moved: `Offset.dx` towards the end, and `Offset.dy` down.
- `SketchHatch? hatch`: The lines that fill it; null fills it with a plain colour.
- `Color? color`: The colour; null uses that of the outline.
