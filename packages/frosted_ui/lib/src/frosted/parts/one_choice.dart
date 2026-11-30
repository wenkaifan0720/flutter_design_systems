/// One choice of a set, for the pressables a choice control lays out.
library;

import 'package:flutter/widgets.dart';

/// Marks the pressables under it that carry a choice (a
/// `FrostedPressable.selected` that is not null) as one choice of a mutually
/// exclusive set, as ui_core's `RawSegmentedButton` announces a segment of a
/// one-choice set: a radio, checked or not, in a mutually exclusive group,
/// not a button that is selected. The segmented pill, the filter chips, a run
/// of choice chips and the icon picker stand their choices under it. Plumbing
/// of the components.
class FrostedOneChoice extends InheritedWidget {
  /// Marks the choices in [child] as one of a set.
  const FrostedOneChoice({super.key, required super.child});

  /// Whether [context] stands under a [FrostedOneChoice].
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedOneChoice>() != null;

  @override
  bool updateShouldNotify(FrostedOneChoice oldWidget) => false;
}
