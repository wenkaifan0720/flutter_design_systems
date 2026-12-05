/// The bottom inset a shell's bar asks its pages to keep clear:
/// [RawShellInsets].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The bottom inset the shell's bar asks every branch root to keep clear:
/// published by a design system's shell over its branch container (and by a
/// preview that stands the bar under a lone page), spent by the system's
/// screen on its scroll padding and by its toast on its inset. An app that
/// builds its own shell publishes one over its pages the same way.
///
/// ```dart
/// RawShellInsets(bottomInset: 80, child: const Text('Today'))
/// ```
///
/// {@category Navigation & shell}
class RawShellInsets extends InheritedWidget {
  /// Creates a [RawShellInsets].
  const RawShellInsets({
    required this.bottomInset,
    required super.child,
    super.key,
  });

  /// The height above the screen's bottom edge a page keeps clear, as the
  /// system measures it (its bar, any accessory, any bottom inset it
  /// covers).
  final double bottomInset;

  /// The bottom inset [context]'s page keeps clear: the published one on a
  /// root, 0 outside any shell and on any route that is not first in its
  /// navigator — a pushed page, where the bar has yielded, or a sheet,
  /// which covers it.
  static double of(BuildContext context) =>
      ModalRoute.of(context)?.isFirst == false
      ? 0
      : context
                .dependOnInheritedWidgetOfExactType<RawShellInsets>()
                ?.bottomInset ??
            0.0;

  @override
  bool updateShouldNotify(RawShellInsets oldWidget) =>
      bottomInset != oldWidget.bottomInset;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('bottomInset', bottomInset));
  }
}
