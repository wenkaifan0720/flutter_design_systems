import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/shape.dart';
import 'colors.dart';

/// How one Pixel part looks: ui_core's [RawStyle], as every part's `style`
/// and the theme's per-part slots (such as [PixelThemeData.buttonStyle])
/// take it. A part reads its own `style` first, then its theme slot, then
/// Pixel's own drawing.
///
/// Pixel reads a style on the art grid:
///
/// * [RawStyle.backgroundColor] is the face; Pixel shades its own ramp
///   from it (the lit top, the shade, the front band), as
///   [PixelRamp.shaded] does. [PixelStyleSlots.ramp] gives a whole ramp.
/// * [RawStyle.foregroundColor] (and [RawStyle.iconColor]) are the words
///   and glyphs; [RawStyle.sideColor] is the outline.
/// * [RawStyle.corners] is the corner's step, the same on all four
///   corners: [RawCorner.none] square; [RawCorner.extraSmall] and
///   [RawCorner.small] one pixel; [RawCorner.medium] two then one;
///   [RawCorner.large] and [RawCorner.extraLarge] three, one, one;
///   [RawCorner.full] round.
/// * [RawStyle.padding] and [RawStyle.minimumSize] are rounded to whole art
///   pixels.
/// * [RawStyle.depth] scales the front band a raised part stands on, in
///   whole art pixels (0 sets it flat).
/// * [RawStyle.mouseCursor], [RawStyle.textStyle] (merged over the part's
///   own) and [RawStyle.motion] where the part moves.
///
/// Each part's `style` documentation lists the slots it reads.
///
/// ```dart
/// PixelButton.primary(
///   style: const PixelStyle(
///     backgroundColor: WidgetStatePropertyAll(Color(0xFF2E9A4A)),
///   ),
///   onPressed: start,
///   child: const Text('Start'),
/// )
/// ```
///
/// {@category Theme}
typedef PixelStyle = RawStyle;

/// Pixel's own slots on a [PixelStyle] ([RawStyle.slots]).
///
/// {@category Theme}
abstract final class PixelStyleSlots {
  /// A whole ramp for the face, over [RawStyle.backgroundColor],
  /// [RawStyle.sideColor] and [RawStyle.foregroundColor].
  ///
  /// ```dart
  /// PixelStyle(slots: {PixelStyleSlots.ramp: WidgetStatePropertyAll(ramp)})
  /// ```
  static const RawStyleSlot<PixelRamp> ramp = RawStyleSlot<PixelRamp>(
    'pixel.ramp',
    lerp: PixelRamp.lerp,
  );
}

/// Room inside a part, in whole art pixels.
///
/// {@category Theme}
typedef PixelInsets = ({int left, int top, int right, int bottom});

/// A part's [PixelStyle]s read at its states, in Pixel's units: colours as
/// they are, sizes in whole art pixels.
///
/// ```dart
/// final look = PixelStyleOf([style, theme.chipStyle], states);
/// final ramp = look.ramp(theme.colors.key);
/// ```
///
/// {@category Theme}
class PixelStyleOf extends RawStyleOf {
  /// The [layers] (first wins) read at [states].
  const PixelStyleOf(super.layers, super.states);

  /// The face's ramp: [PixelStyleSlots.ramp] when given; else [fallback],
  /// shaded anew from [backgroundColor], its outline [sideColor] and its
  /// words [foregroundColor] where those are given.
  PixelRamp ramp(PixelRamp fallback) {
    final whole = slot(PixelStyleSlots.ramp);
    if (whole != null) return whole;
    final face = backgroundColor;
    final base = face == null || face == fallback.face
        ? fallback
        : PixelRamp.shaded(face, onFace: fallback.onFace, edge: fallback.edge);
    final side = sideColor;
    final words = foregroundColor;
    if (side == null && words == null) return base;
    return base.copyWith(edge: side, onFace: words);
  }

  /// The words' colour: [foregroundColor], else [fallback].
  Color words(Color fallback) => foregroundColor ?? fallback;

  /// A glyph's colour: [iconColor], else [foregroundColor], else [fallback].
  Color glyph(Color fallback) => iconColor ?? foregroundColor ?? fallback;

  /// The outline's colour: [sideColor], else [fallback].
  Color outline(Color fallback) => sideColor ?? fallback;

  /// [padding] on [grid] in whole art pixels for [direction]; null when no
  /// layer gives one.
  PixelInsets? artPadding(PixelGrid grid, TextDirection direction) {
    final room = padding(direction);
    if (room == null) return null;
    int whole(double v) => math.max(0, grid.round(v));
    return (
      left: whole(room.left),
      top: whole(room.top),
      right: whole(room.right),
      bottom: whole(room.bottom),
    );
  }

  /// [minimumSize] on [grid] in whole art pixels (rounded up); null when no
  /// layer gives one.
  (int, int)? artMinimumSize(PixelGrid grid) {
    final least = minimumSize;
    if (least == null) return null;
    return (grid.ceil(least.width), grid.ceil(least.height));
  }

  /// The corner steps from [corners] (the first corner given), else
  /// [fallback]. A round corner fits a part [height] art pixels high.
  List<int> cornerSteps(List<int> fallback, {required int height}) {
    final given = corners;
    final step =
        given?.topStart ??
        given?.topEnd ??
        given?.bottomStart ??
        given?.bottomEnd;
    return switch (step) {
      null => fallback,
      RawCorner.none => PixelCorners.none,
      RawCorner.extraSmall || RawCorner.small => PixelCorners.small,
      RawCorner.medium => PixelCorners.medium,
      RawCorner.large || RawCorner.extraLarge => PixelCorners.large,
      RawCorner.full => PixelCorners.circle(height),
    };
  }

  /// The front band [fallback] art pixels high, scaled by [depth] to whole
  /// art pixels.
  int band(int fallback) {
    final scale = depth;
    if (scale == null) return fallback;
    return math.max(0, (fallback * scale).round());
  }

  /// The pointer's cursor: [mouseCursor], else [fallback].
  MouseCursor cursor(MouseCursor fallback) => mouseCursor ?? fallback;

  /// [base] with [textStyle] merged over it.
  TextStyle text(TextStyle base) => base.merge(textStyle);
}
