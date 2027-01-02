import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'spin.dart';
import 'time_parts.dart';

/// A field for a time, with two small buttons to change it. Holding one keeps
/// changing it.
///
/// The buttons and the up and down arrow keys change the hour, the minute or AM
/// and PM, whichever has the focus; the left and right ones go from one to the
/// next. The user can type the time, too.
///
/// ```dart
/// Win95TimeField(
///   labelText: 'Start:',
///   value: start,
///   onChanged: (time) => setState(() => start = time),
/// )
/// ```
///
/// {@category Forms}
class Win95TimeField extends StatefulWidget {
  /// A time field with [value].
  const Win95TimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.onEditingComplete,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  });

  /// The time; null for none.
  final RawTimeOfDay? value;

  /// Called with the new time, or with null when a part of it is cleared; null
  /// disables the field.
  final ValueChanged<RawTimeOfDay?>? onChanged;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether it has a 24-hour clock; null is as the user's device and language
  /// have it.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when the user presses Enter.
  final VoidCallback? onEditingComplete;

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// What helps to fill in the field, below it.
  final String? helperText;

  /// What is wrong with the value, in red below the field instead of
  /// [helperText].
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The style of its two buttons, over [Win95ThemeData.numberFieldStyle]. The
  /// field itself has [Win95ThemeData.textFieldStyle].
  ///
  /// Uses only `mouseCursor`.
  final Win95Style? style;

  @override
  State<Win95TimeField> createState() => _Win95TimeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeOfDay>('value', value))
      ..add(FlagProperty('showSeconds', value: showSeconds, ifTrue: 'seconds'))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _Win95TimeFieldState extends State<Win95TimeField> {
  final FocusNode _parts = FocusNode(
    debugLabel: 'Win95TimeField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // What the buttons change: what had the focus last.
  RawDateSegmentType _at = RawDateSegmentType.hour;

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  void _step(int by) {
    final time = widget.value;
    widget.onChanged?.call(
      time == null
          ? const RawTimeOfDay(hour: 12, minute: 0)
          : Win95TimeParts.step(time, _at, by),
    );
  }

  void _focus() {
    if (_parts.hasFocus) return;
    _parts.traversalDescendants.firstOrNull?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final parts = Win95TimeParts.of(context, enabled: enabled);
    Widget button(int by) => Win95SpinButton(
      isIncrement: by > 0,
      onStep: enabled ? () => _step(by) : null,
      mouseCursor: win95Cursor([
        widget.style,
        Win95Theme.of(context).numberFieldStyle,
      ]),
    );
    return Win95Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      child: Win95Spin(
        onPressed: enabled ? _focus : null,
        decrement: button(-1),
        increment: button(1),
        field: Focus(
          focusNode: _parts,
          includeSemantics: false,
          child: RawTimeField(
            value: widget.value,
            onChanged: widget.onChanged,
            showSeconds: widget.showSeconds,
            alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
            autofocus: widget.autofocus,
            onEditingComplete: widget.onEditingComplete,
            semanticLabel: widget.semanticLabel,
            literalBuilder: parts.literal,
            segmentBuilder: (context, part) {
              if (part.states.contains(WidgetState.focused)) _at = part.type;
              return parts.segment(context, part);
            },
            frameBuilder: parts.frame,
          ),
        ),
      ),
    );
  }
}
