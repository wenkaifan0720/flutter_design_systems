/// Radio buttons on Flutter's [RadioGroup].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds a radio button for its states.
typedef KeycapRadioBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// Radio buttons of which one can be chosen, built on Flutter's [RadioGroup].
/// Each one in [child] is a [KeycapGroupRadio].
class KeycapGroupRadios<T> extends StatelessWidget {
  /// A group in which the radio button for [value] is chosen.
  const KeycapGroupRadios({
    required this.value,
    required this.onChanged,
    required this.child,
    this.semanticLabel,
    super.key,
  });

  /// The value of the chosen radio button; null for none.
  final T? value;

  /// Called with the new value; null when the chosen one is deselected
  /// ([KeycapGroupRadio.toggleable]).
  final ValueChanged<T?> onChanged;

  /// The widget that contains the radio buttons.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: value,
    onChanged: (choice) {
      if (choice != value) onChanged(choice);
    },
    child: RawRadioGroupTraversal<T>(
      child: semanticLabel == null
          ? child
          : Semantics(label: semanticLabel, child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T?>('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A radio button that [builder] draws, for a component of your own that
/// chooses one of several options. It needs a [RadioGroup] above it.
class KeycapGroupRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const KeycapGroupRadio({
    required this.value,
    required this.enabled,
    required this.label,
    required this.builder,
    this.toggleable = false,
    super.key,
  });

  /// The value it stands for.
  final T value;

  /// Whether it can be chosen.
  final bool enabled;

  /// The name for a screen reader.
  final String label;

  /// Draws it.
  final KeycapRadioBuilder builder;

  /// Whether a press on the chosen one deselects it.
  final bool toggleable;

  // A click while it can be chosen, else the pointer round it.
  static final WidgetStateProperty<MouseCursor> _cursor =
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click,
      );

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
    // In a field in error each radio shows it and is heard as invalid.
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadioButton<T>(
        value: value,
        mouseCursor: _cursor,
        toggleable: toggleable,
        groupRegistry: registry,
        enabled: enabled && registry != null,
        builder: (context, radio, radioStates) => Semantics(
          label: label,
          validationResult: wrong
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: ExcludeSemantics(
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: builder(context, {
                ...radioStates,
                if (radio.downPosition != null) WidgetState.pressed,
                if (wrong) WidgetState.error,
              }),
            ),
          ),
        ),
      ),
    );
  }
}
