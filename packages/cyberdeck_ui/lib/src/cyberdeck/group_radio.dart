// One radio of a Flutter [RadioGroup], drawn by Cyberdeck.

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds a radio button in its states.
typedef CyberdeckGroupRadioBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// The radio buttons of a group, with one of them chosen. With a keyboard, Tab
/// enters the group once and the arrow keys change it.
///
/// Each radio button in [child] is a [CyberdeckGroupRadio].
class CyberdeckGroupRadios<T> extends StatelessWidget {
  /// A group with the chosen value [value].
  const CyberdeckGroupRadios({
    required this.value,
    required this.onChanged,
    required this.child,
    this.semanticLabel,
    super.key,
  });

  /// The chosen value; null for none.
  final T? value;

  /// Called with the new value, or with null when a
  /// [CyberdeckGroupRadio.toggleable] one is turned off.
  final ValueChanged<T?> onChanged;

  /// The radio buttons.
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

/// A radio button of a [CyberdeckGroupRadios], drawn by [builder].
class CyberdeckGroupRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const CyberdeckGroupRadio({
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

  /// Builds what is shown.
  final CyberdeckGroupRadioBuilder builder;

  /// Whether pressing the chosen one turns it off.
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
    // In a field in error each radio draws it and says it is invalid.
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
