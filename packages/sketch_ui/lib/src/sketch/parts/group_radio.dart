/// A radio button in Flutter's [RadioGroup], drawn by the app.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds a radio button for its states.
typedef SketchRadioBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// Radio buttons of which one can be chosen, built on Flutter's [RadioGroup].
/// Each one in [child] is a [SketchGroupRadio].
class SketchGroupRadios<T> extends StatelessWidget {
  /// A group in which the radio button for [value] is chosen.
  const SketchGroupRadios({
    required this.value,
    required this.onChanged,
    required this.child,
    this.semanticLabel,
    super.key,
  });

  /// The value of the chosen radio button; null for none.
  final T? value;

  /// Called with the new value; null when the chosen one is deselected
  /// ([SketchGroupRadio.toggleable]).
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

/// A radio button that [builder] draws. It needs a [SketchGroupRadios] or a
/// [RadioGroup] above it; without one, it is disabled.
class SketchGroupRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const SketchGroupRadio({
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
  final SketchRadioBuilder builder;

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
    return MergeSemantics(
      child: RawRadioButton<T>(
        value: value,
        mouseCursor: _cursor,
        toggleable: toggleable,
        groupRegistry: registry,
        enabled: enabled && registry != null,
        builder: (context, radio, radioStates) => Semantics(
          label: label,
          // Heard as invalid while a field round it is in error.
          validationResult: RawInputDecorator.isErrorOf(context)
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: ExcludeSemantics(
            child: MetaData(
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
}
