import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'well.dart';
import 'named_ranges.dart';

/// The days from [start] to [end], with both of them.
///
/// {@category Inputs}
@immutable
class OneDateRange {
  /// The days from [start] to [end].
  const OneDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is OneDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'OneDateRange($start, $end)';
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// A calendar for choosing a day or, with [OneCalendar.range], a range of days.
/// With a keyboard, the arrow keys move by a day, and Page Up and Page Down by
/// a month.
///
/// ```dart
/// OneCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class OneCalendar extends StatefulWidget {
  /// A calendar for one day.
  const OneCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.selectedDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.cells = true,
    this.style,
  }) : selectedRange = null,
       onRangeChanged = null,
       namedRanges = const [],
       months = 1,
       _range = false;

  /// A calendar for a range of days: press the first one and the last one.
  const OneCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.namedRanges = const [],
    this.autofocus = false,
    this.cells = true,
    this.style,
  }) : selectedDate = null,
       onDateChanged = null,
       _range = true;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The chosen day.
  final DateTime? selectedDate;

  /// Called with the new day; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range.
  final OneDateRange? selectedRange;

  /// Called with the new range when both ends are chosen; null disables it.
  final ValueChanged<OneDateRange>? onRangeChanged;

  /// The day marked as today; null takes that of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months are shown beside each other.
  final int months;

  /// Ranges that can be chosen by a name, such as "Last 7 days". None by
  /// default.
  final List<RawNamedDateRange> namedRanges;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// Whether each day has a cell, for a calendar on a page. Without cells it
  /// looks as in a dialog.
  final bool cells;

  /// Its style, over [OneThemeData.calendarStyle]: the background of the chosen
  /// day and the numbers.
  final OneStyle? style;

  final bool _range;

  @override
  State<OneCalendar> createState() => _OneCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<DateTime>(
          'selectedDate',
          selectedDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<OneDateRange>(
          'selectedRange',
          selectedRange,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _OneCalendarState extends State<OneCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: widget._range ? RawCalendarMode.range : RawCalendarMode.single,
    selectedDate: widget.selectedDate,
    selectedRange: switch (widget.selectedRange) {
      final span? => RawDateRange(span.start, span.end),
      null => null,
    },
    currentDate: widget.currentDate,
    selectable: (day) =>
        _enabled && (widget.selectableDayPredicate?.call(day) ?? true),
  );

  @override
  void didUpdateWidget(OneCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old._range != widget._range;
    final moved = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              _dayOf(widget.selectedDate!) != _controller.selectedDate;
    if (rebuilt || moved) {
      _controller.dispose();
      _controller = _make();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(DateTime day) {
    if (!widget._range) {
      widget.onDateChanged?.call(day);
      return;
    }
    if (_controller.selectedRange case RawDateRange(
      :final start,
      :final end?,
    )) {
      widget.onRangeChanged?.call(OneDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final calendar = OneMonths(
      controller: _controller,
      months: widget.months,
      autofocus: widget.autofocus,
      cells: widget.cells,
      onChanged: _changed,
      style: widget.style,
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : OneNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: OneMonths.widthOf(context, months: widget.months),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

/// The months of a calendar.
class OneMonths extends StatelessWidget {
  /// The months of [controller].
  const OneMonths({
    super.key,
    required this.controller,
    this.months = 1,
    this.autofocus = false,
    this.cells = true,
    this.onChanged,
    this.style,
  });

  /// What is shown and chosen.
  final RawCalendarController controller;

  /// How many are beside each other.
  final int months;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// Whether each day has a cell.
  final bool cells;

  /// Called with the day that is pressed.
  final ValueChanged<DateTime>? onChanged;

  /// Its style, over [OneThemeData.calendarStyle].
  final OneStyle? style;

  static const double _gap = 24;

  // The room between two days.
  static const double _between = 3;

  /// The greatest width of [months] months; on a phone that of the page.
  static double widthOf(BuildContext context, {int months = 1}) {
    final window = MediaQuery.sizeOf(context).width;
    if (window < 480) return window;
    return months * dayOf(context) * 7 + (months - 1) * _gap;
  }

  /// The width of a day.
  static double dayOf(BuildContext context) {
    // Seven days have to fit a phone, so past 130 % the figures stay as they
    // are.
    final figures = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3)
        .scale(16);
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    return (touch ? 46.0 : 42.0) + math.max(0, figures - 18);
  }

  @override
  Widget build(BuildContext context) {
    final targets = RawTapTargets.of(context);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: RawTapTargetScope(
        // The weeks of a dialog's month stand close: a day's target is as high
        // as its row.
        targets: cells
            ? targets
            : targets.copyWith(touch: Size(targets.touch.width, _row)),
        child: Builder(builder: _build),
      ),
    );
  }

  int _placeOf(DateTime month) {
    final first = controller.month;
    return (month.year - first.year) * 12 + month.month - first.month;
  }

  Widget _build(BuildContext context) {
    final layers = [style, OneTheme.of(context).calendarStyle];
    final part = OnePart(context, layers, const {});
    final c = part.colors;
    final text = part.theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final day = dayOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widthOf(context, months: months)),
      child: RawCalendarDatePicker(
        controller: controller,
        months: months,
        autofocus: autofocus,
        onChanged: onChanged,
        // Where seven days do not fit, a finger still finds each.
        minDayWidth: math.min(day, 44),
        headerBuilder: (context, header) {
          final place = _placeOf(header.month);
          // Months side by side share one pair of arrows: back over the
          // first, on over the last.
          final back = OneFieldButton(
            icon: const OneIcon(OneIcons.chevronStart),
            semanticLabel: words.previousMonthTooltip,
            onPressed: header.previous,
          );
          final on = OneFieldButton(
            icon: const OneIcon(OneIcons.chevronEnd),
            semanticLabel: words.nextMonthTooltip,
            onPressed: header.next,
          );
          // The others keep the room, so that a name in the middle is there
          // and the weeks stand level.
          Widget kept(Widget arrow, {required bool shown}) => Visibility(
            visible: shown,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: arrow,
          );
          final name = Text(
            cells ? header.label.toUpperCase() : header.label,
            textAlign: cells ? null : TextAlign.center,
            style: part.text(
              cells
                  ? oneWeight(text.bodyStrong, 700).copyWith(fontSize: 17.5)
                  : text.body.copyWith(fontSize: 17),
              part.ink(cells ? c.ink : c.inkSoft),
            ),
          );
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                if (!cells) kept(back, shown: place <= 0),
                Expanded(
                  child: cells
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(start: 10),
                          child: name,
                        )
                      : name,
                ),
                if (cells && place <= 0) back,
                if (!cells || place > 0 || months == 1)
                  kept(on, shown: place >= months - 1),
              ],
            ),
          );
        },
        weekdayBuilder: (context, weekday, label) => SizedBox(
          height: cells ? 28 : 36,
          child: Center(
            child: cells
                ? Text(
                    RawWidgetsLocalizations.of(context)
                        .formatNarrowWeekday(weekday),
                    style: oneWeight(text.caption, 600).copyWith(
                      color: weekday == DateTime.sunday ? c.sunday : c.inkMuted,
                    ),
                  )
                : Text(
                    label.toUpperCase(),
                    style: text.caption.copyWith(
                      fontSize: 11.3,
                      color: weekday == DateTime.sunday ? c.sunday : c.inkMuted,
                    ),
                  ),
          ),
        ),
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [for (final month in list) Expanded(child: month)],
        ),
        dayBuilder: (context, details, states) {
          final own = OnePart(context, layers, {
            ...states,
            if (!details.enabled) WidgetState.disabled,
          });
          return cells ? _day(own, details, day) : _figure(own, details);
        },
      ),
    );
  }

  Widget _day(OnePart part, RawCalendarDayDetails day, double size) {
    final c = part.colors;
    final chosen =
        day.selected || day.isRangeStart || day.isRangeEnd || day.isPreviewEnd;
    final between = day.inRange || day.inPreview;
    final off = part.isDisabled || !day.inMonth;
    final ink = off
        ? (part.isStrong && !part.isDisabled ? c.hint : c.inkOff)
        : day.date.weekday == DateTime.sunday
        ? c.sunday
        : c.ink;
    final cell = off ? c.cell.withValues(alpha: c.cell.a / 2) : c.cell;
    final figure = Text(
      day.label,
      style: part.text(
        oneWeight(
          part.theme.textTheme.control,
          600,
        ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        day.isToday ? c.card : ink,
      ),
    );
    return SizedBox(
      height: size + _between,
      child: Padding(
        padding: const EdgeInsets.all(_between / 2),
        child: OnePressable(
          minSize: Size.zero,
          child: part.surface(
            OneFace(
              fill: between
                  ? Color.alphaBlend(part.accent.withValues(alpha: 0.16), cell)
                  : chosen
                  ? c.card
                  : cell,
              radius: 5.5,
              edge: chosen ? c.inkMuted : null,
              edgeWidth: chosen ? 1.3 : 0,
              // The next row's cells would lie over a line round this one.
              lineGap: oneInside,
            ),
            rim: false,
            child: Center(
              child: day.isToday
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: off ? c.inkOff : c.ink,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(7),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        child: figure,
                      ),
                    )
                  : figure,
            ),
          ),
        ),
      ),
    );
  }

  // A day without a cell: a figure, and a disc in the accent under the one
  // that is chosen. A span is a band from one disc to the other.
  Widget _figure(OnePart part, RawCalendarDayDetails day) {
    final c = part.colors;
    final first = day.selected || day.isRangeStart;
    final last = day.isRangeEnd || day.isPreviewEnd;
    final chosen = first || last;
    final between = day.inRange || day.inPreview;
    final off = part.isDisabled || !day.inMonth;
    final ink = chosen
        ? part.onAccent
        : off
        ? (part.isStrong && !part.isDisabled ? c.hint : c.inkOff)
        : day.date.weekday == DateTime.sunday
        ? c.sunday
        : day.isToday
        ? part.accentInk
        : c.ink;
    return SizedBox(
      height: _row,
      child: OnePressable(
        minSize: Size.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (between && !(first && last))
              Positioned.fill(
                child: Align(
                  alignment: first
                      ? AlignmentDirectional.centerEnd
                      : last
                      ? AlignmentDirectional.centerStart
                      : Alignment.center,
                  child: FractionallySizedBox(
                    widthFactor: chosen ? 0.5 : 1,
                    child: SizedBox(
                      height: _disc,
                      child: ColoredBox(
                        color: part.accent.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                ),
              ),
            part.surface(
              OneFace(
                fill: chosen
                    ? (off ? c.fade(part.accent) : part.accent)
                    : c.card.withValues(alpha: 0),
                radius: _disc / 2,
              ),
              rim: false,
              child: SizedBox.square(
                dimension: _disc,
                child: Center(
                  child: OneWords(
                    style: part.text(
                      oneWeight(part.theme.textTheme.control, 400).copyWith(
                        fontSize: 15,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      ink,
                    ),
                    child: Text(day.label),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const double _row = 32, _disc = 28;
}
