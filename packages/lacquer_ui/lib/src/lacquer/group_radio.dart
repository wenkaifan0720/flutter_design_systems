/// One radio of a Flutter [RadioGroup], drawn by Lacquer.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds a Lacquer group's radio from its states.
typedef LacquerGroupRadioBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// A group of radios as Flutter's [RadioGroup] makes one: one Tab stop, at
/// the chosen radio (or the first that can be chosen), and the arrows choose
/// as they move. [value] is chosen; [onChanged] hears a new choice, and null
/// when the chosen radio lets up ([LacquerGroupRadio.toggleable]). ui_core's
/// [RawRadioGroupTraversal] stands inside, round [child], until Flutter's own
/// fixes do; [semanticLabel] names the group. Each radio in [child] is a
/// [LacquerGroupRadio].
class LacquerGroupRadios<T> extends StatelessWidget {
  /// A group whose chosen radio stands for [value].
  const LacquerGroupRadios({
    required this.value,
    required this.onChanged,
    required this.child,
    this.semanticLabel,
    super.key,
  });

  /// The value of the chosen radio; null when none is.
  final T? value;

  /// Hears a new choice; null when the chosen radio lets up.
  final ValueChanged<T?> onChanged;

  /// The radios, laid out as the group likes.
  final Widget child;

  /// What a screen reader calls the group.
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

/// One radio of the [RadioGroup] above it: a [RawRadio] that takes the
/// focus, the press, the group's keys and the radio's semantics (checked,
/// one of a group), named [label], its radio drawn by [builder] from the
/// radio's states, the whole surface its target. With [toggleable], a press on
/// the chosen radio lets it up. Turned off when [enabled] is false or no
/// group stands above it.
class LacquerGroupRadio<T> extends StatefulWidget {
  /// A radio standing for [value].
  const LacquerGroupRadio({
    required this.value,
    required this.enabled,
    required this.label,
    required this.builder,
    this.toggleable = false,
    super.key,
  });

  /// What choosing it makes the group's value.
  final T value;

  /// Whether it can be chosen.
  final bool enabled;

  /// What a screen reader calls it.
  final String label;

  /// Draws its radio.
  final LacquerGroupRadioBuilder builder;

  /// Whether a press on it, chosen, lets it up.
  final bool toggleable;

  @override
  State<LacquerGroupRadio<T>> createState() => _LacquerGroupRadioState<T>();
}

class _LacquerGroupRadioState<T> extends State<LacquerGroupRadio<T>> {
  final FocusNode _node = FocusNode();

  // Focus shows after a key only, never after a touch or a click. Made with
  // the radio, not at its first focus: it hears which input came last from
  // then on, the key that brings the focus too.
  late final RawFocusShown _shown;
  bool _keyboard = false;

  @override
  void initState() {
    super.initState();
    _shown = RawFocusShown((on) => setState(() => _keyboard = on));
    _node.addListener(_moved);
  }

  void _moved() => _shown.onFocusChange(_node.hasFocus);

  // A click while it can be chosen, else the pointer round it.
  static final WidgetStateProperty<MouseCursor> _cursor =
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click,
      );

  @override
  void dispose() {
    _node.removeListener(_moved);
    _shown.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
    // In a field in error each radio shows it and is heard as invalid.
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: _cursor,
        toggleable: widget.toggleable,
        focusNode: _node,
        autofocus: false,
        groupRegistry: registry,
        enabled: widget.enabled && registry != null,
        builder: (context, radio) => Semantics(
          label: widget.label,
          validationResult: wrong
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: ExcludeSemantics(
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: widget.builder(context, {
                ...radio.states.where((s) => s != WidgetState.focused),
                if (_keyboard) WidgetState.focused,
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
