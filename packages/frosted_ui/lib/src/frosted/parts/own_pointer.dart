import 'package:flutter/widgets.dart';

/// Marks a part that answers a pointer in its own drawing (a link's words, a
/// page's dot): the surface round it takes no step and lights no rim under a
/// pointer. The keyboard's focus shows on it as on any part.
class FrostedOwnPointer extends InheritedWidget {
  /// Marks [child].
  const FrostedOwnPointer({required super.child, super.key});

  /// Whether the part here answers a pointer itself.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedOwnPointer>() != null;

  @override
  bool updateShouldNotify(FrostedOwnPointer oldWidget) => false;
}

/// Whether a pointer rests on or presses a live part in [states].
bool frostedPointed(Set<WidgetState> states) =>
    !states.contains(WidgetState.disabled) &&
    (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed));
