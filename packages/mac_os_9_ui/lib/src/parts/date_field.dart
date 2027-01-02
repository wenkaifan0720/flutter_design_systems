import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'parts_field.dart';

/// A field for a date with two little arrows beside it.
///
/// The day, the month and the year are separate: click one and type it, or change
/// it with the little arrows or the arrow keys.
///
/// ```dart
/// MacOs9DateField(
///   labelText: 'Due:',
///   value: due,
///   onChanged: (date) => setState(() => due = date),
/// )
/// ```
///
/// {@category Forms}
class MacOs9DateField extends StatelessWidget {
  /// A date field with [value].
  const MacOs9DateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.autofocus = false,
    this.onEditingComplete,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  });

  /// The date; null for none.
  final DateTime? value;

  /// Called with the new date, or with null when a part of it is cleared; null
  /// disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first date that can be chosen; null for the year 1.
  final DateTime? firstDate;

  /// The last date that can be chosen; null for the year 9999.
  final DateTime? lastDate;

  /// The day that the arrows begin with when there is no [value]; null for the
  /// device's date.
  final DateTime? currentDate;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when the user presses Return.
  final VoidCallback? onEditingComplete;

  /// The label before it.
  final String? labelText;

  /// What helps to fill it in, in small letters under the field.
  final String? helperText;

  /// What is wrong with the date, in red under the field.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize` and
  /// `textStyle`.
  final MacOs9Style? style;

  void _step(RawDateSegmentType part, int by) {
    final now = currentDate ?? DateTime.now();
    final old = value;
    if (old == null) return _choose(DateTime(now.year, now.month, now.day));
    var DateTime(:year, :month, :day) = old;
    switch (part) {
      case RawDateSegmentType.year:
        year += by;
      case RawDateSegmentType.month:
        month += by;
        if (month < 1 || month > 12) {
          year += by;
          month -= 12 * by;
        }
      case _:
        return _choose(DateTime(year, month, day + by));
    }
    final last = DateTime(year, month + 1, 0).day;
    _choose(DateTime(year, month, day > last ? last : day));
  }

  void _choose(DateTime date) {
    if (firstDate case final first? when date.isBefore(first)) return;
    if (lastDate case final last? when date.isAfter(last)) return;
    if (date.year < 1 || date.year > 9999) return;
    onChanged?.call(date);
  }

  @override
  Widget build(BuildContext context) => MacOs9PartsField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    onStep: onChanged == null ? null : _step,
    style: style,
    builder: (context, parts, frame) => RawDateField(
      value: value,
      onChanged: onChanged,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      autofocus: autofocus,
      onEditingComplete: onEditingComplete,
      semanticLabel: semanticLabel ?? labelText,
      literalBuilder: parts.literal,
      segmentBuilder: parts.segment,
      frameBuilder: frame,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}
