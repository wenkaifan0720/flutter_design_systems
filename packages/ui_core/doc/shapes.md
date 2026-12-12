# Shapes and corners

A design system may open its corners, its line weight and its depth to an app, as Material 3 opens its shape scale.
`RawShapeScheme` holds three things:

- a `RawCornerScale`: a radius per step (none, extra small, small, medium, large, extra large and full, with Material
  3's numbers by default) and one `RawCornerStyle` for every corner (round, continuous, bevel, notch, step or
  concave);
- a `stroke`;
- a `depth`.

A null `stroke` or `depth` is "not opened": the design system draws its own constant. A value given is drawn as given, a stroke
on a design system that has none of its own included.

`RawCornerBorder` is the `ShapeBorder` a style draws:

- A round corner at rest draws and clips as an `RRect`, Flutter's fast path.
- A `ShapeBorderTween` between two styles morphs the corner. Flutter's borders of two kinds switch halfway instead.
- `inset` gives the visible box inside a frame with its corners concentric, and `outset` gives a focus ring's outline
  around it. `RawCornerBorder.maybeFrom` takes Flutter's rounded, superellipse, bevelled and stadium borders too, so a
  design system insets an app's border concentrically.

A design system keeps its scheme in ranges, which it writes down as a `RawShapeRanges`: the styles its presets use
and a `RawBand` per value, for its docs, an editor's sliders and its own preset tests (`describe`). Nothing applies
them: an app that passes a radius past a range, or a style the design system never uses, gets exactly that.

A design system puts the scheme on its theme data and lerps it in its theme's lerp. Its theme's API stays its own. A sketch:

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class InkThemeData {
  /// Ink's theme: the app's [shapeScheme], drawn as given.
  const InkThemeData({this.shapeScheme = const RawShapeScheme()});

  /// Ink's design, for its docs and an editor's sliders: round or
  /// continuous corners, a medium corner from 8 to 16, a stroke from 1 to 2.
  /// Nothing holds an app's scheme to it.
  static const shapeRanges = RawShapeRanges(
    styles: {RawCornerStyle.round, RawCornerStyle.continuous},
    medium: RawBand(8, 16),
    stroke: RawBand(1, 2),
  );

  final RawShapeScheme shapeScheme;

  /// A card's outline.
  ShapeBorder get card => shapeScheme.corners.border(RawCorner.medium);

  static InkThemeData lerp(InkThemeData a, InkThemeData b, double t) =>
      InkThemeData(
        shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      );
}
```

### A part's own corners

An app can give one part its own shape three ways, in this order:

- `shape`: any `OutlinedBorder`, drawn as given, as Material's `ButtonStyle.shape` is;
- `borderRadius`: a radius per corner (`BorderRadius` or `BorderRadiusDirectional`), drawn in the design system's corner style;
- `corners`: a step of the design system's scale per corner (`RawCorners`), so it follows the theme. A corner it leaves out keeps
  the part's own. `RawCorners.vertical` and `RawCorners.horizontal` give a symmetric pair.

On the web, for a part that fills its shape with a gradient, give it a `RawCornerBorder` with
`RawCornerStyle.continuous` rather than Flutter's `RoundedSuperellipseBorder`: Flutter's web renderers (3.47 and 3.50)
move a superellipse's gradient by the shape's place on the page, so it shows mostly one end's colour. A plain colour
draws right.

Every corner given is drawn: a design system never ignores one. Start and end mirror in a right-to-left app.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

// An app: a card with two diagonal corners cut, the others square.
const cut = RawStyle(
  corners: WidgetStatePropertyAll(
    RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none),
  ),
);

// A design system's card: an app's shape as given, else its radii in its
// corner style, else its steps over the card's own (medium), on its
// scale. The default card (nothing given) keeps its medium step.
ShapeBorder cardShape(RawShapeScheme scheme, RawStyle? style) {
  final resolved = RawStyleOf([style], const {});
  final radius = resolved.borderRadius;
  if (resolved.shape case final shape?) return shape;
  if (radius != null) {
    return RawCornerBorder(style: scheme.corners.style, borderRadius: radius);
  }
  const own = RawCorners.all(RawCorner.medium);
  return scheme.corners.borderOf(
    (resolved.corners ?? const RawCorners()).over(own),
  );
}
```

A theme's lerp switches `corners` halfway, as `ButtonStyle.lerp` does with what it cannot blend. A part whose design
moves its shapes morphs the border it resolves to (a `ShapeBorderTween`), so the corners move each frame.
