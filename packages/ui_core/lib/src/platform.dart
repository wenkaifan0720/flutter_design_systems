import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'haptics.dart' show RawHaptics;
import 'localizations.dart' show RawWidgetsLocalizations;
import 'page_transitions.dart' show RawPageRoute;
import 'shortcut_label.dart' show rawShortcutLabel;
import 'tap_target.dart' show RawDensity, RawTapTargets;
import 'text_field.dart' show RawTextField;
import 'text_selection.dart' show RawTextMagnifier, RawTextSelectionMenu;

/// The platform whose behaviour ui_core's parts follow below it, as
/// `ThemeData.platform` is for Material's widgets: a preview that draws one
/// platform's screen on another device puts one round what it draws, and so
/// can a test.
///
/// [of] gives the nearest scope's platform, and the device's
/// ([defaultTargetPlatform]) where none stands above. What follows it is what
/// follows `ThemeData.platform` in Material's widgets:
///
///  * [RawTextField]'s caret (its rounded corners, offset and fade on iOS and
///    macOS), its taps, long presses and drags (iOS's caret at a word's edge
///    on a tap, a desktop's at the pointer), its lens over a drag
///    ([RawTextMagnifier] and the default lens), its force press, its focus
///    following a screen reader, its default handles, its default
///    [RawTextField.maxLengthEnforcement], and its menu hiding while a drag
///    selects on a desktop.
///  * [RawTextSelectionMenu]'s layout: a bar on phones, a list on desktops.
///  * The menu's words from [RawWidgetsLocalizations.of]: Apple's ("Select
///    All", "Share...") on iOS and macOS.
///  * [RawPageRoute]'s swipe back on iOS.
///  * [RawTapTargets.of]'s input, a finger or a pointer, where the targets
///    set none.
///  * [RawHaptics.of]'s default long-press haptic.
///
/// What the device does stays the device's, as it does under Material: a
/// text field's editing keys (Flutter's own) and spell check, iOS's own edit
/// menu, shortcut labels ([rawShortcutLabel]), the system font's proportions
/// and [RawDensity.adaptivePlatformDensity].
///
/// Scroll physics are [ScrollConfiguration]'s. A host that changes the
/// platform for them too sets it there as well, as `MaterialApp`'s scroll
/// behaviour does from `ThemeData.platform`:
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
/// A scope inside another replaces it for its subtree. It is an
/// [InheritedTheme], so what an overlay builds from a context below it (a
/// text field's handles and menu) follows it too.
///
/// {@category Styles & themes}
class RawPlatformScope extends InheritedTheme {
  /// Puts [platform] in force for [child].
  const RawPlatformScope({
    super.key,
    required this.platform,
    required super.child,
  });

  /// The platform whose behaviour the parts below follow.
  final TargetPlatform platform;

  /// The nearest scope's platform at [context], or null where none stands
  /// above. [context] builds again when it changes.
  static TargetPlatform? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawPlatformScope>()?.platform;

  /// The platform in force at [context]: the nearest scope's, else the
  /// device's ([defaultTargetPlatform]). [context] builds again when it
  /// changes.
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
