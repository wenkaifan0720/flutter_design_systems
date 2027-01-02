/// Calendars, and fields for a date, a time and a colour.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cursor.dart';
import '../grid.dart';
import '../primitives/digits.dart';
import '../primitives/field_cursor.dart';
import '../primitives/list_open.dart';
import '../primitives/menu_marks.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/field_frame.dart';
import '../primitives/menu.dart';
import '../primitives/named_ranges.dart';
import '../primitives/words.dart';
import '../primitives/style_slots.dart';
import '../primitives/pointer.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'button.dart';
import 'key_hint.dart';
import 'pane.dart';
import 'text_field.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

/// [date] as a text such as `2026-11-14`, with the digits of [localizations] if
/// you give them.
String termDate(DateTime date, {RawWidgetsLocalizations? localizations}) {
  final l = localizations;
  String figure(int n, int width) => l == null
      ? n.toString().padLeft(width, '0')
      : termDigits(l, n, width: width);
  return '${figure(date.year, 4)}-${figure(date.month, 2)}-'
      '${figure(date.day, 2)}';
}

// A week, a month, a quarter or a year as it is written in a terminal:
// `2026-W46`, `2026-11`, `2026-Q4` and `2026`. A week without its number is its
// first day, or with [isEnd] its last one.
String _periodText(
  DateTime date,
  RawWidgetsLocalizations l, {
  required RawCalendarUnit unit,
  required int? firstWeekday,
  required bool? showWeekNumbers,
  bool isEnd = false,
}) {
  final year = termDigits(l, date.year, width: 4);
  switch (unit) {
    case RawCalendarUnit.day:
      return termDate(date, localizations: l);
    case RawCalendarUnit.week:
      final first = firstWeekday ?? l.firstDayOfWeek;
      if (showWeekNumbers ?? true) {
        final week = rawWeekOf(date, firstWeekday: first);
        return '${termDigits(l, week.year, width: 4)}'
            '-W${termDigits(l, week.number, width: 2)}';
      }
      final start = date.day - (date.weekday - first) % 7;
      return termDate(
        DateTime(date.year, date.month, isEnd ? start + 6 : start),
        localizations: l,
      );
    case RawCalendarUnit.month:
      return '$year-${termDigits(l, date.month, width: 2)}';
    case RawCalendarUnit.quarter:
      return '$year-Q${termDigits(l, (date.month + 2) ~/ 3)}';
    case RawCalendarUnit.year:
      return year;
  }
}

// The form of a date in the reader's placeholders, such as `yyyy-mm-dd`.
String _dateForm(
  RawWidgetsLocalizations l,
  RawCalendarUnit unit,
  bool? showWeekNumbers,
) {
  final year = l.dateFieldYearPlaceholder;
  return switch (unit) {
    RawCalendarUnit.week when showWeekNumbers ?? true => '$year-W--',
    RawCalendarUnit.day || RawCalendarUnit.week =>
      '$year-${l.dateFieldMonthPlaceholder}-${l.dateFieldDayPlaceholder}',
    RawCalendarUnit.month => '$year-${l.dateFieldMonthPlaceholder}',
    RawCalendarUnit.quarter => '$year-Q-',
    RawCalendarUnit.year => year,
  };
}

// How many columns a month has: one more with the numbers of the weeks.
int _columnsOf(RawCalendarUnit unit, bool? showWeekNumbers) => switch (unit) {
  RawCalendarUnit.day => showWeekNumbers ?? false ? 8 : 7,
  RawCalendarUnit.week => showWeekNumbers ?? true ? 8 : 7,
  _ => 7,
};

/// A month to choose a day or a range from, or with a [RawCalendarUnit] weeks,
/// months, quarters or years.
///
/// You make its [controller] and dispose it.
///
/// ```dart
/// TermCalendar(controller: calendar, onChanged: (day) => setState(() {}))
/// ```
class TermCalendar extends StatelessWidget {
  /// A calendar for [controller].
  const TermCalendar({
    super.key,
    required this.controller,
    this.onChanged,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The month that is shown and what is chosen.
  final RawCalendarController controller;

  /// Called with the day that is chosen.
  final ValueChanged<DateTime>? onChanged;

  /// How many months are side by side. Where the [controller] chooses months,
  /// quarters or years they are pages of them.
  final int months;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by their name, such as "Last 7 days". They need a
  /// [controller] that chooses a range.
  final List<RawNamedDateRange> namedRanges;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Its style, over [TermComponentThemes.calendar]. `backgroundColor` is that
  /// of a chosen day, `sideColor` that of the brackets of the day with the
  /// focus.
  ///
  /// Doesn't use `side`, `shape`, `borderRadius`, `corners` and `padding`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) => namedRanges.isEmpty
      ? _months(context)
      : TermNamedRanges(
          controller: controller,
          ranges: namedRanges,
          months: months,
          width:
              months *
              _columnsOf(controller.unit, showWeekNumbers) *
              _dayWidthOf(context),
          onChanged: (range) => onChanged?.call(range.end!),
          calendar: _months(context),
        );

  // The narrowest a day is beside the names: its two figures, or its target.
  static double _dayWidthOf(BuildContext context) => math.max(
    context.termGrid.cols(4),
    RawTapTargets.of(context).sizeOn().width,
  );

  Widget _months(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.calendar], const {});
    final floor = termMinTapTargetSize(context);
    final touch = termForFingers(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final columns = _columnsOf(controller.unit, showWeekNumbers);
    return LayoutBuilder(
      builder: (context, box) {
        // A day holds its two figures and half a cell between it and the
        // next: in a month narrower than that at the reader's text the
        // calendar's text grows only as far as it fits, as Material's does.
        final fit = box.hasBoundedWidth
            ? math.max(
                1.0,
                box.maxWidth / months / columns / theme.grid.cols(2.5),
              )
            : double.infinity;
        final cap = math.min(_dayScaleCap, fit);
        return termSized(
          rest,
          RawCalendarDatePicker(
            mouseCursor: termStateCursor([
              style,
              TermTheme.of(context).components.calendar,
            ]),
            controller: controller,
            onChanged: onChanged,
            months: months,
            firstWeekday: firstWeekday,
            showWeekNumbers: columns == 8,
            focusNode: focusNode,
            autofocus: autofocus,
            // Each day owns one seventh of the month. Its block and hit area
            // must stop at that column even when the user's text grows.
            // At large text in a narrow month the year goes under the month's
            // name, at the reader's size, rather than off the head.
            headerBuilder: (context, header) => _headSized(
              fit,
              (context) => ConstrainedBox(
                constraints: BoxConstraints(minHeight: floor.height),
                child: Row(
                  children: [
                    // Months side by side share a pair of arrows: back over
                    // the first, on over the last. The others keep the room,
                    // so that each name is in the middle.
                    Visibility(
                      visible: header.index == 0,
                      maintainState: true,
                      maintainAnimation: true,
                      maintainSize: true,
                      child: TermIconButton(
                        glyph: Text(
                          rtl
                              ? context.termGlyphs.chevronEnd
                              : context.termGlyphs.chevronStart,
                        ),
                        semanticLabel: header.previousLabel.toLowerCase(),
                        onPressed: header.previous,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: _MonthName(
                          header,
                          theme.boldStyle.merge(rest.textStyle),
                        ),
                      ),
                    ),
                    Visibility(
                      visible: header.index == months - 1,
                      maintainState: true,
                      maintainAnimation: true,
                      maintainSize: true,
                      child: TermIconButton(
                        glyph: Text(
                          rtl
                              ? context.termGlyphs.chevronStart
                              : context.termGlyphs.chevronEnd,
                        ),
                        semanticLabel: header.nextLabel.toLowerCase(),
                        onPressed: header.next,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // The weekdays and the days grow with the reader's text to twice its
            // size, as Material's calendar's do: past that a day's two figures
            // no longer fit its seventh of the month.
            weekdayBuilder: (context, weekday, label) => _daySized(
              cap,
              (context) => SizedBox(
                height: context.termGrid.lineHeight,
                child: Center(
                  child: ExcludeSemantics(
                    child: Text(
                      label.characters.take(2).toString(),
                      style: theme.dimStyle.merge(rest.textStyle),
                    ),
                  ),
                ),
              ),
            ),
            weekNumberBuilder: (context, number, label) => _daySized(
              cap,
              (context) => Center(
                heightFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  style: theme.dimStyle.merge(rest.textStyle),
                ),
              ),
            ),
            weekBuilder: (context, week, states, days) => _daySized(
              cap,
              (context) => _DayCell(
                day: week,
                states: states,
                style: style,
                isTall: touch,
                days: days,
              ),
            ),
            dayBuilder: (context, day, states) => _daySized(
              cap,
              (context) => switch (day.unit) {
                RawCalendarUnit.day => _DayCell(
                  day: day,
                  states: states,
                  style: style,
                  isTall: touch,
                ),
                RawCalendarUnit.week => Center(
                  child: _DayFigure(
                    day: day,
                    states: _WeekStates.of(context) ?? states,
                    style: style,
                  ),
                ),
                // Where the page is as high as that of the days, it keeps its
                // own height.
                _ => Center(
                  heightFactor: 1,
                  child: _DayCell(
                    day: day,
                    states: states,
                    style: style,
                    isTall: touch,
                  ),
                ),
              },
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

// The name over the days, in bold. A press shows the months of the year, and
// another the years.
class _MonthName extends StatelessWidget {
  const _MonthName(this.header, this.style);

  final RawCalendarHeaderDetails header;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final zoomOut = header.zoomOut;
    final name = Text(
      header.label,
      textAlign: TextAlign.center,
      style: zoomOut == null ? style : null,
    );
    if (zoomOut == null) return name;
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    return TermTapTarget(
      child: RawButton(
        onPressed: zoomOut,
        mouseCursor: SystemMouseCursors.click,
        builder: (context, states, _) => TermStateSprings(
          pressed: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          builder: (context, press, focus) => CustomPaint(
            painter: TermBracketPainter(
              brackets: theme.brackets.cell,
              glyphStyle: theme.textStyle,
              cursorShape: theme.cursor.shape,
              grid: grid,
              color: const Color(0x00000000),
              stroke: termStrokeWidth(theme, grid),
              fill: theme.foreground,
              fillAmount: press,
              cursor: focus,
              cursorColor: theme.cursorColor,
              knockout: theme.onAccent,
            ),
            child: _CellsBeside(
              label: header.label,
              child: DefaultTextStyle.merge(
                style: style.copyWith(
                  color: termCursorTextColor(
                    theme,
                    termInverseTextColor(
                      theme,
                      termHoverTextColor(
                        theme,
                        style.color ?? theme.foreground,
                        states,
                      ),
                      press,
                    ),
                    focus,
                  ),
                ),
                child: name,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A cell at each side of a name, where its longest word has room for them.
class _CellsBeside extends StatelessWidget {
  const _CellsBeside({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final grid = context.termGrid;
      final longest = label
          .split(' ')
          .fold(0, (most, word) => math.max(most, word.characters.length));
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: box.maxWidth < grid.cols(longest + 2.0)
              ? 0
              : grid.cols(1),
        ),
        child: child,
      );
    },
  );
}

// The states of a week that is one button, for its days.
class _WeekStates extends InheritedWidget {
  const _WeekStates({required this.states, required super.child});

  final Set<WidgetState> states;

  static Set<WidgetState>? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WeekStates>()?.states;

  @override
  bool updateShouldNotify(_WeekStates old) => !setEquals(states, old.states);
}

// The keys' day; in a date field's calendar the pointer opened, its brackets wait
// for a key ([TermMenuMarks]): the chosen day alone reads current.
bool _isCursorOn(BuildContext context, Set<WidgetState> states) =>
    states.contains(WidgetState.focused) &&
    (TermMenuMarks.shownOf(context) ?? true);

// Held, a day is in inverse video, as a button's cells are.
bool _isHeld(
  RawCalendarDayDetails day,
  Set<WidgetState> states, {
  required bool isFocused,
}) =>
    day.enabled &&
    !day.isChosen &&
    !isFocused &&
    states.contains(WidgetState.pressed);

RawStyleOf _dayStyleOf(
  TermThemeData theme,
  TermStyle? style,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
) => RawStyleOf(
  [style, theme.components.calendar],
  {
    ...states.difference(const {WidgetState.selected}),
    if (day.isChosen) WidgetState.selected,
  },
);

// The number of a day, or the name of a month, a quarter or a year. Today is
// underlined; under the pointer it takes the accent.
class _DayFigure extends StatelessWidget {
  const _DayFigure({
    required this.day,
    required this.states,
    required this.style,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.calendar], const {});
    final isFocused = _isCursorOn(context, states);
    final isHeld = _isHeld(day, states, isFocused: isFocused);
    // A bar, an underline and an outline leave the day as it is.
    final isCovered = isFocused && theme.cursor.shape == TermCursorShape.block;
    final ink = !day.enabled
        ? theme.rule
        : isHeld
        ? theme.background
        : isCovered
        ? (day.isChosen ? theme.accent : theme.onAccent)
        : day.isChosen
        ? theme.onAccent
        : _dayStyleOf(theme, style, day, states).foregroundColor ??
              termHoverTextColor(
                theme,
                day.inMonth ? theme.foreground : theme.dim,
                states,
              );
    return Text(
      day.label.padLeft(2),
      maxLines: 1,
      softWrap: false,
      style: (day.isToday ? theme.boldStyle : theme.textStyle)
          .merge(rest.textStyle)
          .copyWith(
            color: ink,
            decoration: day.isToday ? TextDecoration.underline : null,
            decorationColor: ink,
          ),
    );
  }
}

// A day on its block, or a week, a month, a quarter or a year, whose block is as
// wide as its column. The keys' day is the cursor: its block in the accent, a
// pair of brackets cut out of its end cells; on the chosen day, hollow.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.states,
    required this.style,
    required this.isTall,
    this.days,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final TermStyle? style;

  // Whether it is two lines high, for a finger.
  final bool isTall;

  // The days of a week.
  final Widget? days;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = _dayStyleOf(theme, style, day, states);
    final isDay = day.unit == RawCalendarUnit.day;
    final isFocused = _isCursorOn(context, states);
    final ground = _isHeld(day, states, isFocused: isFocused)
        ? theme.foreground
        : day.isChosen
        ? own.backgroundColor ?? theme.accent
        : null;
    // The band runs unbroken from the start's middle to the end's, across the
    // gaps between the days. A wide block that begins or ends it at the end of
    // its row has no piece of it.
    final isBanded =
        (day.inRange || day.inPreview) && (days == null || !day.isChosen);
    final before =
        isBanded &&
        !day.isRangeStart &&
        (isDay || !day.isChosen || !day.isRowStart);
    final after =
        isBanded &&
        !day.isRangeEnd &&
        !day.isPreviewEnd &&
        (isDay || !day.isChosen || !day.isRowEnd);
    final figure = _DayFigure(day: day, states: states, style: style);
    final block = SizedBox(
      width: isDay ? grid.cols(4) : double.infinity,
      height: grid.lineHeight,
      child: CustomPaint(
        painter: isFocused
            ? TermBracketPainter(
                brackets: theme.brackets.cell,
                glyphStyle: theme.textStyle,
                cursorShape: theme.cursor.shape,
                grid: grid,
                color: theme.onAccent,
                stroke: termStrokeWidth(theme, grid),
                fill: ground,
                cursor: 1,
                cursorColor: own.sideColor ?? theme.cursorColor,
                knockout: theme.onAccent,
                hollow: day.isChosen,
              )
            : null,
        child: ColoredBox(
          color: isFocused || ground == null ? const Color(0x00000000) : ground,
          child: switch (days) {
            final days? => _WeekStates(states: states, child: days),
            _ when isDay => Center(child: figure),
            _ => Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: grid.cols(1)),
                  child: figure,
                ),
              ),
            ),
          },
        ),
      ),
    );
    return SizedBox(
      height: isTall ? grid.lines(2) : grid.lineHeight,
      child: CustomPaint(
        painter: before || after
            ? _BandPainter(
                color: theme.rule.withValues(alpha: 0.35),
                height: grid.lineHeight,
                before: before,
                after: after,
                textDirection: Directionality.of(context),
              )
            : null,
        // The day's own block: its number and a cell each side, as a terminal
        // calendar marks it, however wide the column runs.
        child: Center(
          child: isDay || days != null
              ? block
              : Padding(
                  padding: EdgeInsets.symmetric(horizontal: grid.cellWidth / 2),
                  child: block,
                ),
        ),
      ),
    );
  }
}

/// A field that opens a calendar to choose a day.
///
/// ```dart
/// TermDatePicker(
///   labelText: 'freeze from',
///   value: freeze,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2030),
///   onChanged: (d) => setState(() => freeze = d),
/// )
/// ```
class TermDatePicker extends StatefulWidget {
  /// A field for [value].
  const TermDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.style,
  });

  /// The chosen day; null for none.
  final DateTime? value;

  /// Called with the day that is chosen; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is chosen; null shows how a date is written, such as
  /// "yyyy-mm-dd".
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day that is marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Its style, over [TermComponentThemes.select]. The calendar takes
  /// [TermComponentThemes.calendar].
  ///
  /// Doesn't use `backgroundColor`, `foregroundColor` and `alignment`.
  final TermStyle? style;

  @override
  State<TermDatePicker> createState() => _TermDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

class _TermDatePickerState extends State<TermDatePicker> {
  late RawCalendarController _calendar = _newCalendar();

  RawCalendarController _newCalendar() => RawCalendarController(
    unit: widget.unit,
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    selectedDate: widget.value,
    currentDate: widget.currentDate,
  );

  @override
  void didUpdateWidget(TermDatePicker old) {
    super.didUpdateWidget(old);
    if (widget.unit == old.unit) return;
    _calendar.dispose();
    _calendar = _newCalendar();
  }

  @override
  void dispose() {
    _calendar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final l = RawWidgetsLocalizations.of(context);
    return _DateField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      words: value == null
          ? null
          : _periodText(
              value,
              l,
              unit: widget.unit,
              firstWeekday: widget.firstWeekday,
              showWeekNumbers: widget.showWeekNumbers,
            ),
      spoken: value == null || widget.unit == RawCalendarUnit.day
          ? null
          : RawPeriodWords.of(context).dateLabel(
              value,
              unit: widget.unit,
              firstWeekday: widget.firstWeekday,
              numbersWeeks: widget.showWeekNumbers ?? true,
            ),
      hintText:
          widget.hintText ?? _dateForm(l, widget.unit, widget.showWeekNumbers),
      columns: _columnsOf(widget.unit, widget.showWeekNumbers),
      enabled: widget.onChanged != null,
      style: widget.style,
      // Each opening starts the keys on the chosen day, wherever they were
      // left the last time.
      onOpen: () {
        if (widget.value case final day?) _calendar.focus(day);
      },
      calendar: (close, days) => TermCalendar(
        controller: _calendar,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: widget.showWeekNumbers,
        focusNode: days,
        autofocus: true,
        onChanged: (day) {
          close();
          widget.onChanged?.call(day);
        },
      ),
    );
  }
}

/// A field that opens a calendar to choose a first and a last day.
///
/// ```dart
/// TermDateRangePicker(
///   labelText: 'window',
///   value: window,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2030),
///   onChanged: (r) => setState(() => window = r),
/// )
/// ```
class TermDateRangePicker extends StatefulWidget {
  /// A field for [value].
  const TermDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.style,
  });

  /// The chosen range; null for none.
  final RawDateRange? value;

  /// Called with the range when its end is chosen; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is chosen; null shows how two dates are written.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day that is marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by their name, such as "Last 7 days".
  final List<RawNamedDateRange> namedRanges;

  /// Its style, over [TermComponentThemes.select]. The calendar takes
  /// [TermComponentThemes.calendar].
  ///
  /// Doesn't use `backgroundColor`, `foregroundColor` and `alignment`.
  final TermStyle? style;

  @override
  State<TermDateRangePicker> createState() => _TermDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      );
  }
}

class _TermDateRangePickerState extends State<TermDateRangePicker> {
  late RawCalendarController _calendar = _newCalendar();

  RawCalendarController _newCalendar() => RawCalendarController(
    unit: widget.unit,
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: RawCalendarMode.range,
    selectedRange: widget.value,
    currentDate: widget.currentDate,
  );

  @override
  void didUpdateWidget(TermDateRangePicker old) {
    super.didUpdateWidget(old);
    if (widget.unit == old.unit) return;
    _calendar.dispose();
    _calendar = _newCalendar();
  }

  @override
  void dispose() {
    _calendar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final l = RawWidgetsLocalizations.of(context);
    final end = value?.end;
    String textOf(DateTime date, {bool isEnd = false}) => _periodText(
      date,
      l,
      unit: widget.unit,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      isEnd: isEnd,
    );
    final form = _dateForm(l, widget.unit, widget.showWeekNumbers);
    return _DateField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      words: value == null || end == null
          ? null
          : '${textOf(value.start)} → ${textOf(end, isEnd: true)}',
      range: value == null || end == null
          ? null
          : (textOf(value.start), textOf(end, isEnd: true)),
      spoken: value == null || widget.unit == RawCalendarUnit.day
          ? null
          : RawPeriodWords.of(context).rangeLabel(
              value,
              unit: widget.unit,
              firstWeekday: widget.firstWeekday,
              numbersWeeks: widget.showWeekNumbers ?? true,
            ),
      hintText: widget.hintText ?? '$form → $form',
      columns: _columnsOf(widget.unit, widget.showWeekNumbers),
      enabled: widget.onChanged != null,
      style: widget.style,
      // Each opening starts the keys on the range's first day.
      onOpen: () {
        if (value != null) _calendar.focus(value.start);
      },
      beside: widget.namedRanges.isEmpty ? 0 : TermNamedRanges.roomOf(context),
      calendar: (close, days) => TermCalendar(
        controller: _calendar,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: widget.showWeekNumbers,
        namedRanges: widget.namedRanges,
        focusNode: days,
        autofocus: true,
        onChanged: (_) {
          final range = _calendar.selectedRange;
          if (range != null && range.end != null) {
            close();
            widget.onChanged?.call(range);
          }
        },
      ),
    );
  }
}

// A select-like field that opens [calendar] in place under it.
class _DateField extends StatefulWidget {
  const _DateField({
    required this.labelText,
    required this.helperText,
    required this.errorText,
    this.label,
    this.helper,
    this.error,
    required this.words,
    this.range,
    required this.spoken,
    required this.columns,
    required this.hintText,
    required this.enabled,
    required this.style,
    required this.calendar,
    this.beside = 0,
    this.onOpen,
  });

  final String? labelText;
  final String? helperText;
  final String? errorText;
  final Widget? label;
  final Widget? helper;
  final Widget? error;
  final String? words;
  final (String, String)? range;
  // What a screen reader says in place of [words].
  final String? spoken;
  // How many columns its calendar has.
  final int columns;
  final String hintText;
  final bool enabled;
  final TermStyle? style;
  // The calendar, on [days], its days' focus.
  final Widget Function(VoidCallback close, FocusNode days) calendar;

  // The room of what stands beside the calendar's days, where there is room
  // for it.
  final double beside;

  // Called as it opens, before the calendar is built.
  final VoidCallback? onOpen;

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  final _focus = FocusNode();
  final _days = FocusNode(debugLabel: 'days');
  final _menu = MenuController();

  @override
  void dispose() {
    _focus.dispose();
    _days.dispose();
    super.dispose();
  }

  // Opens the calendar under the field: where the page scrolls and the
  // month would not fit under the field (a field low on a phone), the page
  // first brings the field up to its top, so the calendar never covers the
  // form above it. Where the page can't move far enough it opens above.
  VoidCallback? _opener(BuildContext field, RawOverlayAnchor anchor) {
    final open = termOpener(_focus, anchor);
    if (open == null) return null;
    return () async {
      if (!anchor.controller.isOpen) await _roomUnder(field);
      if (mounted) open();
    };
  }

  Future<void> _roomUnder(BuildContext field) async {
    final box = field.findRenderObject();
    final scrollable = Scrollable.maybeOf(field);
    final view = scrollable?.context.findRenderObject();
    if (box is! RenderBox || !box.attached || view is! RenderBox) return;
    final grid = field.termGrid;
    final floor = termMinTapTargetSize(field);
    // The month: its head and its six weeks at the target floor, the
    // weekdays' line and the frame's two.
    final month = floor.height * 7 + grid.lines(3);
    final under =
        view.size.height -
        box.localToGlobal(Offset(0, box.size.height), ancestor: view).dy;
    if (under >= month) return;
    final still = rawReduceMotionOf(field);
    await scrollable!.position.ensureVisible(
      box,
      duration: still ? Duration.zero : context.termTheme.motion.screen,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    TermMenuMarks.watchInput();
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final enabled = widget.enabled;
    final rest = RawStyleOf([widget.style, theme.components.select], const {});
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: context.termTheme.motion.reveal.dampingRatio,
        stiffness: context.termTheme.motion.reveal.stiffness,
      ),
      controller: _menu,
      semanticLabel: widget.labelText ?? termTextOf(widget.label),
      onOpenChanged: (open) {
        if (open) widget.onOpen?.call();
      },
      // The calendar wants its whole month before it picks a side: it
      // opens above a field low on a phone rather than running off the
      // screen's foot, and scrolls only when neither side holds the month.
      placement: RawPopoverPlacement(
        gap: 0,
        // Up to the window's edge, as a select's list, to stay in the field's
        // columns.
        margin: 0,
        fit: RawPopoverFit.whole,
        matchAnchorWidth: widget.beside == 0,
      ),
      anchorBuilder: (context, anchor) => LayoutBuilder(
        builder: (context, constraints) {
          var words = widget.words ?? widget.hintText;
          final room = math.max(1.0, constraints.maxWidth - grid.cols(6));
          final range = widget.range;
          var lines = 1;
          if (range != null && grid.widthOf(words) > room) {
            final (start, end) = range;
            words = grid.widthOf('→ $end') <= room
                ? '$start\n→ $end'
                : '$start\n→\n$end';
            final text = TextPainter(
              text: TextSpan(
                text: words,
                style: theme.textStyle.merge(rest.textStyle),
              ),
              textScaler: MediaQuery.textScalerOf(context),
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: room);
            lines = text.computeLineMetrics().length;
            text.dispose();
          }
          return RawInputDecorator(
            labelText: widget.labelText ?? termTextOf(widget.label),
            helperText: widget.helperText ?? termTextOf(widget.helper),
            errorText: widget.errorText ?? termTextOf(widget.error),
            isError: widget.error != null,
            enabled: enabled,
            focusNode: _focus,
            builder: (context, parts) => MergeSemantics(
              child: RawButton(
                onPressed: enabled ? _opener(context, anchor) : null,
                focusNode: _focus,
                expanded: anchor.isOpen,
                isError: parts.isError,
                semanticValue: widget.spoken ?? widget.words,
                shortcuts: const {
                  SingleActivator(LogicalKeyboardKey.arrowDown):
                      ActivateIntent(),
                },
                mouseCursor: termMouseCursor([
                  widget.style,
                  TermTheme.of(context).components.select,
                ], enabled: enabled),
                builder: (context, states, _) {
                  final own = RawStyleOf([
                    widget.style,
                    theme.components.select,
                  ], states);
                  // The frame doubles as every field's does; the keys' focus
                  // puts the value line under the cursor, as a select's.
                  return TermStateSprings(
                    pressed: states.contains(WidgetState.pressed),
                    focused: states.contains(WidgetState.focused),
                    builder: (context, press, focus) => TermFieldFrame(
                      parts: parts,
                      active:
                          states.contains(WidgetState.focused) || anchor.isOpen,
                      // Under the pointer or a finger the frame's line takes
                      // the accent.
                      edge:
                          own.sideColor ??
                          ((termHovered(states) ||
                                      states.contains(WidgetState.pressed)) &&
                                  !parts.isError
                              ? theme.accent
                              : null),
                      style: own,
                      lines: lines,
                      label: widget.label,
                      helper: widget.helper,
                      error: widget.error,
                      // Held, the value line fills in as a key's face does,
                      // at once under a finger.
                      child: TermFieldCursor(
                        focus: math.max(press, focus),
                        child: parts.control,
                      ),
                    ),
                  );
                },
              ),
            ),
            child: Builder(
              builder: (context) => Row(
                children: [
                  Expanded(
                    // The button says the value once: the words drawn here,
                    // on one line or folded, aren't said again before it.
                    child: ExcludeSemantics(
                      excluding: widget.words != null,
                      child: Text(
                        words,
                        maxLines: lines,
                        softWrap: lines > 1,
                        overflow: TextOverflow.ellipsis,
                        // A date reads left to right in every app, and stands
                        // at the field's start, as every field's value does.
                        textDirection: TextDirection.ltr,
                        textAlign:
                            Directionality.of(context) == TextDirection.rtl
                            ? TextAlign.right
                            : TextAlign.left,
                        style: widget.words == null
                            ? theme.dimStyle
                                  .merge(rest.textStyle)
                                  .copyWith(
                                    color: TermFieldCursor.textColorOf(
                                      context,
                                      theme.dim,
                                    ),
                                  )
                            : theme.textStyle
                                  .merge(rest.textStyle)
                                  .copyWith(
                                    color: TermFieldCursor.textColorOf(
                                      context,
                                      enabled ? theme.foreground : theme.rule,
                                    ),
                                  ),
                      ),
                    ),
                  ),
                  SizedBox(width: grid.cellWidth),
                  ExcludeSemantics(
                    child: Text(
                      context.termGlyphs.dropdown,
                      style: theme.textStyle
                          .merge(rest.textStyle)
                          .copyWith(
                            color: TermFieldCursor.textColorOf(
                              context,
                              enabled ? theme.accent : theme.rule,
                            ),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      overlayBuilder: (context, info) {
        final dayWidth = math.max(
          grid.cols(2),
          RawTapTargets.of(context).sizeOn().width,
        );
        // Beside the names a day has its two figures and room round them.
        final least =
            widget.columns * math.max(dayWidth, grid.cols(4)) +
            grid.cols(4) +
            widget.beside;
        final width = math.min(
          info.maxSize.width,
          math.max(
            info.anchorRect.width,
            widget.beside > 0 && least <= info.maxSize.width
                ? least
                : widget.columns * dayWidth + grid.cols(2),
          ),
        );
        final calendar = TermMenuReveal(
          info: info,
          child: SizedBox(
            width: width,
            child: TermPane(
              padding: EdgeInsets.zero,
              raised: true,
              focused: true,
              // The keys on the chosen day (or today) as it opens: the
              // calendar asks for the focus as it mounts. Opened by the
              // pointer, the chosen day alone reads current until a key.
              child: TermMenuMarks(
                quietFirst: false,
                // The names run on up to the frame, not over its line.
                child: ClipRect(
                  child: SingleChildScrollView(
                    padding: width - grid.cols(4) < widget.columns * dayWidth
                        ? EdgeInsets.zero
                        : grid.cells(1),
                    child: widget.calendar(info.close, _days),
                  ),
                ),
              ),
            ),
          ),
        );
        return TermOnFieldEdge(
          side: info.side,
          hasWords:
              (widget.helperText ??
                  widget.errorText ??
                  widget.helper ??
                  widget.error) !=
              null,
          list: calendar,
        );
      },
    );
  }
}

/// A field to type a time from 00:00 to 23:59. The up and down keys change it.
///
/// ```dart
/// TermTimeField(
///   labelText: 'deploy at',
///   value: const TermTime(hour: 14, minute: 30),
///   onChanged: (t) => setState(() => at = t),
/// )
/// ```
class TermTimeField extends StatefulWidget {
  /// A field for [value].
  const TermTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText = _timeHelp,
    this.label,
    this.helper,
    this.step = 15,
    this.style,
    this.errorText,
  });

  /// The time; null for none.
  final TermTime? value;

  /// Called with every correct time; null disables it.
  final ValueChanged<TermTime>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it. The default says which times and which keys there
  /// are.
  final String? helperText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// How many minutes the up and down keys change it by.
  final int step;

  /// Its style, over [TermComponentThemes.textField].
  ///
  /// Doesn't use `backgroundColor` and `alignment`.
  final TermStyle? style;

  /// The error text under it. For a text that isn't a time it shows one by
  /// itself.
  final String? errorText;

  @override
  State<TermTimeField> createState() => _TermTimeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('step', step, defaultValue: 15))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

const String _timeHelp = '00:00–23:59 · ↑↓';

class _TermTimeFieldState extends State<TermTimeField> {
  final _text = TextEditingController();
  RawWidgetsLocalizations? _words;
  String? _error;

  String _write(TermTime? t) {
    final l = _words ?? const DefaultRawWidgetsLocalizations();
    return t == null
        ? ''
        : '${termDigits(l, t.hour, width: 2)}:'
              '${termDigits(l, t.minute, width: 2)}';
  }

  TermTime? _read(String text) {
    final l = _words ?? const DefaultRawWidgetsLocalizations();
    final m = RegExp(r'^(\d{1,2}):(\d{2})$')
        .firstMatch(termAsciiDigits(l, text.trim()));
    if (m == null) return null;
    final h = int.parse(m.group(1)!);
    final min = int.parse(m.group(2)!);
    if (h > 23 || min > 59) return null;
    return TermTime(hour: h, minute: min);
  }

  // The times it takes, in the reader's digits: `00:00–23:59`.
  String get _range =>
      '${_write(const TermTime(hour: 0, minute: 0))}–'
      '${_write(const TermTime(hour: 23, minute: 59))}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l = RawWidgetsLocalizations.of(context);
    if (identical(l, _words)) return;
    final shown = _words == null ? widget.value : _read(_text.text);
    _words = l;
    // The same time in the new reader's digits; words that do not read yet
    // stay as typed.
    if (shown != null || _text.text.isEmpty) _text.text = _write(shown);
  }

  @override
  void didUpdateWidget(TermTimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _write(widget.value);
    if (widget.value != oldWidget.value && _read(_text.text) != widget.value) {
      _text.text = next;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final t = _read(text);
    setState(() => _error = t == null && text.isNotEmpty ? _range : null);
    if (t != null) widget.onChanged?.call(t);
  }

  void _stepBy(int minutes) {
    final now =
        _read(_text.text) ?? widget.value ?? const TermTime(hour: 0, minute: 0);
    var total = (now.hour * 60 + now.minute + minutes) % (24 * 60);
    if (total < 0) total += 24 * 60;
    final t = TermTime(hour: total ~/ 60, minute: total % 60);
    _text.text = _write(t);
    setState(() => _error = null);
    widget.onChanged?.call(t);
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _stepBy(widget.step),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _stepBy(-widget.step),
      },
      child: TermTextField(
        controller: _text,
        labelText: widget.labelText,
        helperText: widget.helperText == _timeHelp
            ? (termKeysShown(context) ? '$_range · ↑↓' : _range)
            : widget.helperText,
        errorText: _error ?? widget.errorText,
        label: widget.label,
        helper: widget.helper,
        hintText: '--:--',
        enabled: widget.onChanged != null,
        autocorrect: false,
        textDirection: TextDirection.ltr,
        keyboardType: TextInputType.datetime,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[${termDigitClass(l)}:]')),
          LengthLimitingTextInputFormatter(5),
        ],
        onChanged: _typed,
        style: widget.style,
      ),
    );
  }
}

/// A field for a day and a time, to type them or to choose them from a
/// calendar.
///
/// ```dart
/// TermDateTimePicker(labelText: 'call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (next) => setState(() => callAt = next))
/// ```
class TermDateTimePicker extends StatelessWidget {
  /// A field for [value].
  const TermDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.labelText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.alwaysUse24HourFormat = true,
    this.autofocus = false,
    this.style,
  });

  /// The day with its time; null until both are complete.
  final DateTime? value;

  /// Called with the new value, or with null when something is removed; null
  /// disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The time the calendar begins with while there is no [value]; null leaves
  /// it empty.
  final RawTimeOfDay? initialTime;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The day that is marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether it has 24 hours; false follows the device.
  final bool alwaysUse24HourFormat;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [TermComponentThemes.textField]. `sideColor` is the colour
  /// of the frame.
  ///
  /// Doesn't use `backgroundColor`, `alignment` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final enabled = onChanged != null;
    Widget field({RawOverlayAnchor? anchor}) {
      final line = _line(
        context,
        enabled: enabled,
        style: style,
        labelText: labelText,
        helperText: helperText,
        errorText: errorText,
        open: anchor?.isOpen ?? false,
        trailing: RawOpener(
          isOpen: anchor?.isOpen,
          child: TermIconButton(
            glyph: Text(context.termGlyphs.dropdown),
            semanticLabel: words.datePickerHelpText,
            selected: anchor?.isOpen,
            onPressed: anchor?.toggle,
          ),
        ),
      );
      return RawDateTimeField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        alwaysUse24HourFormat: alwaysUse24HourFormat ? true : null,
        autofocus: autofocus,
        frameBuilder: line.frame,
        literalBuilder: line.literal,
        segmentBuilder: line.segment,
        separatorBuilder: (context) => SizedBox(width: grid.cellWidth),
      );
    }

    if (!enabled) return field();
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: theme.motion.reveal.dampingRatio,
        stiffness: theme.motion.reveal.stiffness,
      ),
      semanticLabel: labelText,
      placement: const RawPopoverPlacement(
        gap: 0,
        margin: 0,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => field(anchor: anchor),
      overlayBuilder: (context, info) {
        final dayWidth = math.max(
          grid.cols(2),
          RawTapTargets.of(context).sizeOn().width,
        );
        final width = math.min(
          info.maxSize.width,
          math.max(info.anchorRect.width, 7 * dayWidth + grid.cols(2)),
        );
        final panel = TermMenuReveal(
          info: info,
          child: SizedBox(
            width: width,
            child: TermPane(
              raised: true,
              focused: true,
              child: TermMenuMarks(
                quietFirst: false,
                child: SingleChildScrollView(
                  child: RawDateTimePicker(
                    initialValue: value,
                    initialTime: initialTime,
                    firstDate: firstDate,
                    lastDate: lastDate,
                    currentDate: currentDate,
                    onCancel: info.close,
                    onCommit: (when) {
                      info.close();
                      onChanged?.call(when);
                    },
                    builder: (context, picker) {
                      final time = _line(
                        context,
                        enabled: true,
                        style: style,
                        labelText: words.timePickerInputHelpText,
                      );
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TermCalendar(
                            controller: picker.calendar,
                            autofocus: true,
                          ),
                          SizedBox(height: grid.lineHeight),
                          RawTimeField(
                            value: picker.time,
                            onChanged: picker.onTimeChanged,
                            onEditingComplete: picker.commit,
                            alwaysUse24HourFormat: alwaysUse24HourFormat
                                ? true
                                : null,
                            frameBuilder: time.frame,
                            literalBuilder: time.literal,
                            segmentBuilder: time.segment,
                          ),
                          SizedBox(height: grid.lineHeight),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: grid.cellWidth,
                            children: [
                              TermButton(
                                label: Text(words.cancelButtonLabel),
                                onPressed: picker.cancel,
                              ),
                              TermButton.filled(
                                label: Text(words.okButtonLabel),
                                onPressed: picker.commit,
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        return TermOnFieldEdge(
          side: info.side,
          hasWords: (helperText ?? errorText) != null,
          list: panel,
        );
      },
    );
  }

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
        DiagnosticsProperty<RawTimeOfDay>(
          'initialTime',
          initialTime,
          defaultValue: const RawTimeOfDay(hour: 9, minute: 0),
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifFalse: 'platform clock',
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

/// A field to type a start and an end into, such as opening hours. The up and
/// down keys change the figure they are on. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// TermTimeRangePicker(labelText: 'doors', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
class TermTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const TermTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.alwaysUse24HourFormat = true,
    this.style,
  });

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A label of your own, instead of [labelText].
  final Widget? label;

  /// A help text of your own, instead of [helperText].
  final Widget? helper;

  /// An error of your own, instead of [errorText].
  final Widget? error;

  /// Whether it has 24 hours; false follows the device.
  final bool alwaysUse24HourFormat;

  /// Its style, over [TermComponentThemes.textField]. `sideColor` is the colour of the frame.
  ///
  /// Doesn't use `backgroundColor`, `alignment` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final periods = RawPeriodWords.of(context);
    final isWrong = range != null && range.isEmpty;
    final line = _line(
      context,
      enabled: change != null,
      style: style,
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText ?? (isWrong ? periods.sameTimesLabel : null),
      error: error,
    );
    return RawTimeRangeField(
      value: range,
      onChanged: change,
      alwaysUse24HourFormat: alwaysUse24HourFormat ? true : null,
      // The frame reads the label once.
      frameBuilder: (context, states, times) => line.frame(
        context,
        states,
        // On one line, or under one another where that is too long.
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: grid.cellWidth,
          children: [
            times,
            if (range != null && !isWrong)
              // A screen reader hears it with the range.
              ExcludeSemantics(
                child: Text(
                  [
                    periods.durationLabel(range.duration),
                    if (range.endsNextDay) periods.nextDayLabel,
                  ].join(' · '),
                  style: theme.dimStyle.copyWith(
                    color: change == null ? theme.rule : null,
                  ),
                ),
              ),
          ],
        ),
      ),
      separatorBuilder: (context) => Padding(
        padding: EdgeInsets.symmetric(horizontal: grid.cellWidth),
        child: line.literal(context, '→'),
      ),
      literalBuilder: line.literal,
      segmentBuilder: line.segment,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTimeRange>('value', value, defaultValue: null),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

// The figures in the frame every field draws: the one the keys are on in
// the cursor's block; [trailing] at the line's end.
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_line(
  BuildContext context, {
  required bool enabled,
  required TermStyle? style,
  required String? labelText,
  String? helperText,
  String? errorText,
  Widget? label,
  Widget? helper,
  Widget? error,
  bool open = false,
  Widget? trailing,
}) {
  final theme = TermTheme.of(context);
  final grid = context.termGrid;
  final rest = RawStyleOf([style, theme.components.textField], const {});
  final figures = theme.textStyle.merge(rest.textStyle);
  return (
    frame: (context, states, segments) => RawInputDecorator(
      labelText: labelText ?? termTextOf(label),
      helperText: helperText ?? termTextOf(helper),
      errorText: errorText ?? termTextOf(error),
      isError: error != null || states.contains(WidgetState.error),
      enabled: enabled,
      builder: (context, parts) {
        final own = RawStyleOf([style, theme.components.textField], states);
        return TermFieldFrame(
          parts: parts,
          active: states.contains(WidgetState.focused) || open,
          // At large text or in a narrow field the time goes under the day
          // and the day breaks: the frame takes the lines.
          grows: true,
          // Under the pointer the frame's line takes the accent.
          edge:
              own.sideColor ??
              (termHovered(states) && !parts.isError ? theme.accent : null),
          style: own,
          label: label,
          helper: helper,
          error: error,
          child: parts.control,
        );
      },
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: segments,
            ),
          ),
          if (trailing != null) ...[SizedBox(width: grid.cellWidth), trailing],
        ],
      ),
    ),
    literal: (context, literal) => Text(
      literal,
      style: figures.copyWith(color: enabled ? theme.dim : theme.rule),
    ),
    segment: (context, segment) {
      final on = enabled && segment.states.contains(WidgetState.focused);
      return ColoredBox(
        // The keys' figure in the cursor's block, as a terminal's cursor.
        color: on ? theme.accent : const Color(0x00000000),
        child: Text(
          segment.text,
          style: figures.copyWith(
            color: on
                ? theme.onAccent
                : !enabled
                ? theme.rule
                : segment.isPlaceholder
                ? theme.dim
                : rest.foregroundColor ?? theme.foreground,
          ),
        ),
      );
    },
  );
}

/// Controls to choose a colour: an area, a bar for the hue, and the theme's
/// sixteen colours.
///
/// You make its [controller] and dispose it.
///
/// ```dart
/// TermColorPicker(controller: colour)
/// ```
class TermColorPicker extends StatelessWidget {
  /// Controls for the colour of [controller].
  const TermColorPicker({
    super.key,
    required this.controller,
    this.lines = 8,
    this.style,
  });

  /// The chosen colour.
  final RawColorController controller;

  /// The height of the area, in lines of the grid.
  final int lines;

  /// Its style, over [TermComponentThemes.colorPicker]. `sideColor` is the
  /// colour of the rings around what is chosen.
  ///
  /// Doesn't use `backgroundColor`, `side`, `shape`, `borderRadius` and
  /// `corners`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.colorPicker], const {});
    final ring = own.sideColor ?? theme.foreground;
    final p = theme.palette;
    final swatches = [
      p.black,
      p.red,
      p.green,
      p.yellow,
      p.blue,
      p.magenta,
      p.cyan,
      p.white,
      p.brightBlack,
      p.brightRed,
      p.brightGreen,
      p.brightYellow,
      p.brightBlue,
      p.brightMagenta,
      p.brightCyan,
      p.brightWhite,
    ];
    return termSized(
      own,
      termPadded(
        own,
        Directionality.of(context),
        RawColorPicker(
          controller: controller,
          areaHeight: grid.lines(lines),
          // The keyboard's focus on the area: the cursor round it, hollow, its
          // first and last columns and its top and bottom rows of half-block
          // pixels, a pair of brackets its height cut out of the columns, as a
          // chosen row's end cells take it; the thumb's brackets go to the
          // cursor too.
          areaBuilder: (context, area) => CustomPaint(
            painter: _HalfBlockArea(grid: grid, hue: area.color.hue),
            foregroundPainter: area.states.contains(WidgetState.focused)
                ? _AreaCursor(
                    lineHeight: grid.lineHeight,
                    cellWidth: grid.cellWidth,
                    color: theme.accent,
                    knockout: theme.onAccent,
                    stroke: termStrokeWidth(theme, grid),
                  )
                : null,
            child: const SizedBox.expand(),
          ),
          areaThumbBuilder: (context, area) => _Ring(
            grid: grid,
            color: ring,
            focus: area.states.contains(WidgetState.focused) ? 1 : 0,
            accent: theme.accent,
          ),
          trackBuilder: (context, channel, color) => SizedBox(
            height: grid.lineHeight,
            child: CustomPaint(
              painter: _HueCells(grid: grid, color: color, channel: channel),
            ),
          ),
          thumbBuilder: (context, states) => _Ring(
            grid: grid,
            color: ring,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
            accent: theme.accent,
          ),
          layoutBuilder: (context, parts) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              parts[0],
              SizedBox(height: grid.lineHeight * 0.5),
              for (final part in parts.skip(1)) part,
              SizedBox(height: grid.lineHeight * 0.5),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => Row(
                  children: [
                    SizedBox(
                      width: grid.cols(4),
                      height: grid.lineHeight,
                      child: ColoredBox(color: controller.color),
                    ),
                    SizedBox(width: grid.cellWidth),
                    Text(
                      controller.hex,
                      textDirection: TextDirection.ltr,
                      style: theme.textStyle
                          .merge(own.textStyle)
                          .copyWith(
                            color: own.foregroundColor ?? theme.foreground,
                          ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: grid.lineHeight * 0.5),
              Wrap(
                children: [
                  for (final (i, c) in swatches.indexed)
                    TermTapTarget(
                      child: RawButton(
                        onPressed: () => controller.color = c,
                        semanticLabel: TermLocalizations.of(context)
                            .paletteColorName(i),
                        mouseCursor: termMouseCursor([
                          style,
                          TermTheme.of(context).components.colorPicker,
                        ]),
                        builder: (context, states, _) => SizedBox(
                          width: grid.cols(3),
                          height: grid.lineHeight,
                          // The keyboard's focus: the cursor on the swatch's end
                          // cells, brackets cut out of it, its colour between.
                          // Under the pointer: brackets in the accent in the
                          // same cells; held, in the text's colour.
                          child: CustomPaint(
                            foregroundPainter:
                                states.contains(WidgetState.focused)
                                ? TermBracketPainter(
                                    brackets: theme.brackets.cell,
                                    glyphStyle: theme.textStyle,
                                    cursorShape: theme.cursor.shape,
                                    grid: grid,
                                    color: theme.onAccent,
                                    stroke: termStrokeWidth(theme, grid),
                                    cursor: 1,
                                    cursorColor: theme.cursorColor,
                                    knockout: theme.onAccent,
                                    hollow: true,
                                  )
                                : states.contains(WidgetState.pressed) ||
                                      termHovered(states)
                                ? TermBracketPainter(
                                    brackets: theme.brackets.cell,
                                    glyphStyle: theme.textStyle,
                                    cursorShape: theme.cursor.shape,
                                    grid: grid,
                                    color: states.contains(WidgetState.pressed)
                                        ? theme.foreground
                                        : theme.accent,
                                    stroke:
                                        termStrokeWidth(theme, grid) *
                                        (states.contains(WidgetState.pressed)
                                            ? 2
                                            : 1),
                                    cursor: 0,
                                    cursorColor: theme.cursorColor,
                                    knockout: theme.onAccent,
                                  )
                                : null,
                            child: Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: grid.cellWidth * 0.5,
                              ),
                              child: ColoredBox(color: c),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The cursor on a colour area, hollow: its first and last columns and its
// top and bottom half-lines in [color], a bracket the area's height cut out
// of each column in [knockout].
class _AreaCursor extends CustomPainter {
  const _AreaCursor({
    required this.lineHeight,
    required this.cellWidth,
    required this.color,
    required this.knockout,
    required this.stroke,
  });

  final double lineHeight;
  final double cellWidth;
  final Color color;
  final Color knockout;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final pixel = lineHeight / 2;
    final ground = Paint()..color = color;
    final ink = Paint()..color = knockout;
    final h = size.height;
    final arm = cellWidth * 0.4;
    final inset = cellWidth * 0.3;
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, cellWidth, h), ground)
      ..drawRect(Rect.fromLTWH(size.width - cellWidth, 0, cellWidth, h), ground)
      ..drawRect(Rect.fromLTWH(0, 0, size.width, pixel), ground)
      ..drawRect(Rect.fromLTWH(0, h - pixel, size.width, pixel), ground);
    void bracket(double x, double dir) {
      final y0 = pixel / 2;
      final y1 = h - y0;
      canvas
        ..drawRect(Rect.fromLTWH(x - stroke / 2, y0, stroke, y1 - y0), ink)
        ..drawRect(Rect.fromLTWH(dir > 0 ? x : x - arm, y0, arm, stroke), ink)
        ..drawRect(
          Rect.fromLTWH(dir > 0 ? x : x - arm, y1 - stroke, arm, stroke),
          ink,
        );
    }

    bracket(inset + stroke / 2, 1);
    bracket(size.width - inset - stroke / 2, -1);
  }

  @override
  bool shouldRepaint(_AreaCursor old) =>
      old.lineHeight != lineHeight ||
      old.cellWidth != cellWidth ||
      old.color != color ||
      old.knockout != knockout ||
      old.stroke != stroke;
}

// The saturation-brightness area for [hue] as cells of two half-block
// pixels each: stepped, as a terminal's picture is.
class _HalfBlockArea extends CustomPainter {
  const _HalfBlockArea({required this.grid, required this.hue});

  final TermGrid grid;
  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final half = grid.lineHeight / 2;
    final cols = math.max(1, (size.width / cw).floor());
    final rows = math.max(1, (size.height / half).floor());
    final w = size.width / cols;
    final h = size.height / rows;
    final paint = Paint();
    for (var r = 0; r < rows; r++) {
      final v = rows == 1 ? 1.0 : 1 - r / (rows - 1);
      for (var c = 0; c < cols; c++) {
        final s = cols == 1 ? 1.0 : c / (cols - 1);
        paint.color = HSVColor.fromAHSV(1, hue, s, v).toColor();
        canvas.drawRect(Rect.fromLTWH(c * w, r * h, w + 0.5, h + 0.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_HalfBlockArea old) => old.hue != hue || old.grid != grid;
}

// A slider's track: a cell for each step of [channel].
class _HueCells extends CustomPainter {
  const _HueCells({
    required this.grid,
    required this.color,
    required this.channel,
  });

  final TermGrid grid;
  final HSVColor color;
  final RawColorChannel channel;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final cols = math.max(1, (size.width / cw).floor());
    final w = size.width / cols;
    final paint = Paint();
    final top = size.height * 0.2;
    for (var c = 0; c < cols; c++) {
      final t = cols == 1 ? 0.0 : c / (cols - 1);
      paint.color = channel == RawColorChannel.alpha
          ? color.withAlpha(t).toColor()
          : HSVColor.fromAHSV(1, t * 360, 1, 1).toColor();
      canvas.drawRect(
        Rect.fromLTWH(c * w, top, w + 0.5, size.height - top * 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_HueCells old) =>
      old.color != color || old.channel != channel || old.grid != grid;
}

// A thumb: a cell outlined in [color], doubled in [accent] under focus.
class _Ring extends StatelessWidget {
  const _Ring({
    required this.grid,
    required this.color,
    required this.focus,
    required this.accent,
  });

  final TermGrid grid;
  final Color color;
  final double focus;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    return Center(
      child: SizedBox(
        width: grid.cols(3),
        height: grid.lineHeight,
        child: CustomPaint(
          // The keyboard's focus: the cursor on the brackets' cells, the
          // brackets cut out of it, the colour between them left showing.
          painter: TermBracketPainter(
            brackets: theme.brackets.cell,
            glyphStyle: theme.textStyle,
            cursorShape: theme.cursor.shape,
            grid: grid,
            color: color,
            stroke: termStrokeWidth(theme, grid) * 2,
            cursor: focus,
            cursorColor: accent,
            knockout: theme.onAccent,
            hollow: true,
          ),
        ),
      ),
    );
  }
}

// The shade of a range behind one day's cell: from its middle back to the
// cell's start side ([before]) and on to its end side ([after]), a line
// tall, so the days of a range join in one band.
class _BandPainter extends CustomPainter {
  _BandPainter({
    required this.color,
    required this.height,
    required this.before,
    required this.after,
    required this.textDirection,
  });

  final Color color;
  final double height;
  final bool before;
  final bool after;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final top = (size.height - height) / 2;
    final mid = size.width / 2;
    final ltr = textDirection == TextDirection.ltr;
    // Its edges on whole pixels, so that a week's band is one piece.
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    void span(double a, double b) =>
        canvas.drawRect(Rect.fromLTRB(a, top, b, top + height), paint);
    if (before) ltr ? span(0, mid) : span(mid, size.width);
    if (after) ltr ? span(mid, size.width) : span(0, mid);
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color ||
      old.height != height ||
      old.before != before ||
      old.after != after ||
      old.textDirection != textDirection;
}

/// A time of the day, for a [TermTimeField].
@immutable
class TermTime {
  /// A time with [hour] and [minute].
  const TermTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  /// A copy with the given values replaced.
  TermTime copyWith({int? hour, int? minute}) =>
      TermTime(hour: hour ?? this.hour, minute: minute ?? this.minute);

  @override
  bool operator ==(Object other) =>
      other is TermTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() =>
      'TermTime(${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')})';
}

/// How much a day grows at most with the device's text size.
const double _dayScaleCap = 2;

// [build] under the reader's text scale capped at [cap] (at most
// [_dayScaleCap]), its grid (`context.termGrid`) capped with it.
Widget _daySized(double cap, WidgetBuilder build) =>
    MediaQuery.withClampedTextScaling(
      maxScaleFactor: cap,
      child: Builder(builder: build),
    );

// [build] under the reader's text scale capped at [fit], where the calendar's
// width sets one.
Widget _headSized(double fit, WidgetBuilder build) => fit.isFinite
    ? MediaQuery.withClampedTextScaling(
        maxScaleFactor: fit,
        child: Builder(builder: build),
      )
    : Builder(builder: build);
