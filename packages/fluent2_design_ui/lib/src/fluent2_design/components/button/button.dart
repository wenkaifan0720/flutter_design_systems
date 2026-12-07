import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/signal.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/corners.dart';
import '../../parts/measure.dart';
import '../../parts/menu_lead.dart';
import '../../parts/menu_surface.dart';
import '../../parts/sizes.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../menu/menu.dart';
import '../pressable/pressable.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// Fluent's medium CompoundButton's space (14 12 16 12): deeper under the
/// words than over them, so the title and its secondary line sit on the
/// 40 glyph's middle; off the 4-pt grid on purpose.
const EdgeInsets _compoundInsets = EdgeInsets.fromLTRB(12, 14, 12, 16);

/// Which side of the text a part's glyph stands on, Fluent's
/// `iconPosition`: [before] (the default) or [after] (a "Next" that points
/// on).
enum Fluent2IconPosition {
  /// The glyph before the label.
  before,

  /// The glyph after the label.
  after,
}

/// How loud a [Fluent2Button] is, Fluent's `appearance`: [secondary] the
/// default (the surface with its stroke), [primary] the brand fill (the
/// one act a view exists for), [outline] the stroke alone, [subtle] no
/// fill until the pointer is over it, [transparent] never a fill, its
/// words in the brand under the pointer.
enum Fluent2ButtonAppearance {
  /// The surface with its stroke, the default.
  secondary,

  /// The brand fill, for the one act a view exists for.
  primary,

  /// The stroke alone, no fill.
  outline,

  /// No fill until the pointer is over it.
  subtle,

  /// Never a fill; its text in the brand under the pointer.
  transparent,
}

/// A button's size, Fluent's `size`: [small] 24 tall (caption1), [medium]
/// 32 (body1Strong), [large] 40 (subtitle2's 16/22).
enum Fluent2ButtonSize {
  /// The small size.
  small,

  /// The medium size.
  medium,

  /// The large size.
  large,
}

/// A button's corners, Fluent's `shape`: [rounded] at 4, [circular] a
/// pill, [square] none.
enum Fluent2ButtonShape {
  /// Rounded corners.
  rounded,

  /// A pill, or a disc when icon-only.
  circular,

  /// Square corners.
  square,
}

/// The surfaces a button wears in each state: Fluent's button styles, read
/// from `useButtonStyles` per appearance. Plumbing of the buttons.
typedef Fluent2ButtonColors = Fluent2ButtonFace;

/// The same as [Fluent2ButtonColors], under its old name.
@Deprecated(
  'Use Fluent2ButtonColors. This was deprecated in fluent2_design_ui 4.1.0.',
)
@immutable
final class Fluent2ButtonFace with Diagnosticable {
  /// A typeface of [fill], [stroke], [foreground] and [glyph].
  const Fluent2ButtonFace({
    required this.fill,
    required this.stroke,
    Color? foreground,
    @Deprecated(
      'Use foreground. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    Color? ink,
    required this.glyph,
  }) : assert(
         (foreground ?? ink) != null,
         'Fluent2ButtonColors needs foreground.',
       ),
       foreground = foreground ?? ink ?? const Color(0x00000000);

  /// The surface's fill.
  final Color fill;

  /// The surface's stroke.
  final Color stroke;

  /// The text colour.
  final Color foreground;

  /// The same as [foreground].
  @Deprecated('Use foreground. This was deprecated in fluent2_design_ui 4.1.0.')
  Color get ink => foreground;

  /// The glyph's text colour.
  final Color glyph;

  /// The surface a share [t] of the way from [a] to [b]: what a button wears
  /// while it eases from one state to the next.
  static Fluent2ButtonColors lerp(
    Fluent2ButtonColors a,
    Fluent2ButtonColors b,
    double t,
  ) => Fluent2ButtonColors(
    fill: Color.lerp(a.fill, b.fill, t)!,
    stroke: Color.lerp(a.stroke, b.stroke, t)!,
    foreground: Color.lerp(a.foreground, b.foreground, t)!,
    glyph: Color.lerp(a.glyph, b.glyph, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is Fluent2ButtonColors &&
      other.fill == fill &&
      other.stroke == stroke &&
      other.foreground == foreground &&
      other.glyph == glyph;

  @override
  int get hashCode => Object.hash(fill, stroke, foreground, glyph);

  /// The surface of [appearance] in [press], checked or not (a toggle); with
  /// [danger] a loss's: a primary on danger's solid (Fluent's
  /// `colorStatusDangerBackground3` and its hover and pressed steps), the
  /// others in danger's text colour on their own surface.
  static Fluent2ButtonColors of(
    Fluent2ThemeData t,
    Fluent2ButtonAppearance appearance,
    Fluent2Press press, {
    bool checked = false,
    bool danger = false,
  }) {
    final c = t.colors;
    if (fluent2OnWindows(t) &&
        !(danger && press != Fluent2Press.disabled) &&
        _windowsKinds.contains(appearance)) {
      return _windows(t, appearance, press, checked: checked);
    }
    if (danger && press != Fluent2Press.disabled) {
      if (appearance == Fluent2ButtonAppearance.primary) {
        return Fluent2ButtonColors(
          fill: press.pick(
            c.statusDangerBackground3,
            c.statusDangerBackground3Hover,
            c.statusDangerBackground3Pressed,
          ),
          stroke: c.transparentStroke,
          foreground: t.onDanger,
          glyph: t.onDanger,
        );
      }
      final own = of(t, appearance, press, checked: checked);
      return Fluent2ButtonColors(
        fill: own.fill,
        stroke: own.stroke,
        foreground: t.danger,
        glyph: t.danger,
      );
    }
    if (press == Fluent2Press.disabled) {
      final quiet =
          appearance == Fluent2ButtonAppearance.subtle ||
          appearance == Fluent2ButtonAppearance.transparent;
      // Fluent's disabled greys laid as steps over the ground, so a
      // disabled primary keeps its shape on the brand-tinted page.
      return Fluent2ButtonColors(
        fill: quiet ? c.transparentBackground : fluent2WellDisabled(t),
        stroke: quiet || appearance == Fluent2ButtonAppearance.primary
            ? c.transparentStroke
            : fluent2Step(t, c.neutralStrokeDisabled),
        foreground: c.neutralForegroundDisabled,
        glyph: c.neutralForegroundDisabled,
      );
    }
    switch (appearance) {
      case Fluent2ButtonAppearance.secondary:
        final fill = checked
            ? press.pick(
                c.neutralBackground1Selected,
                c.neutralBackground1Hover,
                c.neutralBackground1Pressed,
              )
            : press.pick(
                c.neutralBackground1,
                c.neutralBackground1Hover,
                c.neutralBackground1Pressed,
              );
        final ink = checked
            ? c.neutralForeground1Selected
            : press.pick(
                c.neutralForeground1,
                c.neutralForeground1Hover,
                c.neutralForeground1Pressed,
              );
        return Fluent2ButtonColors(
          fill: fill,
          stroke: press.pick(
            c.neutralStroke1,
            c.neutralStroke1Hover,
            c.neutralStroke1Pressed,
          ),
          foreground: ink,
          glyph: ink,
        );
      case Fluent2ButtonAppearance.primary:
        return Fluent2ButtonColors(
          fill: checked
              ? press.pick(
                  c.brandBackgroundSelected,
                  c.brandBackgroundHover,
                  c.brandBackgroundPressed,
                )
              : press.pick(
                  c.brandBackground,
                  c.brandBackgroundHover,
                  c.brandBackgroundPressed,
                ),
          stroke: c.transparentStroke,
          foreground: c.neutralForegroundOnBrand,
          glyph: c.neutralForegroundOnBrand,
        );
      case Fluent2ButtonAppearance.outline:
        final ink = press.pick(
          c.neutralForeground1,
          c.neutralForeground1Hover,
          c.neutralForeground1Pressed,
        );
        return Fluent2ButtonColors(
          fill: checked
              ? c.transparentBackgroundSelected
              : press.pick(
                  c.transparentBackground,
                  c.transparentBackgroundHover,
                  c.transparentBackgroundPressed,
                ),
          stroke: press.pick(
            c.neutralStroke1,
            c.neutralStroke1Hover,
            c.neutralStroke1Pressed,
          ),
          foreground: ink,
          glyph: ink,
        );
      case Fluent2ButtonAppearance.subtle:
        return Fluent2ButtonColors(
          fill: checked
              ? fluent2Step(t, c.subtleBackgroundSelected)
              : press.pick(
                  c.subtleBackground,
                  fluent2Step(t, c.subtleBackgroundHover),
                  fluent2Step(t, c.subtleBackgroundPressed),
                ),
          stroke: c.transparentStroke,
          foreground: checked
              ? c.neutralForeground2Selected
              : press.pick(
                  c.neutralForeground2,
                  c.neutralForeground2Hover,
                  c.neutralForeground2Pressed,
                ),
          glyph: checked
              ? c.neutralForeground2BrandSelected
              : press.pick(
                  c.neutralForeground2,
                  c.neutralForeground2BrandHover,
                  c.neutralForeground2BrandPressed,
                ),
        );
      case Fluent2ButtonAppearance.transparent:
        final ink = checked
            ? c.neutralForeground2BrandSelected
            : press.pick(
                c.neutralForeground2,
                c.neutralForeground2BrandHover,
                c.neutralForeground2BrandPressed,
              );
        return Fluent2ButtonColors(
          fill: c.transparentBackground,
          stroke: c.transparentStroke,
          foreground: ink,
          glyph: ink,
        );
    }
  }

  /// The appearances with a WinUI counterpart: the accent button
  /// (primary), the standard button (secondary) and the subtle button.
  /// Outline and transparent have none, and keep the web's surfaces.
  static const Set<Fluent2ButtonAppearance> _windowsKinds = {
    Fluent2ButtonAppearance.primary,
    Fluent2ButtonAppearance.secondary,
    Fluent2ButtonAppearance.subtle,
  };

  /// WinUI's surfaces (`Button_themeresources.xaml`): the accent button
  /// (`AccentButtonBackground*`: the accent fill at 1, 0.9 and 0.8, its
  /// words `TextOnAccentFillColorPrimary`, the secondary pressed), also a
  /// checked toggle (`ToggleButtonBackgroundChecked*`); the standard
  /// button (`ButtonBackground*`: `ControlFillColorDefault`, `Secondary`,
  /// `Tertiary`, `Disabled`, its text `TextFillColorPrimary`, the
  /// secondary pressed); the subtle button (`SubtleFillColorTransparent`,
  /// `Secondary`, `Tertiary`).
  static Fluent2ButtonColors _windows(
    Fluent2ThemeData t,
    Fluent2ButtonAppearance appearance,
    Fluent2Press press, {
    required bool checked,
  }) {
    final w = Fluent2WinColors.of(t);
    final clear = w.subtleFillColorTransparent;
    if (appearance == Fluent2ButtonAppearance.primary ||
        (checked && appearance == Fluent2ButtonAppearance.secondary)) {
      final a = Fluent2WinAccent.of(t);
      final ink = press.pick(
        w.textOnAccentFillColorPrimary,
        w.textOnAccentFillColorPrimary,
        w.textOnAccentFillColorSecondary,
        w.textOnAccentFillColorDisabled,
      );
      return Fluent2ButtonColors(
        fill: press.pick(
          a.fill,
          a.fillSecondary,
          a.fillTertiary,
          w.accentFillColorDisabled,
        ),
        stroke: press == Fluent2Press.rest || press == Fluent2Press.hover
            ? w.controlStrokeColorOnAccentDefault
            : clear,
        foreground: ink,
        glyph: ink,
      );
    }
    final ink = press.pick(
      w.textFillColorPrimary,
      w.textFillColorPrimary,
      w.textFillColorSecondary,
      w.textFillColorDisabled,
    );
    if (appearance == Fluent2ButtonAppearance.subtle) {
      return Fluent2ButtonColors(
        fill: checked
            ? w.subtleFillColorSecondary
            : press.pick(
                clear,
                w.subtleFillColorSecondary,
                w.subtleFillColorTertiary,
                clear,
              ),
        stroke: clear,
        foreground: ink,
        glyph: ink,
      );
    }
    return Fluent2ButtonColors(
      fill: press.pick(
        w.controlFillColorDefault,
        w.controlFillColorSecondary,
        w.controlFillColorTertiary,
        w.controlFillColorDisabled,
      ),
      stroke: w.controlStrokeColorDefault,
      foreground: ink,
      glyph: ink,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('stroke', stroke))
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('glyph', glyph));
  }
}

/// The geometry of a button size: its height, its space at the sides, its
/// least width with words, its glyph and the gap before the text, its
/// type.
@immutable
final class Fluent2ButtonMetrics {
  const Fluent2ButtonMetrics._(
    this.height,
    this.side,
    this.minWidth,
    this.glyph,
    this.gap,
  );

  /// The button's height.
  final double height;

  /// The space at either side of its text.
  final double side;

  /// The least width of a button with words.
  final double minWidth;

  /// The glyph's size.
  final double glyph;

  /// The gap between the glyph and the text.
  final double gap;

  /// The space from the button's outer edge to its content at a side:
  /// Fluent's padding inside its 1 stroke (CSS's border box), where
  /// [Fluent2ButtonBox] draws the stroke without taking space for it.
  double get sidePadding => side + Fluent2Stroke.thin;

  /// The same as [sidePadding].
  @Deprecated(
    'Use sidePadding. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  double get sideRoom => sidePadding;

  /// The space from the outer edge to the glyph of a glyph-only button
  /// (Fluent's 1, 5, 7 of padding inside the stroke): the glyph centred.
  double get iconOnlyPadding => (height - glyph) / 2;

  /// The same as [iconOnlyPadding].
  @Deprecated(
    'Use iconOnlyPadding. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  double get glyphRoom => iconOnlyPadding;

  /// The down chevron a menu button ends in, Fluent's `menuIcon`: 12 on
  /// a small or medium button, 16 on a large, 4 after the text.
  double get chevron => height > 32 ? 16 : 12;

  /// Fluent's three: small 24 tall, 8 at the sides, at least 64 wide, a
  /// 20 glyph 4 before the text; medium 32, 12, 96, 20, 6; large 40, 16,
  /// 96, 24, 6.
  static Fluent2ButtonMetrics of(Fluent2ButtonSize size) => switch (size) {
    Fluent2ButtonSize.small => const Fluent2ButtonMetrics._(24, 8, 64, 20, 4),
    Fluent2ButtonSize.medium => const Fluent2ButtonMetrics._(32, 12, 96, 20, 6),
    Fluent2ButtonSize.large => const Fluent2ButtonMetrics._(40, 16, 96, 24, 6),
  };

  /// The text style at [size]: caption1 on a small button, body1Strong on
  /// a medium, 16/22 semibold on a large.
  static TextStyle typeOf(Fluent2ThemeData t, Fluent2ButtonSize size) =>
      switch (size) {
        Fluent2ButtonSize.small => t.caption1,
        // On Windows a button's words are regular (`Button`'s FontWeight
        // Normal at `ControlContentThemeFontSize`, 14).
        Fluent2ButtonSize.medium when fluent2OnWindows(t) => t.body1,
        Fluent2ButtonSize.medium => t.body1Strong,
        Fluent2ButtonSize.large when fluent2OnWindows(t) => t.body2,
        Fluent2ButtonSize.large => t.subtitle2,
      };

  /// The corner of [shape] at [height], on [theme]'s corners (Fluent's own
  /// when null).
  static double radiusOf(
    Fluent2ButtonShape shape,
    double height, [
    Fluent2ThemeData? theme,
  ]) => switch (shape) {
    Fluent2ButtonShape.rounded =>
      (theme?.shapeScheme ?? Fluent2ThemeData.defaultShapeScheme).corners.small,
    Fluent2ButtonShape.circular => height / 2,
    Fluent2ButtonShape.square => Fluent2Radius.none,
  };
}

/// The box every button draws: the surface's fill inside its stroke at the
/// shape's corner (or along a styled [shape]), [child] centred in it.
/// Plumbing of the buttons.
class Fluent2ButtonBox extends StatelessWidget {
  /// A button's box in [colors], [child] centred in it.
  const Fluent2ButtonBox({
    Fluent2ButtonColors? colors,
    @Deprecated('Use colors. This was deprecated in fluent2_design_ui 4.1.0.')
    Fluent2ButtonColors? face,
    required this.radius,
    required this.height,
    required this.child,
    this.minWidth = 0,
    this.padding = EdgeInsets.zero,
    this.width,
    this.border,
    this.side,
    this.shape,
    CustomPainter? elevationBorder,
    @Deprecated(
      'Use elevationBorder. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    CustomPainter? rim,
    super.key,
  }) : elevationBorder = elevationBorder ?? rim,
       assert((colors ?? face) != null, 'Fluent2ButtonBox needs colors.'),
       colors =
           colors ??
           face ??
           const Fluent2ButtonColors(
             fill: Color(0x00000000),
             stroke: Color(0x00000000),
             foreground: Color(0x00000000),
             glyph: Color(0x00000000),
           );

  /// WinUI's elevation border, drawn over the box in place of its stroke
  /// (the Windows flavour's buttons at rest and under the pointer); null
  /// draws [side].
  final CustomPainter? elevationBorder;

  /// The same as [elevationBorder].
  @Deprecated(
    'Use elevationBorder. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  CustomPainter? get rim => elevationBorder;

  /// The fill, stroke and text colours it draws in.
  final Fluent2ButtonColors colors;

  /// The same as [colors].
  @Deprecated('Use colors. This was deprecated in fluent2_design_ui 4.1.0.')
  Fluent2ButtonColors get face => colors;

  /// The corners.
  final BorderRadiusGeometry radius;

  /// The box's height.
  final double height;

  /// The narrowest the box stands.
  final double minWidth;

  /// A fixed width; null sizes to [child], at least [minWidth].
  final double? width;

  /// The space from the outer edge to [child]: the stroke takes none.
  final EdgeInsetsGeometry padding;

  /// The stroke at chosen sides (a split button's half); null is [side] all
  /// round.
  final BoxBorder? border;

  /// The stroke all round; null is 1 of the surface's stroke.
  final BorderSide? side;

  /// A styled outline; it wins over [radius]. Null draws Fluent's corner.
  final OutlinedBorder? shape;

  /// The box's content: its glyph and words.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rim = side ?? BorderSide(color: colors.stroke);
    final drawn = shape;
    final elevation = elevationBorder;
    Widget box = DecoratedBox(
      decoration: drawn != null && border == null
          ? ShapeDecoration(
              color: colors.fill,
              shape: drawn.copyWith(side: rim),
            )
          : BoxDecoration(
              color: colors.fill,
              // Square, no radius at all: Flutter paints a stroke on some
              // sides only with a radius of null, never of zero.
              borderRadius: radius == BorderRadius.zero ? null : radius,
              border: elevation != null
                  ? null
                  : border ?? Border.all(color: rim.color, width: rim.width),
            ),
      child: Padding(
        padding: padding,
        child: Center(
          widthFactor: width == null ? 1 : null,
          heightFactor: 1,
          child: child,
        ),
      ),
    );
    if (elevation != null) {
      box = CustomPaint(foregroundPainter: elevation, child: box);
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height, minWidth: minWidth),
      child: SizedBox(width: width, child: box),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Fluent2ButtonColors>('colors', colors))
      ..add(DiagnosticsProperty<BorderRadiusGeometry>('radius', radius))
      ..add(DoubleProperty('height', height))
      ..add(DoubleProperty('minWidth', minWidth, defaultValue: 0))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<BoxBorder>('border', border, defaultValue: null),
      )
      ..add(DiagnosticsProperty<BorderSide>('side', side, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<CustomPainter>(
          'elevationBorder',
          elevationBorder,
          defaultValue: null,
        ),
      );
  }
}

/// A button appearance's component theme on [t].
Fluent2Style fluent2ButtonThemeOf(
  Fluent2ThemeData t,
  Fluent2ButtonAppearance appearance,
) => switch (appearance) {
  Fluent2ButtonAppearance.primary => t.primaryButtonTheme,
  Fluent2ButtonAppearance.secondary => t.secondaryButtonTheme,
  Fluent2ButtonAppearance.outline => t.outlineButtonTheme,
  Fluent2ButtonAppearance.subtle => t.subtleButtonTheme,
  Fluent2ButtonAppearance.transparent => t.transparentButtonTheme,
};

/// A button's look in its states, slot by slot: its own `style:`, then the
/// icon button's theme (for one) and its appearance's theme, then
/// Fluent's own, moved by the theme's `density`. Plumbing of the buttons.
@immutable
final class Fluent2ButtonLook {
  /// The look of a button of [appearance] at [size].
  const Fluent2ButtonLook(
    this.t, {
    required this.appearance,
    required this.size,
    this.style,
    this.shape,
    this.icon = false,
    this.touch = false,
    double? minTapTargetSize,
    @Deprecated(
      'Use minTapTargetSize. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    double? touchFloor,
    this.danger = false,
  }) : minTapTargetSize = minTapTargetSize ?? touchFloor ?? 24;

  /// The theme it reads.
  final Fluent2ThemeData t;

  /// The button's appearance.
  final Fluent2ButtonAppearance appearance;

  /// The button's size.
  final Fluent2ButtonSize size;

  /// The button's own style.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  /// The button's own corners; null leaves them to the style and the
  /// theme, then Fluent's rounded.
  final Fluent2ButtonShape? shape;

  /// An icon button, which reads the icon button theme first.
  final bool icon;

  /// Under a finger ([Fluent2Layout.padded]): the surface stands at least the
  /// minimum touch target ([minTapTargetSize]), as a field's and a strip's do, so controls
  /// that share a row show one top and one bottom where an app raises the
  /// minimum past Fluent's sizes.
  final bool touch;

  /// The minimum touch target the surface stands under a finger: the enclosing
  /// `RawTapTargetScope`'s ([Fluent2Layout.hitTargetOf]), Fluent's 24 unless
  /// an app raises it.
  final double minTapTargetSize;

  /// The same as [minTapTargetSize].
  @Deprecated(
    'Use minTapTargetSize. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  double get touchFloor => minTapTargetSize;

  /// A loss's button: danger's colours ([Fluent2ButtonColors.of]).
  final bool danger;

  /// Fluent's measures at [size].
  Fluent2ButtonMetrics get metrics => Fluent2ButtonMetrics.of(size);

  List<Fluent2Style?> get _themes => [
    if (icon) t.iconButtonTheme,
    fluent2ButtonThemeOf(t, appearance),
  ];

  /// Every layer, first wins.
  List<Fluent2Style?> get layers => [style, ..._themes];

  /// The styled outline in [states]: the style's (its `shape`, else its
  /// `corners`), else (no [shape] given) the themes'. Null draws Fluent's
  /// corner, [radius].
  OutlinedBorder? outline(Set<WidgetState> states) {
    final own = Fluent2StyleOf([style], states).outline(t, step);
    if (own != null || shape != null) return own;
    return Fluent2StyleOf(_themes, states).outline(t, step);
  }

  /// The corners a style names in [states] over the button's own
  /// [step]: the style's, else (no [shape] given) the themes'. Null when a
  /// styled shape wins or none names corners.
  RawCorners? partCorners(Set<WidgetState> states) {
    final mine = Fluent2StyleOf([style], states);
    if (mine.shape != null) return null;
    final own = mine.partCorners(t, step);
    if (own != null || shape != null) return own;
    return Fluent2StyleOf(_themes, states).partCorners(t, step);
  }

  /// The step of the button's own corners: a rounded button's control
  /// corner, a circular one's capsule, a square one's none.
  RawCorner get step => switch (shape ?? Fluent2ButtonShape.rounded) {
    Fluent2ButtonShape.rounded => RawCorner.small,
    Fluent2ButtonShape.circular => RawCorner.full,
    Fluent2ButtonShape.square => RawCorner.none,
  };

  /// [outline] for any states, as the focus ring reads it.
  WidgetStateProperty<OutlinedBorder?> get outlines =>
      WidgetStateProperty.resolveWith(outline);

  /// The surface's height at rest: the style's fixed height, drawn as given;
  /// else its least height, else Fluent's at the theme's density, 20 at the
  /// tightest (Fluent's smallest control, the extra-small tag: a small
  /// button two steps in would stand 16, its strokes on its text's line),
  /// under a finger at least [minTapTargetSize]; at most the style's most height.
  /// The tap target keeps its base whatever the surface ([tapArea]).
  double get height {
    final look = Fluent2StyleOf(layers, const {});
    final fixed = look.fixedSize?.height;
    if (fixed != null && fixed.isFinite) return fixed;
    final own =
        look.minimumSize?.height ?? t.density.height(metrics.height, least: 20);
    final drawn = touch ? math.max(own, minTapTargetSize) : own;
    final most = look.maximumSize?.height;
    return most != null && most < drawn ? most : drawn;
  }

  /// The least tap area round the surface: [minimum] (the platform's), raised
  /// on either side by the style's `tapTargetSize`, never lowered.
  Size tapArea(Size minimum) {
    final asked = Fluent2StyleOf(layers, const {}).tapTargetSize;
    if (asked == null) return minimum;
    return Size(
      math.max(minimum.width, asked.width),
      math.max(minimum.height, asked.height),
    );
  }

  /// Fluent's corner for [shape] at [height].
  double get radius => Fluent2ButtonMetrics.radiusOf(
    shape ?? Fluent2ButtonShape.rounded,
    height,
    t,
  );

  /// The space at each side at the theme's density; a medium button on
  /// Windows takes WinUI's `ButtonPadding` (11) inside its stroke.
  double get sidePadding => math.max(
    t.spacing.xs,
    (_windows && size == Fluent2ButtonSize.medium
            ? Fluent2WinMetrics.buttonPadding.left + t.strokes.thin
            : metrics.sidePadding) +
        t.density.paddingDelta,
  );

  /// The same as [sidePadding].
  @Deprecated(
    'Use sidePadding. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  double get sideRoom => sidePadding;

  bool get _windows => fluent2OnWindows(t);

  /// The surface in [states] ([checked] for a toggled button), the style's
  /// fill, foreground, edge and overlay over Fluent's.
  Fluent2ButtonColors colors(Set<WidgetState> states, {bool checked = false}) {
    final own = Fluent2ButtonColors.of(
      t,
      appearance,
      states.press,
      checked: checked,
      danger: danger,
    );
    final look = Fluent2StyleOf(layers, states);
    final wash = Fluent2Style.first(layers, (s) => s.overlayColor, states);
    final fill = look.backgroundColor ?? own.fill;
    final ink = look.foregroundColor;
    return Fluent2ButtonColors(
      fill: wash == null ? fill : Color.alphaBlend(wash, fill),
      // A disabled button keeps its own rim colour under an app's plain
      // side or edge.
      stroke: fluent2KeepsBorder(look)
          ? own.stroke
          : look.sideColor ?? own.stroke,
      foreground: ink ?? own.foreground,
      glyph: ink ?? own.glyph,
    );
  }

  /// The same as [colors].
  @Deprecated('Use colors. This was deprecated in fluent2_design_ui 4.1.0.')
  Fluent2ButtonColors face(Set<WidgetState> states, {bool checked = false}) =>
      colors(states, checked: checked);

  /// The border in [states] on [colors]: the style's side, else the surface's
  /// stroke at the theme's regular width.
  BorderSide side(Set<WidgetState> states, Fluent2ButtonColors colors) {
    final look = Fluent2StyleOf(layers, states);
    final side = look.side;
    if (side != null && fluent2KeepsBorder(look)) {
      return side.copyWith(color: colors.stroke);
    }
    return side ?? BorderSide(color: colors.stroke, width: t.strokes.thin);
  }

  /// The least width in [states]: the style's, else Fluent's [fallback];
  /// on Windows none (a WinUI button is as wide as its content).
  double minWidth(Set<WidgetState> states, double fallback) =>
      Fluent2StyleOf(layers, states).minimumSize?.width ??
      (_windows && _windowsFace ? 0 : fallback);

  /// Whether the button wears a WinUI surface ([Fluent2ButtonColors]'s Windows
  /// appearances), which takes WinUI's measures too.
  bool get _windowsFace =>
      !danger && Fluent2ButtonColors._windowsKinds.contains(appearance);

  /// WinUI's elevation border for [states] on Windows: the accent button's
  /// (a checked toggle's too) or the standard button's, at rest and under
  /// the pointer, when no style sets a side or an outline; null otherwise.
  CustomPainter? _rim(Set<WidgetState> states, OutlinedBorder? drawn) {
    if (!_windows || drawn != null) return null;
    if (Fluent2StyleOf(layers, states).side != null) return null;
    if (Fluent2StyleOf(layers, states).sideColor != null) return null;
    final press = states.press;
    if (press != Fluent2Press.rest && press != Fluent2Press.hover) return null;
    final accent =
        appearance == Fluent2ButtonAppearance.primary ||
        (appearance == Fluent2ButtonAppearance.secondary &&
            states.contains(WidgetState.selected));
    if (danger && accent) return null;
    if (!accent && appearance != Fluent2ButtonAppearance.secondary) {
      return null;
    }
    return Fluent2WinElevationBorderPainter.of(
      t,
      accent
          ? Fluent2WinElevationBorder.accent
          : Fluent2WinElevationBorder.control,
      BorderRadius.circular(radius),
    );
  }

  /// The space inside in [states], read for [direction]: the style's, else
  /// [fallback].
  EdgeInsetsGeometry padding(
    Set<WidgetState> states,
    EdgeInsetsGeometry fallback,
    TextDirection direction,
  ) => Fluent2StyleOf(layers, states).padding(direction) ?? fallback;

  /// The text style in [color], the style's merged over Fluent's.
  TextStyle type(Set<WidgetState> states, Color color) =>
      Fluent2ButtonMetrics.typeOf(
        t,
        size,
      ).merge(Fluent2StyleOf(layers, states).textStyle).c(color);

  /// A glyph's size in [states].
  double glyph(Set<WidgetState> states) =>
      Fluent2StyleOf(layers, states).iconSize ?? metrics.glyph;

  /// The box for [states], [child] inside: the styled outline eases to each
  /// new one; the style's fixed and most sizes hold it as a Material
  /// button's do.
  Widget box(
    Set<WidgetState> states, {
    Fluent2ButtonColors? colors,
    @Deprecated('Use colors. This was deprecated in fluent2_design_ui 4.1.0.')
    Fluent2ButtonColors? face,
    required Widget child,
    double? minWidth,
    double? width,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) {
    assert(colors != null || face != null, 'box needs colors.');
    final drawnColors = (colors ?? face)!;
    return AnimatedFluent2Shape(
      shape: outline(states),
      builder: (context, drawn) => fluent2Sized(
        Fluent2StyleOf(layers, states),
        Fluent2ButtonBox(
          colors: drawnColors,
          radius: BorderRadius.circular(radius),
          shape: drawn,
          elevationBorder: _rim(states, drawn),
          side: side(states, drawnColors),
          height: height,
          minWidth: this.minWidth(states, minWidth ?? 0),
          width: width,
          padding: this.padding(states, padding, Directionality.of(context)),
          child: child,
        ),
      ),
    );
  }
}

/// Where a button fills the width it is given: the acts of a phone's sheet
/// foot, a narrow dialog's stacked acts. Plumbing of those surfaces; a
/// page asks a button to fill with its `expand`.
class Fluent2ActsFill extends InheritedWidget {
  /// Buttons under [child] fill their cells.
  const Fluent2ActsFill({super.key, required super.child});

  /// Whether a button at [context] fills its cell.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2ActsFill>() != null;

  @override
  bool updateShouldNotify(Fluent2ActsFill oldWidget) => false;
}

/// Aligns [button] to the leading edge at its natural width.
/// Under [Fluent2ActsFill] the button expands to fill its cell.
Widget fluent2OwnWidth(BuildContext context, Widget button) =>
    Fluent2ActsFill.of(context) ? button : _OwnWidth(child: button);

class _OwnWidth extends Align {
  const _OwnWidth({required super.child})
    : super(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
      );

  @override
  RenderPositionedBox createRenderObject(BuildContext context) =>
      _RenderOwnWidth(
        alignment: alignment,
        widthFactor: widthFactor,
        heightFactor: heightFactor,
        textDirection: Directionality.maybeOf(context),
      );
}

/// Offers a hit to the button even outside this box, where a tap target
/// round it reaches past its surface.
class _RenderOwnWidth extends RenderPositionedBox {
  _RenderOwnWidth({
    super.alignment,
    super.widthFactor,
    super.heightFactor,
    super.textDirection,
  });

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

/// Fluent 2's Button: [child] in the size's type, an optional [icon] before it
/// (after it with [iconPosition] [Fluent2IconPosition.after]), on the
/// [appearance]'s surface at the [shape]'s corner, stepping through its rest,
/// hover and pressed colours. [expand] stretches it across its parent (a
/// sheet's one act). Read as a button named [child]; null [onPressed] draws it
/// disabled. Use one [Fluent2ButtonAppearance.primary] per view. [danger]
/// marks a loss (Delete, Discard): a primary on danger's solid, any other
/// appearance in danger's text colour.
///
/// [style] restyles it slot by slot (fill, foreground, edge, overlay, side,
/// shape, padding, minimumSize, textStyle, iconSize) over its appearance's
/// component theme (`Fluent2ThemeData.primaryButtonTheme` and its
/// siblings), then Fluent's own, moved by the theme's `density`.
///
/// ```dart
/// Fluent2Button(appearance: Fluent2ButtonAppearance.primary, icon: Fluent2Icon(Fluent2Icons.save), onPressed: save, child: Text('Save'))
/// ```
class Fluent2Button extends StatelessWidget {
  /// A button labelled [child] that calls [onPressed].
  const Fluent2Button({
    required this.child,
    required this.onPressed,
    this.appearance = Fluent2ButtonAppearance.secondary,
    this.size = Fluent2ButtonSize.medium,
    this.shape,
    this.icon,
    this.iconPosition = Fluent2IconPosition.before,
    this.expand = false,
    this.danger = false,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The text on its surface.
  final Widget child;

  /// {@template fluent2.onPressed}
  /// Called when it is pressed; null puts it out of use.
  /// {@endtemplate}
  final VoidCallback? onPressed;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// Fluent's `size`: how large it is drawn.
  final Fluent2ButtonSize size;

  /// Fluent's corners; null leaves them to [style], the theme and its
  /// shape scale, then [Fluent2ButtonShape.rounded].
  final Fluent2ButtonShape? shape;

  /// A glyph beside the text, on the side [iconPosition] says.
  final Widget? icon;

  /// Which side of the text [icon] stands on.
  final Fluent2IconPosition iconPosition;

  /// Stretch across the parent's width.
  final bool expand;

  /// Whether it loses something (Delete, Discard): a primary on danger's
  /// solid, any other appearance in danger's text colour. Out of use it wears the
  /// disabled greys as any button does.
  ///
  /// ```dart
  /// Fluent2Button(danger: true, onPressed: discard, child: Text('Discard'))
  /// ```
  final bool danger;

  /// What a screen reader says; null says [child].
  final String? semanticLabel;

  /// This button's own look, slot by slot, over its theme's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final look = Fluent2ButtonLook(
      context.fluent2Theme,
      touch: Fluent2Layout.padded(context),
      minTapTargetSize: Fluent2Layout.hitTargetOf(context),
      appearance: appearance,
      size: size,
      style: style,
      shape: shape,
      danger: danger,
    );
    final m = look.metrics;
    return fluent2OwnWidth(
      context,
      RawTapTargetPadding(
        minSize: look.tapArea(Fluent2Layout.minTapTargetOf(context)),
        child: Fluent2Pressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: onPressed,
          semanticLabel: semanticLabel ?? fluent2PlainText(child),
          radius: look.radius,
          shape: look.outlines,
          builder: (context, states) {
            return Fluent2Eased<Fluent2ButtonColors>(
              value: look.colors(states),
              lerp: Fluent2ButtonColors.lerp,
              builder: (context, face) {
                final words = fluent2CapCentred(
                  fluent2Text(
                    child,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: look.type(states, face.foreground),
                  ),
                );
                final glyph = icon == null
                    ? null
                    : fluent2IconSlot(
                        icon!,
                        size: look.glyph(states),
                        color: face.glyph,
                        active: fluent2IconActiveOn(states),
                      );
                return look.box(
                  states,
                  colors: face,
                  minWidth: m.minWidth,
                  // Filling, from 600 it stops at 320 (a cell's width still
                  // holds it).
                  width: expand
                      ? (fluent2Roomy(context)
                            ? fluent2ControlMax
                            : double.infinity)
                      : null,
                  padding: EdgeInsets.symmetric(horizontal: look.sidePadding),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: m.gap,
                    children: [
                      if (iconPosition == Fluent2IconPosition.before) ?glyph,
                      Flexible(child: words),
                      if (iconPosition == Fluent2IconPosition.after) ?glyph,
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(fluent2WidgetProperty('child', child))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(
        EnumProperty<Fluent2ButtonAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2ButtonAppearance.secondary,
        ),
      )
      ..add(
        EnumProperty<Fluent2ButtonSize>(
          'size',
          size,
          defaultValue: Fluent2ButtonSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2ButtonShape>('shape', shape, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<Fluent2IconPosition>(
          'iconPosition',
          iconPosition,
          defaultValue: Fluent2IconPosition.before,
        ),
      )
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(FlagProperty('danger', value: danger, ifTrue: 'danger'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Fluent 2's icon-only Button: one glyph in a square of the size's height
/// (24, 32, 40), on the [appearance]'s surface (subtle by default, as a
/// toolbar's and a bar's commands are), named by [semanticLabel] for a screen
/// reader. [filled] is the glyph worn while [selected] (a toggled
/// command, read as a button selected or not, as Flutter's
/// `IconButton(isSelected:)` is); its tap target is the base (Fluent's 24 under a finger and a pointer, unless an app raises it). [style]
/// restyles it over `Fluent2ThemeData.iconButtonTheme`, then its
/// appearance's button theme and the theme's knobs.
///
/// ```dart
/// Fluent2IconButton(Fluent2Icon(Fluent2Icons.moreHorizontal), semanticLabel: 'More options', onPressed: openMenu)
/// ```
class Fluent2IconButton extends StatelessWidget {
  /// An icon-only button showing [icon], read as [semanticLabel].
  const Fluent2IconButton(
    this.icon, {
    required this.semanticLabel,
    required this.onPressed,
    this.appearance = Fluent2ButtonAppearance.subtle,
    this.size = Fluent2ButtonSize.medium,
    this.shape,
    this.selected,
    this.filled,
    this.color,
    this.badge,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The glyph on its typeface.
  final Widget icon;

  /// What a screen reader says.
  final String semanticLabel;

  /// {@macro fluent2.onPressed}
  final VoidCallback? onPressed;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// Fluent's `size`: how large it is drawn.
  final Fluent2ButtonSize size;

  /// Fluent's corners; null leaves them to [style], the theme and its
  /// shape scale, then [Fluent2ButtonShape.rounded].
  final Fluent2ButtonShape? shape;

  /// This button's own look, slot by slot, over its theme's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  /// Set for a toggled command: on or off.
  final bool? selected;

  /// The glyph worn while [selected]; null wears [icon]'s filled twin.
  final Widget? filled;

  /// The glyph's colour, overriding the typeface's (a bar on a photograph).
  final Color? color;

  /// What rides the button's top end corner (a counter badge).
  final Widget? badge;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final look = Fluent2ButtonLook(
      context.fluent2Theme,
      touch: Fluent2Layout.padded(context),
      minTapTargetSize: Fluent2Layout.hitTargetOf(context),
      appearance: appearance,
      size: size,
      style: style,
      shape: shape,
      icon: true,
    );
    final on = selected ?? false;
    return fluent2OwnWidth(
      context,
      RawTapTargetPadding(
        minSize: look.tapArea(Fluent2Layout.minTapTargetOf(context)),
        child: Fluent2Pressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: onPressed,
          semanticLabel: semanticLabel,
          selected: selected,
          radius: look.radius,
          shape: look.outlines,
          builder: (context, states) {
            return Fluent2Eased<Fluent2ButtonColors>(
              value: look.colors(states, checked: on),
              lerp: Fluent2ButtonColors.lerp,
              builder: (context, face) {
                final box = look.box(
                  states,
                  colors: face,
                  // Square at its height, on Windows too: a glyph is its
                  // whole content, which WinUI's content width would take
                  // to nothing.
                  width:
                      Fluent2StyleOf(look.layers, states).minimumSize?.width ??
                      look.height,
                  child: fluent2IconSlot(
                    on ? (filled ?? icon) : icon,
                    size: look.glyph(states),
                    color: color ?? face.glyph,
                    active: on || fluent2IconActiveOn(states),
                  ),
                );
                final b = badge;
                if (b == null) return box;
                // The badge rides the face a pointer sees (32 at medium), its
                // corner by the glyph's, under a finger as with a pointer: the
                // floor's target round it is room, not face.
                final shown = Fluent2ButtonLook(
                  context.fluent2Theme,
                  appearance: appearance,
                  size: size,
                  style: style,
                  shape: shape,
                  icon: true,
                ).height;
                final room = math.max(0.0, (look.height - shown) / 2) - 2;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    box,
                    PositionedDirectional(top: room, end: room, child: b),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(fluent2WidgetProperty('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(
        EnumProperty<Fluent2ButtonAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2ButtonAppearance.subtle,
        ),
      )
      ..add(
        EnumProperty<Fluent2ButtonSize>(
          'size',
          size,
          defaultValue: Fluent2ButtonSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2ButtonShape>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(fluent2WidgetProperty('filled', filled, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Fluent 2's ToggleButton: a [Fluent2Button] that stays pressed while
/// [value], on the appearance's selected typeface, its glyph turning to
/// [checkedIcon]; a press asks [onChanged] for the other state. Read as
/// Flutter's `IconButton(isSelected:)` is: a button named [child], selected
/// while [value].
///
/// ```dart
/// Fluent2ToggleButton(value: bold, icon: Fluent2Icon(Fluent2Icons.edit), onChanged: (v) => setState(() => bold = v), child: Text('Bold'))
/// ```
class Fluent2ToggleButton extends StatelessWidget {
  /// A button labelled [child] that holds [value] on or off.
  const Fluent2ToggleButton({
    required this.child,
    required this.value,
    required this.onChanged,
    this.appearance = Fluent2ButtonAppearance.secondary,
    this.size = Fluent2ButtonSize.medium,
    this.shape,
    this.icon,
    this.checkedIcon,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The text on its surface.
  final Widget child;

  /// Whether it is on (drawn in the brand fill).
  final bool value;

  /// {@template fluent2.onChanged}
  /// Called with the new value when the user changes it; null puts it out of
  /// use.
  /// {@endtemplate}
  final ValueChanged<bool>? onChanged;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// Fluent's `size`: how large it is drawn.
  final Fluent2ButtonSize size;

  /// Fluent's corners; null leaves them to [style], the theme and its
  /// shape scale, then [Fluent2ButtonShape.rounded].
  final Fluent2ButtonShape? shape;

  /// The glyph before [child]; null shows none.
  final Widget? icon;

  /// The glyph worn while [checked]; null wears [icon]'s filled twin.
  final Widget? checkedIcon;

  /// This button's own look, slot by slot, over its appearance's theme;
  /// [WidgetState.selected] while [value].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final look = Fluent2ButtonLook(
      context.fluent2Theme,
      touch: Fluent2Layout.padded(context),
      minTapTargetSize: Fluent2Layout.hitTargetOf(context),
      appearance: appearance,
      size: size,
      style: style,
      shape: shape,
    );
    final m = look.metrics;
    final change = onChanged;
    return fluent2OwnWidth(
      context,
      RawTapTargetPadding(
        minSize: look.tapArea(Fluent2Layout.minTapTargetOf(context)),
        child: Fluent2Pressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: change == null ? null : () => change(!value),
          semanticLabel: fluent2PlainText(child),
          selected: value,
          radius: look.radius,
          shape: look.outlines,
          builder: (context, states) {
            return Fluent2Eased<Fluent2ButtonColors>(
              value: look.colors(states, checked: value),
              lerp: Fluent2ButtonColors.lerp,
              builder: (context, face) {
                final glyph = icon == null
                    ? null
                    : fluent2IconSlot(
                        value ? (checkedIcon ?? icon!) : icon!,
                        size: look.glyph(states),
                        color: face.glyph,
                        active: value || fluent2IconActiveOn(states),
                      );
                return look.box(
                  states,
                  colors: face,
                  minWidth: m.minWidth,
                  padding: EdgeInsets.symmetric(horizontal: look.sidePadding),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: m.gap,
                    children: [
                      ?glyph,
                      Flexible(
                        child: fluent2CapCentred(
                          fluent2Text(
                            child,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: look.type(states, face.foreground),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(fluent2WidgetProperty('child', child))
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(
        EnumProperty<Fluent2ButtonAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2ButtonAppearance.secondary,
        ),
      )
      ..add(
        EnumProperty<Fluent2ButtonSize>(
          'size',
          size,
          defaultValue: Fluent2ButtonSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2ButtonShape>('shape', shape, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(
        fluent2WidgetProperty('checkedIcon', checkedIcon, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Fluent 2's CompoundButton: a 40 glyph before two lines, the [child] in
/// body1Strong over its [secondary] line in caption1, 14 over and under
/// and 12 at the sides; for a choice that needs its consequence said
/// ("Join now / With camera and mic on"). [style] restyles it over its
/// appearance's button theme and the theme's knobs.
///
/// ```dart
/// Fluent2CompoundButton(secondary: Text('With camera and mic on'), icon: Fluent2Icon(Fluent2Icons.video), appearance: Fluent2ButtonAppearance.primary, onPressed: join, child: Text('Join now'))
/// ```
class Fluent2CompoundButton extends StatelessWidget {
  /// A button with [child] over the quieter [secondary] line.
  const Fluent2CompoundButton({
    required this.child,
    required this.secondary,
    required this.onPressed,
    this.icon,
    this.appearance = Fluent2ButtonAppearance.secondary,
    this.expand = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The main words.
  final Widget child;

  /// The quieter line under [child].
  final Widget secondary;

  /// {@macro fluent2.onPressed}
  final VoidCallback? onPressed;

  /// The glyph before the text; null shows none.
  final Widget? icon;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// Whether it fills its row's width.
  final bool expand;

  /// This button's own look, slot by slot, over its theme's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final look = Fluent2ButtonLook(
      t,
      touch: Fluent2Layout.padded(context),
      minTapTargetSize: Fluent2Layout.hitTargetOf(context),
      appearance: appearance,
      size: Fluent2ButtonSize.medium,
      style: style,
    );
    // Fluent's medium CompoundButton: 14 12 16 12 inside its 1 stroke, a 40
    // glyph 12 before the words.
    final room =
        t.density.padding(_compoundInsets) + EdgeInsets.all(t.strokes.thin);
    return fluent2OwnWidth(
      context,
      Fluent2Pressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        semanticLabel: [
          ?fluent2PlainText(child),
          ?fluent2PlainText(secondary),
        ].join(', '),
        radius: look.radius,
        shape: look.outlines,
        builder: (context, states) {
          final press = states.press;
          return Fluent2Eased<Fluent2ButtonColors>(
            value: look.colors(states),
            lerp: Fluent2ButtonColors.lerp,
            builder: (context, face) {
              final quiet = appearance == Fluent2ButtonAppearance.primary
                  ? face.foreground
                  : press == Fluent2Press.disabled
                  ? face.foreground
                  : t.colors.neutralForeground2;
              // Fluent's secondary content: caption1 on a line as tall as its
              // type (`lineHeight: 100%`).
              final words = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  fluent2Text(child, style: look.type(states, face.foreground)),
                  fluent2Text(
                    secondary,
                    style: t.caption1.copyWith(height: 1).c(quiet),
                  ),
                ],
              );
              return look.box(
                states,
                colors: face,
                width: expand
                    ? (fluent2Roomy(context)
                          ? fluent2ControlMax
                          : double.infinity)
                    : null,
                padding: room,
                child: Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  spacing: t.spacing.m,
                  children: [
                    if (icon != null)
                      fluent2IconSlot(
                        icon!,
                        size: 40,
                        color: face.glyph,
                        active: fluent2IconActiveOn(states),
                      ),
                    if (expand)
                      Expanded(child: words)
                    else
                      Flexible(child: words),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(fluent2WidgetProperty('child', child))
      ..add(fluent2WidgetProperty('secondary', secondary))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<Fluent2ButtonAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2ButtonAppearance.secondary,
        ),
      )
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Fluent 2's MenuButton: a [Fluent2Button] whose words end in the down
/// chevron, saying it opens a menu; [onPressed] opens it (a [Fluent2Menu]).
///
/// ```dart
/// Fluent2MenuButton(icon: Fluent2Icon(Fluent2Icons.arrowSort), onPressed: () => Fluent2Menu.show(context, items: sorts), child: Text('Sort'))
/// ```
class Fluent2MenuButton extends StatelessWidget {
  /// A button labelled [child] with a chevron that opens a menu.
  const Fluent2MenuButton({
    required this.child,
    required this.onPressed,
    this.appearance = Fluent2ButtonAppearance.secondary,
    this.size = Fluent2ButtonSize.medium,
    this.icon,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The text on its surface.
  final Widget child;

  /// {@macro fluent2.onPressed}
  final VoidCallback? onPressed;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// Fluent's `size`: how large it is drawn.
  final Fluent2ButtonSize size;

  /// The glyph before [child]; null shows none.
  final Widget? icon;

  /// This button's own look, slot by slot, over its appearance's theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final look = Fluent2ButtonLook(
      context.fluent2Theme,
      touch: Fluent2Layout.padded(context),
      minTapTargetSize: Fluent2Layout.hitTargetOf(context),
      appearance: appearance,
      size: size,
      style: style,
    );
    final m = look.metrics;
    return fluent2OwnWidth(
      context,
      RawTapTargetPadding(
        minSize: look.tapArea(Fluent2Layout.minTapTargetOf(context)),
        child: Fluent2Pressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: onPressed,
          semanticLabel: fluent2PlainText(child),
          hint: Fluent2Localizations.of(context).opensMenu,
          radius: look.radius,
          shape: look.outlines,
          builder: (context, states) {
            return Fluent2Eased<Fluent2ButtonColors>(
              value: look.colors(states),
              lerp: Fluent2ButtonColors.lerp,
              builder: (context, face) {
                return look.box(
                  states,
                  colors: face,
                  padding: EdgeInsets.symmetric(horizontal: look.sidePadding),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        fluent2IconSlot(
                          icon!,
                          size: look.glyph(states),
                          color: face.glyph,
                          active: fluent2IconActiveOn(states),
                        ),
                        SizedBox(width: m.gap),
                      ],
                      Flexible(
                        child: fluent2CapCentred(
                          fluent2Text(
                            child,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: look.type(states, face.foreground),
                          ),
                        ),
                      ),
                      const SizedBox(width: Fluent2Spacing.xs),
                      Icon(
                        m.chevron > 12
                            ? Fluent2Icons.chevronDown16
                            : Fluent2Icons.chevronDown12,
                        size: m.chevron,
                        color: face.glyph,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(fluent2WidgetProperty('child', child))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(
        EnumProperty<Fluent2ButtonAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2ButtonAppearance.secondary,
        ),
      )
      ..add(
        EnumProperty<Fluent2ButtonSize>(
          'size',
          size,
          defaultValue: Fluent2ButtonSize.medium,
        ),
      )
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// One of a [Fluent2SplitButton]'s other choices: its [label] (and [icon])
/// on a menu row, [onPressed] run when it is chosen; a null [onPressed]
/// draws the row in the disabled text colour and passes it over.
///
/// ```dart
/// Fluent2SplitAction('Reply', onPressed: reply, icon: Fluent2Icon(Fluent2Icons.arrowReply))
/// ```
@immutable
class Fluent2SplitAction {
  /// A choice labelled [label] that calls [onPressed].
  const Fluent2SplitAction(
    this.label, {
    this.labelWidget,
    required this.onPressed,
    this.icon,
  });

  /// The menu row's words.
  final String label;

  /// [label] as a widget of the app's own, drawn in its place; [label]
  /// still names it (for a screen reader, search and type-ahead).
  final Widget? labelWidget;

  /// Called when the choice is picked; null disables it.
  final VoidCallback? onPressed;

  /// The menu row's glyph; null shows none.
  final Widget? icon;
}

/// Fluent 2's SplitButton: the act ([child], [onPressed]) and, joined to it
/// past a hairline, the chevron that opens a menu of its other choices
/// ([actions]) under its end. Two tap targets, two buttons to a screen
/// reader ("[child]", "More options for [child]", which says whether its
/// menu is open); Down on either half opens the menu, the arrows walk it,
/// Escape closes it and gives focus back. One row of the open menu is
/// current: opened by a key, its first in the focus ring; by a pointer,
/// none until the pointer or a key moves. The behaviour is the shared
/// RawSplitButton; Fluent 2 paints both halves and the menu.
///
/// ```dart
/// Fluent2SplitButton(icon: Fluent2Icon(Fluent2Icons.arrowReply), appearance: Fluent2ButtonAppearance.primary, onPressed: reply, actions: [Fluent2SplitAction('Reply all', onPressed: replyAll), Fluent2SplitAction('Forward', onPressed: forward)], child: Text('Reply'))
/// ```
class Fluent2SplitButton extends StatelessWidget {
  /// A button labelled [child] beside a chevron that opens its other choices.
  const Fluent2SplitButton({
    required this.child,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.appearance = Fluent2ButtonAppearance.secondary,
    this.size = Fluent2ButtonSize.medium,
    this.icon,
    this.style,
    super.key,
  });

  /// The main act's words.
  final Widget child;

  /// The main act; null draws that half disabled.
  final VoidCallback? onPressed;

  /// The menu's choices; none draws the chevron half disabled.
  final List<Fluent2SplitAction> actions;

  /// What a screen reader calls the chevron half; null:
  /// [Fluent2Localizations.moreOptionsFor] the child.
  final String? menuLabel;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// Fluent's `size`: how large it is drawn.
  final Fluent2ButtonSize size;

  /// The glyph before [child]; null shows none.
  final Widget? icon;

  /// Both halves' own look, slot by slot, over the appearance's theme. A
  /// styled shape lends the halves its corner radius: the act takes the
  /// start corners, the chevron the end ones.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    // Its menu opens a frame after the key or click that opens it: which
    // hand moved last says whether its first row lights.
    fluent2WatchInput();
    final t = context.fluent2Theme;
    final look = Fluent2ButtonLook(
      t,
      touch: Fluent2Layout.padded(context),
      minTapTargetSize: Fluent2Layout.hitTargetOf(context),
      appearance: appearance,
      size: size,
      style: style,
    );
    final m = look.metrics;
    final h = look.height;
    final divider = appearance == Fluent2ButtonAppearance.primary
        ? t.colors.neutralStrokeOnBrand
        : t.colors.neutralStroke1;
    final words = Fluent2Localizations.of(context);
    final direction = Directionality.of(context);
    Radius corner(Set<WidgetState> states) => Radius.circular(
      fluent2CornerOf(look.outline(states), h, t.radiusMedium),
    );
    // A style's corners: the act takes the start ones, the chevron the end
    // ones; where the halves meet stays square.
    BorderRadius half(Set<WidgetState> states, {required bool start}) {
      final held = look.partCorners(states);
      final BorderRadiusDirectional radii = held == null
          ? start
                ? BorderRadiusDirectional.horizontal(start: corner(states))
                : BorderRadiusDirectional.horizontal(end: corner(states))
          : fluent2CornerRadii(
              t,
              held,
              h,
              topStart: start,
              bottomStart: start,
              topEnd: !start,
              bottomEnd: !start,
            );
      return radii.resolve(direction);
    }

    // The halves keep the button's own height. Under a finger each half is
    // its own target: it stands the floor tall round its face, and each
    // face is at least the floor wide, so the halves still meet at the
    // divider.
    final touch = Fluent2Layout.padded(context);
    final least = touch ? Fluent2Layout.hitTargetOf(context) : 0.0;
    Widget ring(Widget face, Set<WidgetState> states, {required bool start}) =>
        !states.focused
        ? face
        : Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              face,
              Positioned.fill(
                child: IgnorePointer(
                  child: look.partCorners(states) == null
                      ? Fluent2FocusRing(radius: corner(states).x)
                      : Fluent2FocusRing(
                          shape: RoundedRectangleBorder(
                            borderRadius: half(states, start: start),
                          ),
                        ),
                ),
              ),
            ],
          );
    Widget main(Set<WidgetState> states) {
      return Fluent2Eased<Fluent2ButtonColors>(
        value: look.colors(states),
        lerp: Fluent2ButtonColors.lerp,
        builder: (context, face) {
          final stroke = look.side(states, face);
          // Fluent's act is a button whose end stroke is the divider: here the
          // hairline after it.
          return ring(
            Fluent2ButtonBox(
              colors: face,
              radius: half(states, start: true),
              height: h,
              minWidth: math.max(
                least,
                look.minWidth(states, m.minWidth - t.strokes.thin),
              ),
              border: BorderDirectional(
                top: stroke,
                bottom: stroke,
                start: stroke,
              ),
              padding: look.padding(
                states,
                EdgeInsetsDirectional.only(
                  start: look.sidePadding,
                  end: look.sidePadding - t.strokes.thin,
                ),
                Directionality.of(context),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: m.gap,
                children: [
                  if (icon != null)
                    fluent2IconSlot(
                      icon!,
                      size: look.glyph(states),
                      color: face.glyph,
                      active: fluent2IconActiveOn(states),
                    ),
                  fluent2CapCentred(
                    fluent2Text(
                      child,
                      maxLines: 1,
                      style: look.type(states, face.foreground),
                    ),
                  ),
                ],
              ),
            ),
            states,
            start: true,
          );
        },
      );
    }

    Widget toggle(Set<WidgetState> states, bool open) {
      // While its menu is open the chevron half holds its pressed face.
      final held = open && states.press != Fluent2Press.disabled
          ? {...states, WidgetState.pressed}
          : states;
      return Fluent2Eased<Fluent2ButtonColors>(
        value: look.colors(held),
        lerp: Fluent2ButtonColors.lerp,
        builder: (context, face) {
          final stroke = look.side(held, face);
          // Fluent's menu part: a glyph-only button's room (1, 5, 7) round the
          // chevron, its stroke at the end only, at least 24 wide.
          return ring(
            Fluent2ButtonBox(
              colors: face,
              radius: half(held, start: false),
              height: h,
              width: math.max(
                math.max(24, least),
                2 * ((h - m.glyph) / 2 - t.strokes.thin) +
                    m.chevron +
                    t.strokes.thin,
              ),
              border: BorderDirectional(
                top: stroke,
                bottom: stroke,
                end: stroke,
              ),
              child: Icon(
                m.chevron > 12
                    ? Fluent2Icons.chevronDown16
                    : Fluent2Icons.chevronDown12,
                size: m.chevron,
                color: face.glyph,
              ),
            ),
            states,
            start: false,
          );
        },
      );
    }

    return fluent2OwnWidth(
      context,
      RawSplitButton(
        label: fluent2PlainText(child) ?? '',
        onPressed: onPressed,
        menuLabel:
            menuLabel ?? words.moreOptionsFor(fluent2PlainText(child) ?? ''),
        minimumSize: Size(0, least),
        actions: [
          for (final a in actions)
            RawSplitAction(label: a.label, onPressed: a.onPressed, data: a),
        ],
        buttonBuilder: (context, details) => details.part == RawSplitPart.main
            ? main(details.states)
            : toggle(details.states, details.isOpen),
        layoutBuilder: (context, main, toggle) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            main,
            SizedBox(
              width: t.strokes.thin,
              height: h,
              child: ColoredBox(color: divider),
            ),
            toggle,
          ],
        ),
        itemBuilder: (context, action, states) => Fluent2MenuRowSurface(
          content: (action.data as Fluent2SplitAction?)?.labelWidget,
          label: action.label,
          icon: (action.data as Fluent2SplitAction?)?.icon,
          states: {
            ...states,
            if (action.onPressed == null) WidgetState.disabled,
          },
          ring: true,
        ),
        surfaceBuilder: (context, info, items) =>
            Fluent2MenuSurface(info: info, items: items),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(fluent2WidgetProperty('child', child))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(IterableProperty<Fluent2SplitAction>('actions', actions))
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null))
      ..add(
        EnumProperty<Fluent2ButtonAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2ButtonAppearance.secondary,
        ),
      )
      ..add(
        EnumProperty<Fluent2ButtonSize>(
          'size',
          size,
          defaultValue: Fluent2ButtonSize.medium,
        ),
      )
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
