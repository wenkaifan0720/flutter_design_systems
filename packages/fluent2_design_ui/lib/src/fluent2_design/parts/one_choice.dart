/// One choice of a set, for the pressables a choice control lays out.
library;

import 'package:flutter/widgets.dart';

/// Marks the pressables under it that carry a choice (a
/// `Fluent2Pressable.selected` that is not null) as one choice of a mutually
/// exclusive set, as ui_core's `RawSegmentedButton` announces a segment of a
/// one-choice set: a radio, checked or not, in a mutually exclusive group,
/// not a button that is selected. A segmented button's track and a one-choice
/// tag group stand their items under it. Plumbing of the components.
class Fluent2OneChoice extends InheritedWidget {
  /// Marks the choices in [child] as one of a set.
  const Fluent2OneChoice({super.key, required super.child});

  /// Whether [context] stands under a [Fluent2OneChoice].
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2OneChoice>() != null;

  @override
  bool updateShouldNotify(Fluent2OneChoice oldWidget) => false;
}
