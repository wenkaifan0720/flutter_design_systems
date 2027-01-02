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
import 'pickers.dart';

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

/// A calendar for choosing a day or, with [OneCalendar.range], a range of days.
/// With [unit] it is for whole weeks, months, quarters or years. With a
/// keyboard, the arrow keys move by a day, and Page Up and Page Down by a month.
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
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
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
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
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

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null takes that of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all. Of a month, a quarter or a
  /// year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// takes that of the app's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months are shown beside each other; where months, quarters or
  /// years are chosen, how many pages of them.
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
    unit: widget.unit,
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
        old.unit != widget.unit ||
        old._range != widget._range;
    final moved = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              !_controller.isSelected(widget.selectedDate!);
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
    final numbers =
        (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week) &&
        widget.unit.index <= RawCalendarUnit.week.index;
    final calendar = OneMonths(
      controller: _controller,
      months: widget.months,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: numbers,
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
            width: OneMonths.widthOf(
              context,
              months: widget.months,
              showWeekNumbers: numbers,
            ),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

/// The months of a calendar.
class OneMonths extends StatefulWidget {
  /// The months of [controller].
  const OneMonths({
    super.key,
    required this.controller,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers = false,
    this.autofocus = false,
    this.cells = true,
    this.onChanged,
    this.style,
  });

  /// What is shown and chosen.
  final RawCalendarController controller;

  /// How many are beside each other.
  final int months;

  /// The first day of a week; null takes that of the app's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it.
  final bool showWeekNumbers;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// Whether each day has a cell.
  final bool cells;

  /// Called with the day that is pressed.
  final ValueChanged<DateTime>? onChanged;

  /// Its style, over [OneThemeData.calendarStyle].
  final OneStyle? style;

  static const double _gap = 24;

  /// The greatest width of [months] months; on a phone that of the page.
  static double widthOf(
    BuildContext context, {
    int months = 1,
    bool showWeekNumbers = false,
  }) {
    final window = MediaQuery.sizeOf(context).width;
    if (window < 480) return window;
    return months * dayOf(context) * (showWeekNumbers ? 8 : 7) +
        (months - 1) * _gap;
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
  State<OneMonths> createState() => _OneMonthsState();
}

class _OneMonthsState extends State<OneMonths> {
  // The room between two days.
  static const double _between = 3;

  // How high the wheels for the month and the year are; null while the days
  // show. They keep the days' height, so that nothing moves.
  double? _wheels;

  RawCalendarController get controller => widget.controller;

  int get months => widget.months;

  bool get cells => widget.cells;

  double get _names => cells ? 28 : 36;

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

  void _turnWheels(double week, int firstWeekday) => setState(
    () => _wheels = _wheels == null
        ? controller.weeksOf(controller.month, firstWeekday).length * week +
              _names
        : null,
  );

  Widget _build(BuildContext context) {
    final layers = [widget.style, OneTheme.of(context).calendarStyle];
    final part = OnePart(context, layers, const {});
    final c = part.colors;
    final text = part.theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final day = OneMonths.dayOf(context);
    final wheels = _wheels;
    void turn() => _turnWheels(
      cells ? day + _between : _row,
      widget.firstWeekday ?? words.firstDayOfWeek,
    );
    final size = BoxConstraints(
      maxWidth: OneMonths.widthOf(
        context,
        months: months,
        showWeekNumbers: widget.showWeekNumbers,
      ),
    );
    if (wheels != null) {
      return ConstrainedBox(
        constraints: size,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => _head(
                part,
                words.formatMonthYear(controller.month),
                isOpen: true,
                onName: turn,
              ),
            ),
            SizedBox(
              height: wheels,
              child: Center(child: _monthAndYear(words, wheels)),
            ),
          ],
        ),
      );
    }
    return ConstrainedBox(
      constraints: size,
      child: LayoutBuilder(
        builder: (context, box) {
          // Where seven days do not fit, a finger still finds each: a day lies over
          // the ones beside it, and its share of a band doesn't.
          final reach = math.min(day, 44.0);
          final column =
              (box.maxWidth - (months - 1) * OneMonths._gap) /
              (months * (widget.showWeekNumbers ? 8 : 7));
          final over = math.max(0.0, (reach - column) / 2);
          return RawCalendarDatePicker(
            controller: controller,
            months: months,
            firstWeekday: widget.firstWeekday,
            showWeekNumbers: widget.showWeekNumbers,
            autofocus: widget.autofocus,
            onChanged: widget.onChanged,
            minDayWidth: reach,
            headerBuilder: (context, header) {
              // Over months side by side there is no room for wheels.
              final hasWheels =
                  months == 1 &&
                  header.unit.index <= RawCalendarUnit.week.index;
              return _head(
                part,
                header.label,
                header: header,
                isOpen: hasWheels ? false : null,
                onName: hasWheels ? turn : header.zoomOut,
              );
            },
            weekdayBuilder: (context, weekday, label) => SizedBox(
              height: _names,
              child: Center(
                child: cells
                    ? Text(
                        words.formatNarrowWeekday(weekday),
                        style: oneWeight(text.caption, 600).copyWith(
                          color: weekday == DateTime.sunday
                              ? c.sunday
                              : c.inkMuted,
                        ),
                      )
                    : Text(
                        label.toUpperCase(),
                        style: text.caption.copyWith(
                          fontSize: 11.3,
                          color: weekday == DateTime.sunday
                              ? c.sunday
                              : c.inkMuted,
                        ),
                      ),
              ),
            ),
            monthsBuilder: (context, list) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: OneMonths._gap,
              children: [for (final month in list) Expanded(child: month)],
            ),
            weekNumberBuilder: (context, week, label) => SizedBox(
              height: cells ? day + _between : _row,
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  style: text.caption.copyWith(
                    fontSize: 11.3,
                    color: c.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            weekBuilder: (context, week, states, days) =>
                _week(OnePart(context, layers, states), week, days),
            dayBuilder: (context, details, states) {
              final own = OnePart(context, layers, {
                // A week shows as one where the pointer or the focus is.
                if (details.unit != RawCalendarUnit.week) ...states,
                if (!details.enabled) WidgetState.disabled,
              });
              if (details.unit.index > RawCalendarUnit.week.index) {
                return _period(own, details, day);
              }
              return cells
                  ? _day(own, details, day)
                  : _figure(own, details, over);
            },
          );
        },
      ),
    );
  }

  // The month's name, which opens the wheels or leads to the years, and the
  // arrows, which are away while the wheels show.
  Widget _head(
    OnePart part,
    String label, {
    RawCalendarHeaderDetails? header,
    bool? isOpen,
    VoidCallback? onName,
  }) {
    final text = part.theme.textTheme;
    final index = header?.index ?? 0;
    // Months side by side share one pair of arrows: back over the first, on
    // over the last. The others keep the room, so that a name in the middle is
    // there and the weeks stand level.
    Widget arrow(
      OneIconData icon,
      String? label,
      VoidCallback? go, {
      required bool shown,
    }) => Visibility(
      visible: shown && header != null,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      child: OneFieldButton(
        icon: OneIcon(icon),
        semanticLabel: label ?? '',
        onPressed: go,
      ),
    );
    final back = arrow(
      OneIcons.chevronStart,
      header?.previousLabel,
      header?.previous,
      shown: index == 0,
    );
    final on = arrow(
      OneIcons.chevronEnd,
      header?.nextLabel,
      header?.next,
      shown: index == months - 1,
    );
    final name = Text(
      cells ? label.toUpperCase() : label,
      textAlign: cells ? null : TextAlign.center,
      style: part.text(
        cells
            ? oneWeight(text.bodyStrong, 700).copyWith(fontSize: 17.5)
            : text.body.copyWith(fontSize: 17),
        part.ink(cells ? part.colors.ink : part.colors.inkSoft),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          if (!cells) back,
          Expanded(
            child: Align(
              alignment: cells
                  ? AlignmentDirectional.centerStart
                  : Alignment.center,
              heightFactor: 1,
              child: onName == null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: name,
                    )
                  : _NameButton(
                      label: label,
                      name: name,
                      isOpen: isOpen,
                      style: widget.style,
                      onPressed: onName,
                    ),
            ),
          ),
          if (cells && index == 0) back,
          if (!cells || index > 0 || months == 1) on,
        ],
      ),
    );
  }

  // Two wheels, in the order in which the reader writes a month and a year.
  Widget _monthAndYear(RawWidgetsLocalizations words, double height) {
    final month = controller.month;
    final first = controller.firstDate.year;
    final yearFirst = words
        .formatMonthYear(month)
        .startsWith(words.formatYear(month));
    final columns = [
      OneWheelColumn(
        itemCount: 12,
        itemLabel: (index) => words.formatMonth(DateTime(2024, index + 1)),
      ),
      OneWheelColumn(
        itemCount: controller.lastDate.year - first + 1,
        itemLabel: (index) => words.formatYear(DateTime(first + index)),
      ),
    ];
    final turned = [month.month - 1, month.year - first];
    return OneWheelPicker(
      semanticLabel: words.selectYearSemanticsLabel,
      visibleItemCount: height < 274 ? 3 : 5,
      autofocus: true,
      style: widget.style,
      columns: yearFirst ? columns.reversed.toList() : columns,
      selection: yearFirst ? turned.reversed.toList() : turned,
      onChanged: (rows) {
        final [m, y] = yearFirst ? rows.reversed.toList() : rows;
        // The calendar has no month before its first or after its last.
        final to = DateTime(first + y, m + 1);
        final low = DateTime(first, controller.firstDate.month);
        final high = DateTime(
          controller.lastDate.year,
          controller.lastDate.month,
        );
        final next = to.isBefore(low)
            ? low
            : to.isAfter(high)
            ? high
            : to;
        setState(
          () => controller.turn(
            (next.year - month.year) * 12 + next.month - month.month,
          ),
        );
      },
    );
  }

  // The whole of a week, for the pointer, the focus and, among cells, the line
  // round the chosen one.
  Widget _week(OnePart part, RawCalendarDayDetails week, Widget days) {
    final c = part.colors;
    return Stack(
      alignment: Alignment.center,
      children: [
        if (!cells) Positioned.fill(child: Center(child: _whole(part))),
        days,
        if (cells)
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.all(_between / 2),
                child: part.surface(
                  OneFace(
                    fill: c.card.withValues(alpha: 0),
                    radius: 5.5,
                    edge: week.isChosen ? c.inkMuted : null,
                    edgeWidth: week.isChosen ? 1.3 : 0,
                    lineGap: oneInside,
                  ),
                  rim: false,
                ),
              ),
            ),
          ),
      ],
    );
  }

  static Widget _whole(OnePart part) => part.surface(
    OneFace(fill: part.colors.card.withValues(alpha: 0), radius: _disc / 2),
    rim: false,
    child: const SizedBox(height: _disc, width: double.infinity),
  );

  // A month, a quarter or a year: a cell as wide as it has room, or a capsule in
  // the accent under the one that is chosen.
  Widget _period(OnePart part, RawCalendarDayDetails day, double size) {
    final c = part.colors;
    final chosen = day.isChosen;
    final ink = part.isDisabled
        ? c.inkOff
        : chosen && !cells
        ? part.onAccent
        : day.isToday
        ? (cells ? c.card : part.accentInk)
        : c.ink;
    final name = Text(
      day.label,
      maxLines: 1,
      softWrap: false,
      style: part.text(
        oneWeight(part.theme.textTheme.control, cells ? 600 : 400).copyWith(
          fontSize: cells ? null : 15,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        ink,
      ),
    );
    final cell = part.isDisabled
        ? c.cell.withValues(alpha: c.cell.a / 2)
        : c.cell;
    final face = cells
        ? _cellFace(part, cell, isChosen: chosen, inBand: day.inBand)
        : OneFace(
            fill: part.accent.withValues(alpha: chosen ? 1 : 0),
            radius: size / 2,
          );
    final body = OnePressable(
      minSize: Size.zero,
      child: part.surface(
        face,
        rim: false,
        child: Container(
          width: double.infinity,
          height: cells ? size + 8 : size - 4,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: cells && day.isToday
              ? _today(part, name, off: part.isDisabled)
              : name,
        ),
      ),
    );
    return cells
        ? Padding(padding: const EdgeInsets.all(_between / 2), child: body)
        : _banded(
            part,
            shown: day.inBand,
            first: day.isRangeStart,
            last: day.isRangeEnd || day.isPreviewEnd,
            height: size - 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: body,
            ),
          );
  }

  // The ground of a cell, and the line round it when it is chosen.
  static OneFace _cellFace(
    OnePart part,
    Color cell, {
    required bool isChosen,
    required bool inBand,
  }) => OneFace(
    fill: inBand
        ? Color.alphaBlend(part.accent.withValues(alpha: 0.16), cell)
        : isChosen
        ? part.colors.card
        : cell,
    radius: 5.5,
    edge: isChosen ? part.colors.inkMuted : null,
    edgeWidth: isChosen ? 1.3 : 0,
    // The next row's cells would lie over a line round this one.
    lineGap: oneInside,
  );

  // The dark ground round the name of today's cell.
  static Widget _today(OnePart part, Widget name, {required bool off}) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: off ? part.colors.inkOff : part.colors.ink,
          borderRadius: const BorderRadius.all(Radius.circular(7)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          child: name,
        ),
      );

  // [child] over its share of the band from the [first] to the [last] disc. It
  // is [over] wider than its column at each side.
  static Widget _banded(
    OnePart part, {
    double over = 0,
    required bool shown,
    required bool first,
    required bool last,
    required double height,
    required Widget child,
  }) => Stack(
    alignment: Alignment.center,
    children: [
      if (shown && !(first && last))
        Positioned.fill(
          left: over,
          right: over,
          child: Center(
            child: CustomPaint(
              size: Size(double.infinity, height),
              painter: _BandPainter(
                color: part.accent.withValues(alpha: 0.16),
                left: !(part.direction == TextDirection.ltr ? first : last),
                right: !(part.direction == TextDirection.ltr ? last : first),
              ),
            ),
          ),
        ),
      child,
    ],
  );

  Widget _day(OnePart part, RawCalendarDayDetails day, double size) {
    final c = part.colors;
    final isWeek = day.unit == RawCalendarUnit.week;
    final chosen = isWeek
        ? day.isChosen
        : day.selected ||
              day.isRangeStart ||
              day.isRangeEnd ||
              day.isPreviewEnd;
    final between = isWeek ? day.inBand : day.inRange || day.inPreview;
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
    final body = part.surface(
      // A chosen week has one line round all its days.
      _cellFace(
        part,
        cell,
        isChosen: chosen,
        inBand: between,
      ).copyWith(edgeWidth: isWeek ? 0 : null),
      rim: false,
      child: Center(
        child: day.isToday ? _today(part, figure, off: off) : figure,
      ),
    );
    return SizedBox(
      height: size + _between,
      child: Padding(
        padding: const EdgeInsets.all(_between / 2),
        child: isWeek ? body : OnePressable(minSize: Size.zero, child: body),
      ),
    );
  }

  // A day without a cell: a figure, and a disc in the accent under the one
  // that is chosen. A span is a band from one disc to the other, and so is a
  // week. The day is [over] wider than its column at each side.
  Widget _figure(OnePart part, RawCalendarDayDetails day, double over) {
    final c = part.colors;
    final isWeek = day.unit == RawCalendarUnit.week;
    final first = isWeek ? day.isChosen && day.isRowStart : day.isRangeStart;
    final last = isWeek
        ? day.isChosen && day.isRowEnd
        : day.isRangeEnd || day.isPreviewEnd;
    final chosen = first || last || !isWeek && day.selected;
    final between = isWeek
        ? day.isChosen || day.inBand
        : day.inRange || day.inPreview;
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
    final body = _banded(
      part,
      over: isWeek ? 0 : over,
      shown: between,
      first: first,
      last: last,
      height: _disc,
      child: part.surface(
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
    );
    return SizedBox(
      height: _row,
      child: isWeek ? body : OnePressable(minSize: Size.zero, child: body),
    );
  }

  static const double _row = 32, _disc = 28;
}

// The name of the month, which opens the wheels for it and the year, or leads
// to the months or the years.
class _NameButton extends StatelessWidget {
  const _NameButton({
    required this.label,
    required this.name,
    required this.isOpen,
    required this.style,
    required this.onPressed,
  });

  final String label;
  final Widget name;

  // Whether the wheels show; null where it opens none.
  final bool? isOpen;
  final OneStyle? style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    expanded: isOpen,
    semanticLabel: label,
    semanticHint: isOpen == null
        ? null
        : RawWidgetsLocalizations.of(context).selectYearSemanticsLabel,
    builder: (context, states, _) {
      final part = OnePart(context, [
        style,
        OneTheme.of(context).calendarStyle,
      ], states);
      return OnePressable(
        minSize: Size.square(oneFieldKeyTarget(context)),
        child: part.surface(
          OneFace(fill: part.colors.card.withValues(alpha: 0), radius: 14),
          rim: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Flexible(child: name),
                if (isOpen case final isOpen?)
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: rawReduceMotionOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    child: OneIcon(
                      OneIcons.chevronDown,
                      size: 16,
                      color: part.ink(part.colors.inkSoft),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

// A day's share of the band behind a span of days. Its ends are hard, so that
// no seam shows between two.
class _BandPainter extends CustomPainter {
  const _BandPainter({
    required this.color,
    required this.left,
    required this.right,
  });

  final Color color;

  // Whether the band goes on to that side.
  final bool left, right;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTRB(
      left ? 0 : size.width / 2,
      0,
      right ? size.width : size.width / 2,
      size.height,
    ),
    Paint()
      ..color = color
      ..isAntiAlias = false,
  );

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color || old.left != left || old.right != right;
}
