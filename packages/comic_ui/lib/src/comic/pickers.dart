/// The calendar, the date field and the time picker.
library;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'controls.dart';
import 'entries.dart';
import 'rows.dart' show ComicFormField;
import 'localizations.dart';
import 'press.dart';
import 'raised.dart';
import 'theme.dart';
import 'component_themes.dart';
import 'frames.dart' show comicPanelInset;
import 'inputs.dart' show ComicCalendar;
import 'styled.dart';
import 'parts/cap_label.dart';
import 'parts/day_color.dart';
import 'parts/lamp_line.dart';
import 'parts/month_name.dart';
import 'parts/lettering.dart' show comicCalendarScaleMost, comicTimeScaleMost;
import 'knobs.dart' show ComicSpace;
import 'parts/style_guard.dart';
import 'parts/corners.dart';
import 'parts/glyph.dart';
import 'parts/field_error.dart';

DateTime _day(DateTime day) => DateTime(day.year, day.month, day.day);

/// A calendar of one month for choosing a day.
///
/// The arrow keys move by a day or a week, Page Up and Page Down by a month. A
/// press on the month's name shows the months of the year.
///
/// With [unit] it is for a whole week, month, quarter or year, and [value] is
/// its first day.
///
/// ```dart
/// ComicDatePicker(value: day, firstDate: opens, lastDate: closes, onChanged: select)
/// ```
class ComicDatePicker extends StatefulWidget {
  /// A calendar with [value] chosen.
  const ComicDatePicker({
    super.key,
    this.style,
    this.value,
    this.onChanged,
    this.errorText,
    this.firstDate,
    this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.monthNames,
    this.dayNames,
    this.previousLabel,
    this.nextLabel,
    this.autofocus = false,
  }) : assert((firstWeekday ?? 1) >= 1 && (firstWeekday ?? 7) <= 7),
       assert(monthNames == null || monthNames.length == 12),
       assert(dayNames == null || dayNames.length == 7);

  /// The chosen day.
  final DateTime? value;

  /// Whether the chosen day, or else today, takes the focus when it first
  /// appears.
  final bool autofocus;

  /// Called with the chosen day; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The error text under it.
  final String? errorText;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of the week, from 1 for Monday to 7 for Sunday; that of the
  /// app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// The names of the months over the days, starting with January; those of the
  /// app's language when null.
  final List<String>? monthNames;

  /// The short names of the weekdays, starting with Monday; those of the app's
  /// language when null.
  final List<String>? dayNames;

  /// The name of the button for the previous month, for a screen reader; one in
  /// the app's language when null.
  final String? previousLabel;

  /// The name of the button for the next month, for a screen reader; one in the
  /// app's language when null.
  final String? nextLabel;

  /// Its style, over [ComicComponentThemes.datePickerStyle].
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final ComicStyle? style;

  /// The height of a day, and its width when there is space.
  ///
  /// In a narrow place the days get narrower, and in a very narrow one the
  /// month scrolls sideways.
  static const double dayWidth = 48;

  /// The width of a month whose days have the width [dayWidth].
  static const double maxWidth = 7 * dayWidth;

  @override
  State<ComicDatePicker> createState() => _ComicDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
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
      ..add(
        IterableProperty<String>('monthNames', monthNames, defaultValue: null),
      )
      ..add(IterableProperty<String>('dayNames', dayNames, defaultValue: null))
      ..add(StringProperty('previousLabel', previousLabel, defaultValue: null))
      ..add(StringProperty('nextLabel', nextLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _ComicDatePickerState extends State<ComicDatePicker> {
  late DateTime _cursor, _month;
  final _nodes = List.generate(31, (_) => FocusNode());

  // The calendar of whole weeks, months, quarters or years, and of days with the
  // numbers of their weeks.
  RawCalendarController? _periods;

  // The months of the year, which a press on the month's name shows in place of
  // the days, as high as they were.
  RawCalendarController? _months;
  double _height = 0;
  final _daysKey = GlobalKey();

  RawCalendarController? _newPeriods() =>
      widget.unit == RawCalendarUnit.day && !(widget.showWeekNumbers ?? false)
      ? null
      : _calendarOf(widget.unit, widget.value);

  RawCalendarController _calendarOf(RawCalendarUnit unit, DateTime? chosen) =>
      RawCalendarController(
        unit: unit,
        firstDate: widget.firstDate ?? DateTime(1),
        lastDate: widget.lastDate ?? DateTime(9999, 12, 31),
        selectedDate: chosen,
        currentDate: widget.currentDate,
      );

  void _showMonths() => setState(() {
    _height = _daysKey.currentContext?.size?.height ?? 0;
    _months = _calendarOf(RawCalendarUnit.month, _month);
  });

  void _showDaysOf(DateTime month) {
    _months?.dispose();
    _months = null;
    final last = DateTime(month.year, month.month + 1, 0).day;
    _walk(
      _bound(DateTime(month.year, month.month, math.min(_cursor.day, last))),
    );
  }

  DateTime get _today => _day(widget.currentDate ?? DateTime.now());
  DateTime _bound(DateTime value) {
    if (widget.firstDate != null && value.isBefore(_day(widget.firstDate!))) {
      return _day(widget.firstDate!);
    }
    if (widget.lastDate != null && value.isAfter(_day(widget.lastDate!))) {
      return _day(widget.lastDate!);
    }
    return value;
  }

  bool _can(DateTime date) =>
      (widget.firstDate == null || !date.isBefore(_day(widget.firstDate!))) &&
      (widget.lastDate == null || !date.isAfter(_day(widget.lastDate!)));
  @override
  void initState() {
    super.initState();
    _cursor = _bound(_day(widget.value ?? _today));
    _month = DateTime(_cursor.year, _cursor.month);
    _periods = _newPeriods();
  }

  @override
  void didUpdateWidget(ComicDatePicker old) {
    super.didUpdateWidget(old);
    final value = widget.value;
    if (old.unit != widget.unit ||
        old.showWeekNumbers != widget.showWeekNumbers ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        (old.value != value &&
            !(value != null && (_periods?.isSelected(value) ?? true)))) {
      _periods?.dispose();
      _periods = _newPeriods();
      _months?.dispose();
      _months = null;
    }
    if (old.value != widget.value && widget.value != null) {
      _cursor = _bound(_day(widget.value!));
      _month = DateTime(_cursor.year, _cursor.month);
    } else if (old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate) {
      _cursor = _bound(_cursor);
      _month = DateTime(_cursor.year, _cursor.month);
    }
  }

  @override
  void dispose() {
    _periods?.dispose();
    _months?.dispose();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _walk(DateTime date, {bool focus = true}) {
    if (!_can(date)) return;
    setState(() {
      _cursor = date;
      _month = DateTime(date.year, date.month);
    });
    if (focus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final node = _nodes[date.day - 1];
        node.requestFocus();
        final target = node.context;
        if (target != null) Scrollable.ensureVisible(target);
      });
    }
  }

  int get _firstWeekday =>
      widget.firstWeekday ?? RawWidgetsLocalizations.of(context).firstDayOfWeek;

  DateTime _shiftMonth(int by) {
    final month = DateTime(_cursor.year, _cursor.month + by);
    return DateTime(
      month.year,
      month.month,
      math.min(_cursor.day, DateTime(month.year, month.month + 1, 0).day),
    );
  }

  KeyEventResult _keys(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey,
        rtl = Directionality.of(context) == TextDirection.rtl;
    DateTime at(int days) =>
        DateTime(_cursor.year, _cursor.month, _cursor.day + days);
    final next = key == LogicalKeyboardKey.arrowRight
        ? at(rtl ? -1 : 1)
        : key == LogicalKeyboardKey.arrowLeft
        ? at(rtl ? 1 : -1)
        : key == LogicalKeyboardKey.arrowDown
        ? at(7)
        : key == LogicalKeyboardKey.arrowUp
        ? at(-7)
        : key == LogicalKeyboardKey.pageDown
        ? _shiftMonth(1)
        : key == LogicalKeyboardKey.pageUp
        ? _shiftMonth(-1)
        : key == LogicalKeyboardKey.home
        ? DateTime(_cursor.year, _cursor.month)
        : key == LogicalKeyboardKey.end
        ? DateTime(_cursor.year, _cursor.month + 1, 0)
        : null;
    if (next == null) return KeyEventResult.ignored;
    _walk(_bound(next));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => comicErrorField(
    errorText: widget.errorText,
    enabled: widget.onChanged != null,
    ownSize: true,
    mergeSemantics: false,
    child: Builder(builder: _picker),
  );

  Widget _picker(BuildContext context) {
    assert(
      widget.firstDate == null ||
          widget.lastDate == null ||
          !_day(widget.firstDate!).isAfter(_day(widget.lastDate!)),
    );
    final t = ComicTheme.of(context),
        dates = RawWidgetsLocalizations.of(context);
    final (minimumDayWidth, narrowestDay) = _dayWidths(context, widget.style);
    if (_months ?? _periods case final calendar?) {
      final change = widget.onChanged;
      return Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 7 * minimumDayWidth),
          child: ComicPeriodHeight(
            // Four rows of months under the arrows, as high as the days.
            height: calendar == _months
                ? math.max(0, (_height - comicTargetOf(context)) / 4 - 4)
                : 0,
            child: ComicCalendar(
              key: ObjectKey(calendar),
              style: widget.style,
              controller: calendar,
              firstWeekday: widget.firstWeekday,
              showWeekNumbers: widget.showWeekNumbers,
              autofocus: calendar == _months || widget.autofocus,
              onChanged: calendar == _months
                  ? _showDaysOf
                  : change == null
                  ? null
                  : (date) => change(calendar.selectedDate ?? date),
            ),
          ),
        ),
      );
    }
    final (_, leastDay) = _dayWidths(
      context,
      widget.style,
      TextScaler.noScaling,
    );
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = (_month.weekday - _firstWeekday + 7) % 7;
    final heading = widget.monthNames == null
        ? dates.formatMonthYear(_month)
        : '${widget.monthNames![_month.month - 1]} ${dates.formatYear(_month)}';
    final canBack =
        widget.firstDate == null ||
        _month.isAfter(
          DateTime(widget.firstDate!.year, widget.firstDate!.month),
        );
    final canNext =
        widget.lastDate == null ||
        _month.isBefore(
          DateTime(widget.lastDate!.year, widget.lastDate!.month),
        );
    // The month's rules, laid once where two days meet (see [_DayRules]).
    final wrong = comicFieldInError(context);
    final rest = comicStyleOf(
      [widget.style, t.components.datePickerStyle],
      {
        if (widget.onChanged == null) WidgetState.disabled,
        if (wrong) WidgetState.error,
      },
    );
    // In error the month's rules take the danger tone, as a field's rim does.
    final rule = comicBorderSide(
      t,
      rest,
      wrong ? t.colors.tones.danger : t.colors.divider,
      1,
    );
    Widget cell(int day) {
      final date = DateTime(_month.year, _month.month, day),
          selected = widget.value != null && date == _day(widget.value!);
      final live = widget.onChanged != null && _can(date);
      _nodes[day - 1].skipTraversal = date != _cursor;
      return ComicPressable(
        look: rest,
        semanticLabel: dates.formatFullDate(date),
        selected: selected,
        tintColor: selected ? t.colors.onCaption : null,
        focusNode: _nodes[day - 1],
        autofocus: widget.autofocus && date == _cursor,
        keys: (_, event) => _keys(event),
        onPressed: live
            ? () {
                setState(() => _cursor = date);
                widget.onChanged!(date);
              }
            : null,
        sink: false,
        overlay: comicStyleOf([
          widget.style,
          t.components.datePickerStyle,
        ], const {}).overlayColor,
        outline: comicPartShapes(
          t,
          comicStyleOf([widget.style, t.components.datePickerStyle], const {}),
          RawCorner.small,
        ),
        builder: (context, states) {
          final look = comicStyleOf([
            widget.style,
            t.components.datePickerStyle,
          ], states);
          // The chosen day's lamp keeps the ink contour every lit fill has: the dark line's cream on the yellow all but
          // vanished, light mode's edge gone. In dark mode the dark line is laid over the ink's outer edge, which the
          // page swallowed (comicLampDarkModeLine).
          final rim = comicBorderSide(
            t,
            look,
            selected ? t.colors.onCaption : t.colors.divider,
            selected ? 2.5 : 1,
          );
          // Every day reserves the thickest rim a day can have, so choosing
          // one never moves the rows under it (a decorated Container adds its
          // rim to its padding: a chosen day's 2.5 rim stood 3 px taller than
          // the 1 px days beside it, and its row grew).
          final reserve = [
            for (final (s, w) in const [
              (<WidgetState>{}, 1.0),
              ({WidgetState.selected}, 2.5),
            ])
              comicBorderSide(
                t,
                comicStyleOf([widget.style, t.components.datePickerStyle], s),
                t.colors.divider,
                w,
              ).width,
          ].reduce(math.max);
          return AnimatedComicShape(
            shape: comicPartShape(t, look, RawCorner.small),
            builder: (context, shape) => ComicStateDecoration(
              decoration: ShapeDecoration(
                color:
                    look.backgroundColor ??
                    (selected ? t.colors.caption : null),
                shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                  // A resting day leaves its edges to the month's rules; the chosen day and one under the keys, the
                  // pointer or a press draw their own, which lifts with the day.
                  side:
                      selected ||
                          rim != rule ||
                          states.any(
                            const {
                              WidgetState.focused,
                              WidgetState.hovered,
                              WidgetState.pressed,
                            }.contains,
                          )
                      ? rim
                      : BorderSide.none,
                ),
              ),
              child: ComicStateDecoration(
                position: DecorationPosition.foreground,
                decoration: ShapeDecoration(
                  shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                    side: selected
                        ? comicLampDarkModeLine(t.colors)
                        : BorderSide.none,
                  ),
                ),
                // A day is as tall as it is wide, as a month's days in the calendar: its number stands in the middle.
                child: Container(
                  height: ComicDatePicker.dayWidth,
                  alignment: Alignment.center,
                  padding:
                      (look.padding(Directionality.of(context)) ??
                              EdgeInsets.zero)
                          .add(
                            EdgeInsets.symmetric(
                              vertical: reserve,
                              horizontal: reserve / 2,
                            ),
                          ),
                  // The number alone sets the cell, its capitals on the middle; today's dot is laid over the cell
                  // under it, so today stands as tall as the days beside it (ui_core's DesignRowCheck: 4 px taller).
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      ComicCapLabel(
                        display: false,
                        child: Text(
                          RawWidgetsLocalizations.of(context)
                              .formatDecimal(day),
                          style:
                              _dayFigure(
                                t,
                                look.textStyle,
                                selected: selected,
                              ).copyWith(
                                color:
                                    look.foregroundColor ??
                                    (selected
                                        ? t.colors.onCaption
                                        // A day the calendar doesn't offer is a tint of the words' ink, as far
                                        // from the days that can be chosen as Material's disabled day.
                                        : _can(date)
                                        ? t.colors.text
                                        : comicUnofferedDayColor(t.colors)),
                              ),
                        ),
                      ),
                      if (date == _today)
                        Positioned(
                          bottom: -5,
                          child: ComicStateDecoration(
                            decoration: ShapeDecoration(
                              color: selected
                                  ? t.colors.onCaption
                                  : _can(date)
                                  ? t.colors.text
                                  : comicUnofferedDayColor(t.colors),
                              shape: t.shapes.full,
                            ),
                            child: const SizedBox(width: 4, height: 4),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    final previous = ComicIconButton(
      const ComicGlyph(RawGlyph.chevronStart),
      semanticLabel:
          widget.previousLabel ??
          RawWidgetsLocalizations.of(context).previousMonthTooltip,
      // The arrows stand on the header's keylines, their targets growing inward.
      targetAlignment: AlignmentDirectional.centerStart,
      onPressed: canBack
          ? () => _walk(_bound(_shiftMonth(-1)), focus: false)
          : null,
    );
    final next = ComicIconButton(
      const ComicGlyph(RawGlyph.chevronEnd),
      semanticLabel:
          widget.nextLabel ??
          RawWidgetsLocalizations.of(context).nextMonthTooltip,
      targetAlignment: AlignmentDirectional.centerEnd,
      onPressed: canNext
          ? () => _walk(_bound(_shiftMonth(1)), focus: false)
          : null,
    );
    final month = Center(
      heightFactor: 1,
      child: ComicMonthName(
        heading,
        look: rest,
        onPressed: widget.onChanged == null ? null : _showMonths,
      ),
    );
    return comicSized(
      rest,
      Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 7 * minimumDayWidth),
          child: _grid(
            previous,
            next,
            month,
            count,
            lead,
            cell,
            minimumDayWidth,
            narrowestDay,
            math.min(leastDay, narrowestDay),
            rule,
            comicPartShape(t, rest, RawCorner.small),
          ),
        ),
      ),
    );
  }

  /// The heading of the month and its weeks.
  Widget _grid(
    Widget previous,
    Widget next,
    Widget month,
    int count,
    int lead,
    Widget Function(int) cell,
    double minimumDayWidth,
    double narrowestDay,
    double leastDay,
    BorderSide rule,
    OutlinedBorder ruleShape,
  ) {
    final t = ComicTheme.of(context);
    final words = ComicLocalizations.of(context);
    return LayoutBuilder(
      key: _daysKey,
      builder: (context, box) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (box.maxWidth < 200)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                month,
                Wrap(
                  spacing: ComicSpace.close,
                  runSpacing: ComicSpace.close,
                  alignment: WrapAlignment.center,
                  children: [previous, next],
                ),
              ],
            )
          else
            Row(
              children: [
                previous,
                Expanded(child: month),
                next,
              ],
            ),
          const SizedBox(height: ComicSpace.close),
          // The weekdays and days grow at most twice, as Material's calendar on a phone: larger, seven initials touch
          // and seven days' numbers outgrew a phone, the grid scrolling sideways. The seven share the width, as
          // Material's calendar's days do, rather than cut Sunday off: where large text outgrows a day (a small phone's
          // dialog), the month's words and numbers shrink together, never under their own size. Only where they don't
          // fit at that size does each keep a touch's width and the month scroll.
          MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: _monthScaler(
                context,
                box.maxWidth / 7,
                narrowestDay,
                leastDay,
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: box.hasBoundedWidth && box.maxWidth >= 7 * leastDay
                    ? box.maxWidth
                    : math.max(
                        7 * minimumDayWidth,
                        box.hasBoundedWidth ? box.maxWidth : 336,
                      ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Row(
                        children: [
                          for (var i = 0; i < 7; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: ComicSpace.close,
                                ),
                                child: Text(
                                  (widget.dayNames ??
                                      words.weekdaysShort)[(_firstWeekday -
                                          1 +
                                          i) %
                                      7],
                                  textAlign: TextAlign.center,
                                  style: t.type.small,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Two days side by side share one rule, as heavy as the month's outer rule: each day's own outline
                    // stood two rules deep against its neighbour's.
                    CustomPaint(
                      painter: _DayRules(
                        lead: lead,
                        count: count,
                        side: rule,
                        shape: ruleShape,
                        direction: Directionality.of(context),
                        devicePixelRatio:
                            MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (
                            var row = 0;
                            row < (count + lead + 6) ~/ 7;
                            row++
                          )
                            Row(
                              children: [
                                for (var col = 0; col < 7; col++)
                                  Expanded(
                                    child:
                                        row * 7 + col - lead + 1 < 1 ||
                                            row * 7 + col - lead + 1 > count
                                        ? const SizedBox(
                                            height: ComicDatePicker.dayWidth,
                                          )
                                        : cell(row * 7 + col - lead + 1),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A time of day, on a 24-hour clock.
@immutable
class ComicTime {
  /// The time [hour]:[minute], on a 24-hour clock.
  const ComicTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  /// The time as a text, such as "7:30 PM", or "19:30" with [use24hFormat].
  ///
  /// [locale] is a language tag such as `de` or `pt_BR`.
  String format({bool use24hFormat = false, String locale = 'en_US'}) {
    final parts = locale.split(RegExp('[_-]'));
    return RawWidgetsLocalizations.forLocale(
      Locale(parts.first, parts.length > 1 ? parts[1] : null),
    ).formatTimeOfDay(
      RawTimeOfDay(hour: hour, minute: minute),
      alwaysUse24HourFormat: use24hFormat,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicTime && other.hour == hour && other.minute == minute;
  @override
  int get hashCode => Object.hash(hour, minute);
}

/// Selects for the hour, the minute and, on a 12-hour clock, AM or PM.
///
/// In a narrow place they are below each other.
///
/// ```dart
/// ComicTimePicker(value: ComicTime(19,30), minuteStep: 15, onChanged: select)
/// ```
class ComicTimePicker extends StatelessWidget {
  /// A time picker at [value].
  const ComicTimePicker({
    super.key,
    this.style,
    this.value,
    this.onChanged,
    this.errorText,
    this.minuteStep = 1,
    this.use24hFormat,
    this.hourLabel,
    this.minuteLabel,
    this.periodLabel,
  }) : assert(minuteStep > 0 && minuteStep <= 60 && 60 % minuteStep == 0);

  /// The chosen time. When null, it shows midnight.
  final ComicTime? value;

  /// Called with the time chosen; null disables it.
  final ValueChanged<ComicTime>? onChanged;

  /// The error text under it.
  final String? errorText;

  /// The minutes from one choice to the next, such as 15. It must divide 60.
  final int minuteStep;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? use24hFormat;

  /// The label of the hour; "Hour" in the app's language when null.
  final String? hourLabel;

  /// The label of the minute; "Minute" in the app's language when null.
  final String? minuteLabel;

  /// The label of AM and PM; one in the app's language when null.
  final String? periodLabel;

  /// Its style, over [ComicComponentThemes.timePickerStyle], for each of its
  /// selects.
  ///
  /// Also uses `iconColor`, `overlayColor`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) => comicErrorField(
    errorText: errorText,
    enabled: onChanged != null,
    ownSize: true,
    child: Builder(builder: _picker),
  );

  Widget _picker(BuildContext context) {
    // The hour, minute and half of the day in the app's language: ui_core's words.
    final shared = RawWidgetsLocalizations.of(context),
        time = value ?? const ComicTime(0, 0),
        h24 = use24hFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final minutes = {
      for (var i = 0; i < 60; i += minuteStep) i,
      time.minute,
    }.toList()..sort();
    final layers = ComicStyle.layered([
      style,
      ComicTheme.of(context).components.timePickerStyle,
    ]);
    final names = [
      hourLabel ?? shared.timePickerHourLabel,
      minuteLabel ?? shared.timePickerMinuteLabel,
      if (!h24) periodLabel ?? shared.timeFieldDayPeriodLabel,
    ];
    final selects = <Widget>[
      ComicSelect<int>(
        style: layers,
        labelText: names[0],
        value: h24 ? time.hour : time.hour % 12,
        options: [
          for (var hour = 0; hour < (h24 ? 24 : 12); hour++)
            // In the app's digits (Arabic's ٩), on this picker's own clock: formatHour would follow the language's
            // clock, and Persian's is 24 hours where this picker may show 12.
            ComicSelectOption(
              hour,
              shared.formatDecimal(
                h24
                    ? hour
                    : hour == 0
                    ? 12
                    : hour,
              ),
            ),
        ],
        onChanged: onChanged == null
            ? null
            : (hour) => onChanged!(
                ComicTime(
                  h24 ? hour : hour + (time.hour >= 12 ? 12 : 0),
                  time.minute,
                ),
              ),
      ),
      ComicSelect<int>(
        style: layers,
        labelText: names[1],
        value: time.minute,
        options: [
          for (final minute in minutes)
            ComicSelectOption(
              minute,
              shared.formatMinute(RawTimeOfDay(hour: 0, minute: minute)),
            ),
        ],
        onChanged: onChanged == null
            ? null
            : (minute) => onChanged!(ComicTime(time.hour, minute)),
      ),
      if (!h24)
        ComicSelect<int>(
          style: layers,
          labelText: names[2],
          value: time.hour ~/ 12,
          options: [
            ComicSelectOption(0, shared.anteMeridiemAbbreviation),
            ComicSelectOption(1, shared.postMeridiemAbbreviation),
          ],
          onChanged: onChanged == null
              ? null
              : (period) => onChanged!(
                  ComicTime(time.hour % 12 + period * 12, time.minute),
                ),
        ),
    ];
    // Hour, minute and AM or PM on one row of equal selects, each label on one line, up to 160 a select; under
    // 96 a select (a phone's narrow column), or under a label's own width, they stack. The least grows with the
    // text: at 200% on a phone the labels would break mid-word ("Minut e") and the selects stand at different
    // heights under them. The words grow at most twice, as Material's time picker's.
    const gap = 12.0, most = 160.0;
    final title = ComicTheme.of(context).type.title;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: comicTimeScaleMost,
      child: LayoutBuilder(
        builder: (context, box) {
          final scaler = MediaQuery.textScalerOf(context);
          var least = math.min(most, scaler.scale(96));
          for (final name in names) {
            final words = TextPainter(
              text: TextSpan(text: name, style: title),
              textDirection: Directionality.of(context),
              textScaler: scaler,
              maxLines: 1,
            )..layout();
            least = math.max(least, words.width);
            words.dispose();
          }
          final n = selects.length;
          final room = box.hasBoundedWidth
              ? box.maxWidth
              : n * most + (n - 1) * gap;
          final each = math.min(most, (room - (n - 1) * gap) / n);
          if (each < least) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < n; i++) ...[
                  if (i > 0) const SizedBox(height: gap),
                  selects[i],
                ],
              ],
            );
          }
          // Hour then minute, left to right in every language, as Material's time picker keeps them (a time reads
          // ٩:٠٥ in Arabic too); AM or PM keeps its place on the reading side.
          Widget select(int i) => SizedBox(width: each, child: selects[i]);
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                textDirection: TextDirection.ltr,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  select(0),
                  const SizedBox(width: gap),
                  select(1),
                ],
              ),
              if (n > 2) ...[const SizedBox(width: gap), select(2)],
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(DiagnosticsProperty<ComicTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<ComicTime>>.has('onChanged', onChanged),
      )
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 1))
      ..add(
        DiagnosticsProperty<bool>(
          'use24hFormat',
          use24hFormat,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hourLabel', hourLabel, defaultValue: null))
      ..add(StringProperty('minuteLabel', minuteLabel, defaultValue: null))
      ..add(StringProperty('periodLabel', periodLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The least space between a day's number and its outline.
const double _dayClearance = 4;

/// A field that shows a date and opens a calendar when it is pressed. The date
/// can't be typed.
///
/// With [unit] it is for a whole week, month, quarter or year, and [value] is
/// its first day.
///
/// With a [validator] it takes part in the `RawForm` around it.
///
/// ```dart
/// ComicDateField(labelText: 'Started', value: started, onChanged: (day) => setState(() => started = day))
/// ```
class ComicDateField extends StatefulWidget {
  /// A field with [value].
  const ComicDateField({
    super.key,
    this.style,
    required this.value,
    this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.required = false,
    this.firstDate,
    this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.textFieldStyle].
  ///
  /// Also uses `iconColor`, `overlayColor`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  /// The chosen date; null shows [hintText].
  final DateTime? value;

  /// Called with the date that is chosen in the calendar; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while no date is chosen; "Choose a date" in the app's language when
  /// null.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText]. When null, that of the
  /// [validator] shows.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The first day that can be chosen; null for no limit.
  final DateTime? firstDate;

  /// The last day that can be chosen; null for no limit.
  final DateTime? lastDate;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of the week, from 1 for Monday to 7 for Sunday; that of the
  /// app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Checks [value] in the form, and returns the error text or null.
  final FormFieldValidator<DateTime>? validator;

  /// Called with [value] when the form is saved.
  final FormFieldSetter<DateTime>? onSaved;

  /// When [validator] runs by itself; when null, as the form says.
  final AutovalidateMode? autovalidateMode;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  State<ComicDateField> createState() => _ComicDateFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'required',
          value: required,
          ifTrue: 'required',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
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
      ..add(
        ObjectFlagProperty<FormFieldValidator<DateTime>>.has(
          'validator',
          validator,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldSetter<DateTime>>.has('onSaved', onSaved),
      )
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _ComicDateFieldState extends State<ComicDateField> {
  FocusNode? _own;

  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  Future<void> _pick(FormFieldState<DateTime> field) async {
    final day = await showComicDatePicker(
      context,
      value: widget.value,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      unit: widget.unit,
      currentDate: widget.currentDate,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      title: widget.labelText,
    );
    if (day == null || !mounted) return;
    field.didChange(day);
    widget.onChanged?.call(day);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    return RawFormField<DateTime>(
      focusNode: _node,
      initialValue: value,
      // The day the field shows is the app's: the form checks and saves that one.
      validator: widget.validator == null
          ? null
          : (_) => widget.validator!(widget.value),
      onSaved: widget.onSaved == null
          ? null
          : (_) => widget.onSaved!(widget.value),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.onChanged != null,
      builder: (field) {
        final box = ComicSelectField(
          style: widget.style,
          value: value == null
              ? widget.hintText ?? ComicLocalizations.of(context).chooseDate
              : RawPeriodWords.of(context).dateLabel(
                  value,
                  unit: widget.unit,
                  firstWeekday: widget.firstWeekday,
                  numbersWeeks: widget.showWeekNumbers ?? true,
                ),
          semanticLabel: widget.labelText == null ? widget.semanticLabel : null,
          focusNode: _node,
          autofocus: widget.autofocus,
          onPressed: widget.onChanged == null ? null : () => _pick(field),
        );
        final label = widget.labelText;
        if (label == null) return box;
        return ComicFormField(
          Text(label),
          helperText: widget.helperText,
          errorText: widget.errorText ?? field.errorText,
          required: widget.required,
          enabled: widget.onChanged != null,
          focusNode: _node,
          child: box,
        );
      },
    );
  }
}

/// Asks for a day, or with [unit] a whole week, month, quarter or year, in a dialog
/// with a calendar. Returns null when the user cancels.
///
/// ```dart
/// final day = await showComicDatePicker(context, value: selected);
/// ```
Future<DateTime?> showComicDatePicker(
  BuildContext context, {
  DateTime? value,
  DateTime? firstDate,
  DateTime? lastDate,
  RawCalendarUnit unit = RawCalendarUnit.day,
  DateTime? currentDate,
  int? firstWeekday,
  bool? showWeekNumbers,
  String? title,
  String? confirmText,
  String? cancelText,
}) {
  assert(
    firstDate == null ||
        lastDate == null ||
        !_day(firstDate).isAfter(_day(lastDate)),
  );
  DateTime? picked = value == null ? null : _day(value);
  if (picked != null && firstDate != null && picked.isBefore(_day(firstDate))) {
    picked = _day(firstDate);
  }
  if (picked != null && lastDate != null && picked.isAfter(_day(lastDate))) {
    picked = _day(lastDate);
  }
  return showComicDialog<DateTime>(
    context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Center(
        // As wide as its content, the calendar's seven days, as Material's date picker dialog is: at the panel's
        // widest the month left a strip of empty paper at its end.
        child: IntrinsicWidth(
          child: ComicDialog(
            style: comicMonthDialogStyleOf(context),
            title: Text(title ?? ComicLocalizations.of(context).chooseDate),
            content: [
              _NaturalWidth(
                width: 7 * _dayWidths(context, null).$1,
                child: ComicDatePicker(
                  value: picked,
                  firstDate: firstDate,
                  lastDate: lastDate,
                  unit: unit,
                  currentDate: currentDate,
                  firstWeekday: firstWeekday,
                  showWeekNumbers: showWeekNumbers,
                  onChanged: (day) => setState(() => picked = day),
                  // The keys start on the chosen day.
                  autofocus: true,
                ),
              ),
            ],
            actions: [
              ComicButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  cancelText ??
                      RawWidgetsLocalizations.of(context).cancelButtonLabel,
                ),
              ),
              ComicButton.filled(
                size: ComicButtonSize.small,
                onPressed: picked == null
                    ? null
                    : () => Navigator.pop(context, picked),
                child: Text(
                  confirmText ?? ComicLocalizations.of(context).choose,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Asks for a time in a dialog. Returns null when the user cancels.
///
/// ```dart
/// final time = await showComicTimePicker(context, value: ComicTime(19,30));
/// ```
Future<ComicTime?> showComicTimePicker(
  BuildContext context, {
  ComicTime? value,
  int minuteStep = 1,
  bool? use24hFormat,
  String? title,
  String? confirmText,
  String? cancelText,
}) {
  var picked = value;
  return showComicDialog<ComicTime>(
    context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => ComicDialog(
        title: Text(title ?? ComicLocalizations.of(context).chooseTime),
        content: [
          ComicTimePicker(
            value: picked,
            minuteStep: minuteStep,
            use24hFormat: use24hFormat,
            onChanged: (time) => setState(() => picked = time),
          ),
        ],
        actions: [
          ComicButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              cancelText ??
                  RawWidgetsLocalizations.of(context).cancelButtonLabel,
            ),
          ),
          ComicButton.filled(
            size: ComicButtonSize.small,
            onPressed: picked == null
                ? null
                : () => Navigator.pop(context, picked),
            child: Text(confirmText ?? ComicLocalizations.of(context).choose),
          ),
        ],
      ),
    ),
  );
}

/// The text style of a day's number, with [own] over it.
TextStyle _dayFigure(
  ComicThemeData t,
  TextStyle? own, {
  required bool selected,
}) => t.type.body
    .copyWith(fontWeight: selected ? FontWeight.w800 : null)
    .merge(own);

/// The width of a month at the user's text size.
double comicMonthWidthOf(BuildContext context, [ComicStyle? style]) =>
    7 * _dayWidths(context, style).$1;

/// The style of a dialog with a calendar. It has less padding on a phone when
/// the days need the space; null when they don't.
ComicStyle? comicMonthDialogStyleOf(BuildContext context) {
  final t = ComicTheme.of(context), media = MediaQuery.of(context);
  final look = comicStyleOf([t.components.dialogStyle], const {});
  if (t.desk || look.padding(Directionality.of(context)) != null) return null;
  final day = math.max(comicTargetOf(context), _dayWidths(context, null).$2);
  // What a dialog leaves its content on a phone, less its sides: a gap to the window's edges, its print and its rim.
  final room =
      media.size.width -
      media.padding.horizontal -
      2 * ComicSpace.gap -
      comicRaisedPlate * t.depth -
      2 * comicBorderSide(t, look, t.colors.darkModeLine, 3).width;
  final side = ((room - 7 * day) / 2).clamp(ComicSpace.close, ComicSpace.gap);
  if (side == ComicSpace.gap) return null;
  return ComicStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: side, vertical: ComicSpace.gap),
    ),
  );
}

/// The style of a dialog with a calendar for a range, and how many months it
/// shows.
///
/// [beside] is the width of a list beside them.
(ComicStyle?, int) comicRangeDialogOf(
  BuildContext context, {
  double beside = 0,
}) {
  final t = ComicTheme.of(context), media = MediaQuery.of(context);
  final look = comicStyleOf([t.components.dialogStyle], const {});
  final own = comicMonthDialogStyleOf(context);
  final sides = _dialogSides(context);
  final given = look.fixedSize?.width ?? look.maximumSize?.width;
  final window =
      media.size.width -
      media.padding.horizontal -
      2 * ComicSpace.gap -
      comicRaisedPlate * t.depth;
  final room = math.min(window, given ?? window) - sides;
  final day = math.max(40, _dayWidths(context, null).$2);
  final months = room >= 14 * day + ComicSpace.room + beside ? 2 : 1;
  if (given != null) return (own, months);
  final list =
      room >= months * 7 * day + (months - 1) * ComicSpace.room + beside;
  final width =
      months * ComicDatePicker.maxWidth +
      (months - 1) * ComicSpace.room +
      (list ? beside : 0);
  final size = ComicStyle(
    maximumSize: WidgetStatePropertyAll(Size(sides + width, double.infinity)),
  );
  return (own == null ? size : own.merge(size), months);
}

// What a month's dialog keeps at its two sides: its padding and its rim.
double _dialogSides(BuildContext context) {
  final t = ComicTheme.of(context);
  final look = comicStyleOf([
    comicMonthDialogStyleOf(context),
    t.components.dialogStyle,
  ], const {});
  return (look.padding(Directionality.of(context)) ?? comicPanelInset(t))
          .horizontal +
      2 * comicBorderSide(t, look, t.colors.darkModeLine, 3).width;
}

/// The width of a dialog with one month, and its space to the edges of the
/// window.
double comicMonthDialogWidthOf(BuildContext context) =>
    comicMonthWidthOf(context) +
    _dialogSides(context) +
    comicRaisedPlate * ComicTheme.of(context).depth +
    2 * ComicSpace.gap;

/// Tells the months of a calendar to share the width of their dialog.
class ComicMonthsAbreast extends InheritedWidget {
  /// The months in [child] share the width.
  const ComicMonthsAbreast({super.key, required super.child});

  /// Whether the months at [context] share the width.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicMonthsAbreast>() != null;

  @override
  bool updateShouldNotify(ComicMonthsAbreast oldWidget) => false;
}

/// The text size in a month whose days are [day] wide: that of the user, or a
/// smaller one when the numbers don't fit.
TextScaler _monthScaler(
  BuildContext context,
  double day,
  double narrowest,
  double least,
) {
  final reader = MediaQuery.textScalerOf(context)
      .clamp(maxScaleFactor: comicCalendarScaleMost);
  if (day >= narrowest || day < least) return reader;
  final size = ComicTheme.of(context).type.body.fontSize!;
  final share = (day - least) / (narrowest - least);
  return TextScaler.linear(1 + (reader.scale(size) / size - 1) * share);
}

(double, double) _dayWidths(
  BuildContext context,
  ComicStyle? style, [
  TextScaler? textScaler,
]) {
  // Reserve the measured day label and its actual outline insets. An
  // arbitrary text allowance made even an ordinary phone scroll sideways.
  // The numbers grow at most twice (see [_grid]), so they are measured so.
  // A day keeps its cell's width (48) where seven fit; where they don't (a
  // phone's dialog) they narrow, and no number comes within 4 of its day's
  // outline, the corner's curve included. [textScaler] measures the numbers
  // at another size than the reader's.
  final t = ComicTheme.of(context);
  var minimumDayWidth = ComicDatePicker.dayWidth, narrowestDay = 0.0;
  final direction = Directionality.of(context);
  for (final states in const <Set<WidgetState>>[
    {},
    {WidgetState.selected},
    {WidgetState.disabled},
  ]) {
    final look = comicStyleOf([style, t.components.datePickerStyle], states);
    final shape = comicPartShape(t, look, RawCorner.small);
    final rim = comicBorderSide(
      t,
      look,
      t.colors.divider,
      states.contains(WidgetState.selected) ? 2.5 : 1,
    );
    final inset = shape
        .copyWith(side: rim)
        .dimensions
        .resolve(direction)
        .horizontal;
    final padding = look.padding(direction)?.horizontal ?? 0;
    final corner = comicCornerInset(shape, direction);
    final painter = TextPainter(
      textDirection: direction,
      textScaler: (textScaler ?? MediaQuery.textScalerOf(context)).clamp(
        maxScaleFactor: comicCalendarScaleMost,
      ),
    );
    final figures = RawWidgetsLocalizations.of(context);
    for (var day = 1; day <= 31; day++) {
      painter.text = TextSpan(
        text: figures.formatDecimal(day),
        style: _dayFigure(
          t,
          look.textStyle,
          selected: states.contains(WidgetState.selected),
        ),
      );
      painter.layout();
      minimumDayWidth = math.max(
        minimumDayWidth,
        (painter.width + inset / 2 + padding).ceilToDouble(),
      );
      narrowestDay = math.max(
        narrowestDay,
        (painter.width + inset + padding + 2 * (_dayClearance + corner))
            .ceilToDouble(),
      );
    }
    painter.dispose();
  }
  return (minimumDayWidth, narrowestDay);
}

/// The lines between the days of a month.
class _DayRules extends CustomPainter {
  _DayRules({
    required this.lead,
    required this.count,
    required this.side,
    required this.shape,
    required this.direction,
    required this.devicePixelRatio,
  });

  final int lead, count;
  final BorderSide side;
  final OutlinedBorder shape;
  final TextDirection direction;
  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    if (side.style == BorderStyle.none || side.width <= 0 || count == 0) return;
    final rows = (count + lead + 6) ~/ 7;
    final half = side.width / 2;
    // A boundary on whole device pixels, the stroke laid from it toward the day after (the last within the box).
    double at(double v, double most) =>
        ((v * devicePixelRatio).roundToDouble() / devicePixelRatio + half)
            .clamp(half, most - half);
    final width = size.width / 7, height = size.height / rows;
    final rtl = direction == TextDirection.rtl;
    final outline = shape.copyWith(side: BorderSide.none);
    final path = Path();
    for (var day = 1; day <= count; day++) {
      final i = day - 1 + lead, row = i ~/ 7, column = i % 7;
      final start = rtl ? 7 - column - 1 : column;
      path.addPath(
        outline.getOuterPath(
          Rect.fromLTRB(
            at(start * width, size.width),
            at(row * height, size.height),
            at((start + 1) * width, size.width),
            at((row + 1) * height, size.height),
          ),
          textDirection: direction,
        ),
        Offset.zero,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side.width
        ..color = side.color,
    );
  }

  @override
  bool shouldRepaint(_DayRules oldDelegate) =>
      oldDelegate.lead != lead ||
      oldDelegate.count != count ||
      oldDelegate.side != side ||
      oldDelegate.shape != shape ||
      oldDelegate.direction != direction ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}

/// Tells an [IntrinsicWidth] around it that the child is [width] wide.
class _NaturalWidth extends SingleChildRenderObjectWidget {
  const _NaturalWidth({required this.width, required super.child});

  final double width;

  @override
  _RenderNaturalWidth createRenderObject(BuildContext context) =>
      _RenderNaturalWidth(width);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderNaturalWidth renderObject,
  ) => renderObject.width = width;
}

class _RenderNaturalWidth extends RenderProxyBox {
  _RenderNaturalWidth(this._width);

  double _width;
  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _width;

  @override
  double computeMaxIntrinsicWidth(double height) => _width;
}
