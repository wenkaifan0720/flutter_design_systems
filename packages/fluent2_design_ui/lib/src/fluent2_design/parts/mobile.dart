// Fluent 2 on a phone: what its parts have in common, read from Fluent UI Apple
// (the *TokenSet.swift files at b2be72ba) and Fluent UI Android (token/
// controlTokens at 4ecb8bd4), both MIT. Each part's own measures stand with the
// part. Not exported.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCorner;

import '../chrome_metrics.dart';
import '../theme.dart';
import 'relief.dart';
import 'windows.dart';

/// Whether [t] shows Fluent 2 for phones.
bool fluent2OnMobile(Fluent2ThemeData t) => t.device == Fluent2Device.mobile;

/// The sizes, colours and text that only a phone's design has.
abstract final class Fluent2Mobile {
  /// [ios] with iOS's sizes, else [android].
  static T pick<T>(Fluent2ThemeData t, T ios, T android) =>
      t.onApple ? ios : android;

  /// The grey of a switch that is off, a search field and a row of pills: the
  /// kits' `background5`, 94 % white in light mode and 24 % in dark mode.
  static Color well(Fluent2ThemeData t) =>
      t.isDark ? t.colors.neutralBackground1Hover : t.colors.neutralBackground4;

  /// The least height of a page's top bar, or of the [first] page's: 44 and 48
  /// with iOS (NavigationBarTokenSet.swift), 56 with Android (AppBar.kt).
  static double topBar(Fluent2ThemeData t, {required bool first}) =>
      !fluent2OnMobile(t)
      ? Fluent2ChromeMetrics.barHeight
      : pick(t, first ? 48 : 44, 56);

  /// The name of a page in its top bar: the kits' `title1` on the [first] page,
  /// `body1Strong` with iOS and `title2` with Android on the others.
  static TextStyle topBarTitle(Fluent2ThemeData t, {required bool first}) =>
      !fluent2OnMobile(t)
      ? t.subtitle1
      : first
      ? t.title2
      : pick(t, t.body1Strong, t.subtitle1);

  /// The height of the bar at the bottom: 48 with iOS (TabBarTokenSet.swift);
  /// with Android 8 and 4 round an icon and a line of text (TabItemTokens.kt).
  static double tabBar(Fluent2ThemeData t) =>
      !fluent2OnMobile(t) ? Fluent2ChromeMetrics.tabBarHeight : pick(t, 48, 54);

  /// The text of a tab in that bar, which has one weight on a phone.
  static TextStyle tabLabel(Fluent2ThemeData t, {required bool selected}) =>
      fluent2OnMobile(t)
      ? t.caption2
      : selected
      ? t.caption1Strong
      : t.caption1;

  /// The least height of a row in a menu or a list of options: on a phone a
  /// line of `body1` with 15 over and under it with iOS
  /// (PopupMenuItemCell.swift), a list's row with Android (Menu.kt).
  static double menuRow(Fluent2ThemeData t) =>
      !fluent2OnMobile(t) ? Fluent2ChromeMetrics.menuItem : pick(t, 52, 48);

  /// The line round a menu. A phone's has none: its rows reach the sides.
  static Color menuLine(Fluent2ThemeData t, List<BoxShadow>? shadows) =>
      fluent2OnMobile(t)
      ? t.colors.transparentStroke
      : fluent2FloatingLine(t, shadows);

  /// The room round a menu's rows, which reach a phone's menu's sides.
  static EdgeInsets menuPadding(Fluent2ThemeData t) => fluent2OnWindows(t)
      ? Fluent2WinMetrics.menuPadding +
            const EdgeInsets.all(Fluent2ChromeMetrics.hairline)
      : !fluent2OnMobile(t)
      ? const EdgeInsets.all(
          Fluent2ChromeMetrics.menuPadding + Fluent2ChromeMetrics.hairline,
        )
      : EdgeInsets.symmetric(vertical: pick(t, 0, Fluent2Spacing.s));

  /// The least width of a menu (PopupMenuController.swift).
  static double menuMinWidth(Fluent2ThemeData t) => fluent2OnWindows(t)
      ? Fluent2WinMetrics.menuMinWidth
      : fluent2OnMobile(t) && t.onApple
      ? 250
      : Fluent2ChromeMetrics.menuMinWidth;

  /// The greatest width of a menu.
  static double menuMaxWidth(Fluent2ThemeData t) => fluent2OnWindows(t)
      ? Fluent2WinMetrics.menuMaxWidth
      : Fluent2ChromeMetrics.menuMaxWidth;

  /// Where a menu's corners are on the corner scale: 8 on a phone.
  static RawCorner menuCorner(Fluent2ThemeData t) =>
      fluent2OnMobile(t) ? RawCorner.large : RawCorner.small;

  /// A menu's corners, 4 or on a phone 8.
  static BorderRadius menuRadius(Fluent2ThemeData t) => BorderRadius.circular(
    fluent2OnMobile(t)
        ? t.shapeScheme.corners.radius(RawCorner.large)
        : t.radiusMedium,
  );

  /// Where a dialog's and a sheet's corners are on the corner scale: 12 on a
  /// phone (BottomSheetTokenSet.swift, BottomSheetTokens.kt, DialogTokens.kt).
  static RawCorner sheetCorner(Fluent2ThemeData t) =>
      fluent2OnMobile(t) ? RawCorner.extraLarge : RawCorner.large;

  /// A dialog's and a sheet's corners, 8 or on a phone 12.
  static double sheetRadius(Fluent2ThemeData t) => fluent2OnMobile(t)
      ? t.shapeScheme.corners.radius(RawCorner.extraLarge)
      : t.radiusXLarge;

  /// The line between a bar and the page, .5 thick on a phone.
  static BorderSide barLine(Fluent2ThemeData t) => BorderSide(
    color: t.colors.neutralStroke2,
    width: fluent2OnMobile(t) ? .5 : 1,
  );

  /// Fluent's `body2` on a phone, 15 on iOS and 14 on Android, in [weight].
  static TextStyle body2(Fluent2ThemeData t, [int weight = 400]) {
    final own = t.body1;
    final (size, line, step) = pick(t, (15.0, 20.0, 17.0), (14.0, 20.0, 16.0));
    return own.copyWith(
      fontSize: (own.fontSize ?? step) * size / step,
      height: line / size,
      letterSpacing: t.onApple && own.letterSpacing != 0 ? -.23 : null,
      fontWeight: FontWeight(weight),
    );
  }
}
