/// Brutal's signature elements as options: the hard shadow's offset, colour
/// and fill, the rule's line, the press, the lettering and the focus mark.
/// Each is a field of [BrutalThemeData]; the defaults draw the look as it
/// has always been.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What fills Brutal's hard shadow.
enum BrutalShadowFill {
  /// A flat block of the shadow's colour: the look's own.
  solid,

  /// Thin lines across the shadow at [BrutalShadow.angle], [BrutalShadow.spacing]
  /// apart: an engraver's hatching.
  hatched,

  /// Bands as wide as the gaps between them, at [BrutalShadow.angle]: a
  /// poster's stripes.
  striped,

  /// Round dots on a grid [BrutalShadow.spacing] apart: a halftone screen.
  dotted,

  /// The shadow's outline alone, in the rule's width: a drawn shadow.
  outline,
}

/// Brutal's hard shadow: where it stands from its surface, its colour and what
/// fills it. The surface of anything you can press stands on it, and a press
/// moves the surface along [offset] ([BrutalThemeData.press]).
///
/// [offset]'s x points toward the end side (right in left-to-right text, left
/// in right-to-left), its y down: `Offset(4, 4)` by default. Any offset
/// draws; `Offset.zero` is a flat look, a negative one casts up or back.
///
/// ```dart
/// const BrutalShadow(offset: Offset(6, 6), fill: BrutalShadowFill.hatched)
/// ```
@immutable
class BrutalShadow with Diagnosticable {
  /// A shadow [offset] from its surface, in [color], filled with [fill].
  const BrutalShadow({
    this.offset = const Offset(4, 4),
    this.color,
    this.fill = BrutalShadowFill.solid,
    this.weight,
    this.spacing,
    this.angle = 0.7853981633974483,
  });

  /// No shadow: a flat surface, and a press that has nowhere to go.
  static const BrutalShadow none = BrutalShadow(offset: Offset.zero);

  /// Where the shadow stands from its surface: x toward the end side, y down.
  final Offset offset;

  /// The shadow's colour; null takes the theme's text colour.
  final Color? color;

  /// What fills it.
  final BrutalShadowFill fill;

  /// The weight of a hatched fill's lines and the radius of a dotted fill's
  /// dots; null takes the rule's width, so a pattern is as heavy as the
  /// lines round it.
  final double? weight;

  /// The pitch of a hatched, striped or dotted fill, from one line (or dot)
  /// to the next; null: three weights for hatching, four for stripes (each
  /// stripe half of it) and three and a half for dots.
  final double? spacing;

  /// The angle of a hatched or striped fill's lines, in radians from the
  /// horizontal: a quarter turn (45°) by default.
  final double angle;

  /// Whether it casts anything: an offset other than zero.
  bool get casts => offset != Offset.zero;

  /// [offset] in [direction]: its x turned to point toward the end side.
  Offset shiftIn(TextDirection direction) =>
      direction == TextDirection.rtl ? Offset(-offset.dx, offset.dy) : offset;

  /// A copy with the given fields replaced.
  BrutalShadow copyWith({
    Offset? offset,
    Color? color,
    BrutalShadowFill? fill,
    double? weight,
    double? spacing,
    double? angle,
  }) => BrutalShadow(
    offset: offset ?? this.offset,
    color: color ?? this.color,
    fill: fill ?? this.fill,
    weight: weight ?? this.weight,
    spacing: spacing ?? this.spacing,
    angle: angle ?? this.angle,
  );

  /// Between [a] and [b] at [t]; the fill changes half way.
  static BrutalShadow lerp(BrutalShadow a, BrutalShadow b, double t) {
    if (identical(a, b)) return a;
    return BrutalShadow(
      offset: Offset.lerp(a.offset, b.offset, t)!,
      color: Color.lerp(a.color, b.color, t),
      fill: t < 0.5 ? a.fill : b.fill,
      weight: lerpDouble(a.weight, b.weight, t),
      spacing: lerpDouble(a.spacing, b.spacing, t),
      angle: lerpDouble(a.angle, b.angle, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalShadow &&
      other.offset == offset &&
      other.color == color &&
      other.fill == fill &&
      other.weight == weight &&
      other.spacing == spacing &&
      other.angle == angle;

  @override
  int get hashCode => Object.hash(offset, color, fill, weight, spacing, angle);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Offset>('offset', offset))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(EnumProperty<BrutalShadowFill>('fill', fill))
      ..add(DoubleProperty('weight', weight, defaultValue: null))
      ..add(DoubleProperty('spacing', spacing, defaultValue: null))
      ..add(DoubleProperty('angle', angle));
  }
}

/// How Brutal's rule is drawn.
enum BrutalBorderLine {
  /// One line the rule's width: the look's own.
  single,

  /// Two lines in the rule's width, each a third of it with a third between:
  /// a newspaper's double rule.
  double,
}

/// What a press does to a surface that stands on its shadow.
enum BrutalPress {
  /// The surface slides along the shadow's offset until the shadow is gone
  /// under it: the look's own.
  sink,

  /// The surface rises away from its shadow by half the offset, so the shadow
  /// grows under a finger.
  lift,

  /// The surface stays put.
  none,
}

/// How Brutal sets the text it sets in capitals (a section's heading, a
/// tag, a column's head, a bar's places).
enum BrutalLettering {
  /// In capitals: the look's own.
  upper,

  /// As the app wrote them.
  asWritten,
}

/// The form of Brutal's keyboard focus mark.
enum BrutalFocusForm {
  /// A block along the lower edge: on the shadow under a raised surface, inside
  /// the lower edge of a flat one. The look's own.
  bar,

  /// A rule round the whole surface, [BrutalFocusStyle.gap] outside it.
  outline,

  /// No mark of the look's own: for an app that marks focus itself (a part's
  /// style `overlay` at `WidgetState.focused`, say).
  none,
}

/// Brutal's keyboard focus mark: its form, colour, weight and gap. It shows
/// for the keyboard alone, never under a finger or a pointer.
///
/// ```dart
/// const BrutalFocusStyle(form: BrutalFocusForm.outline, color: Color(0xFF2B50FF), width: 3)
/// ```
@immutable
class BrutalFocusStyle with Diagnosticable {
  /// A focus mark of [form] in [color].
  const BrutalFocusStyle({
    this.form = BrutalFocusForm.bar,
    this.color,
    this.width = 2,
    this.gap = 2,
  });

  /// Its form.
  final BrutalFocusForm form;

  /// Its colour; null takes the signal.
  final Color? color;

  /// The bar's thickness, or the outline's width.
  final double width;

  /// How far an outline stands outside the surface, and how far a cell's bar
  /// stands inside the cell.
  final double gap;

  /// A copy with the given fields replaced.
  BrutalFocusStyle copyWith({
    BrutalFocusForm? form,
    Color? color,
    double? width,
    double? gap,
  }) => BrutalFocusStyle(
    form: form ?? this.form,
    color: color ?? this.color,
    width: width ?? this.width,
    gap: gap ?? this.gap,
  );

  /// Between [a] and [b] at [t]; the form changes half way.
  static BrutalFocusStyle lerp(
    BrutalFocusStyle a,
    BrutalFocusStyle b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return BrutalFocusStyle(
      form: t < 0.5 ? a.form : b.form,
      color: Color.lerp(a.color, b.color, t),
      width: lerpDouble(a.width, b.width, t)!,
      gap: lerpDouble(a.gap, b.gap, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalFocusStyle &&
      other.form == form &&
      other.color == color &&
      other.width == width &&
      other.gap == gap;

  @override
  int get hashCode => Object.hash(form, color, width, gap);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<BrutalFocusForm>('form', form))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('gap', gap));
  }
}
