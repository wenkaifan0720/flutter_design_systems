import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import 'parts/behaviour_platform.dart';

/// Shared hit-target minima for desktop chrome, controls and kit composites.
///
/// ```dart
/// SizedBox(height: RetroDesktopChromeMetrics.targetOf(context))
/// ```
abstract final class RetroDesktopChromeMetrics {
  /// The least height a control reaches under a pointer: the look's press
  /// height on a desk, round its 38 px surfaces. Across, a desk control reaches
  /// the pointer's minimum (`RawTapTargets`, 24).
  static const double target = 40;

  /// Whether a finger reaches the controls at [context]: by the app's
  /// `RawTapTargets` input, else the platform the look's host keeps.
  static bool touchOf(BuildContext context) =>
      RawTapTargets.of(context)
          .inputOn(RetroDesktopBehaviourPlatform.of(context)) ==
      RawInput.touch;

  /// The least a control reaches at [context]: the finger's minimum in effect
  /// where a finger reaches the controls, else the desk's [target] (never
  /// under the pointer's minimum in effect).
  static double targetOf(BuildContext context) {
    final floors = RawTapTargets.of(context);
    return touchOf(context)
        ? floors.touch.height
        : math.max(target, floors.pointer.height);
  }
}
