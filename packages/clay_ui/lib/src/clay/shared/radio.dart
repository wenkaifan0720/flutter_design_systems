/// A radio button for components that choose one of several options.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A radio button that [builder] draws, for a component of your own that
/// chooses one of several options. It needs a [RadioGroup] above it.
///
/// ```dart
/// ClayGroupRadio<String>(value: 'week', label: 'Week', builder: (context, states) => Text(states.contains(WidgetState.selected) ? 'Week, chosen' : 'Week'))
/// ```
class ClayGroupRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const ClayGroupRadio({
    super.key,
    required this.value,
    required this.label,
    required this.builder,
    this.enabled = true,
    this.toggleable = false,
  });

  /// The value it stands for.
  final T value;

  /// The name for a screen reader.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether a press on the chosen one deselects it.
  final bool toggleable;

  /// Draws the radio button in its states.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: RawRadioButton<T>(
      value: value,
      toggleable: toggleable,
      groupRegistry: RadioGroup.maybeOf<T>(context),
      enabled: enabled,
      // Hit all over, between the face's painted parts too: RawRadio takes a
      // press only where its face is hit.
      builder: (context, radio, radioStates) => Semantics(
        label: label,
        child: ExcludeSemantics(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            child: builder(context, {
              ...radioStates,
              if (radio.downPosition != null) WidgetState.pressed,
            }),
          ),
        ),
      ),
    ),
  );
}
