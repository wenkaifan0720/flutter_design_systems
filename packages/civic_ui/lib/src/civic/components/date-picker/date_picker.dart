import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/paint.dart';
import '../../parts/segment_well.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/icon_button.dart';
import '../calendar/calendar.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/named_ranges.dart';

// A date's caller reads the range it holds; a time's caller, the time.
export 'package:ui_core/ui_core.dart' show RawTimeOfDay, RawTimeRange;

/// A field to type a date, with a button that opens a calendar.
///
/// The date is written as the app's language does it. For the day first in
/// English, set the app's locale to `Locale('en', 'GB')`.
///
/// For a date that people know, such as a date of birth, a [CivicDateInput] is
/// quicker. With [unit] the field is for a whole week, month, quarter or year,
/// and [value] is its first day.
///
/// ```dart
/// CivicDatePicker(
///   labelText: 'When do you want the permit to start?',
///   helperText:
///       'For example, ${CivicDatePicker.exampleOf(context, DateTime(2026, 3, 27))}',
///   value: start,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2030),
///   onChanged: (day) => setState(() => start = day),
/// )
/// ```
class CivicDatePicker extends StatefulWidget {
  /// A field for a date.
  const CivicDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.labelText,
    this.helperText,
    this.errorText,
    this.chooseLabel,
    this.autofocus = false,
    this.style,
  });

  /// The date; null for none.
  final DateTime? value;

  /// Called with the date when it is complete, and with null when a part of it
  /// is deleted. Null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that
  /// of the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// The label.
  final String? labelText;

  /// The help text under the label. For an example of a date, use [exampleOf].
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// The label of the button for the calendar; "Choose date" in the app's
  /// language when null, and "Choose month" with [RawCalendarUnit.month]. A week,
  /// a quarter and a year have no button beside them: the field opens the
  /// calendar, and shows the label while nothing is chosen.
  final String? chooseLabel;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// The style of the field, over [CivicThemeData.textFieldStyle].
  ///
  /// Doesn't use `foreground`, `iconSize`, `textStyle` and `shadows`.
  final CivicStyle? style;

  /// The date [day] as the field writes it, such as "3/27/2026", for a help
  /// text.
  static String exampleOf(BuildContext context, DateTime day) {
    final words = RawWidgetsLocalizations.of(context);
    final pattern = words.dateFieldPattern;
    final out = StringBuffer();
    var i = 0;
    while (i < pattern.length) {
      final c = pattern[i];
      if (c == "'") {
        final end = pattern.indexOf("'", i + 1);
        if (end == i + 1) {
          out.write("'");
        } else {
          out.write(pattern.substring(i + 1, end < 0 ? pattern.length : end));
        }
        i = end < 0 ? pattern.length : end + 1;
        continue;
      }
      var j = i;
      while (j < pattern.length && pattern[j] == c) {
        j++;
      }
      out.write(switch (c) {
        'y' => words.formatYear(day),
        'M' || 'L' => words.formatDecimal(day.month),
        'd' => words.formatDecimal(day.day),
        _ => pattern.substring(i, j),
      });
      i = j;
    }
    return out.toString();
  }

  @override
  State<CivicDatePicker> createState() => _CivicDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicDatePickerState extends State<CivicDatePicker> {
  late RawCalendarController _dates = _make();

  RawCalendarController _make() {
    final value = widget.value;
    // A month can begin before the first day that can be chosen.
    final inRange =
        value != null &&
        (widget.unit != RawCalendarUnit.day ||
            !value.isBefore(widget.firstDate) &&
                !value.isAfter(widget.lastDate));
    return RawCalendarController(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      unit: widget.unit,
      currentDate: widget.currentDate,
      selectedDate: inRange ? value : null,
      initialMonth: inRange ? value : null,
    );
  }

  @override
  void didUpdateWidget(CivicDatePicker old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.currentDate != widget.currentDate ||
        old.unit != widget.unit) {
      _dates.dispose();
      _dates = _make();
    }
  }

  @override
  void dispose() {
    _dates.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final change = widget.onChanged;
    final unit = widget.unit;
    final hasError =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    final choose = widget.chooseLabel ?? _chooseLabel(context, unit);
    final framed =
        widget.labelText != null ||
        widget.helperText != null ||
        widget.errorText != null ||
        RawInputDecorator.isErrorOf(context);
    return _CalendarButton(
      field: [widget.style, t.textFieldStyle],
      label: choose,
      hasNumbers: _hasNumbers(unit, widget.showWeekNumbers),
      enabled: change != null,
      // The calendar opens from the whole field, its label and help too, so
      // above the field it stands clear of the label.
      around: (anchor, button) {
        // The typed date takes its line's width beside the button, as a
        // text field takes its column's.
        final row = _isTyped(unit)
            ? _LevelWrap(
                spacing: CivicSpacing.s8,
                runSpacing: CivicSpacing.s8,
                fillFirst: true,
                slots: [
                  (
                    null,
                    RawDateField(
                      value: widget.value,
                      onChanged: change,
                      showDay: unit == RawCalendarUnit.day,
                      firstDate: widget.firstDate,
                      lastDate: widget.lastDate,
                      semanticLabel: widget.labelText,
                      autofocus: widget.autofocus,
                      segmentBuilder: (context, details) =>
                          CivicDateSegment(details: details),
                      literalBuilder: civicSegmentLiteral,
                      frameBuilder: (context, states, segments) =>
                          civicSegmentWell(
                            context,
                            states,
                            segments,
                            styles: [widget.style, t.textFieldStyle],
                            isError: hasError,
                          ),
                    ),
                  ),
                  (null, button()),
                ],
              )
            : _ChosenField(
                label: widget.labelText ?? choose,
                text: switch (widget.value) {
                  null => null,
                  final value => RawPeriodWords.of(context).dateLabel(
                    value,
                    unit: unit,
                    firstWeekday: widget.firstWeekday,
                    numbersWeeks: widget.showWeekNumbers ?? true,
                  ),
                },
                emptyText: choose,
                styles: [widget.style, t.textFieldStyle],
                isError: hasError,
                autofocus: widget.autofocus,
                onPressed: change == null ? null : anchor.toggle,
              );
        if (!framed) return row;
        return RawInputDecorator(
          labelText: widget.labelText,
          helperText: widget.helperText,
          errorText: widget.errorText,
          enabled: change != null,
          builder: (context, parts) => CivicFieldFrame(parts: parts),
          child: row,
        );
      },
      builder: (context, close) => CivicCalendar(
        controller: _dates,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: widget.showWeekNumbers,
        autofocus: true,
        onChanged: (day) {
          close();
          change?.call(day);
        },
      ),
    );
  }
}

// Whether a [unit] is typed into the field, and not only chosen.
bool _isTyped(RawCalendarUnit unit) =>
    unit == RawCalendarUnit.day || unit == RawCalendarUnit.month;

// Whether the numbers of the weeks stand beside them in the calendar.
bool _hasNumbers(RawCalendarUnit unit, bool? shown) => switch (unit) {
  RawCalendarUnit.day => shown ?? false,
  RawCalendarUnit.week => shown ?? true,
  _ => false,
};

// What the button for the calendar says.
String _chooseLabel(
  BuildContext context,
  RawCalendarUnit unit, {
  bool isRange = false,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final one = switch (unit) {
    RawCalendarUnit.day => 'date',
    RawCalendarUnit.week => 'week',
    RawCalendarUnit.month => 'month',
    RawCalendarUnit.quarter => 'quarter',
    RawCalendarUnit.year => 'year',
  };
  return civicLocalizedText(
    context,
    isRange ? 'Choose ${one}s' : 'Choose $one',
    isRange ? words.dateRangePickerHelpText : words.datePickerHelpText,
  );
}

/// A field whose value is only chosen: the whole of it opens the calendar.
class _ChosenField extends StatelessWidget {
  const _ChosenField({
    required this.label,
    required this.text,
    required this.emptyText,
    required this.styles,
    required this.isError,
    required this.onPressed,
    this.autofocus = false,
  });

  final String label;

  /// The value; null for none, where [emptyText] is shown.
  final String? text;
  final String emptyText;
  final List<CivicStyle?> styles;
  final bool isError, autofocus;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = this.text;
    final enabled = onPressed != null;
    return RawButton(
      onPressed: onPressed,
      autofocus: autofocus,
      semanticLabel: label,
      semanticValue: text,
      builder: (context, states, _) => civicSegmentWell(
        context,
        states,
        Row(
          spacing: CivicSpacing.s8,
          children: [
            Expanded(
              child: Padding(
                // Where a typed figure stands.
                padding: const EdgeInsetsDirectional.only(
                  start: CivicSpacing.s4,
                ),
                child: Text(
                  text ?? emptyText,
                  style: context.civicText.body.copyWith(
                    color: !enabled
                        ? t.textDisabled
                        : text == null
                        ? t.textSecondary
                        : t.textPrimary,
                  ),
                ),
              ),
            ),
            CivicGlyphSlot(
              const CivicGlyph(RawGlyph.calendar),
              size: 24,
              color: enabled ? t.textPrimary : t.textDisabled,
            ),
          ],
        ),
        styles: styles,
        isError: isError,
      ),
    );
  }
}

/// A field with a button that opens a calendar.
class _CalendarButton extends StatelessWidget {
  const _CalendarButton({
    required this.label,
    required this.field,
    required this.builder,
    required this.around,
    this.months = 1,
    this.hasNumbers = false,
    this.beside = 0,
    this.enabled = true,
    this.joined = false,
  });

  final String label;

  /// The styles of the field, for the corners.
  final List<CivicStyle?> field;
  final Widget Function(BuildContext context, VoidCallback close) builder;
  final Widget Function(RawOverlayAnchor anchor, Widget Function() button)
  around;
  final int months;

  /// Whether the numbers of the weeks stand beside them.
  final bool hasNumbers;

  /// The width of the list beside the months.
  final double beside;
  final bool enabled;

  /// Whether the button is inside the field and shows only an icon.
  final bool joined;

  // The calendar's own width at [context]: its months of seven days side by
  // side, each day a finger's floor wide, the gap between them, and the
  // surface's padding.
  double _widthOf(BuildContext context) =>
      months * (hasNumbers ? 8 : 7) * RawTapTargets.of(context).touch.width +
      (months - 1) * CivicCalendar.monthGap +
      2 * CivicSpacing.s16;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    // In dark mode what floats stands on the raised band, and the calendar on
    // it takes that band for its page.
    final face = t.isDark ? t.surface : t.background;
    return RawPopover(
      semanticLabel: label,
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.start,
        matchAnchorWidth: false,
        // A month can't shrink: it opens on the side that holds it whole.
        fit: RawPopoverFit.whole,
        gap: CivicSpacing.s8,
      ),
      anchorBuilder: (context, anchor) => around(
        anchor,
        () => RawOpener(
          isOpen: anchor.isOpen,
          child: joined
              ? CivicIconButton(
                  icon: const CivicGlyph(RawGlyph.calendar),
                  semanticLabel: label,
                  tooltip: label,
                  // The well's edge frames it, in the error colour too.
                  style: const CivicStyle(
                    side: WidgetStatePropertyAll(BorderSide.none),
                  ),
                  onPressed: enabled ? anchor.toggle : null,
                )
              : CivicButton.secondary(
                  onPressed: enabled ? anchor.toggle : null,
                  icon: const CivicGlyph(RawGlyph.calendar),
                  expand: false,
                  child: Text(label),
                ),
        ),
      ),
      overlayBuilder: (context, info) => FadeTransition(
        opacity: info.animation,
        child: SizedBox(
          width: math.min(
            _widthOf(context) +
                (_widthOf(context) + beside <= info.maxSize.width ? beside : 0),
            info.maxSize.width,
          ),
          child: DecoratedBox(
            decoration: civicFloating(
              color: face,
              hairline: t.floatingEdge,
              dark: t.isDark,
              shape: civicFieldPanelOutline(t, RawStyleOf(field, const {})),
            ),
            child: CivicTheme(
              data: t.copyWith(background: face),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(CivicSpacing.s16),
                  child: builder(context, info.close),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two fields to type the start and the end of a range of dates, each with a
/// button that opens a calendar. With [unit] they are for whole weeks, months,
/// quarters or years.
///
/// ```dart
/// CivicDateRangePicker(
///   labelText: 'When will your visitor stay?',
///   value: stay,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2030),
///   onChanged: (range) => setState(() => stay = range),
/// )
/// ```
class CivicDateRangePicker extends StatefulWidget {
  /// Fields for a range of dates.
  const CivicDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.labelText,
    this.helperText,
    this.errorText,
    this.startLabel,
    this.endLabel,
    this.chooseLabel,
    this.isQuestion = false,
    this.style,
  });

  /// The range; null for none.
  final RawDateRange? value;

  /// Called with the range when both dates are complete, and with null when one
  /// of them is deleted. An end before the start is swapped with it. Null
  /// disables it.
  final ValueChanged<RawDateRange?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years. The range
  /// is then from the first day of one to the last day of another.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that
  /// of the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// calendar.
  final List<RawNamedDateRange> namedRanges;

  /// The label.
  final String? labelText;

  /// The help text under the label, such as an example.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// The label of the first date; "From" in the app's language when null.
  final String? startLabel;

  /// The label of the second date; "To" in the app's language when null.
  final String? endLabel;

  /// The name of the buttons for the calendar, also their tooltip; "Choose
  /// dates" in the app's language when null.
  final String? chooseLabel;

  /// Whether the label is larger, for a question that isn't one of several
  /// fields in a form.
  final bool isQuestion;

  /// The style of the fields, over [CivicThemeData.textFieldStyle].
  ///
  /// Doesn't use `foreground`, `iconSize`, `textStyle` and `shadows`.
  final CivicStyle? style;

  @override
  State<CivicDateRangePicker> createState() => _CivicDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawDateRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange?>>.has(
          'onChanged',
          onChanged,
        ),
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
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('isQuestion', value: isQuestion, ifTrue: 'question'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicDateRangePickerState extends State<CivicDateRangePicker> {
  late RawCalendarController _dates;
  DateTime? _start;
  DateTime? _end;

  RawCalendarController _make() {
    final value = widget.value;
    _start = value?.start;
    _end = value?.end;
    return RawCalendarController(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      mode: RawCalendarMode.range,
      unit: widget.unit,
      selectedRange: value,
      initialMonth: value?.start,
      currentDate: widget.currentDate,
    );
  }

  @override
  void initState() {
    super.initState();
    _dates = _make();
  }

  @override
  void didUpdateWidget(CivicDateRangePicker old) {
    super.didUpdateWidget(old);
    if (old.value?.start != widget.value?.start ||
        old.value?.end != widget.value?.end ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.currentDate != widget.currentDate ||
        old.unit != widget.unit) {
      _dates.dispose();
      _dates = _make();
    }
  }

  @override
  void dispose() {
    _dates.dispose();
    super.dispose();
  }

  void _typed() {
    final start = _start;
    final end = _end;
    final change = widget.onChanged;
    if (change == null) return;
    if (start == null || end == null) {
      if (widget.value != null) change(null);
      return;
    }
    final (first, last) = end.isBefore(start) ? (end, start) : (start, end);
    change(
      RawDateRange(
        first,
        // A typed month is its first day.
        widget.unit == RawCalendarUnit.month
            ? DateTime(last.year, last.month + 1, 0)
            : last,
      ),
    );
  }

  // One end: its name over its well, the calendar [control] joined at the
  // well's end over its edge, as a text field's suffixIcon stands. [open] opens
  // the calendar where nothing is typed.
  Widget _field(
    BuildContext context,
    String label,
    DateTime? value,
    ValueChanged<DateTime?> set,
    Widget Function() control,
    VoidCallback open,
  ) {
    final t = context.civicTheme;
    final text = context.civicText;
    final room = CivicMetrics.controlHeight;
    final enabled = widget.onChanged != null;
    final isError =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(label, style: text.body.copyWith(color: t.textPrimary)),
        ),
        const SizedBox(height: CivicSpacing.s4),
        if (!_isTyped(widget.unit))
          _ChosenField(
            label: label,
            text: value == null
                ? null
                : RawPeriodWords.of(context).dateLabel(
                    value,
                    unit: widget.unit,
                    firstWeekday: widget.firstWeekday,
                    numbersWeeks: widget.showWeekNumbers ?? true,
                  ),
            emptyText: _chooseLabel(context, widget.unit),
            styles: [widget.style, t.textFieldStyle],
            isError: isError,
            onPressed: enabled ? open : null,
          )
        else
          Stack(
            fit: StackFit.passthrough,
            children: [
              RawDateField(
                value: value,
                onChanged: enabled ? set : null,
                showDay: widget.unit == RawCalendarUnit.day,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                // The field says the question once; each end says only its own
                // name (From, To).
                semanticLabel: label,
                segmentBuilder: (context, details) =>
                    CivicDateSegment(details: details),
                literalBuilder: civicSegmentLiteral,
                frameBuilder: (context, states, segments) => civicSegmentWell(
                  context,
                  states,
                  segments,
                  styles: [widget.style, t.textFieldStyle],
                  isError: isError,
                  endRoom: room,
                ),
              ),
              PositionedDirectional(
                top: 0,
                bottom: 0,
                end: 0,
                width: room,
                child: control(),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final change = widget.onChanged;
    final beside = widget.namedRanges.isEmpty ? 0.0 : CivicNamedRanges.room;
    final wide =
        (MediaQuery.maybeSizeOf(context)?.width ?? 1024) >=
        CivicLayout.medium + beside;
    final months = wide ? 2 : 1;
    return _CalendarButton(
      field: [widget.style, context.civicTheme.textFieldStyle],
      label:
          widget.chooseLabel ??
          _chooseLabel(context, widget.unit, isRange: true),
      hasNumbers: _hasNumbers(widget.unit, widget.showWeekNumbers),
      months: months,
      beside: beside,
      enabled: change != null,
      joined: true,
      // The calendar opens from the whole field, its legend and help too.
      around: (anchor, button) => RawInputDecorator(
        labelText: widget.labelText,
        helperText: widget.helperText,
        errorText: widget.errorText,
        enabled: change != null,
        builder: (context, parts) =>
            CivicFieldFrame(parts: parts, isLegend: widget.isQuestion),
        // From over To, as USWDS stands a range's two date pickers: each
        // well the column's width, so the two stand one width whatever
        // their figures, the calendar joined at its end.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _field(
              context,
              widget.startLabel ??
                  civicLocalizedText(
                    context,
                    'From',
                    RawWidgetsLocalizations.of(context).dateRangeStartLabel,
                  ),
              _start,
              (d) {
                _start = d;
                _typed();
              },
              button,
              anchor.toggle,
            ),
            const SizedBox(height: CivicSpacing.s16),
            _field(
              context,
              widget.endLabel ??
                  civicLocalizedText(
                    context,
                    'To',
                    RawWidgetsLocalizations.of(context).dateRangeEndLabel,
                  ),
              _end,
              (d) {
                _end = d;
                _typed();
              },
              button,
              anchor.toggle,
            ),
          ],
        ),
      ),
      builder: (context, close) => CivicCalendar(
        controller: _dates,
        months: months,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: widget.showWeekNumbers,
        namedRanges: widget.namedRanges,
        autofocus: true,
        onChanged: (_) {
          final range = _dates.selectedRange;
          final end = range?.end;
          if (range != null && end != null) {
            close();
            change?.call(range);
          }
        },
      ),
    );
  }
}

/// Places controls with their labels side by side, or in more rows when they
/// don't fit.
class _LevelWrap extends MultiChildRenderObjectWidget {
  _LevelWrap({
    required List<(Widget?, Widget)> slots,
    required this.spacing,
    required this.runSpacing,
    this.fillFirst = false,
  }) : labels = [
         for (final (label, _) in slots) ...[if (label != null) true, false],
       ],
       super(
         children: [
           for (final (label, control) in slots) ...[?label, control],
         ],
       );

  /// Whether each child is a label, not a control.
  final List<bool> labels;

  final double spacing;
  final double runSpacing;
  final bool fillFirst;

  @override
  _RenderLevelWrap createRenderObject(BuildContext context) => _RenderLevelWrap(
    labels,
    spacing,
    runSpacing,
    Directionality.of(context),
    fillFirst,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderLevelWrap renderObject,
  ) => renderObject
    ..labels = labels
    ..spacing = spacing
    ..runSpacing = runSpacing
    ..direction = Directionality.of(context)
    ..fillFirst = fillFirst;
}

class _LevelParentData extends ContainerBoxParentData<RenderBox> {}

typedef _Slot = ({RenderBox? label, RenderBox control});

class _RenderLevelWrap extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _LevelParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _LevelParentData> {
  _RenderLevelWrap(
    this._labels,
    this._spacing,
    this._runSpacing,
    this._direction,
    this._fillFirst,
  );

  bool _fillFirst;
  set fillFirst(bool v) {
    if (v == _fillFirst) return;
    _fillFirst = v;
    markNeedsLayout();
  }

  List<bool> _labels;
  set labels(List<bool> v) {
    if (listEquals(v, _labels)) return;
    _labels = v;
    markNeedsLayout();
  }

  double _spacing;
  set spacing(double v) {
    if (v == _spacing) return;
    _spacing = v;
    markNeedsLayout();
  }

  double _runSpacing;
  set runSpacing(double v) {
    if (v == _runSpacing) return;
    _runSpacing = v;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection v) {
    if (v == _direction) return;
    _direction = v;
    markNeedsLayout();
  }

  static const double _labelGap = CivicSpacing.s4;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _LevelParentData) {
      child.parentData = _LevelParentData();
    }
  }

  List<_Slot> get _slots {
    final out = <_Slot>[];
    RenderBox? label;
    var child = firstChild;
    var i = 0;
    while (child != null) {
      if (i < _labels.length && _labels[i]) {
        label = child;
      } else {
        out.add((label: label, control: child));
        label = null;
      }
      child = childAfter(child);
      i++;
    }
    return out;
  }

  double _slotWidth(_Slot s, double Function(RenderBox) width) =>
      math.max(s.label == null ? 0 : width(s.label!), width(s.control));

  @override
  double computeMinIntrinsicWidth(double height) => _slots.fold(
    0,
    (most, s) => math.max(
      most,
      _slotWidth(s, (b) => b.getMinIntrinsicWidth(double.infinity)),
    ),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final slots = _slots;
    if (slots.isEmpty) return 0;
    return slots.fold<double>(
          0,
          (sum, s) =>
              sum +
              _slotWidth(s, (b) => b.getMaxIntrinsicWidth(double.infinity)),
        ) +
        _spacing * (slots.length - 1);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _layout(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _layout(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() => size = _layout(constraints, dry: false);

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final slots = _slots;
    if (slots.isEmpty) return constraints.smallest;
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    Size measure(RenderBox box, BoxConstraints c) =>
        dry ? box.getDryLayout(c) : (box..layout(c, parentUsesSize: true)).size;
    final labels = [
      for (final s in slots)
        s.label == null ? Size.zero : measure(s.label!, loose),
    ];
    final controls = [for (final s in slots) measure(s.control, loose)];
    final widths = [
      for (var i = 0; i < slots.length; i++)
        math.max(labels[i].width, controls[i].width),
    ];
    // The slots on each line, as a Wrap breaks them.
    final runs = <List<int>>[];
    var x = 0.0;
    for (var i = 0; i < slots.length; i++) {
      if (runs.isEmpty || x + widths[i] > constraints.maxWidth) {
        runs.add([i]);
        x = widths[i] + _spacing;
      } else {
        runs.last.add(i);
        x += widths[i] + _spacing;
      }
    }
    // The first control takes the room its line leaves.
    if (_fillFirst && constraints.hasBoundedWidth && runs.first.first == 0) {
      final line = runs.first;
      final used =
          line.fold<double>(0, (sum, i) => sum + widths[i]) +
          _spacing * (line.length - 1);
      final room = constraints.maxWidth - used;
      if (room > 0) {
        final c = BoxConstraints.tightFor(width: controls[0].width + room);
        controls[0] = measure(slots[0].control, c);
        widths[0] = math.max(labels[0].width, controls[0].width);
      }
    }
    // Each line: the band its labels take, and its controls' one height.
    final bands = [
      for (final run in runs)
        run.fold<double>(
          0,
          (most, i) => slots[i].label == null
              ? most
              : math.max(most, labels[i].height + _labelGap),
        ),
    ];
    final levels = [
      for (final run in runs)
        run.fold<double>(0, (most, i) => math.max(most, controls[i].height)),
    ];
    final widest = runs.fold<double>(
      0,
      (most, run) => math.max(
        most,
        run.fold<double>(0, (sum, i) => sum + widths[i]) +
            _spacing * (run.length - 1),
      ),
    );
    var height = 0.0;
    for (var r = 0; r < runs.length; r++) {
      height += bands[r] + levels[r];
    }
    height += _runSpacing * (runs.length - 1);
    final box = constraints.constrain(Size(widest, height));
    if (dry) return box;
    var y = 0.0;
    for (var r = 0; r < runs.length; r++) {
      var at = 0.0;
      for (final i in runs[r]) {
        final s = slots[i];
        // Every control on the line stands as tall as the tallest.
        if (controls[i].height < levels[r]) {
          s.control.layout(
            BoxConstraints.tightFor(
              width: controls[i].width,
              height: levels[r],
            ),
            parentUsesSize: true,
          );
        }
        // Right to left, a line starts at the box's right edge.
        double start(double width) =>
            _direction == TextDirection.rtl ? box.width - at - width : at;
        (s.control.parentData! as _LevelParentData).offset = Offset(
          start(controls[i].width),
          y + bands[r],
        );
        final label = s.label;
        if (label != null) {
          (label.parentData! as _LevelParentData).offset = Offset(
            start(labels[i].width),
            y + bands[r] - _labelGap - labels[i].height,
          );
        }
        at += widths[i] + _spacing;
      }
      y += bands[r] + levels[r] + _runSpacing;
    }
    return box;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// A field to type a time.
///
/// ```dart
/// CivicTimeInput(
///   labelText: 'What time will you arrive?',
///   helperText: 'For example, 9:30 AM',
///   value: arrival,
///   onChanged: (time) => setState(() => arrival = time),
/// )
/// ```
class CivicTimeInput extends StatelessWidget {
  /// A field for a time.
  const CivicTimeInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.style,
  });

  /// The time; null for none.
  final RawTimeOfDay? value;

  /// Called with the time when it is complete, and with null when a part of it
  /// is deleted. Null disables it.
  final ValueChanged<RawTimeOfDay?>? onChanged;

  /// The label.
  final String? labelText;

  /// The help text under the label, such as an example.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Whether it uses 24 hours; as the device or the language does when null.
  final bool? alwaysUse24HourFormat;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Its style, over [CivicThemeData.textFieldStyle].
  ///
  /// Doesn't use `foreground`, `iconSize`, `textStyle` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final field = Align(
      alignment: AlignmentDirectional.centerStart,
      child: RawTimeField(
        value: value,
        onChanged: onChanged,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: labelText,
        autofocus: autofocus,
        segmentBuilder: (context, details) =>
            CivicDateSegment(details: details),
        literalBuilder: civicSegmentLiteral,
        frameBuilder: (context, states, segments) => civicSegmentWell(
          context,
          states,
          segments,
          styles: [style, t.textFieldStyle],
          isError: errorText != null || RawInputDecorator.isErrorOf(context),
        ),
      ),
    );
    if (labelText == null && helperText == null && errorText == null) {
      return field;
    }
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: onChanged != null,
      builder: (context, parts) => CivicFieldFrame(parts: parts),
      child: field,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTimeOfDay>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeOfDay?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// Two fields to type the start and the end of a range of times, such as opening
/// hours. Under them stands how long it is.
///
/// An end before the start is on the next day, as of a night shift, and the
/// field says so.
///
/// ```dart
/// CivicTimeRangePicker(
///   labelText: 'When is the office open?',
///   value: hours,
///   onChanged: (next) => setState(() => hours = next),
/// )
/// ```
class CivicTimeRangePicker extends StatelessWidget {
  /// Fields for a range of times.
  const CivicTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.startLabel,
    this.endLabel,
    this.alwaysUse24HourFormat,
    this.isQuestion = false,
    this.style,
  });

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label.
  final String? labelText;

  /// The help text under the label, such as an example.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// The label of the first time; "Start" in the app's language when null.
  final String? startLabel;

  /// The label of the second time; "End" in the app's language when null.
  final String? endLabel;

  /// Whether it uses 24 hours; as the device or the language does when null.
  final bool? alwaysUse24HourFormat;

  /// Whether the label is larger, for a question that isn't one of several
  /// fields in a form.
  final bool isQuestion;

  /// The style of the fields, over [CivicThemeData.textFieldStyle].
  ///
  /// Doesn't use `foreground`, `iconSize`, `textStyle` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final t = context.civicTheme;
    final text = context.civicText;
    final words = RawPeriodWords.of(context);
    final isWrong = range != null && range.isEmpty;
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText ?? (isWrong ? words.sameTimesLabel : null),
      enabled: change != null,
      builder: (context, parts) =>
          CivicFieldFrame(parts: parts, isLegend: isQuestion),
      child: RawTimeRangeField(
        value: range,
        onChanged: change,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: labelText,
        runSpacing: CivicSpacing.s16,
        segmentBuilder: (context, details) =>
            CivicDateSegment(details: details),
        literalBuilder: civicSegmentLiteral,
        separatorBuilder: (context) => const SizedBox(width: CivicSpacing.s16),
        timeBuilder: (context, isEnd, states, segments) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CivicSpacing.s4,
          children: [
            // The field has the name for a screen reader.
            ExcludeSemantics(
              child: Text(
                isEnd
                    ? endLabel ?? words.endTimeLabel
                    : startLabel ?? words.startTimeLabel,
                style: text.body.copyWith(color: t.textPrimary),
              ),
            ),
            civicSegmentWell(
              context,
              states,
              segments,
              styles: [style, t.textFieldStyle],
              isError:
                  errorText != null ||
                  isWrong ||
                  RawInputDecorator.isErrorOf(context),
            ),
          ],
        ),
        frameBuilder: (context, states, times) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CivicSpacing.s8,
            children: [
              times,
              if (range != null && !isWrong)
                // A screen reader hears it with the range.
                ExcludeSemantics(
                  child: Text(
                    [
                      words.durationLabel(range.duration),
                      if (range.endsNextDay) words.nextDayLabel,
                    ].join(' · '),
                    style: text.caption,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTimeRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('isQuestion', value: isQuestion, ifTrue: 'question'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
