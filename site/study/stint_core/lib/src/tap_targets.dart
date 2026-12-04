import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawTapTargetScope, RawTapTargets;

import 'controller.dart';

/// The touch floor an app that asks for larger tap targets raises its look's
/// to: 40 by 40 under a finger, ui_core's own ([RawTapTargets.fallback]).
const largerTouchFloor = Size.square(40);

/// The tap-target floors under an edition, shared with a host through
/// [settings]: it hands over the floors the look declares
/// ([StintSettings.lookTargets]) and, while [StintSettings.largerTargets] is
/// on, raises a touch floor under [largerTouchFloor] to it with a
/// [RawTapTargetScope], as the looks' READMEs tell an app to.
///
/// It stands in the app's `builder:`, under the look's host, whose scope
/// declares the look's floors.
class StintTapTargets extends StatelessWidget {
  /// Shares the floors above [child] through [settings].
  const StintTapTargets({
    super.key,
    required this.settings,
    required this.child,
  });

  /// The settings the edition runs with.
  final StintSettings settings;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final declared = RawTapTargets.maybeOf(context);
    final look = declared ?? RawTapTargets.fallback;
    if (look != settings.lookTargets) {
      // Settings notify their listeners, so they change after the frame.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => settings.lookTargets = look,
      );
    }
    // A look with no floors of its own stands on ui_core's fallback, whose
    // touch floor is already 40 by 40: there is nothing to raise.
    if (declared == null) return child;
    // The scope stays in place, raised or not, so the toggle changes a value
    // and not the tree: the app keeps its state and its focus.
    return ListenableBuilder(
      listenable: settings,
      builder: (context, child) => RawTapTargetScope(
        targets: _raised(look) ? look.copyWith(touch: largerTouchFloor) : look,
        child: child!,
      ),
      child: child,
    );
  }

  bool _raised(RawTapTargets look) =>
      settings.largerTargets &&
      (look.touch.width < largerTouchFloor.width ||
          look.touch.height < largerTouchFloor.height);
}
