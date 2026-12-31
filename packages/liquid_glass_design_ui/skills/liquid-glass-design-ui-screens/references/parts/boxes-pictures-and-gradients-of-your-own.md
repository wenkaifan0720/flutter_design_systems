# Boxes, pictures and gradients of your own

## `GlassRoundedSuperellipseBorder`

The shape of a box of your own. In an iPhone's browser it is faster than Flutter's.

`GlassRoundedSuperellipseBorder(…)`

- `BorderSide side = BorderSide.none`: The border outline's color and weight.
- `BorderRadiusGeometry? borderRadius`: The radii for each corner.

## `GlassClipRSuperellipse`

Cuts a picture to that shape. In an iPhone's browser it is faster than Flutter's.

`GlassClipRSuperellipse(…)`

- `BorderRadiusGeometry borderRadius = BorderRadius.zero`: The corners.
- `CustomClipper<RSuperellipse>? clipper`: Says where to cut, in place of `borderRadius`.
- `Clip clipBehavior = Clip.antiAlias`: How it cuts.
- `Widget? child`: What it cuts.

## `GlassLinearGradient`

A gradient of your own. An iPhone's browser pauses as it first draws one of Flutter's.

`GlassLinearGradient(…)`

- `AlignmentGeometry begin = Alignment.centerLeft`: The offset at which stop 0.0 of the gradient is placed.
- `AlignmentGeometry end = Alignment.centerRight`: The offset at which stop 1.0 of the gradient is placed.
- `required List<Color> colors`: The colors the gradient should obtain at each of the stops.
- `List<double>? stops`: A list of values from 0.0 to 1.0 that denote fractions along the gradient.
- `TileMode tileMode = TileMode.clamp`: How this gradient should tile the plane beyond in the region before `begin` and after `end`.
- `GradientTransform? transform`: The transform, if any, to apply to the gradient.

## `GlassRadialGradient`

The same, from a middle outwards.

`GlassRadialGradient(…)`

- `AlignmentGeometry center = Alignment.center`: The center of the gradient, as an offset into the (-1.0, -1.0) x (1.0, 1.0) square describing the gradient which will be mapped onto the paint box.
- `double radius = 0.5`: The radius of the gradient, as a fraction of the shortest side of the paint box.
- `required List<Color> colors`: The colors the gradient should obtain at each of the stops.
- `List<double>? stops`: A list of values from 0.0 to 1.0 that denote fractions along the gradient.
- `TileMode tileMode = TileMode.clamp`: How this gradient should tile the plane beyond the outer ring at `radius` pixels from the `center`.
- `AlignmentGeometry? focal`: The focal point of the gradient.
- `double focalRadius = 0.0`: The radius of the focal point of gradient, as a fraction of the shortest side of the paint box.
- `GradientTransform? transform`: The transform, if any, to apply to the gradient.

## `GlassSweepGradient`

The same, round a middle.

`GlassSweepGradient(…)`

- `AlignmentGeometry center = Alignment.center`: The center of the gradient, as an offset into the (-1.0, -1.0) x (1.0, 1.0) square describing the gradient which will be mapped onto the paint box.
- `double startAngle = 0.0`: The angle in radians at which stop 0.0 of the gradient is placed.
- `double endAngle = math.pi * 2`: The angle in radians at which stop 1.0 of the gradient is placed.
- `required List<Color> colors`: The colors the gradient should obtain at each of the stops.
- `List<double>? stops`: A list of values from 0.0 to 1.0 that denote fractions along the gradient.
- `TileMode tileMode = TileMode.clamp`: How this gradient should tile the plane in the region before `startAngle` and after `endAngle`.
- `GradientTransform? transform`: The transform, if any, to apply to the gradient.
