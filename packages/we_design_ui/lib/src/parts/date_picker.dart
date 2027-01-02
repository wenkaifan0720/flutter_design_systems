import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'calendar.dart';
import 'chooser.dart';
import 'date_field.dart';
import 'day_panel.dart';
import 'field.dart';
import 'foot.dart';
import 'named_ranges.dart';
import 'select.dart';

// Two days as one span: a year they share is written once, and this year's
// not at all.
String _spanWords(
  RawWidgetsLocalizations words,
  WeDateRange span,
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
  required WeStyle? style,
  required bool isOpen,
  required VoidCallback open,
  required bool enabled,
  required bool wrong,
  required String? shown,
  required String? spoken,
  required String? hintText,
  required FocusNode? focusNode,
}) {
  final layers = [style, WeTheme.of(context).selectStyle];
  return RawButton(
    focusNode: focusNode,
    onPressed: enabled ? open : null,
    expanded: isOpen,
    semanticValue: spoken,
    isError: wrong,
    excludeSemantics: shown != null,
    builder: (context, states, _) => weChoiceField(
      context,
      layers,
      states,
      shown: shown,
      hintText: hintText,
      icon: WeIcons.calendar,
    ),
  );
}

/// A field that opens a calendar to choose a day. With [unit] it is for
/// whole weeks, months, quarters or years.
///
/// To type a date, use a [WeDateField].
///
/// ```dart
/// WeDatePicker(
///   labelText: 'Due',
///   value: due,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   onChanged: (next) => setState(() => due = next),
/// )
/// ```
///
/// {@category Inputs}
class WeDatePicker extends StatelessWidget {
  /// A field with [value].
  const WeDatePicker({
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

  /// The selected day; null for none.
  final DateTime? value;

  /// Called with the selected day, or null when it is cleared; null disables
  /// it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null. Of a month, a quarter or a year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it, and the field shows a week by
  /// its number. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether the calendar has a button to clear the day.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [WeThemeData.selectStyle].
  final WeStyle? style;

  /// The style of the calendar, over [WeThemeData.calendarStyle].
  final WeStyle? calendarStyle;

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
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      focusNode: focusNode,
      inside: true,
      child: weDayChooser(
        title: labelText ?? words.datePickerHelpText,
        value: day,
        firstDate: firstDate,
        unit: unit,
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        lastDate: lastDate,
        currentDate: currentDate,
        selectableDayPredicate: selectableDayPredicate,
        calendarStyle: calendarStyle,
        onChanged: change,
        onClear: clearable && day != null ? () => change?.call(null) : null,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A field that opens a calendar to choose a range of days. With [unit] it
/// is for whole weeks, months, quarters or years.
///
/// {@category Inputs}
class WeDateRangePicker extends StatelessWidget {
  /// A field with [value].
  const WeDateRangePicker({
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

  /// The selected range; null for none.
  final WeDateRange? value;

  /// Called with the range when both days are selected; null disables it.
  final ValueChanged<WeDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null. Of a month, a quarter or a year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it, and the field shows a week by
  /// its number. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// calendar.
  final List<RawNamedDateRange> namedRanges;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [WeThemeData.selectStyle].
  final WeStyle? style;

  /// The style of the calendar, over [WeThemeData.calendarStyle].
  final WeStyle? calendarStyle;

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
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      focusNode: focusNode,
      inside: true,
      child: WeChooser(
        title: labelText ?? words.datePickerHelpText,
        spreads: true,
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
        builder: (context, close) => WeCalendar.range(
          namedRanges: namedRanges,
          firstDate: firstDate,
          lastDate: lastDate,
          selectedRange: span,
          unit: unit,
          firstWeekday: firstWeekday,
          showWeekNumbers: showWeekNumbers,
          currentDate: currentDate,
          selectableDayPredicate: selectableDayPredicate,
          // Two months side by side where the window has room, and one where it
          // is as wide as its field.
          months:
              !WeSpread.of(context) &&
                  MediaQuery.sizeOf(context).width >=
                      WeMonths.widthOf(
                            context,
                            months: 2,
                            showWeekNumbers: numbers,
                          ) +
                          80 +
                          (namedRanges.isEmpty ? 0 : WeNamedRanges.room)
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
      ..add(DiagnosticsProperty<WeDateRange>('value', value))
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
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A field that opens a calendar with a time below it.
///
/// {@category Inputs}
class WeDateTimePicker extends StatelessWidget {
  /// A field with [value].
  const WeDateTimePicker({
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

  /// The selected day and time; null for none.
  final DateTime? value;

  /// Called with the selected day and time, or null when they are cleared; null
  /// disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Whether the calendar has a button to clear the day and the time.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [WeThemeData.selectStyle].
  final WeStyle? style;

  /// The style of the calendar, over [WeThemeData.calendarStyle].
  final WeStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = WeTheme.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final change = onChanged;
    final when = value;
    String time(DateTime at) => words.formatTimeOfDay(
      RawTimeOfDay.fromDateTime(at),
      alwaysUse24HourFormat: long,
    );
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      focusNode: focusNode,
      inside: true,
      child: WeChooser(
        title: labelText ?? words.datePickerHelpText,
        spreads: true,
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
            width: WeSpread.of(context) ? null : 7 * WeMonths.dayOf(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WeMonths(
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
                      weSegmentWell(context, [theme.textFieldStyle], segments),
                  literalBuilder: (context, literal) =>
                      weDateLiteral(context, [theme.textFieldStyle], literal),
                  segmentBuilder: (context, segment) =>
                      weDateSegment(context, [theme.textFieldStyle], segment),
                ),
                const SizedBox(height: 12),
                if (clearable && when != null)
                  Center(
                    child: WeButton.text(
                      onPressed: () {
                        close();
                        change?.call(null);
                      },
                      child: Text(words.clearButtonTooltip),
                    ),
                  ),
                weFootAcross(
                  WeButton(
                    onPressed: picker.cancel,
                    expand: true,
                    child: Text(words.cancelButtonLabel),
                  ),
                  WeButton.primary(
                    onPressed: picker.commit,
                    expand: true,
                    child: Text(words.okButtonLabel),
                  ),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
