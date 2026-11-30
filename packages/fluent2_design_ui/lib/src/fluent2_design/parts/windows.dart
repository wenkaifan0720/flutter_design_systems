// Fluent 2 as Windows 11 draws it: WinUI 3's theme resources, read from
// microsoft-ui-xaml (MIT) at 8b908ce2, the values the parts take in
// the Windows flavour. Not exported.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/acrylic.dart';
import '../components/pressable/pressable.dart';
import '../styled.dart';
import '../theme.dart';

/// Whether [t] draws Fluent 2 as Windows 11 does ([Fluent2Flavor.windows]).
bool fluent2OnWindows(Fluent2ThemeData t) => t.flavor == Fluent2Flavor.windows;

/// WinUI's colour resources in one appearance, each by its XAML key in
/// `controls/dev/CommonStyles/Common_themeresources_any.xaml` (the `Light`
/// dictionary by day, `Default` by night).
@immutable
final class Fluent2WinColors {
  const Fluent2WinColors._({
    required this.textFillColorPrimary,
    required this.textFillColorSecondary,
    required this.textFillColorTertiary,
    required this.textFillColorDisabled,
    required this.textFillColorInverse,
    required this.textOnAccentFillColorPrimary,
    required this.textOnAccentFillColorSecondary,
    required this.textOnAccentFillColorDisabled,
    required this.controlFillColorDefault,
    required this.controlFillColorSecondary,
    required this.controlFillColorTertiary,
    required this.controlFillColorDisabled,
    required this.controlFillColorInputActive,
    required this.controlStrongFillColorDefault,
    required this.controlStrongFillColorDisabled,
    required this.controlSolidFillColorDefault,
    required this.subtleFillColorSecondary,
    required this.subtleFillColorTertiary,
    required this.controlAltFillColorSecondary,
    required this.controlAltFillColorTertiary,
    required this.controlAltFillColorQuarternary,
    required this.accentFillColorDisabled,
    required this.controlStrokeColorDefault,
    required this.controlStrokeColorSecondary,
    required this.controlStrokeColorOnAccentDefault,
    required this.controlStrokeColorOnAccentSecondary,
    required this.controlStrongStrokeColorDefault,
    required this.controlStrongStrokeColorDisabled,
    required this.cardStrokeColorDefault,
    required this.surfaceStrokeColorDefault,
    required this.surfaceStrokeColorFlyout,
    required this.dividerStrokeColorDefault,
    required this.cardBackgroundFillColorDefault,
    required this.cardBackgroundFillColorSecondary,
    required this.layerFillColorDefault,
    required this.layerFillColorAlt,
    required this.smokeFillColorDefault,
    required this.solidBackgroundFillColorBase,
    required this.solidBackgroundFillColorBaseAlt,
    required this.solidBackgroundFillColorTertiary,
    required this.systemFillColorSuccess,
    required this.systemFillColorCaution,
    required this.systemFillColorCritical,
    required this.systemFillColorAttentionBackground,
    required this.systemFillColorSuccessBackground,
    required this.systemFillColorCautionBackground,
    required this.systemFillColorCriticalBackground,
    required this.focusStrokeColorOuter,
    required this.focusStrokeColorInner,
    required this.subtleFillColorTransparent,
    required this.controlAltFillColorDisabled,
  });

  /// `TextFillColorPrimary`.
  final Color textFillColorPrimary;

  /// `TextFillColorSecondary`.
  final Color textFillColorSecondary;

  /// `TextFillColorTertiary`.
  final Color textFillColorTertiary;

  /// `TextFillColorDisabled`.
  final Color textFillColorDisabled;

  /// `TextFillColorInverse`.
  final Color textFillColorInverse;

  /// `TextOnAccentFillColorPrimary`.
  final Color textOnAccentFillColorPrimary;

  /// `TextOnAccentFillColorSecondary`.
  final Color textOnAccentFillColorSecondary;

  /// `TextOnAccentFillColorDisabled`.
  final Color textOnAccentFillColorDisabled;

  /// `ControlFillColorDefault`.
  final Color controlFillColorDefault;

  /// `ControlFillColorSecondary`.
  final Color controlFillColorSecondary;

  /// `ControlFillColorTertiary`.
  final Color controlFillColorTertiary;

  /// `ControlFillColorDisabled`.
  final Color controlFillColorDisabled;

  /// `ControlFillColorInputActive`.
  final Color controlFillColorInputActive;

  /// `ControlStrongFillColorDefault`.
  final Color controlStrongFillColorDefault;

  /// `ControlStrongFillColorDisabled`.
  final Color controlStrongFillColorDisabled;

  /// `ControlSolidFillColorDefault`.
  final Color controlSolidFillColorDefault;

  /// `SubtleFillColorSecondary`.
  final Color subtleFillColorSecondary;

  /// `SubtleFillColorTertiary`.
  final Color subtleFillColorTertiary;

  /// `ControlAltFillColorSecondary`.
  final Color controlAltFillColorSecondary;

  /// `ControlAltFillColorTertiary`.
  final Color controlAltFillColorTertiary;

  /// `ControlAltFillColorQuarternary`.
  final Color controlAltFillColorQuarternary;

  /// `AccentFillColorDisabled`.
  final Color accentFillColorDisabled;

  /// `ControlStrokeColorDefault`.
  final Color controlStrokeColorDefault;

  /// `ControlStrokeColorSecondary`.
  final Color controlStrokeColorSecondary;

  /// `ControlStrokeColorOnAccentDefault`.
  final Color controlStrokeColorOnAccentDefault;

  /// `ControlStrokeColorOnAccentSecondary`.
  final Color controlStrokeColorOnAccentSecondary;

  /// `ControlStrongStrokeColorDefault`.
  final Color controlStrongStrokeColorDefault;

  /// `ControlStrongStrokeColorDisabled`.
  final Color controlStrongStrokeColorDisabled;

  /// `CardStrokeColorDefault`.
  final Color cardStrokeColorDefault;

  /// `SurfaceStrokeColorDefault`.
  final Color surfaceStrokeColorDefault;

  /// `SurfaceStrokeColorFlyout`.
  final Color surfaceStrokeColorFlyout;

  /// `DividerStrokeColorDefault`.
  final Color dividerStrokeColorDefault;

  /// `CardBackgroundFillColorDefault`.
  final Color cardBackgroundFillColorDefault;

  /// `CardBackgroundFillColorSecondary`.
  final Color cardBackgroundFillColorSecondary;

  /// `LayerFillColorDefault`.
  final Color layerFillColorDefault;

  /// `LayerFillColorAlt`.
  final Color layerFillColorAlt;

  /// `SmokeFillColorDefault`.
  final Color smokeFillColorDefault;

  /// `SolidBackgroundFillColorBase`.
  final Color solidBackgroundFillColorBase;

  /// `SolidBackgroundFillColorBaseAlt`.
  final Color solidBackgroundFillColorBaseAlt;

  /// `SolidBackgroundFillColorTertiary`.
  final Color solidBackgroundFillColorTertiary;

  /// `SystemFillColorSuccess`.
  final Color systemFillColorSuccess;

  /// `SystemFillColorCaution`.
  final Color systemFillColorCaution;

  /// `SystemFillColorCritical`.
  final Color systemFillColorCritical;

  /// `SystemFillColorAttentionBackground`.
  final Color systemFillColorAttentionBackground;

  /// `SystemFillColorSuccessBackground`.
  final Color systemFillColorSuccessBackground;

  /// `SystemFillColorCautionBackground`.
  final Color systemFillColorCautionBackground;

  /// `SystemFillColorCriticalBackground`.
  final Color systemFillColorCriticalBackground;

  /// `FocusStrokeColorOuter`.
  final Color focusStrokeColorOuter;

  /// `FocusStrokeColorInner`.
  final Color focusStrokeColorInner;

  /// `SubtleFillColorTransparent`.
  final Color subtleFillColorTransparent;

  /// `ControlAltFillColorDisabled`.
  final Color controlAltFillColorDisabled;

  /// By day: the `Light` dictionary.
  static const Fluent2WinColors light = Fluent2WinColors._(
    textFillColorPrimary: Color(0xE4000000),
    textFillColorSecondary: Color(0x9E000000),
    textFillColorTertiary: Color(0x72000000),
    textFillColorDisabled: Color(0x5C000000),
    textFillColorInverse: Color(0xFFFFFFFF),
    textOnAccentFillColorPrimary: Color(0xFFFFFFFF),
    textOnAccentFillColorSecondary: Color(0xB3FFFFFF),
    textOnAccentFillColorDisabled: Color(0xFFFFFFFF),
    controlFillColorDefault: Color(0xB3FFFFFF),
    controlFillColorSecondary: Color(0x80F9F9F9),
    controlFillColorTertiary: Color(0x4DF9F9F9),
    controlFillColorDisabled: Color(0x4DF9F9F9),
    controlFillColorInputActive: Color(0xFFFFFFFF),
    controlStrongFillColorDefault: Color(0x72000000),
    controlStrongFillColorDisabled: Color(0x51000000),
    controlSolidFillColorDefault: Color(0xFFFFFFFF),
    subtleFillColorSecondary: Color(0x09000000),
    subtleFillColorTertiary: Color(0x06000000),
    controlAltFillColorSecondary: Color(0x06000000),
    controlAltFillColorTertiary: Color(0x0F000000),
    controlAltFillColorQuarternary: Color(0x18000000),
    accentFillColorDisabled: Color(0x37000000),
    controlStrokeColorDefault: Color(0x0F000000),
    controlStrokeColorSecondary: Color(0x29000000),
    controlStrokeColorOnAccentDefault: Color(0x14FFFFFF),
    controlStrokeColorOnAccentSecondary: Color(0x66000000),
    controlStrongStrokeColorDefault: Color(0x72000000),
    controlStrongStrokeColorDisabled: Color(0x37000000),
    cardStrokeColorDefault: Color(0x0F000000),
    surfaceStrokeColorDefault: Color(0x66757575),
    surfaceStrokeColorFlyout: Color(0x0F000000),
    dividerStrokeColorDefault: Color(0x0F000000),
    cardBackgroundFillColorDefault: Color(0xB3FFFFFF),
    cardBackgroundFillColorSecondary: Color(0x80F6F6F6),
    layerFillColorDefault: Color(0x80FFFFFF),
    layerFillColorAlt: Color(0xFFFFFFFF),
    smokeFillColorDefault: Color(0x4D000000),
    solidBackgroundFillColorBase: Color(0xFFF3F3F3),
    solidBackgroundFillColorBaseAlt: Color(0xFFDADADA),
    solidBackgroundFillColorTertiary: Color(0xFFF9F9F9),
    systemFillColorSuccess: Color(0xFF0F7B0F),
    systemFillColorCaution: Color(0xFF9D5D00),
    systemFillColorCritical: Color(0xFFC42B1C),
    systemFillColorAttentionBackground: Color(0x80F6F6F6),
    systemFillColorSuccessBackground: Color(0xFFDFF6DD),
    systemFillColorCautionBackground: Color(0xFFFFF4CE),
    systemFillColorCriticalBackground: Color(0xFFFDE7E9),
    focusStrokeColorOuter: Color(0xE4000000),
    focusStrokeColorInner: Color(0xB3FFFFFF),
    subtleFillColorTransparent: Color(0x00FFFFFF),
    controlAltFillColorDisabled: Color(0x00FFFFFF),
  );

  /// By night: the `Default` dictionary.
  static const Fluent2WinColors dark = Fluent2WinColors._(
    textFillColorPrimary: Color(0xFFFFFFFF),
    textFillColorSecondary: Color(0xC5FFFFFF),
    textFillColorTertiary: Color(0x87FFFFFF),
    textFillColorDisabled: Color(0x5DFFFFFF),
    textFillColorInverse: Color(0xE4000000),
    textOnAccentFillColorPrimary: Color(0xFF000000),
    textOnAccentFillColorSecondary: Color(0x80000000),
    textOnAccentFillColorDisabled: Color(0x87FFFFFF),
    controlFillColorDefault: Color(0x0FFFFFFF),
    controlFillColorSecondary: Color(0x15FFFFFF),
    controlFillColorTertiary: Color(0x08FFFFFF),
    controlFillColorDisabled: Color(0x0BFFFFFF),
    controlFillColorInputActive: Color(0xB31E1E1E),
    controlStrongFillColorDefault: Color(0x8BFFFFFF),
    controlStrongFillColorDisabled: Color(0x3FFFFFFF),
    controlSolidFillColorDefault: Color(0xFF454545),
    subtleFillColorSecondary: Color(0x0FFFFFFF),
    subtleFillColorTertiary: Color(0x0AFFFFFF),
    controlAltFillColorSecondary: Color(0x19000000),
    controlAltFillColorTertiary: Color(0x0BFFFFFF),
    controlAltFillColorQuarternary: Color(0x12FFFFFF),
    accentFillColorDisabled: Color(0x28FFFFFF),
    controlStrokeColorDefault: Color(0x12FFFFFF),
    controlStrokeColorSecondary: Color(0x18FFFFFF),
    controlStrokeColorOnAccentDefault: Color(0x14FFFFFF),
    controlStrokeColorOnAccentSecondary: Color(0x23000000),
    controlStrongStrokeColorDefault: Color(0x8BFFFFFF),
    controlStrongStrokeColorDisabled: Color(0x28FFFFFF),
    cardStrokeColorDefault: Color(0x19000000),
    surfaceStrokeColorDefault: Color(0x66757575),
    surfaceStrokeColorFlyout: Color(0x33000000),
    dividerStrokeColorDefault: Color(0x15FFFFFF),
    cardBackgroundFillColorDefault: Color(0x0DFFFFFF),
    cardBackgroundFillColorSecondary: Color(0x08FFFFFF),
    layerFillColorDefault: Color(0x4C3A3A3A),
    layerFillColorAlt: Color(0x0DFFFFFF),
    smokeFillColorDefault: Color(0x4D000000),
    solidBackgroundFillColorBase: Color(0xFF202020),
    solidBackgroundFillColorBaseAlt: Color(0xFF0A0A0A),
    solidBackgroundFillColorTertiary: Color(0xFF282828),
    systemFillColorSuccess: Color(0xFF6CCB5F),
    systemFillColorCaution: Color(0xFFFCE100),
    systemFillColorCritical: Color(0xFFFF99A4),
    systemFillColorAttentionBackground: Color(0x08FFFFFF),
    systemFillColorSuccessBackground: Color(0xFF393D1B),
    systemFillColorCautionBackground: Color(0xFF433519),
    systemFillColorCriticalBackground: Color(0xFF442726),
    focusStrokeColorOuter: Color(0xFFFFFFFF),
    focusStrokeColorInner: Color(0xB3000000),
    subtleFillColorTransparent: Color(0x00FFFFFF),
    controlAltFillColorDisabled: Color(0x00FFFFFF),
  );

  /// [t]'s appearance.
  static Fluent2WinColors of(Fluent2ThemeData t) => t.isDark ? dark : light;
}

/// Windows' accent on a palette. Windows takes the person's accent and
/// derives its shades at run time, for contrast (color.md: "generated
/// automatically and optimized for contrast in both light and dark
/// modes"); WinUI fills an accent control with `SystemAccentColorDark1` by
/// day and `SystemAccentColorLight2` by night (`AccentFillColorDefault`),
/// its hover and pressed the same at 0.9 and 0.8 opacity, and writes accent
/// words in `SystemAccentColorDark2` and `Light3`
/// (`AccentTextFillColorPrimary`). The palette's key colour is the accent
/// (shade 80); its shades are the ramp's, Dark1 to Dark2 one step of 10
/// apart toward black and Light2 to Light3 steps of 20 toward white, each
/// moved further along the ramp until its job's contrast holds: the fill
/// 4.5:1 under its words (`TextOnAccentFillColorPrimary`, white by day,
/// black by night), the accent words 4.5:1 on every ground they stand on.
@immutable
final class Fluent2WinAccent {
  const Fluent2WinAccent._({required this.fill, required this.text});

  /// `AccentFillColorDefault`: an accent button, a checked box, a switch
  /// on, a slider's value, the nav pane's selection.
  final Color fill;

  /// `AccentTextFillColorPrimary`: accent words on the page.
  final Color text;

  /// `AccentFillColorSecondary`: [fill] at 0.9, under the pointer.
  Color get fillSecondary => fill.withValues(alpha: 0.9);

  /// `AccentFillColorTertiary`: [fill] at 0.8, pressed.
  Color get fillTertiary => fill.withValues(alpha: 0.8);

  static final Expando<Fluent2WinAccent> _made = Expando();

  /// The accent of [t]'s palette in its appearance.
  static Fluent2WinAccent of(Fluent2ThemeData t) =>
      _made[t] ??= _derive(t.brandVariants, dark: t.isDark);

  static Fluent2WinAccent _derive(List<Color> ramp, {required bool dark}) {
    final w = dark ? Fluent2WinColors.dark : Fluent2WinColors.light;
    // The grounds accent words stand on: the window's, the layer's, a
    // card's on the layer and the acrylic's fallback.
    final layer = Color.alphaBlend(
      w.layerFillColorDefault,
      w.solidBackgroundFillColorBase,
    );
    final grounds = [
      w.solidBackgroundFillColorBase,
      layer,
      Color.alphaBlend(w.cardBackgroundFillColorDefault, layer),
      w.solidBackgroundFillColorTertiary,
    ];
    // The first shade from [from], stepping [by] along the ramp, that
    // passes [holds]; the ramp's end when none does.
    Color first(int from, int by, bool Function(Color) holds) {
      for (var i = from; i >= 0 && i < ramp.length; i += by) {
        if (holds(ramp[i])) return ramp[i];
      }
      return ramp[(by < 0 ? 0 : ramp.length - 1)];
    }

    bool reads(Color words, Color fill) =>
        RawPalette.contrastRatio(words, fill) >= 4.5;
    final under = w.textOnAccentFillColorPrimary;
    // Shade n is ramp[n ~/ 10 - 1]: Dark1 70, Dark2 60; Light2 120, Light3 140.
    return dark
        ? Fluent2WinAccent._(
            fill: first(11, 1, (c) => reads(under, c)),
            text: first(13, 1, (c) => grounds.every((g) => reads(c, g))),
          )
        : Fluent2WinAccent._(
            fill: first(6, -1, (c) => reads(under, c)),
            text: first(5, -1, (c) => grounds.every((g) => reads(c, g))),
          );
  }
}

/// WinUI's measures and timings the Windows flavour takes, by resource key
/// (`controls/dev/CommonStyles/*_themeresources.xaml` unless named).
abstract final class Fluent2WinMetrics {
  /// `ControlCornerRadius`: an in-page control's corner.
  static const double controlCorner = 4;

  /// `OverlayCornerRadius`: a flyout's, a menu's, a dialog's, a teaching
  /// tip's corner.
  static const double overlayCorner = 8;

  /// A control's height: `TextControlThemeMinHeight`,
  /// `ContentDialogButtonMinHeight`, `ComboBoxMinHeight`.
  static const double controlHeight = 32;

  /// `ButtonPadding`: 11 at the sides, 5 over and 6 under.
  static const EdgeInsets buttonPadding = EdgeInsets.fromLTRB(11, 5, 11, 6);

  /// `TextControlThemePadding`: 10, 5, 6, 6.
  static const EdgeInsets textPadding = EdgeInsets.fromLTRB(10, 5, 6, 6);

  /// A text control's focused bottom border
  /// (`TextControlBorderThemeThicknessFocused` 1,1,1,2).
  static const double textFocusedBottom = 2;

  /// The toggle switch's track (`ToggleSwitch_themeresources.xaml`'s
  /// `OuterBorder`, 40 by 20, corner 10).
  static const Size switchTrack = Size(40, 20);

  /// The knob at rest, under the pointer, pressed (17 wide, 14 tall).
  static const double knobRest = 12;

  /// The knob under the pointer.
  static const double knobHover = 14;

  /// The knob pressed: 17 wide by 14 tall.
  static const Size knobPressed = Size(17, 14);

  /// How far the knob travels on (`KnobTranslateTransform` X 20).
  static const double knobTravel = 20;

  /// `CheckBoxSize`: the box, its corner `ControlCornerRadius`.
  static const double checkBox = 20;

  /// `CheckBoxGlyphSize`: the check.
  static const double checkGlyph = 12;

  /// The mixed state's mark: `CheckBoxIndeterminateGlyph` (U+E9AE) at
  /// `CheckBoxGlyphSize` is an 8 × 1 dash, centred.
  static const Size checkDash = Size(8, 1);

  /// The radio's outer ellipse (`OuterEllipse` 20).
  static const double radio = 20;

  /// The radio's checked dot at rest (`CheckGlyph` 12).
  static const double radioDot = 12;

  /// The dot under the pointer, and out of use.
  static const double radioDotHover = 14;

  /// The dot pressed.
  static const double radioDotPressed = 10;

  /// `SliderHorizontalThumbWidth`: the thumb.
  static const double sliderThumb = 18;

  /// The thumb's inner dot (`SliderInnerThumb` 12), scaled 0.86 at rest,
  /// 1.167 under the pointer, 0.71 pressed.
  static const double sliderInner = 12;

  /// The inner dot's scale at rest.
  static const double sliderInnerRest = 0.86;

  /// The inner dot's scale under the pointer (and out of use).
  static const double sliderInnerHover = 1.167;

  /// The inner dot's scale pressed.
  static const double sliderInnerPressed = 0.71;

  /// `SliderTrackThemeHeight`: the track.
  static const double sliderTrack = 4;

  /// `NavigationViewItemOnLeftMinHeight`: a pane item's height.
  static const double paneItem = 36;

  /// `NavigationViewItemButtonMargin`: 4 at the sides, 2 over and under.
  static const EdgeInsets paneItemMargin = EdgeInsets.symmetric(
    horizontal: 4,
    vertical: 2,
  );

  /// The selection indicator: 3 by 16, its corner 2
  /// (`NavigationViewSelectionIndicatorWidth`/`Height`/`Radius`).
  static const Size paneIndicator = Size(3, 16);

  /// The selection indicator's corner.
  static const double paneIndicatorCorner = 2;

  /// `InfoBarMinHeight`.
  static const double infoBarMinHeight = 48;

  /// `ContentDialogPadding`.
  static const double dialogPadding = 24;

  /// `ContentDialogButtonSpacing`.
  static const double dialogButtonSpacing = 8;

  /// `ContentDialogMinWidth`.
  static const double dialogMinWidth = 320;

  /// `ContentDialogMaxWidth`.
  static const double dialogMaxWidth = 548;

  /// `ContentDialogTitleMargin`: 12 under the title.
  static const double dialogTitleGap = 12;

  /// `TeachingTipMinWidth`.
  static const double teachingTipMinWidth = 320;

  /// `TeachingTipMaxWidth`.
  static const double teachingTipMaxWidth = 336;

  /// `TeachingTipContentMargin`.
  static const double teachingTipPadding = 12;

  /// The room between a teaching tip's title, content and buttons
  /// (`TeachingTipMainContentPresentMargin`, `TeachingTipButtonPanelMargin`).
  static const double teachingTipGap = 12;

  /// Between a teaching tip's two buttons
  /// (`TeachingTipLeftButtonMargin` 4 + `TeachingTipRightButtonMargin` 4).
  static const double teachingTipButtonSpacing = 8;

  /// `ListViewItemMinHeight`.
  static const double listItem = 40;

  /// `MenuFlyoutThemeMinHeight`: a menu row.
  static const double menuItem = 32;

  /// `ControlFasterAnimationDuration`: a control's colours
  /// (`BrushTransition`), the switch's knob growing.
  static const Duration faster = Duration(milliseconds: 83);

  /// `ControlFastAnimationDuration`.
  static const Duration fast = Duration(milliseconds: 167);

  /// `ControlNormalAnimationDuration`.
  static const Duration normal = Duration(milliseconds: 250);

  /// `ControlFastOutSlowInKeySpline` (0,0,0,1): what enters and grows.
  static const Curve fastOutSlowIn = Cubic(0, 0, 0, 1);

  /// motion.md's point to point (0.55,0.55,0,1): an element that moves.
  static const Curve pointToPoint = Cubic(0.55, 0.55, 0, 1);

  /// The nav pane's selection moving (`NavigationView.cpp`
  /// `PlayIndicatorAnimations`): 600 ms in all.
  static const Duration paneSelection = Duration(milliseconds: 600);

  /// Its first third stretches toward the new item (0.9,0.1,1,0.2).
  static const Curve paneStretch = Cubic(0.9, 0.1, 1, 0.2);

  /// Its last two thirds draw in to it (0.1,0.9,0.2,1).
  static const Curve paneContract = Cubic(0.1, 0.9, 0.2, 1);
}

/// Which of WinUI's elevation borders a part draws.
enum Fluent2WinRim {
  /// `ControlElevationBorderBrush`: a button's, a slider thumb's.
  control,

  /// `AccentControlElevationBorderBrush`: an accent button's.
  accent,

  /// `TextControlElevationBorderBrush`: a text field's.
  text,
}

/// WinUI's elevation border round a control: a 1 px stroke whose edge
/// toward the light is the lip, a gradient over the first [depth] px,
/// solid for its first. `ControlElevationBorderBrush` runs 3 px
/// (stops 0.33 `ControlStrokeColorSecondary`, 1.0
/// `ControlStrokeColorDefault`), flipped by day so the darker lip is at
/// the bottom and upright by night so the brighter lip is at the top;
/// `AccentControlElevationBorderBrush` the same with the on-accent
/// strokes, flipped in both; `TextControlElevationBorderBrush` 2 px (0.5
/// `ControlStrongStrokeColorDefault`, 1.0 `ControlStrokeColorDefault`),
/// flipped.
class Fluent2WinRimPainter extends CustomPainter {
  /// The [kind] border in [t] round a box of [radius].
  factory Fluent2WinRimPainter.of(
    Fluent2ThemeData t,
    Fluent2WinRim kind,
    BorderRadius radius,
  ) {
    final w = Fluent2WinColors.of(t);
    return switch (kind) {
      Fluent2WinRim.control => Fluent2WinRimPainter(
        edge: w.controlStrokeColorDefault,
        lip: w.controlStrokeColorSecondary,
        depth: 3,
        bottom: !t.isDark,
        radius: radius,
      ),
      Fluent2WinRim.accent => Fluent2WinRimPainter(
        edge: w.controlStrokeColorOnAccentDefault,
        lip: w.controlStrokeColorOnAccentSecondary,
        depth: 3,
        bottom: true,
        radius: radius,
      ),
      Fluent2WinRim.text => Fluent2WinRimPainter(
        edge: w.controlStrokeColorDefault,
        lip: w.controlStrongStrokeColorDefault,
        depth: 2,
        bottom: true,
        radius: radius,
      ),
    };
  }

  /// A border of [edge] with its [lip] at the [bottom] (else the top).
  const Fluent2WinRimPainter({
    required this.edge,
    required this.lip,
    required this.depth,
    required this.bottom,
    required this.radius,
  });

  /// The stroke away from the lip.
  final Color edge;

  /// The stroke at the lip's edge.
  final Color lip;

  /// How far the gradient runs from that edge.
  final double depth;

  /// Whether the lip is at the bottom.
  final bool bottom;

  /// The box's corners.
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final h = size.height;
    final a = math.min(1.0, 1 / h);
    final b = math.min(1.0, depth / h);
    final rect = Offset.zero & size;
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: bottom ? [edge, edge, lip, lip] : [lip, lip, edge, edge],
      stops: bottom ? [0, 1 - b, 1 - a, 1] : [0, a, b, 1],
    ).createShader(rect);
    final most = size.shortestSide / 2;
    Radius held(Radius r) => Radius.circular(math.min(r.x, most));
    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: held(radius.topLeft),
      topRight: held(radius.topRight),
      bottomLeft: held(radius.bottomLeft),
      bottomRight: held(radius.bottomRight),
    ).deflate(0.5);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = shader,
    );
  }

  @override
  bool shouldRepaint(Fluent2WinRimPainter old) =>
      old.edge != edge ||
      old.lip != lip ||
      old.depth != depth ||
      old.bottom != bottom ||
      old.radius != radius;
}

/// What floats over the page on Windows (a menu, a flyout, a list's
/// drop-down): WinUI's acrylic (`AcrylicBackgroundFillColorDefaultBrush`,
/// the theme's [Fluent2ThemeData.acrylic], its fallback under
/// [Fluent2ThemeData.solidAcrylic]) at `OverlayCornerRadius` in
/// `SurfaceStrokeColorFlyout` (`MenuFlyoutPresenterBorderBrush`,
/// `FlyoutBorderThemeBrush`), [child] inside [padding], in [shadows].
/// A [fill] stands a solid colour in for the acrylic (a teaching tip's).
class Fluent2WinSurface extends StatelessWidget {
  /// A Windows surface round [child].
  const Fluent2WinSurface({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.shadows,
    this.fill,
    this.edge,
    super.key,
  });

  /// What stands on the surface.
  final Widget child;

  /// The room round [child], inside the stroke.
  final EdgeInsetsGeometry padding;

  /// The surface's shadows.
  final List<BoxShadow>? shadows;

  /// A solid fill in place of the acrylic.
  final Color? fill;

  /// The stroke; null is `SurfaceStrokeColorFlyout`.
  final Color? edge;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final radius = BorderRadius.circular(t.radiusXLarge);
    final inner = Padding(padding: padding, child: child);
    final solid = fill;
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: shadows),
      position: DecorationPosition.background,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: edge ?? Fluent2WinColors.of(t).surfaceStrokeColorFlyout,
          ),
        ),
        child: solid != null
            ? ClipRRect(
                borderRadius: radius,
                child: ColoredBox(color: solid, child: inner),
              )
            : Fluent2Acrylic(radius: radius, child: inner),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('padding', padding))
      ..add(IterableProperty<BoxShadow>('shadows', shadows))
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('edge', edge));
  }
}

/// A menu's plate: on Windows, when no style sets its fill or its outline,
/// the [Fluent2WinSurface] (a MenuFlyout's acrylic at 8 in the flyout
/// stroke); elsewhere Fluent's [Fluent2Plate] as given.
Widget fluent2MenuPlate(
  Fluent2ThemeData t,
  Fluent2StyleOf look, {
  required Color fill,
  required BorderSide side,
  required BorderRadiusGeometry radius,
  required OutlinedBorder? shape,
  required List<BoxShadow>? shadows,
  required EdgeInsetsGeometry padding,
  required Widget child,
  bool clip = false,
}) {
  if (fluent2OnWindows(t) &&
      look.fill == null &&
      look.shape == null &&
      look.corners == null &&
      look.side == null &&
      look.edge == null) {
    return Fluent2WinSurface(padding: padding, shadows: shadows, child: child);
  }
  return Fluent2Plate(
    fill: fill,
    side: side,
    radius: radius,
    shape: shape,
    shadows: shadows,
    padding: padding,
    clip: clip,
    child: child,
  );
}

/// The ground a contrast check reads: the theme's
/// [Fluent2ThemeData.background], over the Mica fallback
/// (`SolidBackgroundFillColorBase`) where it lets the window show through
/// (a transparent ground under a window plugin's Mica).
Color fluent2SolidGround(Fluent2ThemeData t) {
  final g = t.background;
  if (g.a >= 1) return g;
  return Color.alphaBlend(
    g,
    Fluent2WinColors.of(t).solidBackgroundFillColorBase,
  );
}

/// A menu or list row's fill on Windows while it is not the chosen one:
/// WinUI's `MenuFlyoutItemBackground*` and `ListViewItemBackground*`
/// (`SubtleFillColorTransparent`, `Secondary` under the pointer,
/// `Tertiary` pressed), so the acrylic shows through at rest; null off
/// Windows or for the chosen row, which keeps Fluent's.
Color? fluent2WinRowFill(
  Fluent2ThemeData t,
  Fluent2Press press, {
  required bool chosen,
}) {
  if (!fluent2OnWindows(t) || (chosen && press != Fluent2Press.disabled)) {
    return null;
  }
  final w = Fluent2WinColors.of(t);
  return press.pick(
    w.subtleFillColorTransparent,
    w.subtleFillColorSecondary,
    w.subtleFillColorTertiary,
    w.subtleFillColorTransparent,
  );
}

/// A card's fill on Windows in [press]: WinUI's card (an Expander's header
/// and content: `CardBackgroundFillColorDefault`, `Secondary` when
/// [alternative]), the pointer's wash a list item's
/// (`SubtleFillColorSecondary`, `Tertiary` pressed) over it. Its edge is
/// `CardStrokeColorDefault` and it casts no shadow.
Color fluent2WinCardFill(
  Fluent2ThemeData t,
  Fluent2Press press, {
  bool alternative = false,
}) {
  final w = Fluent2WinColors.of(t);
  final base = alternative
      ? w.cardBackgroundFillColorSecondary
      : w.cardBackgroundFillColorDefault;
  return press.pick(
    base,
    Color.alphaBlend(w.subtleFillColorSecondary, base),
    Color.alphaBlend(w.subtleFillColorTertiary, base),
  );
}
