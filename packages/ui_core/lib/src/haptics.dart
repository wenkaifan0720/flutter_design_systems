/// Haptics, as one table: the moments ui_core's behaviours mark with a
/// haptic (a wheel's detent, a slider's tick, a long press that opened
/// something, a drag passing the point where letting go acts), each one
/// callback an app or a design system swaps or silences.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'platform.dart';

/// The haptics ui_core's behaviours play: one callback per moment; a null
/// callback plays nothing.
///
/// The default plays the platform's own: [HapticFeedback.selectionClick]
/// for a step, the platform's long-press feedback (Android's vibration, as
/// `Feedback.forLongPress` plays it; iOS's medium impact) and
/// [HapticFeedback.lightImpact] for a threshold. Platforms with no haptics
/// (desktop, the web) ignore them.
///
/// A behaviour reads the table where it plays, with [of]; a
/// [RawHapticsScope] above it swaps the table for its subtree:
/// [RawHaptics.silent] for none, or a table of the design system's or the
/// app's own. Under flutter_test no haptic plays (the platform message has
/// no receiver); a test that checks one gives a table that records.
///
/// ```dart
/// RawHaptics.of(context).selectionChanged?.call();
/// ```
///
/// {@category Motion & haptics}
@immutable
class RawHaptics {
  /// A table of the given callbacks; each defaults to the platform's own.
  const RawHaptics({
    this.selectionChanged = HapticFeedback.selectionClick,
    this.longPress = _longPress,
    this.thresholdCrossed = HapticFeedback.lightImpact,
  });

  /// A table that plays nothing.
  const RawHaptics.silent()
    : selectionChanged = null,
      longPress = null,
      thresholdCrossed = null;

  /// A step from one value to the next: a wheel's row crossing its centre,
  /// a slider's thumb crossing a division, a rating's step while dragged.
  /// Null plays nothing.
  final VoidCallback? selectionChanged;

  /// A long press that opened something (a context menu) or lifted it
  /// (a row to reorder). Null plays nothing.
  final VoidCallback? longPress;

  /// A drag passing the point where letting go acts (a swipe row's action,
  /// a sheet's dismiss). Null plays nothing.
  final VoidCallback? thresholdCrossed;

  /// The table in force at [context]: the nearest [RawHapticsScope]'s,
  /// else the platform's own (`const RawHaptics()`).
  ///
  /// The default long press plays the haptic of the platform
  /// [RawPlatformScope.of] gives at [context], as Material's
  /// `Feedback.forLongPress` follows `ThemeData.platform`.
  static RawHaptics of(BuildContext context) {
    final haptics =
        context
            .dependOnInheritedWidgetOfExactType<RawHapticsScope>()
            ?.haptics ??
        const RawHaptics();
    final platform = RawPlatformScope.maybeOf(context);
    if (platform == null || haptics.longPress != _longPress) return haptics;
    return RawHaptics(
      selectionChanged: haptics.selectionChanged,
      longPress: _longPressOn(platform),
      thresholdCrossed: haptics.thresholdCrossed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RawHaptics &&
      other.selectionChanged == selectionChanged &&
      other.longPress == longPress &&
      other.thresholdCrossed == thresholdCrossed;

  @override
  int get hashCode =>
      Object.hash(selectionChanged, longPress, thresholdCrossed);
}

// The platform's long-press feedback: Android's and Fuchsia's vibration (as
// Flutter's Feedback.forLongPress), iOS's medium impact (UIKit's context
// menus); nothing elsewhere.
void _longPress() => _longPressOn(defaultTargetPlatform)();

// [platform]'s long-press feedback, one function per platform's, so a table
// built for a scope compares equal to another for the same platform.
VoidCallback _longPressOn(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android || TargetPlatform.fuchsia => _vibrate,
  TargetPlatform.iOS => _mediumImpact,
  TargetPlatform.linux ||
  TargetPlatform.macOS ||
  TargetPlatform.windows => _noLongPress,
};

void _vibrate() => HapticFeedback.vibrate();

void _mediumImpact() => HapticFeedback.mediumImpact();

void _noLongPress() {}

/// Puts [haptics] in force for [child]: the table every ui_core behaviour
/// below reads with [RawHaptics.of].
///
/// ```dart
/// const RawHapticsScope(haptics: RawHaptics.silent(), child: Text('Quiet'))
/// ```
///
/// {@category Motion & haptics}
class RawHapticsScope extends InheritedWidget {
  /// Puts [haptics] in force for [child].
  const RawHapticsScope({
    super.key,
    required this.haptics,
    required super.child,
  });

  /// The table for the subtree.
  final RawHaptics haptics;

  @override
  bool updateShouldNotify(RawHapticsScope oldWidget) =>
      haptics != oldWidget.haptics;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RawHaptics>('haptics', haptics));
  }
}
