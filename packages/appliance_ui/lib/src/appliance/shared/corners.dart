/// A part's own corners in Appliance: the radii a style's `shape` names,
/// and the corners a style gives a part made of several keys (a toolbar
/// strip, a toggle group, a selector, a split key) on its outer frame only.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../lists.dart' show ApplianceListGroup;
import '../material.dart';
import '../merge.dart';
import '../theme.dart';

/// The radii [shape] gives a surface: a rounded rectangle's, a stadium's or a
/// circle's (half the shorter side); null for any other border, which a surface
/// is moulded along ([ApplianceSurfaceDecoration.shape]).
BorderRadiusGeometry? applianceRadiiOf(ShapeBorder? shape) => switch (shape) {
  StadiumBorder() || CircleBorder() => _full,
  // A rounded corner border; a bevelled or notched one is moulded along its
  // path (`ApplianceSurfaceDecoration.shape`).
  RawCornerBorder(
    style: RawCornerStyle.round || RawCornerStyle.continuous,
    styles: null,
    full: true,
  ) =>
    _full,
  RawCornerBorder(
    style: RawCornerStyle.round || RawCornerStyle.continuous,
    styles: null,
    :final borderRadius,
  ) =>
    borderRadius,
  RoundedRectangleBorder(:final borderRadius) => borderRadius,
  ContinuousRectangleBorder(:final borderRadius) => borderRadius,
  _ => null,
};

const _full = BorderRadius.all(Radius.circular(double.infinity));

/// The outer corners [frame] gives a part made of several keys whose own
/// corner is [radius], start and end as it reads in [direction], or null
/// when it gives none and the part keeps its own.
///
/// A `shape` wins as given; else `corners` name a step per corner, drawn in
/// [theme]'s scale.
BorderRadiusDirectional? applianceOuterCorners(
  ApplianceThemeData theme,
  RawStyleOf frame,
  double radius,
  TextDirection direction,
) {
  final radii = applianceRadiiOf(frame.shape) ?? frame.borderRadius;
  if (radii != null) return _directional(radii, direction);
  final corners = frame.corners;
  if (corners == null) return null;
  final face = ApplianceSurfaceDecoration(
    top: const Color(0x00000000),
    bottom: const Color(0x00000000),
    radius: BorderRadius.circular(radius),
    corners: corners,
  ).resolveCorners(theme, direction);
  return _directional(face.borderRadius!, direction);
}

/// The corners of a fill nested in a part whose outer corners are [outer]
/// (a segment's block, a key in a toggle group's strip, a switch's cap, a
/// list group's row): each of [outer]'s drawn [inset] further in, so the
/// fill stands concentric with the part on every side (family rule 8). A
/// square corner stays square; each is held to [most] when given.
BorderRadiusDirectional applianceNestedCorners(
  BorderRadiusDirectional outer, {
  required double inset,
  double? most,
}) {
  final hi = most == null ? double.infinity : math.max(0.0, most);
  Radius less(Radius r) => Radius.elliptical(
    (r.x - inset).clamp(0.0, hi),
    (r.y - inset).clamp(0.0, hi),
  );
  return BorderRadiusDirectional.only(
    topStart: less(outer.topStart),
    bottomStart: less(outer.bottomStart),
    topEnd: less(outer.topEnd),
    bottomEnd: less(outer.bottomEnd),
  );
}

/// The fills a group nests: a list group's rows, a menu plate's rows, a
/// toolbar's keys. A fill reads only the group of its own kind, so a key in a
/// list group's row, or a menu opened from inside a group, keeps its own.
enum ApplianceNested {
  /// [ApplianceListTile]s in an [ApplianceListGroup].
  listRow,

  /// [ApplianceMenuRow]s on an [ApplianceMenuPlate].
  menuRow,

  /// Buttons in an [ApplianceToolbar]'s strip.
  key,
}

/// The outer corners a group's style gives it, for the [fills] nested in
/// it. A fill inside draws its corners concentric with the group's
/// ([applianceNestedDecoration]) unless its own `style:` gives it a shape.
///
/// Read it with [maybeOf]. An app's own group publishes itself with one round
/// its fills, and they keep concentric with its corners as in an
/// [ApplianceListGroup]:
///
/// ```dart
/// ApplianceNest(
///   fills: ApplianceNested.listRow,
///   outer: const BorderRadiusDirectional.all(Radius.circular(20)),
///   child: ApplianceListTile(title: const Text('Timer'), onTap: () {}),
/// )
/// ```
///
/// A fill chooses whether to keep to it ([ApplianceMerge],
/// [ApplianceMergeScope], [ApplianceThemeData.merges]).
class ApplianceNest extends InheritedWidget {
  /// The group's [outer] corners, its [fills] [inset] in from its edge.
  const ApplianceNest({
    super.key,
    required this.fills,
    required this.outer,
    this.inset = 0,
    required super.child,
  });

  /// The kind of fill the group nests.
  final ApplianceNested fills;

  /// The group's outer corners when a style gives them; null: the theme's,
  /// with which the fills' own stand concentric already.
  final BorderRadiusDirectional? outer;

  /// How far in from the group's edge its fills stand.
  final double inset;

  /// The nearest group round [context] that nests [fills], or null.
  static ApplianceNest? maybeOf(BuildContext context, ApplianceNested fills) {
    final nest = context.dependOnInheritedWidgetOfExactType<ApplianceNest>();
    return nest?.fills == fills ? nest : null;
  }

  @override
  bool updateShouldNotify(ApplianceNest oldWidget) =>
      oldWidget.fills != fills ||
      oldWidget.outer != outer ||
      oldWidget.inset != inset;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ApplianceNested>('fills', fills))
      ..add(
        DiagnosticsProperty<BorderRadiusDirectional>(
          'outer',
          outer,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('inset', inset, defaultValue: 0));
  }
}

/// [decoration] in [layered]'s colours, border and relief for a [fill] nested in a
/// group: inside an [ApplianceNest] of its kind its corners are the group's
/// outer corners drawn [inset] further in than the group's fills, concentric,
/// unless [own] (the row's own `style:`) gives a `shape`, `borderRadius`
/// or `corners`; a shape from the theme's row style gives way to the
/// group's. Outside a group, or when a part of [kind] stands separate from
/// it ([ApplianceMerge]), [layered]'s corners as given.
ApplianceSurfaceDecoration applianceNestedDecoration(
  BuildContext context,
  ApplianceNested fill,
  RawStyleOf layered,
  ApplianceSurfaceDecoration decoration, {
  RawStyle? own,
  Set<WidgetState> states = const {},
  double inset = 0,
  Type? kind,
}) {
  final colors = ApplianceTheme.of(context).colors;
  final nest = ApplianceNest.maybeOf(context, fill);
  if (nest == null ||
      ApplianceMerge.resolve(context, kind: kind) == ApplianceMerge.separate) {
    return layered.on(decoration, colors: colors);
  }
  final mine = RawStyleOf([own], states);
  if (mine.shape != null || mine.borderRadius != null || mine.corners != null) {
    return layered.on(decoration, colors: colors);
  }
  final drawn = layered.on(decoration, corners: false, colors: colors);
  final outer = nest.outer;
  return outer == null
      ? drawn
      : drawn.copyWith(
          borderRadius: applianceNestedCorners(
            outer,
            inset: nest.inset + inset,
          ),
        );
}

/// The clip of what a well holds [inset] in from its edge (a picture, a
/// carousel's slides, a colour area) when an app gave the well [outer]:
/// concentric with them, [inner] standing for the well's own; null when it
/// gave none, and the part clips at its own [inner].
CustomClipper<RRect>? applianceWindowClip(
  BorderRadiusDirectional? outer,
  double inner, {
  required double inset,
  required TextDirection direction,
}) => outer == null
    ? null
    : ApplianceCornerClipper(
        applianceNestedCorners(outer, inset: inset),
        direction,
      );

/// [decoration] with [look]'s corners: the steps its `corners` name, or the
/// radii its `shape` gives. A part whose style colours the surface its own
/// way takes only the corners from it.
ApplianceSurfaceDecoration applianceCornersOn(
  ApplianceSurfaceDecoration decoration,
  RawStyleOf look,
) => decoration.copyWith(
  corners: look.corners,
  borderRadius: applianceRadiiOf(look.shape) ?? look.borderRadius,
);

/// [radii] as a surface draws them: a corner past half the shorter side stands
/// at the half. A part's shadow, cast by the corners an app gave it, and its
/// [side] (a tag's rule) drawn round them.
class ApplianceCornerShape extends ShapeBorder {
  /// A shape with [radii].
  const ApplianceCornerShape(this.radii, {this.side = BorderSide.none});

  /// The corners.
  final BorderRadiusGeometry radii;

  /// The line drawn round it, inside its edge; none by default.
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(applianceCornerRect(rect, radii, textDirection));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(applianceCornerRect(rect, radii, textDirection));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawRRect(
      applianceCornerRect(rect, radii, textDirection).deflate(side.width / 2),
      side.toPaint(),
    );
  }

  @override
  ShapeBorder scale(double t) =>
      ApplianceCornerShape(radii * t, side: side.scale(t));

  @override
  bool operator ==(Object other) =>
      other is ApplianceCornerShape &&
      other.radii == radii &&
      other.side == side;

  @override
  int get hashCode => Object.hash(radii, side);
}

/// [rect] with [radii] laid in [direction], each corner at most half the
/// shorter side.
RRect applianceCornerRect(
  Rect rect,
  BorderRadiusGeometry radii,
  TextDirection? direction,
) {
  final r = radii.resolve(direction ?? TextDirection.ltr);
  final most = rect.shortestSide / 2;
  Radius held(Radius c) =>
      Radius.elliptical(c.x.clamp(0, most), c.y.clamp(0, most));
  return RRect.fromRectAndCorners(
    rect,
    topLeft: held(r.topLeft),
    topRight: held(r.topRight),
    bottomLeft: held(r.bottomLeft),
    bottomRight: held(r.bottomRight),
  );
}

/// A part's shadow (and [color]) under its corners: [own], or [radii] when
/// an app gave the part its own.
Decoration applianceShadowed({
  required BorderRadiusGeometry? radii,
  required BorderRadiusGeometry own,
  Color? color,
  required List<BoxShadow> shadows,
}) => radii == null
    ? BoxDecoration(color: color, borderRadius: own, boxShadow: shadows)
    : ShapeDecoration(
        color: color,
        shape: ApplianceCornerShape(radii),
        shadows: shadows,
      );

/// Clips to [radii] as a surface is drawn with them: a corner past half the
/// shorter side stands at the half. What a part holds (a dialog's body, a
/// list on its glass) stays inside the corners an app gave it.
class ApplianceCornerClipper extends CustomClipper<RRect> {
  /// A clip to [radii], laid in [direction].
  ApplianceCornerClipper(this.radii, this.direction);

  /// The corners.
  final BorderRadiusGeometry radii;

  /// Which way the part reads.
  final TextDirection direction;

  @override
  RRect getClip(Size size) =>
      applianceCornerRect(Offset.zero & size, radii, direction);

  @override
  bool shouldReclip(ApplianceCornerClipper oldClipper) =>
      oldClipper.radii != radii || oldClipper.direction != direction;
}

BorderRadiusDirectional _directional(
  BorderRadiusGeometry radii,
  TextDirection direction,
) {
  if (radii is BorderRadiusDirectional) return radii;
  final r = radii.resolve(direction);
  final ltr = direction == TextDirection.ltr;
  return BorderRadiusDirectional.only(
    topStart: ltr ? r.topLeft : r.topRight,
    topEnd: ltr ? r.topRight : r.topLeft,
    bottomStart: ltr ? r.bottomLeft : r.bottomRight,
    bottomEnd: ltr ? r.bottomRight : r.bottomLeft,
  );
}
