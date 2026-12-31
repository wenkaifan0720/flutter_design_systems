# Plastic

## `PolariscopeBands`

How much colour a piece holds at rest, for one card or for the whole app.

`PolariscopeBands(…)`

- `double strength = 0.55`: How strong the colours are, from 0 for none to 1 for the strongest on which text is easy to read.
- `double cover = 0.6`: How much of a component the bands cover: 0 is a narrow edge, 1 all of it.
- `double width = 1`: How wide the bands are; 1 is Polariscope's own width.
- `double colors = 1`: How many colours follow each other in the bands; 1 is Polariscope's own number.
- `double shift = 1`: How far the bands move with the pointer, with scrolling and when a window opens; 1 is Polariscope's own.
- `double drift = 0`: How fast the bands move by themselves: 0 is still, and 1 takes about half a minute from one side to the other.

Has to be true: `strength >= 0`; `cover >= 0`; `width >= 0`; `colors >= 0`; `shift >= 0`; `drift >= 0`.

## `PolariscopeEffects`

How strongly the material shows, also under a press.

`PolariscopeEffects(…)`

- `double orders = 2.4`: How often the colours repeat between the edge and the middle of a full press.
- `double press = 1.0`: How strongly a touch presses the plastic; 1 is Polariscope's own.
- `double silhouette = 1.0`: How clearly the edge of a component shows, from 0 to 1.
- `PolariscopeBands bands = const PolariscopeBands()`: The bands of colour while nobody touches it.

Has to be true: `orders >= 0`; `press >= 0`; `silhouette >= 0 && silhouette <= 1`.

## `PolariscopeDye`

A colour the clear plastic is dyed in, for an accent of your own.

`PolariscopeDye(color)`

- `Color color`: The colour; null for `clear`.

## `PolariscopeMergeScope`

Makes the parts in a card pieces of their own.

`PolariscopeMergeScope(…)`

- `required PolariscopeMerge merge`: Whether they continue the bands.
- `required Widget child`: The widget below this widget in the tree.

## `PolariscopeIcon`

An icon in thin even strokes.

`PolariscopeIcon(icon, …)`

- `PolariscopeIconData icon`: The icon.
- `double? size`: The width and height; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; as the `IconTheme` says when null, which is yes in Polariscope.

## Its pieces

`PolariscopeIconData(path, …)`: An icon of Polariscope: one outline on a 24 by 24 grid.

- `String path`: The outline as SVG path data, on a 24 by 24 grid.
- `bool directional = false`: Whether it points in the reading direction, so that it is mirrored where text runs from right to left.

`PolariscopeMerge`: `merge`, `separate`
