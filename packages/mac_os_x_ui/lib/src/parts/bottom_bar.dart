import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'bar_surface.dart';

/// A bar at the foot of a page on a phone, for its buttons or for the field of a
/// chat.
///
/// ```dart
/// MacOsXBottomBar(
///   child: Row(
///     spacing: 10,
///     children: [
///       Expanded(
///         child: MacOsXButton(onPressed: start, child: const Text('Start')),
///       ),
///       Expanded(
///         child: MacOsXButton(
///           isDefault: true,
///           onPressed: finish,
///           child: const Text('Mark Done'),
///         ),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Navigation}
class MacOsXBottomBar extends StatelessWidget {
  /// A bar round [child].
  const MacOsXBottomBar({super.key, required this.child});

  /// What stands in it, usually a row of buttons.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawToasterKeepClear(
    child: MacOsXBarSurface(
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          // Close to the system's line at the edge, which has space of its own.
          padding: EdgeInsets.fromLTRB(
            12,
            12,
            12,
            math.max(12, MediaQuery.viewPaddingOf(context).bottom - 4),
          ),
          child: child,
        ),
      ),
    ),
  );
}
