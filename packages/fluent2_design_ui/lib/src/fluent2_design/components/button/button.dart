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
import '../../parts/footer_band.dart';
import '../../parts/label_room.dart';
import '../../parts/measure.dart';
import '../../parts/mobile.dart';
import '../../parts/menu_lead.dart';
import '../../parts/menu_surface.dart';
import '../../parts/sizes.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../parts/words_room.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../menu/menu.dart';
import '../pressable/pressable.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';
import '../../parts/subtle.dart';
import '../pressable/cursor.dart';

/// The padding of a compound button; a little more below, so that both lines
/// are centred on the icon.
const EdgeInsets _compoundInsets = EdgeInsets.fromLTRB(12, 14, 12, 16);

/// Whether an icon is before or after the label.
enum Fluent2IconPosition {
  /// Before the label.
  before,

  /// After the label, as for "Next".
  after,
}

/// How strongly a button stands out.
enum Fluent2ButtonAppearance {
  /// A neutral background with a border, the default.
  secondary,

  /// The brand colour, for the main action. Use one per page.
  primary,

  /// A border without a background.
  outline,

  /// No background until it is hovered.
  subtle,

  /// Never a background; its label turns to the brand colour when hovered.
  transparent,
}

/// A button's size.
enum Fluent2ButtonSize {
  /// 24 tall; 28 on a phone.
  small,

  /// 32 tall; on a phone 40 with iOS and 36 with Android.
  medium,

  /// 40 tall; on a phone 52 with iOS and 48 with Android.
  large,
}

/// A button's corners.
enum Fluent2ButtonShape {
  /// The theme's corners, 4 by default. On a phone with iOS 8, and 12 for a
  /// large button.
  rounded,

  /// Fully round ends; a circle for an icon button.
  circular,

  /// Square corners.
  square,
}

/// The colours of a button in one state.
@immutable
final class Fluent2ButtonColors with Diagnosticable {
  /// The four colours.
  const Fluent2ButtonColors({
    required this.fill,
    required this.stroke,
    required this.foreground,
    required this.glyph,
  });

  /// The background.
  final Color fill;

  /// The border.
  final Color stroke;

  /// The label.
  final Color foreground;

  /// The icon.
  final Color glyph;

  /// Between [a] and [b], for the animation from one state to the next.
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

  /// The colours of [appearance] in the state [press]. [checked] is for a
  /// toggle button that is on, [danger] for a destructive action.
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
        stroke:
            fluent2OnMobile(t) && appearance == Fluent2ButtonAppearance.outline
            ? t.danger
            : own.stroke,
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
    // On a phone the outline button and the one without a background are in
    // the brand colour.
    if (fluent2OnMobile(t) &&
        (appearance == Fluent2ButtonAppearance.outline ||
            appearance == Fluent2ButtonAppearance.subtle)) {
      final ink = press.pick(
        c.compoundBrandForeground1,
        c.compoundBrandForeground1Hover,
        c.compoundBrandForeground1Pressed,
      );
      return Fluent2ButtonColors(
        fill: checked
            ? fluent2SubtleStep(t, c.subtleBackgroundSelected)
            : press.pick(
                c.subtleBackground,
                fluent2SubtleStep(t, c.subtleBackgroundHover),
                fluent2SubtleStep(t, c.subtleBackgroundPressed),
              ),
        stroke: appearance == Fluent2ButtonAppearance.outline
            ? press.pick(
                c.brandStroke1,
                c.compoundBrandStrokeHover,
                c.compoundBrandStrokePressed,
              )
            : c.transparentStroke,
        foreground: ink,
        glyph: ink,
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
              ? fluent2SubtleStep(t, c.subtleBackgroundSelected)
              : press.pick(
                  c.subtleBackground,
                  fluent2SubtleStep(t, c.subtleBackgroundHover),
                  fluent2SubtleStep(t, c.subtleBackgroundPressed),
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

  /// The appearances that Windows 11 has too. The others look the same in both
  /// versions.
  static const Set<Fluent2ButtonAppearance> _windowsKinds = {
    Fluent2ButtonAppearance.primary,
    Fluent2ButtonAppearance.secondary,
    Fluent2ButtonAppearance.subtle,
  };

  /// The colours of the Windows version.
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

/// The measures of a button size.
@immutable
final class Fluent2ButtonMetrics {
  const Fluent2ButtonMetrics._(
    this.height,
    this.side,
    this.minWidth,
    this.glyph,
    this.gap,
  );

  /// The height.
  final double height;

  /// The space at each side of the content.
  final double side;

  /// The least width of a button with a label.
  final double minWidth;

  /// The icon's size.
  final double glyph;

  /// The space between the icon and the label.
  final double gap;

  /// [side] with the border's width.
  double get sidePadding => side + Fluent2Stroke.thin;

  /// The space around the icon of an icon button.
  double get iconOnlyPadding => (height - glyph) / 2;

  /// The size of a menu button's chevron.
  double get chevron => height > 32 ? 16 : 12;

  /// The measures of [size] in [theme]; the web's when that is null.
  static Fluent2ButtonMetrics of(
    Fluent2ButtonSize size, [
    Fluent2ThemeData? theme,
  ]) {
    if (theme != null && fluent2OnMobile(theme)) {
      // `minContainerHeight` and `horizontalPadding` of ButtonTokenSet.swift;
      // `fixedHeight` and `padding` of ButtonTokens.kt. iOS's kit leaves the
      // icon's size to the app: Android's. Neither has a least width.
      final apple = theme.onApple;
      return switch (size) {
        Fluent2ButtonSize.small => const Fluent2ButtonMetrics._(
          28,
          8,
          0,
          16,
          4,
        ),
        Fluent2ButtonSize.medium =>
          apple
              ? const Fluent2ButtonMetrics._(40, 12, 0, 20, 8)
              : const Fluent2ButtonMetrics._(36, 12, 0, 20, 8),
        Fluent2ButtonSize.large =>
          apple
              ? const Fluent2ButtonMetrics._(52, 20, 0, 20, 8)
              : const Fluent2ButtonMetrics._(48, 20, 0, 20, 8),
      };
    }
    return switch (size) {
      Fluent2ButtonSize.small => const Fluent2ButtonMetrics._(24, 8, 64, 20, 4),
      Fluent2ButtonSize.medium => const Fluent2ButtonMetrics._(
        32,
        12,
        96,
        20,
        6,
      ),
      Fluent2ButtonSize.large => const Fluent2ButtonMetrics._(
        40,
        16,
        96,
        24,
        6,
      ),
    };
  }

  /// The label's text style at [size].
  static TextStyle typeOf(Fluent2ThemeData t, Fluent2ButtonSize size) =>
      switch (size) {
        Fluent2ButtonSize.small || Fluent2ButtonSize.medium
            when fluent2OnMobile(t) =>
          Fluent2Mobile.pick(t, t.caption1Strong, Fluent2Mobile.body2(t, 500)),
        Fluent2ButtonSize.small => t.caption1,
        // On Windows a button's words are regular (`Button`'s FontWeight
        // Normal at `ControlContentThemeFontSize`, 14).
        Fluent2ButtonSize.medium when fluent2OnWindows(t) => t.body1,
        Fluent2ButtonSize.medium => t.body1Strong,
        Fluent2ButtonSize.large when fluent2OnWindows(t) => t.body2,
        Fluent2ButtonSize.large => t.subtitle2,
      };

  /// Where the corners of a rounded button of [size] are on the corner scale.
  @internal
  static RawCorner stepOf(Fluent2ThemeData t, Fluent2ButtonSize size) =>
      !fluent2OnMobile(t)
      ? RawCorner.small
      : t.onApple
      ? (size == Fluent2ButtonSize.large
            ? RawCorner.extraLarge
            : RawCorner.large)
      // ButtonTokens.kt; Microsoft's pictures show about 8 for a large one.
      : (size == Fluent2ButtonSize.small ? RawCorner.large : RawCorner.small);

  /// The corner radius of [shape] at [height] in [theme]; Fluent's own when
  /// that is null. [size] is for a phone's, which aren't all the same.
  static double radiusOf(
    Fluent2ButtonShape shape,
    double height, [
    Fluent2ThemeData? theme,
    Fluent2ButtonSize size = Fluent2ButtonSize.medium,
  ]) {
    final c =
        (theme?.shapeScheme ?? Fluent2ThemeData.defaultShapeScheme).corners;
    return switch (shape) {
      Fluent2ButtonShape.rounded =>
        theme == null ? c.small : c.radius(stepOf(theme, size)),
      Fluent2ButtonShape.circular => fluent2RoundEnd(c, height),
      Fluent2ButtonShape.square => Fluent2Radius.none,
    };
  }
}

/// The surface of a button, with [child] in its centre.
class Fluent2ButtonBox extends StatelessWidget {
  /// A surface in [colors].
  const Fluent2ButtonBox({
    required this.colors,
    required this.radius,
    required this.height,
    required this.child,
    this.minWidth = 0,
    this.padding = EdgeInsets.zero,
    this.width,
    this.border,
    this.side,
    this.shape,
    this.elevationBorder,
    super.key,
  });

  /// The two-tone border of a Windows button; null draws [side].
  final CustomPainter? elevationBorder;

  /// The colours.
  final Fluent2ButtonColors colors;

  /// The corners.
  final BorderRadiusGeometry radius;

  /// The least height.
  final double height;

  /// The least width.
  final double minWidth;

  /// A fixed width; when null, the width of [child].
  final double? width;

  /// The space between the edge and [child].
  final EdgeInsetsGeometry padding;

  /// A border on some sides only, for a split button; null draws [side] all
  /// round.
  final BoxBorder? border;

  /// The border all round; when null, 1 wide in the border colour of [colors].
  final BorderSide? side;

  /// The outline; it wins over [radius].
  final OutlinedBorder? shape;

  /// The content.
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

/// The theme's style for [appearance].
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

/// Works out how a button looks: from its own style, then the theme's, then
/// Fluent's own at the theme's density.
@immutable
final class Fluent2ButtonLook {
  /// How a button of [appearance] and [size] looks.
  const Fluent2ButtonLook(
    this.t, {
    required this.appearance,
    required this.size,
    this.style,
    this.shape,
    this.icon = false,
    this.touch = false,
    double? minTapTargetSize,
    this.growth = 0,
    this.danger = false,
  }) : minTapTargetSize = minTapTargetSize ?? 24;

  /// The theme.
  final Fluent2ThemeData t;

  /// The button's appearance.
  final Fluent2ButtonAppearance appearance;

  /// The button's size.
  final Fluent2ButtonSize size;

  /// The button's own style.
  final Fluent2Style? style;

  /// The button's own corners; when null, the style's, the theme's, or else
  /// rounded.
  final Fluent2ButtonShape? shape;

  /// Whether it is an icon button, which uses
  /// [Fluent2ThemeData.iconButtonTheme] first.
  final bool icon;

  /// Whether it is on a touch platform, where it is at least [minTapTargetSize]
  /// tall.
  final bool touch;

  /// The least height on a touch platform, 24 unless the app raises it.
  final double minTapTargetSize;

  /// How much taller it is with large text; 0 for an icon button.
  final double growth;

  /// Whether the action is destructive.
  final bool danger;

  /// Fluent's measures for [size].
  Fluent2ButtonMetrics get metrics => Fluent2ButtonMetrics.of(size, t);

  List<Fluent2Style?> get _themes => [
    if (icon) t.iconButtonTheme,
    fluent2ButtonThemeOf(t, appearance),
  ];

  /// All styles, the strongest first.
  List<Fluent2Style?> get layers => [style, ..._themes];

  /// The outline a style asks for, or null for Fluent's own ([radius]). The
  /// theme's counts only without a [shape].
  OutlinedBorder? outline(Set<WidgetState> states) {
    final own = Fluent2StyleOf([style], states).outline(t, step);
    if (own != null || shape != null) return own;
    return Fluent2StyleOf(_themes, states).outline(t, step);
  }

  /// The corners a style asks for, or null. The theme's count only without a
  /// [shape].
  RawCorners? partCorners(Set<WidgetState> states) {
    final mine = Fluent2StyleOf([style], states);
    if (mine.shape != null) return null;
    final own = mine.partCorners(t, step);
    if (own != null || shape != null) return own;
    return Fluent2StyleOf(_themes, states).partCorners(t, step);
  }

  /// Where the button's own corners are on the corner scale.
  RawCorner get step => switch (shape ?? Fluent2ButtonShape.rounded) {
    Fluent2ButtonShape.rounded => Fluent2ButtonMetrics.stepOf(t, size),
    Fluent2ButtonShape.circular => RawCorner.full,
    Fluent2ButtonShape.square => RawCorner.none,
  };

  /// [outline] for every state.
  WidgetStateProperty<OutlinedBorder?> get outlines =>
      WidgetStateProperty.resolveWith(outline);

  /// The height: the style's, or else Fluent's at the theme's density, at least
  /// 20.
  double get height {
    final look = Fluent2StyleOf(layers, const {});
    final fixed = look.fixedSize?.height;
    if (fixed != null && fixed.isFinite) return fixed;
    final own =
        look.minimumSize?.height ?? t.density.height(metrics.height, least: 20);
    final drawn = (touch ? math.max(own, minTapTargetSize) : own) + growth;
    final most = look.maximumSize?.height;
    return most != null && most < drawn ? most : drawn;
  }

  /// The tap area: [minimum], or the style's `tapTargetSize` where that is
  /// larger.
  Size tapArea(Size minimum) {
    final asked = Fluent2StyleOf(layers, const {}).tapTargetSize;
    if (asked == null) return minimum;
    return Size(
      math.max(minimum.width, asked.width),
      math.max(minimum.height, asked.height),
    );
  }

  /// The corner radius of [shape] at [height].
  double get radius => Fluent2ButtonMetrics.radiusOf(
    shape ?? Fluent2ButtonShape.rounded,
    height,
    t,
    size,
  );

  /// The space at each side at the theme's density.
  double get sidePadding => math.max(
    t.spacing.xs,
    (_windows && size == Fluent2ButtonSize.medium
            ? Fluent2WinMetrics.buttonPadding.left + t.strokes.thin
            : metrics.sidePadding) +
        t.density.paddingDelta,
  );

  bool get _windows => fluent2OnWindows(t);

  /// The colours in [states], with the style's over Fluent's own. [checked] is
  /// for a toggle button that is on.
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

  /// The border in [states].
  BorderSide side(Set<WidgetState> states, Fluent2ButtonColors colors) {
    final look = Fluent2StyleOf(layers, states);
    final side = look.side;
    if (side != null && fluent2KeepsBorder(look)) {
      return side.copyWith(color: colors.stroke);
    }
    return side ??
        BorderSide(
          color: colors.stroke,
          // Without a fill of its own, its line says that it is on. On a phone
          // it has one.
          width:
              appearance == Fluent2ButtonAppearance.outline &&
                  states.contains(WidgetState.selected) &&
                  !fluent2OnMobile(t)
              ? t.strokes.thicker
              : t.strokes.thin,
        );
  }

  /// The least width: the style's, or else [fallback]; none on Windows.
  double minWidth(Set<WidgetState> states, double fallback) =>
      Fluent2StyleOf(layers, states).minimumSize?.width ??
      (_windows && _windowsFace ? 0 : fallback);

  /// Whether it follows Windows 11.
  bool get _windowsFace =>
      !danger && Fluent2ButtonColors._windowsKinds.contains(appearance);

  /// The two-tone border of a Windows button, or null where a style sets a
  /// border or a shape.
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

  /// The padding in [states]: the style's, or else [fallback].
  EdgeInsetsGeometry padding(
    Set<WidgetState> states,
    EdgeInsetsGeometry fallback,
    TextDirection direction,
  ) => Fluent2StyleOf(layers, states).padding(direction) ?? fallback;

  /// The label's text style in [states] and [color].
  TextStyle type(Set<WidgetState> states, Color color) =>
      Fluent2ButtonMetrics.typeOf(
        t,
        size,
      ).merge(Fluent2StyleOf(layers, states).textStyle).c(color);

  /// [child] as the label. Text that is too long takes a second line, and the
  /// button grows.
  Widget words(
    BuildContext context,
    Set<WidgetState> states,
    Color color,
    Widget child,
  ) {
    final own = Fluent2StyleOf(layers, states);
    final style = type(states, color);
    final room = Fluent2LabelRoom(context, style);
    return Fluent2WordsRoom(
      room: child is Text && own.padding(Directionality.of(context)) == null
          ? room.spare(height)
          : 0,
      line: room.line,
      lines: switch (child) {
        Text(:final maxLines?) => maxLines,
        _ => room.lines,
      },
      child: fluent2CapCentred(
        fluent2Text(
          child,
          maxLines: room.lines,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: style,
        ),
      ),
    );
  }

  /// The icon's size in [states].
  double glyph(Set<WidgetState> states) =>
      Fluent2StyleOf(layers, states).iconSize ?? metrics.glyph;

  /// The button's surface with [child] inside, for [states].
  Widget box(
    Set<WidgetState> states, {
    required Fluent2ButtonColors colors,
    required Widget child,
    double? minWidth,
    double? width,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) {
    return AnimatedFluent2Shape(
      shape: outline(states),
      builder: (context, drawn) => fluent2Sized(
        Fluent2StyleOf(layers, states),
        Fluent2ButtonBox(
          colors: colors,
          radius: BorderRadius.circular(radius),
          shape: drawn,
          elevationBorder: _rim(states, drawn),
          side: side(states, colors),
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

/// Makes the buttons inside as wide as their space, as at the bottom of a
/// phone's sheet. To widen one button, use its `expand`.
class Fluent2ActsFill extends InheritedWidget {
  /// Makes the buttons in [child] as wide as their space.
  const Fluent2ActsFill({super.key, required super.child});

  /// Whether a button here fills its space.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2ActsFill>() != null;

  @override
  bool updateShouldNotify(Fluent2ActsFill oldWidget) => false;
}

/// Gives [button] its own width, at the start, or at the end in a page's
/// footer. In a [Fluent2ActsFill] it fills the width.
Widget fluent2OwnWidth(BuildContext context, Widget button) =>
    Fluent2ActsFill.of(context)
    ? button
    : _OwnWidth(
        alignment: Fluent2FooterBand.around(context)
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: button,
      );

class _OwnWidth extends Align {
  const _OwnWidth({required super.alignment, required super.child})
    : super(widthFactor: 1, heightFactor: 1);

  @override
  RenderPositionedBox createRenderObject(BuildContext context) =>
      _RenderOwnWidth(
        alignment: alignment,
        widthFactor: widthFactor,
        heightFactor: heightFactor,
        textDirection: Directionality.maybeOf(context),
      );
}

/// Lets taps through to the button where its tap area is larger than this box.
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

/// A button with a label and optionally an [icon]. A null [onPressed] disables
/// it.
///
/// Use [Fluent2ButtonAppearance.primary] for the one main action on a page.
///
/// ```dart
/// Fluent2Button(appearance: Fluent2ButtonAppearance.primary, icon: Fluent2Icon(Fluent2Icons.save), onPressed: save, child: Text('Save'))
/// ```
class Fluent2Button extends StatelessWidget {
  /// A button with [child] as its label.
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

  /// The label. Text that is too long takes a second line.
  final Widget child;

  /// {@template fluent2.onPressed}
  /// Called when pressed; null disables it.
  /// {@endtemplate}
  final VoidCallback? onPressed;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// The size.
  final Fluent2ButtonSize size;

  /// The corners; when null, those of [style] or the theme, or else
  /// [Fluent2ButtonShape.rounded].
  final Fluent2ButtonShape? shape;

  /// An icon beside the label.
  final Widget? icon;

  /// Whether [icon] is before or after the label.
  final Fluent2IconPosition iconPosition;

  /// Whether it fills the available width. In a window from 600 wide it stops
  /// at 320.
  final bool expand;

  /// Whether the action is destructive, such as deleting. A primary button is
  /// then red, any other has a red label.
  ///
  /// ```dart
  /// Fluent2Button(danger: true, onPressed: discard, child: Text('Discard'))
  /// ```
  final bool danger;

  /// The name for a screen reader; [child] when null.
  final String? semanticLabel;

  /// Its style, over the theme's for its [appearance].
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
      growth: fluent2GrownHeight(context, 0),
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
          mouseCursor: fluent2PressCursor,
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
                final words = look.words(
                  context,
                  states,
                  face.foreground,
                  child,
                );
                final glyph = icon == null
                    ? null
                    : fluent2IconSlot(
                        icon!,
                        size: look.glyph(states),
                        color: face.glyph,
                        active: fluent2IconActiveOn(
                          states,
                          context.fluent2Theme,
                        ),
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

/// A button that shows only an icon. A tooltip isn't included; [semanticLabel]
/// names it for a screen reader.
///
/// ```dart
/// Fluent2IconButton(Fluent2Icon(Fluent2Icons.moreHorizontal), semanticLabel: 'More options', onPressed: openMenu)
/// ```
class Fluent2IconButton extends StatelessWidget {
  /// A button with [icon].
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

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// {@macro fluent2.onPressed}
  final VoidCallback? onPressed;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// The size.
  final Fluent2ButtonSize size;

  /// The corners; when null, those of [style] or the theme, or else
  /// [Fluent2ButtonShape.rounded].
  final Fluent2ButtonShape? shape;

  /// Its style, over the theme's for its [appearance].
  final Fluent2Style? style;

  /// Whether a toggle button is on; null when it isn't one.
  final bool? selected;

  /// The icon while [selected]; when null, [icon] is drawn filled.
  final Widget? filled;

  /// The icon's colour, over the style's and the theme's.
  final Color? color;

  /// Shown at the top end corner, such as a counter badge.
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
          mouseCursor: fluent2PressCursor,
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
                    active:
                        on || fluent2IconActiveOn(states, context.fluent2Theme),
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

/// A button that is on or off.
///
/// ```dart
/// Fluent2ToggleButton(value: bold, icon: Fluent2Icon(Fluent2Icons.edit), onChanged: (v) => setState(() => bold = v), child: Text('Bold'))
/// ```
class Fluent2ToggleButton extends StatelessWidget {
  /// A toggle button with [child] as its label.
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

  /// The label. Text that is too long takes a second line.
  final Widget child;

  /// Whether it is on.
  final bool value;

  /// {@template fluent2.onChanged}
  /// Called with the new value; null disables it.
  /// {@endtemplate}
  final ValueChanged<bool>? onChanged;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// The size.
  final Fluent2ButtonSize size;

  /// The corners; when null, those of [style] or the theme, or else
  /// [Fluent2ButtonShape.rounded].
  final Fluent2ButtonShape? shape;

  /// An icon before [child].
  final Widget? icon;

  /// The icon while [value] is true; when null, [icon] is drawn filled.
  final Widget? checkedIcon;

  /// Its style, over the theme's for its [appearance].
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
      growth: fluent2GrownHeight(context, 0),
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
          mouseCursor: fluent2PressCursor,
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
                        active:
                            value ||
                            fluent2IconActiveOn(states, context.fluent2Theme),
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
                        child: look.words(
                          context,
                          states,
                          face.foreground,
                          child,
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

/// A larger button with a second line under its label, for a choice that needs
/// a short explanation.
///
/// ```dart
/// Fluent2CompoundButton(secondary: Text('With camera and mic on'), icon: Fluent2Icon(Fluent2Icons.video), appearance: Fluent2ButtonAppearance.primary, onPressed: join, child: Text('Join now'))
/// ```
class Fluent2CompoundButton extends StatelessWidget {
  /// A button with [child] and, below it, [secondary].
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

  /// The label.
  final Widget child;

  /// The second line.
  final Widget secondary;

  /// {@macro fluent2.onPressed}
  final VoidCallback? onPressed;

  /// An icon of 40 before the text.
  final Widget? icon;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// Whether it fills the available width. In a window from 600 wide it stops
  /// at 320.
  final bool expand;

  /// Its style, over the theme's for its [appearance].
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
        mouseCursor: fluent2PressCursor,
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
                        active: fluent2IconActiveOn(states, t),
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

/// A button with a chevron that opens a menu. Open the menu in [onPressed],
/// with [Fluent2Menu].
///
/// ```dart
/// Fluent2MenuButton(icon: Fluent2Icon(Fluent2Icons.arrowSort), onPressed: () => Fluent2Menu.show(context, items: sorts), child: Text('Sort'))
/// ```
class Fluent2MenuButton extends StatelessWidget {
  /// A menu button with [child] as its label.
  const Fluent2MenuButton({
    required this.child,
    required this.onPressed,
    this.appearance = Fluent2ButtonAppearance.secondary,
    this.size = Fluent2ButtonSize.medium,
    this.icon,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _isIconOnly = false;

  /// A menu button that shows only [icon], named [semanticLabel].
  const Fluent2MenuButton.iconOnly(
    Widget icon, {
    required String this.semanticLabel,
    required this.onPressed,
    this.appearance = Fluent2ButtonAppearance.secondary,
    this.size = Fluent2ButtonSize.medium,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : child = icon,
       icon = null,
       _isIconOnly = true;

  final bool _isIconOnly;

  /// The label. Text that is too long takes a second line. The icon of a
  /// [Fluent2MenuButton.iconOnly].
  final Widget child;

  /// {@macro fluent2.onPressed}
  final VoidCallback? onPressed;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// The size.
  final Fluent2ButtonSize size;

  /// An icon before [child].
  final Widget? icon;

  /// The name for a screen reader; the text of [child] when null.
  final String? semanticLabel;

  /// Its style, over the theme's for its [appearance].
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
      growth: fluent2GrownHeight(context, 0),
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
          mouseCursor: fluent2PressCursor,
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: onPressed,
          semanticLabel: semanticLabel ?? fluent2PlainText(child),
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
                      if (_isIconOnly ? child : icon case final icon?) ...[
                        fluent2IconSlot(
                          icon,
                          size: look.glyph(states),
                          color: face.glyph,
                          active: fluent2IconActiveOn(
                            states,
                            context.fluent2Theme,
                          ),
                        ),
                        if (!_isIconOnly) SizedBox(width: m.gap),
                      ],
                      if (!_isIconOnly)
                        Flexible(
                          child: look.words(
                            context,
                            states,
                            face.foreground,
                            child,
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

/// An entry in the menu of a [Fluent2SplitButton].
///
/// ```dart
/// Fluent2SplitAction('Reply', onPressed: reply, icon: Fluent2Icon(Fluent2Icons.arrowReply))
/// ```
@immutable
class Fluent2SplitAction {
  /// An entry with [label].
  const Fluent2SplitAction(
    this.label, {
    this.labelWidget,
    required this.onPressed,
    this.icon,
  });

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// Called when the choice is picked; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;
}

/// A button with a second, narrow one beside it that opens a menu with related
/// [actions]. With [selected] it turns something on and off, such as a list
/// with the kinds of list in the menu.
///
/// ```dart
/// Fluent2SplitButton(icon: Fluent2Icon(Fluent2Icons.arrowReply), appearance: Fluent2ButtonAppearance.primary, onPressed: reply, actions: [Fluent2SplitAction('Reply all', onPressed: replyAll), Fluent2SplitAction('Forward', onPressed: forward)], child: Text('Reply'))
/// ```
class Fluent2SplitButton extends StatelessWidget {
  /// A split button with [child] as its label.
  const Fluent2SplitButton({
    required this.child,
    required this.onPressed,
    required this.actions,
    this.selected,
    this.menuLabel,
    this.appearance = Fluent2ButtonAppearance.secondary,
    this.size = Fluent2ButtonSize.medium,
    this.icon,
    this.style,
    super.key,
  });

  /// The label of the main action.
  final Widget child;

  /// Called when the main action is pressed; null disables that half.
  final VoidCallback? onPressed;

  /// Whether it is on, for a button that turns something on and off. Change it
  /// in [onPressed]. Null is a button that isn't on or off.
  final bool? selected;

  /// The entries of the menu; when empty, the second half is disabled.
  final List<Fluent2SplitAction> actions;

  /// The name of the second half for a screen reader; when null,
  /// [Fluent2Localizations.moreOptionsFor] with the label.
  final String? menuLabel;

  /// {@macro fluent2.appearance}
  final Fluent2ButtonAppearance appearance;

  /// The size.
  final Fluent2ButtonSize size;

  /// An icon before [child].
  final Widget? icon;

  /// The style of both halves, over the theme's for the [appearance].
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
      growth: fluent2GrownHeight(context, 0),
      appearance: appearance,
      size: size,
      style: style,
    );
    final m = look.metrics;
    final h = look.height;
    final on = selected ?? false;
    final divider =
        on &&
            fluent2OnWindows(t) &&
            appearance == Fluent2ButtonAppearance.secondary
        ? Fluent2WinColors.of(t).controlStrokeColorOnAccentTertiary
        : appearance == Fluent2ButtonAppearance.primary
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
                  child: Fluent2FocusRing(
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
        value: look.colors(states, checked: on),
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
                      active: on || fluent2IconActiveOn(states, t),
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
      final held = {
        ...states,
        if (on) WidgetState.selected,
        if (open && states.press != Fluent2Press.disabled) WidgetState.pressed,
      };
      return Fluent2Eased<Fluent2ButtonColors>(
        value: look.colors(held, checked: on),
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
                2 * ((h - look.growth - m.glyph) / 2 - t.strokes.thin) +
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
        selected: selected,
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
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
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
