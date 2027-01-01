import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'haptics.dart' show RawHaptics;
import 'page_transitions.dart' show RawPageRoute;
import 'shortcut_label.dart' show rawShortcutLabel;
import 'tap_target.dart' show RawDensity, RawInput, RawTapTargets;
import 'text_field.dart' show RawTextField;

/// Makes ui_core's widgets below it behave as on [platform], as
/// `ThemeData.platform` does for Material's. Use it to preview one platform on
/// another, or in a test.
///
/// These follow it: a [RawTextField]'s caret, taps, handles and menu, the swipe
/// back of a [RawPageRoute], [RawTapTargets.of], [RawHaptics.of] and
/// [RawDevice.of].
///
/// These don't: a text field's editing keys, spell check, [rawShortcutLabel],
/// [RawDensity.adaptivePlatformDensity] and scrolling. Set the density in the
/// theme, and scrolling with a [ScrollConfiguration]:
///
/// ```dart
/// RawPlatformScope(
///   platform: TargetPlatform.iOS,
///   child: ScrollConfiguration(
///     behavior: ScrollConfiguration.of(context)
///         .copyWith(platform: TargetPlatform.iOS),
///     child: const Text('Preview'),
///   ),
/// )
/// ```
///
/// {@category Styles & themes}
class RawPlatformScope extends InheritedTheme {
  /// Sets [platform] for [child].
  const RawPlatformScope({
    super.key,
    required this.platform,
    required super.child,
  });

  /// The platform the widgets below behave as.
  final TargetPlatform platform;

  /// The nearest scope's platform; null without one. [context] is rebuilt when
  /// it changes.
  static TargetPlatform? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawPlatformScope>()?.platform;

  /// The nearest scope's platform, or the device's ([defaultTargetPlatform]).
  /// [context] is rebuilt when it changes.
  static TargetPlatform of(BuildContext context) =>
      maybeOf(context) ?? defaultTargetPlatform;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RawPlatformScope(platform: platform, child: child);

  @override
  bool updateShouldNotify(RawPlatformScope oldWidget) =>
      platform != oldWidget.platform;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<TargetPlatform>('platform', platform));
  }
}

/// What an app runs on: a phone, a tablet or a desktop. Use it to choose
/// between designs for these devices.
///
/// It doesn't say how wide the page is: a desktop's window can be as narrow as
/// a phone. For a layout, such as a bar or a sidebar, ask for the width.
///
/// {@category Styles & themes}
enum RawDevice {
  /// A phone with Android or iOS, upright or on its side.
  phone,

  /// A tablet with Android or iPadOS.
  tablet,

  /// A computer with macOS, Windows or Linux, however small the window is.
  desktop;

  /// The device at [context], in a browser too. [context] is rebuilt when it
  /// changes.
  ///
  /// The platform is that of [RawPlatformScope.of]. With Android and iOS the
  /// shorter side of [MediaQueryData.size] decides: from 600 it is a [tablet].
  /// An app beside another one on a tablet can get the size of a [phone].
  ///
  /// To show a phone's design in a frame on a desktop, set both:
  ///
  /// ```dart
  /// MediaQuery(
  ///   data: MediaQuery.of(context).copyWith(size: const Size(390, 844)),
  ///   child: const RawPlatformScope(
  ///     platform: TargetPlatform.iOS,
  ///     child: Text('Preview'),
  ///   ),
  /// )
  /// ```
  static RawDevice of(BuildContext context) {
    final platform = RawPlatformScope.of(context);
    if (RawInput.forPlatform(platform) == RawInput.pointer) return desktop;
    return MediaQuery.sizeOf(context).shortestSide < 600 ? phone : tablet;
  }
}
