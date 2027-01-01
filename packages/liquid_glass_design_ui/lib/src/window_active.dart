import 'package:flutter/widgets.dart';

import 'sizes.dart' show macSizesAt;

/// Whether the app's window is the one in use, for the parts on it. `GlassHost` gives it.
class WindowActive extends InheritedWidget {
  /// Tells [child] whether the window is [active].
  const WindowActive({super.key, required this.active, required super.child});

  /// Whether the window is the one in use.
  final bool active;

  /// What the host says at [context]; true without one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WindowActive>()?.active ??
      true;

  @override
  bool updateShouldNotify(WindowActive old) => active != old.active;
}

/// Whether the parts at [context] are calm: a Mac's, in a window that isn't in use. Apple's controls are grey there where they were in the
/// accent; links, words, pictures and what an app coloured for its meaning keep their colour.
bool calmAt(BuildContext context) =>
    !WindowActive.of(context) && macSizesAt(context);
