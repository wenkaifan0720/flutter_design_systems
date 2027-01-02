import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'calendar.dart';
import 'calendar_field.dart';
import 'field.dart';

/// A field for a date, with a button that opens a calendar.
///
/// With a mouse and a keyboard the day, the month and the year can be typed or
/// changed with the arrow keys, and Alt with the down arrow opens the calendar.
/// With a finger the whole field opens it.
///
/// ```dart
/// Win95DateField(
///   labelText: '&Due:',
///   value: due,
///   onChanged: (date) => setState(() => due = date),
/// )
/// ```
///
/// {@category Forms}
class Win95DateField extends StatefulWidget {
  /// A date field with [value].
  const Win95DateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.onEditingComplete,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
    this.calendarStyle,
  });

  /// The date; null for none.
  final DateTime? value;

  /// Called with the new date, or with null when a part of it is cleared; null
  /// disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first date that can be chosen; null for the year 1753.
  final DateTime? firstDate;

  /// The last date that can be chosen; null for the year 9999.
  final DateTime? lastDate;

  /// The day with a red ring in the calendar; null for the device's date.
  final DateTime? currentDate;

  /// As [Win95Calendar.firstWeekday].
  final int? firstWeekday;

  /// As [Win95Calendar.showWeekNumbers].
  final bool? showWeekNumbers;

  /// Whether a day can be chosen in the calendar; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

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

  /// Its style, over [Win95ThemeData.selectStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `textStyle` and `mouseCursor`.
  final Win95Style? style;

  /// The style of its calendar, over [Win95ThemeData.calendarStyle].
  final Win95Style? calendarStyle;

  @override
  State<Win95DateField> createState() => _Win95DateFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _Win95DateFieldState extends State<Win95DateField> {
  // The date as the calendar opened: Escape brings it back.
  DateTime? _before;

  @override
  Widget build(BuildContext context) {
    final Win95DateField(:value, :onChanged) = widget;
    final name =
        widget.semanticLabel ?? Win95AccessWords.plain(widget.labelText);
    return Win95Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: onChanged != null,
      child: Win95CalendarField(
        enabled: onChanged != null,
        words: value == null
            ? null
            : RawWidgetsLocalizations.of(context).formatMediumDate(value),
        semanticLabel: name,
        autofocus: widget.autofocus,
        layers: [widget.style, Win95Theme.of(context).selectStyle],
        onOpened: () => _before = widget.value,
        onEscape: () {
          if (widget.value != _before) widget.onChanged?.call(_before);
        },
        listBuilder: (context, close) => Win95ChoosingMonth(
          selected: widget.value,
          isList: true,
          autofocus: true,
          onMoved: widget.onChanged,
          onPicked: (day) {
            close();
            widget.onChanged?.call(day as DateTime);
          },
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          selectableDayPredicate: widget.selectableDayPredicate,
          style: widget.calendarStyle,
        ),
        builder: (context, parts) => RawDateField(
          value: value,
          onChanged: onChanged,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          autofocus: widget.autofocus,
          onEditingComplete: widget.onEditingComplete,
          semanticLabel: name,
          literalBuilder: parts.literal,
          segmentBuilder: parts.segment,
          frameBuilder: parts.frame,
        ),
      ),
    );
  }
}
