/// Civic's options: the button's edge, the link's underline, the motion
/// tokens and the glyphs by role, each a value on [CivicThemeData].
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The solid edge a Civic button stands on: a seat its press sinks onto.
///
/// Civic's is 4 deep in a darker shade of the button's surface
/// ([CivicThemeData.buttonEdge]); [flat] has none, a button's surface standing
/// on the page as a card does.
///
/// ```dart
/// final flat = CivicThemeData.light().copyWith(edge: CivicEdge.flat);
/// ```
@immutable
class CivicEdge with Diagnosticable {
  /// An edge [depth] deep in [color], which a press sinks onto when [sinks].
  const CivicEdge({this.depth = 4, this.color, this.sinks = true});

  /// No edge: a surface with no seat under it.
  static const CivicEdge flat = CivicEdge(depth: 0);

  /// How deep the edge stands under the surface; 0 draws none. A part's
  /// style's `depth` wins over it.
  final double depth;

  /// The edge's colour; null: each button's own (the theme's
  /// [CivicThemeData.buttonEdge], [CivicThemeData.secondaryEdge] or
  /// [CivicThemeData.destructiveEdge]).
  final Color? color;

  /// Whether a press sinks the surface onto its edge (Civic's); false: the surface
  /// stays where it stands and only its colour answers.
  final bool sinks;

  /// A copy with the given fields replaced.
  CivicEdge copyWith({double? depth, Color? color, bool? sinks}) => CivicEdge(
    depth: depth ?? this.depth,
    color: color ?? this.color,
    sinks: sinks ?? this.sinks,
  );

  /// Between [a] and [b]: the depth and colour blend, [sinks] snaps half way.
  static CivicEdge lerp(CivicEdge a, CivicEdge b, double t) {
    if (identical(a, b)) return a;
    return CivicEdge(
      depth: lerpDouble(a.depth, b.depth, t)!,
      color: Color.lerp(a.color, b.color, t),
      sinks: t < 0.5 ? a.sinks : b.sinks,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicEdge &&
      other.depth == depth &&
      other.color == color &&
      other.sinks == sinks;

  @override
  int get hashCode => Object.hash(depth, color, sinks);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('depth', depth, defaultValue: 4.0))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(FlagProperty('sinks', value: sinks, ifFalse: 'stays'));
  }
}

/// When a link shows its underline.
enum CivicUnderlineShow {
  /// Always, as Civic's links do: a link reads as one without a pointer.
  always,

  /// Under a pointer or a press only: a quieter page, for links that sit
  /// apart from body words (a footer's, a menu's).
  hover,
}

/// How a [CivicTabBar] shows its tabs ([CivicThemeData.tabForm]).
enum CivicTabForm {
  /// Civic's own: each tab a link, the chosen one in bold over a bar, on
  /// the strip's rule.
  underlined,

  /// Each tab a box in a row, the chosen one filled in the action colour:
  /// a wayfinding sign's panels.
  boxed,
}

/// How a [CivicTag] shows its tone ([CivicThemeData.tagForm]).
enum CivicTagForm {
  /// Civic's own: the tone's words on the tone's tint.
  tinted,

  /// Solid: the tint's colour on the tone's text colour, the same pair the other way
  /// round.
  solid,
}

/// How Civic underlines a link: [thickness] at rest, [hoverThickness] under a
/// pointer, in [style], shown [show].
///
/// ```dart
/// final quiet = CivicThemeData.light().copyWith(
///   underline: const CivicUnderline(thickness: 1, show: CivicUnderlineShow.hover),
/// );
/// ```
@immutable
class CivicUnderline with Diagnosticable {
  /// An underline.
  const CivicUnderline({
    this.thickness = 1.2,
    this.hoverThickness = 3,
    this.style = TextDecorationStyle.solid,
    this.show = CivicUnderlineShow.always,
  });

  /// The line at rest, as a [TextStyle.decorationThickness] (a multiple of
  /// the surface's own line): Civic's 1.2.
  final double thickness;

  /// The line under a pointer and held: Civic's 3.
  final double hoverThickness;

  /// Solid (Civic's), dotted, dashed, double or wavy. Right to left, where
  /// Civic draws the line itself clear of Arabic descenders, it is solid.
  final TextDecorationStyle style;

  /// When the line shows.
  final CivicUnderlineShow show;

  /// The line's thickness [hover] of the way from [thickness] to
  /// [hoverThickness].
  double thicknessAt(double hover) =>
      thickness + (hoverThickness - thickness) * hover;

  /// [color] as the line draws it [hover] of the way to a pointer over it:
  /// unseen at rest when it shows on hover alone.
  Color colorAt(Color color, double hover) => show == CivicUnderlineShow.always
      ? color
      : color.withValues(alpha: color.a * hover.clamp(0.0, 1.0));

  /// A copy with the given fields replaced.
  CivicUnderline copyWith({
    double? thickness,
    double? hoverThickness,
    TextDecorationStyle? style,
    CivicUnderlineShow? show,
  }) => CivicUnderline(
    thickness: thickness ?? this.thickness,
    hoverThickness: hoverThickness ?? this.hoverThickness,
    style: style ?? this.style,
    show: show ?? this.show,
  );

  /// Between [a] and [b]: the thicknesses blend, the rest snaps half way.
  static CivicUnderline lerp(CivicUnderline a, CivicUnderline b, double t) {
    if (identical(a, b)) return a;
    return CivicUnderline(
      thickness: lerpDouble(a.thickness, b.thickness, t)!,
      hoverThickness: lerpDouble(a.hoverThickness, b.hoverThickness, t)!,
      style: t < 0.5 ? a.style : b.style,
      show: t < 0.5 ? a.show : b.show,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicUnderline &&
      other.thickness == thickness &&
      other.hoverThickness == hoverThickness &&
      other.style == style &&
      other.show == show;

  @override
  int get hashCode => Object.hash(thickness, hoverThickness, style, show);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('thickness', thickness, defaultValue: 1.2))
      ..add(DoubleProperty('hoverThickness', hoverThickness, defaultValue: 3.0))
      ..add(
        EnumProperty<TextDecorationStyle>(
          'style',
          style,
          defaultValue: TextDecorationStyle.solid,
        ),
      )
      ..add(
        EnumProperty<CivicUnderlineShow>(
          'show',
          show,
          defaultValue: CivicUnderlineShow.always,
        ),
      );
  }
}

/// Which of [CivicMotion]'s tokens a change runs on.
enum CivicMotionRole {
  /// A press sinking and rising.
  press,

  /// A keyboard focus arriving.
  focus,

  /// A control changing state: a check, a thumb, a selection bar.
  state,

  /// A panel, a dialog or a menu opening or closing.
  panel,
}

/// Civic's motion: ui_core's [RawMotion] tokens for a press, a focus, a
/// state change and a panel. [standard] is Civic's own: critically damped
/// springs, so nothing bounces or lingers; a press and a control's change
/// settle within 150 ms. [none] lands every change at once, as a
/// [RawMotionScope] with [RawMotionMode.off] does for the whole app.
///
/// ```dart
/// final still = CivicThemeData.light().copyWith(motion: CivicMotion.none);
/// ```
@immutable
class CivicMotion with Diagnosticable {
  /// Motion from its four tokens.
  const CivicMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 2000),
    this.focus = const RawMotion.spring(dampingRatio: 1, stiffness: 6000),
    this.state = const RawMotion.spring(dampingRatio: 1, stiffness: 2000),
    this.panel = const RawMotion.spring(dampingRatio: 1, stiffness: 500),
  });

  /// Civic's own.
  static const CivicMotion standard = CivicMotion();

  /// No motion: every change lands at once.
  static const CivicMotion none = CivicMotion(
    press: RawMotion.none,
    focus: RawMotion.none,
    state: RawMotion.none,
    panel: RawMotion.none,
  );

  /// A press sinking and rising: quick.
  final RawMotion press;

  /// A keyboard focus arriving: all but at once (a frame in it stands
  /// between, a tenth of a second in it is there), so the yellow is seen
  /// whole, never a muddy half-way.
  final RawMotion focus;

  /// A control changing state (a check, a thumb, a selection bar).
  final RawMotion state;

  /// A panel, a dialog or a menu opening or closing.
  final RawMotion panel;

  /// The token for [role].
  RawMotion of(CivicMotionRole role) => switch (role) {
    CivicMotionRole.press => press,
    CivicMotionRole.focus => focus,
    CivicMotionRole.state => state,
    CivicMotionRole.panel => panel,
  };

  /// A copy with the given tokens replaced.
  CivicMotion copyWith({
    RawMotion? press,
    RawMotion? focus,
    RawMotion? state,
    RawMotion? panel,
  }) => CivicMotion(
    press: press ?? this.press,
    focus: focus ?? this.focus,
    state: state ?? this.state,
    panel: panel ?? this.panel,
  );

  /// Between [a] and [b], token by token ([RawMotion.lerp]).
  static CivicMotion lerp(CivicMotion a, CivicMotion b, double t) {
    if (identical(a, b)) return a;
    return CivicMotion(
      press: RawMotion.lerp(a.press, b.press, t)!,
      focus: RawMotion.lerp(a.focus, b.focus, t)!,
      state: RawMotion.lerp(a.state, b.state, t)!,
      panel: RawMotion.lerp(a.panel, b.panel, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicMotion &&
      other.press == press &&
      other.focus == focus &&
      other.state == state &&
      other.panel == panel;

  @override
  int get hashCode => Object.hash(press, focus, state, panel);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('press', press))
      ..add(DiagnosticsProperty<RawMotion>('focus', focus))
      ..add(DiagnosticsProperty<RawMotion>('state', state))
      ..add(DiagnosticsProperty<RawMotion>('panel', panel));
  }
}

/// [motion] as a spring, for the parts ui_core moves on springs (a route, an
/// overlay, a tab bar): a spring as it is, a timed token as a critically
/// damped spring that settles in its duration, none as one that lands at
/// once. Plumbing.
({double dampingRatio, double stiffness}) civicSpringOf(RawMotion motion) =>
    switch (motion) {
      RawSpringMotion(:final dampingRatio, :final stiffness) => (
        dampingRatio: dampingRatio,
        stiffness: stiffness,
      ),
      RawTimedMotion(:final duration) when duration > Duration.zero => (
        dampingRatio: 1,
        // Critically damped, (1 + wt)e^-wt falls under a thousandth at
        // wt = 9.23: w = 9.23 / seconds, k = w^2.
        stiffness: _settle * _settle / _seconds(duration) / _seconds(duration),
      ),
      _ => (dampingRatio: 1, stiffness: 1e12),
    };

const double _settle = 9.23;

double _seconds(Duration d) =>
    d.inMicroseconds / Duration.microsecondsPerSecond;

/// Civic's glyphs by role ([RawGlyph]), from Lucide: the default of
/// [CivicThemeData.glyphs]. An app's own go over them with
/// `copyWith(glyphs: RawGlyphs({RawGlyph.close: (context) => ...}))`.
abstract final class CivicGlyphs {
  /// Every shared role, in Lucide.
  static const RawGlyphs roles = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.chevronLeft,
    RawGlyph.forward: LucideIcons.arrowRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsisVertical,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendarDays,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
  });
}
