import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'calendar.dart';
import 'chooser.dart';
import 'date_field.dart';
import 'field.dart';
import 'named_ranges.dart';
import 'select.dart';

// Two days as one span: a year they share is written once, and this year's
// not at all.
String _spanWords(
  RawWidgetsLocalizations words,
  AuroraDateRange span,
  DateTime today,
) {
  final shared = span.start.year == span.end.year;
  final from = shared
      ? words.formatShortMonthDay(span.start)
      : words.formatMediumDate(span.start);
  final to = shared && span.end.year == today.year
      ? words.formatShortMonthDay(span.end)
      : words.formatMediumDate(span.end);
  return '$from – $to';
}

Widget _field(
  BuildContext context, {
  required AuroraStyle? style,
  required bool isOpen,
  required VoidCallback open,
  required bool enabled,
  required bool wrong,
  required String? shown,
  required String? spoken,
  required String? hintText,
  required FocusNode? focusNode,
}) {
  final layers = [style, AuroraTheme.of(context).selectStyle];
  return RawButton(
    focusNode: focusNode,
    onPressed: enabled ? open : null,
    expanded: isOpen,
    semanticValue: spoken,
    isError: wrong,
    excludeSemantics: shown != null,
    builder: (context, states, _) => auroraChoiceField(
      context,
      layers,
      states,
      shown: shown,
      hintText: hintText,
      icon: AuroraIcons.calendar,
    ),
  );
}

/// A field that opens a calendar for choosing a day. With [unit] it is for
/// whole weeks, months, quarters or years. For typing a date, use an
/// [AuroraDateField].
///
/// ```dart
/// AuroraDatePicker(
///   labelText: 'Due',
///   value: due,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   onChanged: (next) => setState(() => due = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraDatePicker extends StatelessWidget {
  /// A field with the day [value].
  const AuroraDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.clearable = false,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The chosen day; null for none.
  final DateTime? value;

  /// Called with the new day, or with null when it is cleared; null disables
  /// it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The day marked as today; null takes that of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all. Of a month, a quarter or a year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it, and the field shows a week by
  /// its number. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether the calendar has a button that clears the day.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [AuroraThemeData.selectStyle].
  final AuroraStyle? style;

  /// The style of the calendar, over [AuroraThemeData.calendarStyle].
  final AuroraStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final day = value;
    final label = day == null
        ? null
        : RawPeriodWords.of(context).dateLabel(
            day,
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          );
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      focusNode: focusNode,
      child: AuroraChooser(
        title: labelText ?? words.datePickerHelpText,
        fieldBuilder: (context, {required isOpen, required open}) => _field(
          context,
          style: style,
          isOpen: isOpen,
          open: open,
          enabled: change != null,
          wrong: errorText != null,
          shown: label,
          spoken: day == null || unit != RawCalendarUnit.day
              ? label
              : words.formatFullDate(day),
          hintText: hintText,
          focusNode: focusNode,
        ),
        builder: (context, close) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AuroraCalendar(
              firstDate: firstDate,
              lastDate: lastDate,
              selectedDate: day,
              unit: unit,
              firstWeekday: firstWeekday,
              showWeekNumbers: showWeekNumbers,
              currentDate: currentDate,
              selectableDayPredicate: selectableDayPredicate,
              autofocus: true,
              style: calendarStyle,
              onDateChanged: (next) {
                close();
                change?.call(next);
              },
            ),
            if (clearable && day != null) ...[
              const SizedBox(height: 6),
              AuroraButton.text(
                onPressed: () {
                  close();
                  change?.call(null);
                },
                child: Text(words.clearButtonTooltip),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field that opens a calendar for choosing a range of days. With [unit] it
/// is for whole weeks, months, quarters or years.
///
/// {@category Inputs}
class AuroraDateRangePicker extends StatelessWidget {
  /// A field with the days of [value].
  const AuroraDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The chosen days; null for none.
  final AuroraDateRange? value;

  /// Called with the new range when both ends are chosen; null disables it.
  final ValueChanged<AuroraDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The day marked as today; null takes that of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all. Of a month, a quarter or a year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it, and the field shows a week by
  /// its number. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges that can be chosen by a name, such as "Last 7 days". None by
  /// default.
  final List<RawNamedDateRange> namedRanges;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [AuroraThemeData.selectStyle].
  final AuroraStyle? style;

  /// The style of the calendar, over [AuroraThemeData.calendarStyle].
  final AuroraStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final span = value;
    final label = span == null || unit == RawCalendarUnit.day
        ? null
        : RawPeriodWords.of(context).rangeLabel(
            RawDateRange(span.start, span.end),
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          );
    final numbers =
        (showWeekNumbers ?? unit == RawCalendarUnit.week) &&
        unit.index <= RawCalendarUnit.week.index;
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      focusNode: focusNode,
      child: AuroraChooser(
        title: labelText ?? words.datePickerHelpText,
        fieldBuilder: (context, {required isOpen, required open}) => _field(
          context,
          style: style,
          isOpen: isOpen,
          open: open,
          enabled: change != null,
          wrong: errorText != null,
          shown: span == null || label != null
              ? label
              : _spanWords(words, span, currentDate ?? DateTime.now()),
          spoken: span == null || label != null
              ? label
              : '${words.dateRangeStartLabel} '
                    '${words.formatFullDate(span.start)}'
                    '${words.listSeparator}${words.dateRangeEndLabel} '
                    '${words.formatFullDate(span.end)}',
          hintText: hintText,
          focusNode: focusNode,
        ),
        builder: (context, close) => AuroraCalendar.range(
          firstDate: firstDate,
          lastDate: lastDate,
          selectedRange: span,
          unit: unit,
          firstWeekday: firstWeekday,
          showWeekNumbers: showWeekNumbers,
          currentDate: currentDate,
          selectableDayPredicate: selectableDayPredicate,
          namedRanges: namedRanges,
          // Two months side by side where the window has room.
          months:
              MediaQuery.sizeOf(context).width >=
                  AuroraMonths.widthOf(
                        context,
                        months: 2,
                        showWeekNumbers: numbers,
                      ) +
                      56 +
                      (namedRanges.isEmpty ? 0 : AuroraNamedRanges.room)
              ? 2
              : 1,
          autofocus: true,
          style: calendarStyle,
          onRangeChanged: (next) {
            close();
            change?.call(next);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AuroraDateRange>('value', value))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field that opens a calendar with a time below it.
///
/// {@category Inputs}
class AuroraDateTimePicker extends StatelessWidget {
  /// A field with the day and the time of [value].
  const AuroraDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.alwaysUse24HourFormat,
    this.clearable = false,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The chosen day and time; null for none.
  final DateTime? value;

  /// Called with the new day and time, or with null when they are cleared; null
  /// disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The day marked as today; null takes that of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it has 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Whether the calendar has a button that clears the day and the time.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [AuroraThemeData.selectStyle].
  final AuroraStyle? style;

  /// The style of the calendar, over [AuroraThemeData.calendarStyle].
  final AuroraStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = AuroraTheme.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final change = onChanged;
    final when = value;
    String time(DateTime at) => words.formatTimeOfDay(
      RawTimeOfDay.fromDateTime(at),
      alwaysUse24HourFormat: long,
    );
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      focusNode: focusNode,
      child: AuroraChooser(
        title: labelText ?? words.datePickerHelpText,
        fieldBuilder: (context, {required isOpen, required open}) => _field(
          context,
          style: style,
          isOpen: isOpen,
          open: open,
          enabled: change != null,
          wrong: errorText != null,
          shown: when == null
              ? null
              : '${words.formatMediumDate(when)}, ${time(when)}',
          spoken: when == null
              ? null
              : '${words.formatFullDate(when)}, ${time(when)}',
          hintText: hintText,
          focusNode: focusNode,
        ),
        builder: (context, close) => RawDateTimePicker(
          initialValue: when,
          firstDate: firstDate,
          lastDate: lastDate,
          currentDate: currentDate,
          selectable: selectableDayPredicate,
          onCommit: (next) {
            close();
            change?.call(next);
          },
          onCancel: close,
          builder: (context, picker) => SizedBox(
            // As wide as the month over the time and the buttons.
            width: 7 * AuroraMonths.dayOf(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuroraMonths(
                  controller: picker.calendar,
                  autofocus: true,
                  style: calendarStyle,
                ),
                const SizedBox(height: 12),
                RawTimeField(
                  value: picker.time,
                  onChanged: picker.onTimeChanged,
                  onEditingComplete: picker.commit,
                  alwaysUse24HourFormat: long,
                  semanticLabel: words.timePickerInputHelpText,
                  frameBuilder: (context, states, segments) =>
                      auroraSegmentWell(context, [
                        theme.textFieldStyle,
                      ], segments),
                  literalBuilder: (context, literal) => auroraDateLiteral(
                    context,
                    [theme.textFieldStyle],
                    literal,
                  ),
                  segmentBuilder: (context, segment) => auroraDateSegment(
                    context,
                    [theme.textFieldStyle],
                    segment,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (clearable && when != null)
                      AuroraButton.text(
                        onPressed: () {
                          close();
                          change?.call(null);
                        },
                        child: Text(words.clearButtonTooltip),
                      ),
                    AuroraButton.text(
                      onPressed: picker.cancel,
                      child: Text(words.cancelButtonLabel),
                    ),
                    AuroraButton.primary(
                      onPressed: picker.commit,
                      child: Text(words.okButtonLabel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
