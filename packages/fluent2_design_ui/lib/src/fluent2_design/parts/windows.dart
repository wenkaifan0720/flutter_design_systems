// Fluent 2 as Windows 11 draws it: WinUI 3's theme resources, read from
// microsoft-ui-xaml (MIT) at 8b908ce2, the values the parts take in
// the Windows version. Not exported.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import '../components/acrylic.dart';
import '../components/pressable/pressable.dart';
import '../styled.dart';
import '../theme.dart';
import 'high_contrast.dart';

/// Whether [t] is the Windows version.
bool fluent2OnWindows(Fluent2ThemeData t) => t.device == Fluent2Device.windows;

/// The colours of WinUI, for the Windows version. Each has the name of its
/// resource there.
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
    required this.controlStrokeColorOnAccentTertiary,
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
    required this.layerOnMicaBaseAltFillColorDefault,
    required this.layerOnMicaBaseAltFillColorSecondary,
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

  /// `ControlStrokeColorOnAccentTertiary`; in high contrast the
  /// `HighlightText` that the line in a split button that is on has there.
  final Color controlStrokeColorOnAccentTertiary;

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

  /// `LayerOnMicaBaseAltFillColorDefault`.
  final Color layerOnMicaBaseAltFillColorDefault;

  /// `LayerOnMicaBaseAltFillColorSecondary`.
  final Color layerOnMicaBaseAltFillColorSecondary;

  /// The colours in light mode.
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
    controlStrokeColorOnAccentTertiary: Color(0x37000000),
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
    layerOnMicaBaseAltFillColorDefault: Color(0xB3FFFFFF),
    layerOnMicaBaseAltFillColorSecondary: Color(0x0A000000),
  );

  /// The colours in dark mode.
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
    controlStrokeColorOnAccentTertiary: Color(0x37000000),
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
    layerOnMicaBaseAltFillColorDefault: Color(0x733A3A3A),
    layerOnMicaBaseAltFillColorSecondary: Color(0x0FFFFFFF),
  );

  /// The colours in high contrast.
  static const Fluent2WinColors highContrast = Fluent2WinColors._(
    textFillColorPrimary: fluent2ContrastInk,
    textFillColorSecondary: fluent2ContrastInk,
    textFillColorTertiary: fluent2ContrastInk,
    textFillColorDisabled: fluent2ContrastOff,
    textFillColorInverse: fluent2ContrastPage,
    textOnAccentFillColorPrimary: fluent2ContrastPage,
    textOnAccentFillColorSecondary: fluent2ContrastPage,
    textOnAccentFillColorDisabled: fluent2ContrastPage,
    controlFillColorDefault: fluent2ContrastPage,
    controlFillColorSecondary: fluent2ContrastPointed,
    controlFillColorTertiary: fluent2ContrastPointed,
    controlFillColorDisabled: fluent2ContrastPage,
    controlFillColorInputActive: fluent2ContrastPage,
    controlStrongFillColorDefault: fluent2ContrastInk,
    controlStrongFillColorDisabled: fluent2ContrastOff,
    controlSolidFillColorDefault: fluent2ContrastPage,
    subtleFillColorSecondary: fluent2ContrastPointed,
    subtleFillColorTertiary: fluent2ContrastPointed,
    controlAltFillColorSecondary: fluent2ContrastPage,
    controlAltFillColorTertiary: fluent2ContrastPointed,
    controlAltFillColorQuarternary: fluent2ContrastPointed,
    accentFillColorDisabled: fluent2ContrastOff,
    controlStrokeColorDefault: fluent2ContrastInk,
    controlStrokeColorSecondary: fluent2ContrastInk,
    controlStrokeColorOnAccentDefault: fluent2ContrastInk,
    controlStrokeColorOnAccentSecondary: fluent2ContrastInk,
    controlStrokeColorOnAccentTertiary: fluent2ContrastPage,
    controlStrongStrokeColorDefault: fluent2ContrastInk,
    controlStrongStrokeColorDisabled: fluent2ContrastOff,
    cardStrokeColorDefault: fluent2ContrastInk,
    surfaceStrokeColorDefault: fluent2ContrastInk,
    surfaceStrokeColorFlyout: fluent2ContrastInk,
    dividerStrokeColorDefault: fluent2ContrastInk,
    cardBackgroundFillColorDefault: fluent2ContrastPage,
    cardBackgroundFillColorSecondary: fluent2ContrastPage,
    layerFillColorDefault: fluent2ContrastPage,
    layerFillColorAlt: fluent2ContrastPage,
    smokeFillColorDefault: Color(0x4D000000),
    solidBackgroundFillColorBase: fluent2ContrastPage,
    solidBackgroundFillColorBaseAlt: fluent2ContrastPage,
    solidBackgroundFillColorTertiary: fluent2ContrastPage,
    systemFillColorSuccess: fluent2ContrastInk,
    systemFillColorCaution: fluent2ContrastInk,
    systemFillColorCritical: fluent2ContrastInk,
    systemFillColorAttentionBackground: fluent2ContrastPage,
    systemFillColorSuccessBackground: fluent2ContrastPage,
    systemFillColorCautionBackground: fluent2ContrastPage,
    systemFillColorCriticalBackground: fluent2ContrastPage,
    focusStrokeColorOuter: fluent2ContrastBright,
    focusStrokeColorInner: fluent2ContrastPage,
    subtleFillColorTransparent: Color(0x00000000),
    controlAltFillColorDisabled: Color(0x00000000),
    layerOnMicaBaseAltFillColorDefault: fluent2ContrastPointed,
    layerOnMicaBaseAltFillColorSecondary: fluent2ContrastPointed,
  );

  /// The colours for [t].
  static Fluent2WinColors of(Fluent2ThemeData t) =>
      identical(t.colors, fluent2ContrastColors)
      ? highContrast
      : t.isDark
      ? dark
      : light;
}

/// The accent colours of the Windows version, from the theme's brand colour.
@immutable
final class Fluent2WinAccent {
  const Fluent2WinAccent._({required this.fill, required this.text});

  /// The accent as a background, such as a primary button.
  final Color fill;

  /// The accent as a text.
  final Color text;

  /// [fill] while hovered.
  Color get fillSecondary => fill.withValues(alpha: 0.9);

  /// [fill] while pressed.
  Color get fillTertiary => fill.withValues(alpha: 0.8);

  static final Expando<Fluent2WinAccent> _made = Expando();

  /// The accent colours for [t].
  static Fluent2WinAccent of(Fluent2ThemeData t) =>
      _made[t] ??= _derive(t.brandVariants, dark: t.isDark);

  // Shade n is ramp[n ~/ 10 - 1]: Dark1 70, Dark2 60; Light2 120, Light3 140.
  static Fluent2WinAccent _derive(List<Color> ramp, {required bool dark}) =>
      dark
      ? Fluent2WinAccent._(fill: ramp[11], text: ramp[13])
      : Fluent2WinAccent._(fill: ramp[6], text: ramp[5]);
}

/// The sizes and durations of the Windows version, from WinUI.
abstract final class Fluent2WinMetrics {
  /// How long the pointer rests on an entry before its submenu opens, WinUI's
  /// DefaultMenuShowDelay.
  static const Duration submenuDelay = Duration(milliseconds: 400);

  /// The corners of a control.
  static const double controlCorner = 4;

  /// The corners of menus, dialogs and tooltips.
  static const double overlayCorner = 8;

  /// The height of a control.
  static const double controlHeight = 32;

  /// The space inside a button.
  static const EdgeInsets buttonPadding = EdgeInsets.fromLTRB(11, 5, 11, 6);

  /// The space inside a text field.
  static const EdgeInsets textPadding = EdgeInsets.fromLTRB(10, 5, 6, 6);

  /// The bottom border of a text field with the focus.
  static const double textFocusedBottom = 2;

  /// The size of a switch.
  static const Size switchTrack = Size(40, 20);

  /// The handle of a switch.
  static const double knobRest = 12;

  /// The handle of a switch while hovered.
  static const double knobHover = 14;

  /// The handle of a switch while pressed.
  static const Size knobPressed = Size(17, 14);

  /// How far the handle of a switch moves.
  static const double knobTravel = 20;

  /// The size of a checkbox.
  static const double checkBox = 20;

  /// The size of the check mark.
  static const double checkGlyph = 12;

  /// The dash of a checkbox that is partly checked.
  static const Size checkDash = Size(8, 1);

  /// The size of a radio button.
  static const double radio = 20;

  /// The dot of a radio button.
  static const double radioDot = 12;

  /// The dot while hovered or disabled.
  static const double radioDotHover = 14;

  /// The dot while pressed.
  static const double radioDotPressed = 10;

  /// The size of a slider's handle.
  static const double sliderThumb = 18;

  /// The dot in a slider's handle, before it is scaled.
  static const double sliderInner = 12;

  /// The scale of the dot in a slider's handle.
  static const double sliderInnerRest = 0.86;

  /// Its scale while hovered or disabled.
  static const double sliderInnerHover = 1.167;

  /// Its scale while pressed.
  static const double sliderInnerPressed = 0.71;

  /// The height of a slider's track.
  static const double sliderTrack = 4;

  /// The width of the navigation pane (`OpenPaneLength`).
  static const double paneWidth = 320;

  /// The height of an item in the navigation pane.
  static const double paneItem = 36;

  /// The space between an item's icon and its label, which starts 48 from the
  /// pane's edge.
  static const double paneItemGap = 14;

  /// How far an item in a group is set in, for each group it is in.
  static const double paneIndent = 31;

  /// The height of a heading in the navigation pane.
  static const double paneHeading = 40;

  /// The space at the start of a heading, from the pane's edge.
  static const double paneHeadingStart = 16;

  /// The space around a line in the navigation pane.
  static const EdgeInsets paneLineMargin = EdgeInsets.only(top: 3, bottom: 4);

  /// The background of an item in a tree lies this far inside its row.
  static const EdgeInsets treeMargin = EdgeInsets.symmetric(
    horizontal: 4,
    vertical: 2,
  );

  /// The space over and under the line of an item in a tree, which is 20.
  static const EdgeInsets treePadding = EdgeInsets.only(top: 3, bottom: 5);

  /// How far an item of a tree is set in, for each level.
  static const double treeIndent = 16;

  /// The space at the sides of an item's arrow, which is 12.
  static const double treeArrowGap = 14;

  /// The space before the check box of an item, and after it.
  static const double treeCheckStart = 10, treeCheckEnd = 12;

  /// The height of a title bar with no more than an icon and words.
  static const double titleBar = 32;

  /// The height of a title bar with controls in it.
  static const double titleBarTall = 48;

  /// The height of a title bar with tabs in it.
  static const double titleBarTabs = tabViewTop + tabViewItem;

  /// The height of a line of words in a title bar.
  static const double titleBarLine = 16;

  /// The space at the start of a title bar and round its buttons.
  static const double titleBarEdge = 2;

  /// The space before the icon of a title bar.
  static const double titleBarGap = 14;

  /// The back button and the menu button of a title bar.
  static const double titleBarButton = 40;

  /// An icon in a title bar.
  static const double titleBarGlyph = 16;

  /// What stays empty in a title bar, to take hold of the window.
  static const double titleBarHold = 48;

  /// The widest that the middle of a title bar gets: the search field of
  /// Microsoft's WinUI Gallery.
  static const double titleBarContent = 580;

  /// Below it a title bar with controls in the middle shows no title.
  static const double titleBarNarrow = 640;

  /// The minimize, maximize and close buttons of a window, from Windows
  /// Terminal (MIT), which draws its own.
  static const double windowButton = 46;

  /// The sign in a button of a window.
  static const double windowGlyph = 10;

  /// The close button of a window while hovered.
  static const Color closeButton = Color(0xFFC42B1C);

  /// The space over the tabs of open documents.
  static const double tabViewTop = 8;

  /// The height of a tab.
  static const double tabViewItem = 32;

  /// The largest radius with which the selected tab runs out into the page.
  static const double tabViewFoot = 4;

  /// The space in a tab, without and with a close button.
  static const EdgeInsetsDirectional tabViewPadding =
          EdgeInsetsDirectional.only(start: 9, end: 9),
      tabViewClosePadding = EdgeInsetsDirectional.only(start: 9, end: 5);

  /// The icon of a tab, and the space after it.
  static const double tabViewIcon = 16, tabViewIconGap = 10;

  /// The buttons in the row of tabs, and the sign in them.
  static const Size tabViewButton = Size(32, 24);

  /// The sign in those buttons.
  static const double tabViewGlyph = 12;

  /// The space between a tab's text and its close button.
  static const double tabViewCloseGap = 4;

  /// The space between the tabs and the buttons beside them, and round these.
  static const double tabViewButtonGap = 3, tabViewEdge = 8;

  /// How far a line between two tabs stays from their top and bottom.
  static const double tabViewLineInset = 8;

  /// The width of the arrow's column on a group in the navigation pane.
  static const double paneChevron = 40;

  /// The space around an item in the navigation pane.
  static const EdgeInsets paneItemMargin = EdgeInsets.symmetric(
    horizontal: 4,
    vertical: 2,
  );

  /// The bar beside the selected item in the navigation pane.
  static const Size paneIndicator = Size(3, 16);

  /// The corners of that bar.
  static const double paneIndicatorCorner = 2;

  /// The least height of a message bar.
  static const double infoBarMinHeight = 48;

  /// The space inside a dialog.
  static const double dialogPadding = 24;

  /// The space between the buttons of a dialog.
  static const double dialogButtonSpacing = 8;

  /// The least width of a dialog.
  static const double dialogMinWidth = 320;

  /// The greatest width of a dialog.
  static const double dialogMaxWidth = 548;

  /// The space under the title of a dialog.
  static const double dialogTitleGap = 12;

  /// The least width of a teaching popover.
  static const double teachingTipMinWidth = 320;

  /// The greatest width of a teaching popover.
  static const double teachingTipMaxWidth = 336;

  /// The space inside a teaching popover.
  static const double teachingTipPadding = 12;

  /// The space between the title, the content and the buttons of a teaching
  /// popover.
  static const double teachingTipGap = 12;

  /// The space between the buttons of a teaching popover.
  static const double teachingTipButtonSpacing = 8;

  /// The height of a list row.
  static const double listItem = 40;

  /// The height of a menu row.
  static const double menuItem = 32;

  /// The height of a command bar.
  static const double commandBar = 48;

  /// The height of a button in a command bar, and the width of one that shows
  /// only its icon.
  static const double commandButton = 36;

  /// The space at each side of a button in a command bar.
  static const double commandMargin = 2;

  /// The space inside a button with a label in a command bar.
  static const double commandPadding = 10;

  /// The space between the icon and the label of a command.
  static const double commandGap = 8;

  /// An icon in a command bar.
  static const double commandGlyph = 16;

  /// The space at the start of a command bar.
  static const double commandBarEdge = 4;

  /// The height of the line between two commands.
  static const double commandLine = 32;

  /// The room over and under the rows of a menu, inside its border.
  static const EdgeInsets menuPadding = EdgeInsets.symmetric(vertical: 2);

  /// The room round the background of a menu row.
  static const EdgeInsets menuItemMargin = EdgeInsets.symmetric(
    horizontal: 4,
    vertical: 2,
  );

  /// The room over and under a line in a menu, which reaches its sides.
  static const double menuLineMargin = 1;

  /// The space at the sides of a menu row.
  static const double menuItemPadding = 11;

  /// The column of the check mark and that of the icon in a menu.
  static const double menuItemColumn = 28;

  /// The icon of a menu row.
  static const double menuItemIcon = 16;

  /// The space before a menu row's shortcut and before the arrow of a submenu.
  static const double menuItemEndGap = 24;

  /// The dot of the chosen one of several in a menu, as wide as in Microsoft's
  /// picture of a `RadioMenuFlyoutItem`.
  static const double menuItemDot = 6;

  /// How far a submenu stands over the menu beside it, which its border
  /// already covers by 1 (`c_subMenuOverlap` is 4).
  static const double submenuShift = 3;

  /// The least width of a menu (`FlyoutThemeMinWidth`).
  static const double menuMinWidth = 96;

  /// The greatest width of a menu (`FlyoutThemeMaxWidth`).
  static const double menuMaxWidth = 456;

  /// The background of a letter shown while Alt is held (`KeyTipBackground`),
  /// in the light and in the dark.
  static const Color keyTipFill = Color(0xFF767676);

  /// The letter on it (`KeyTipForeground`).
  static const Color keyTipInk = Color(0xFFFFFFFF);

  /// The space round that letter.
  static const double keyTipPadding = 4;

  /// The clear border round its background.
  static const double keyTipBorder = 1;

  /// The space round a name in a menu bar.
  static const double menuBarItemMargin = 4;

  /// The space at the sides of a name in a menu bar.
  static const double menuBarItemPadding = 10;

  /// The duration of a colour change.
  static const Duration faster = Duration(milliseconds: 83);

  /// A short duration.
  static const Duration fast = Duration(milliseconds: 167);

  /// A normal duration.
  static const Duration normal = Duration(milliseconds: 250);

  /// The curve for what appears or grows.
  static const Curve fastOutSlowIn = Cubic(0, 0, 0, 1);

  /// The curve for what moves.
  static const Curve pointToPoint = Cubic(0.55, 0.55, 0, 1);

  /// How long the bar in the navigation pane moves.
  static const Duration paneSelection = Duration(milliseconds: 600);

  /// The curve of the first third of that move.
  static const Curve paneStretch = Cubic(0.9, 0.1, 1, 0.2);

  /// The curve of the rest of that move.
  static const Curve paneContract = Cubic(0.1, 0.9, 0.2, 1);
}

/// The kind of border of a control in the Windows version.
enum Fluent2WinElevationBorder {
  /// For a button.
  control,

  /// For a primary button.
  accent,

  /// For a text field.
  text,
}

/// Paints a border with one stronger edge, as controls have in WinUI.
class Fluent2WinElevationBorderPainter extends CustomPainter {
  /// The border of [kind] in [t].
  factory Fluent2WinElevationBorderPainter.of(
    Fluent2ThemeData t,
    Fluent2WinElevationBorder kind,
    BorderRadius radius,
  ) {
    final w = Fluent2WinColors.of(t);
    return switch (kind) {
      Fluent2WinElevationBorder.control => Fluent2WinElevationBorderPainter(
        edge: w.controlStrokeColorDefault,
        lip: w.controlStrokeColorSecondary,
        depth: 3,
        bottom: !t.isDark,
        radius: radius,
      ),
      Fluent2WinElevationBorder.accent => Fluent2WinElevationBorderPainter(
        edge: w.controlStrokeColorOnAccentDefault,
        lip: w.controlStrokeColorOnAccentSecondary,
        depth: 3,
        bottom: true,
        radius: radius,
      ),
      Fluent2WinElevationBorder.text => Fluent2WinElevationBorderPainter(
        edge: w.controlStrokeColorDefault,
        lip: w.controlStrongStrokeColorDefault,
        depth: 2,
        bottom: true,
        radius: radius,
      ),
    };
  }

  /// A border of [edge] with [lip] at the bottom or the top.
  const Fluent2WinElevationBorderPainter({
    required this.edge,
    required this.lip,
    required this.depth,
    required this.bottom,
    required this.radius,
  });

  /// The colour of the border.
  final Color edge;

  /// The colour of the stronger edge.
  final Color lip;

  /// How far the change between the two colours reaches.
  final double depth;

  /// Whether the stronger edge is at the bottom.
  final bool bottom;

  /// The corners.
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
  bool shouldRepaint(Fluent2WinElevationBorderPainter old) =>
      old.edge != edge ||
      old.lip != lip ||
      old.depth != depth ||
      old.bottom != bottom ||
      old.radius != radius;
}

/// The background of a menu or another floating part in the Windows version.
class Fluent2WinSurface extends StatelessWidget {
  /// A background for [child].
  const Fluent2WinSurface({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.shadows,
    this.fill,
    this.edge,
    super.key,
  });

  /// The content.
  final Widget child;

  /// The space around [child].
  final EdgeInsetsGeometry padding;

  /// The shadows.
  final List<BoxShadow>? shadows;

  /// A solid colour instead of the see-through one.
  final Color? fill;

  /// The colour of the border; when null, the one of WinUI.
  final Color? edge;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final radius = BorderRadius.circular(t.radiusXLarge);
    final inner = Padding(padding: padding, child: child);
    final solid = fill;
    return DecoratedBox(
      decoration: RawBoxDecoration(borderRadius: radius, boxShadow: shadows),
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

/// The background of a menu, for both versions.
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
      look.backgroundColor == null &&
      look.shape == null &&
      look.corners == null &&
      look.side == null &&
      look.sideColor == null) {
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

/// The page colour without transparency.
Color fluent2SolidBackground(Fluent2ThemeData t) {
  final g = t.background;
  if (g.a >= 1) return g;
  return Color.alphaBlend(
    g,
    Fluent2WinColors.of(t).solidBackgroundFillColorBase,
  );
}

/// The background of a menu or list row in the Windows version; null in the web
/// version and for a selected row.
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

/// The background of a card in the Windows version.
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
