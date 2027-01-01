import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'pickers.dart';
import 'well.dart';
import 'named_ranges.dart';

/// The days from [start] to [end], with both of them.
///
/// {@category Inputs}
@immutable
class HyperDateRange {
  /// The days from [start] to [end].
  const HyperDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is HyperDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'HyperDateRange($start, $end)';
}

/// A calendar for choosing a day or, with [HyperCalendar.range], a range of
/// days. With [unit] it is for
/// whole weeks, months, quarters or years. With a keyboard, the arrow keys move by a day, and Page Up and Page
/// Down by a month. With [unit]
/// it is for whole weeks, months, quarters or years.
///
/// ```dart
/// HyperCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperCalendar extends StatefulWidget {
  /// A calendar for one day.
  const HyperCalendar({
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
    this.style,
  }) : selectedRange = null,
       onRangeChanged = null,
       namedRanges = const [],
       months = 1,
       _range = false;

  /// A calendar for a range of days: press the first one and the last one.
  const HyperCalendar.range({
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
  final HyperDateRange? selectedRange;

  /// Called with the new range when both ends are chosen; null disables it.
  final ValueChanged<HyperDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null takes that of the device.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all. Of a month, a quarter or a
  /// year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months are shown beside each other; where months, quarters or years
  /// are chosen, how many pages of them.
  final int months;

  /// Ranges that can be chosen by a name, such as "Last 7 days". None by
  /// default.
  final List<RawNamedDateRange> namedRanges;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HyperThemeData.calendarStyle]: the background of the
  /// chosen day and the numbers.
  final HyperStyle? style;

  final bool _range;

  @override
  State<HyperCalendar> createState() => _HyperCalendarState();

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
        DiagnosticsProperty<HyperDateRange>(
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperCalendarState extends State<HyperCalendar> {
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
  void didUpdateWidget(HyperCalendar old) {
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
      widget.onRangeChanged?.call(HyperDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final numbers =
        (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week) &&
        widget.unit.index <= RawCalendarUnit.week.index;
    final calendar = HyperMonths(
      controller: _controller,
      months: widget.months,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: numbers,
      autofocus: widget.autofocus,
      onChanged: _changed,
      style: widget.style,
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : HyperNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: HyperMonths.widthOf(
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
class HyperMonths extends StatefulWidget {
  /// The months of [controller].
  const HyperMonths({
    super.key,
    required this.controller,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers = false,
    this.autofocus = false,
    this.onChanged,
    this.style,
  });

  /// What is shown and chosen.
  final RawCalendarController controller;

  /// How many are beside each other.
  final int months;

  /// The first day of a week; that of the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it.
  final bool showWeekNumbers;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// Called with the day that is pressed.
  final ValueChanged<DateTime>? onChanged;

  /// Its style, over [HyperThemeData.calendarStyle].
  final HyperStyle? style;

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
    final given = context.dependOnInheritedWidgetOfExactType<HyperDayWidth>();
    final own = _ownDayOf(context);
    if (given == null) return own;
    return given.exact ? given.width : math.max(own, given.width);
  }

  static double _ownDayOf(BuildContext context) =>
      (_onTouch(context) ? 49.0 : 42.0) + math.max(0, _figures(context) - 18);

  static bool _onTouch(BuildContext context) =>
      RawTapTargets.of(context).inputOn() == RawInput.touch;

  // Seven days have to fit a phone, so past 130 % the figures stay as they are.
  static double _figures(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(17);

  @override
  State<HyperMonths> createState() => _HyperMonthsState();
}

/// The width of a day in the calendars in [child], for a calendar below a
/// field.
class HyperDayWidth extends InheritedWidget {
  /// Days that are at least [width] wide, or exactly so with [exact].
  const HyperDayWidth({
    super.key,
    required this.width,
    this.exact = false,
    required super.child,
  });

  /// The width of a day.
  final double width;

  /// Whether a day is [width] wide even where its own width is more.
  final bool exact;

  /// The width of seven such days at [context], for other things that open
  /// below a field; 0 if a day has its own width.
  static double weekOf(BuildContext context) =>
      7 *
      (context.dependOnInheritedWidgetOfExactType<HyperDayWidth>()?.width ?? 0);

  @override
  bool updateShouldNotify(HyperDayWidth old) =>
      width != old.width || exact != old.exact;
}

class _HyperMonthsState extends State<HyperMonths> {
  static const double _names = 28;

  // How high the wheels for the month and the year are; null while the days
  // show. They keep the days' height, so that nothing moves.
  double? _wheels;

  RawCalendarController get controller => widget.controller;

  int get months => widget.months;

  // From one week to the next: wide apart on a phone held upright, as long as
  // six weeks leave room for what stands round them.
  static double _weekOf(BuildContext context) {
    final day = HyperMonths._ownDayOf(context);
    return HyperMonths._onTouch(context) &&
            MediaQuery.sizeOf(context).height >= 760
        ? math.max(day, 64)
        : day;
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Builder(builder: _build),
  );

  int _placeOf(DateTime month) {
    final first = controller.month;
    return (month.year - first.year) * 12 + month.month - first.month;
  }

  void _turnWheels(double week, int firstWeekday) => setState(
    () => _wheels = _wheels == null
        ? controller.weeksOf(controller.month, firstWeekday).length * week +
              _names
        : null,
  );

  Widget _build(BuildContext context) {
    final layers = [widget.style, HyperTheme.of(context).calendarStyle];
    final part = HyperPart(context, layers, const {});
    final words = RawWidgetsLocalizations.of(context);
    final day = HyperMonths.dayOf(context);
    final week = _weekOf(context);
    final wheels = _wheels;
    void turn() =>
        _turnWheels(week, widget.firstWeekday ?? words.firstDayOfWeek);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: HyperMonths.widthOf(
          context,
          months: months,
          showWeekNumbers: widget.showWeekNumbers,
        ),
      ),
      child: wheels != null
          ? Column(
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
            )
          : RawCalendarDatePicker(
              controller: controller,
              months: months,
              firstWeekday: widget.firstWeekday,
              showWeekNumbers: widget.showWeekNumbers,
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
              // Where seven days do not fit, a finger still finds each.
              minDayWidth: math.min(day, 44),
              // A week is chosen whole, also where it is in two months.
              showOutsideDays: controller.unit == RawCalendarUnit.week,
              headerBuilder: (context, header) {
                // Over months side by side there is no room for wheels.
                final hasWheels =
                    months == 1 &&
                    header.unit.index <= RawCalendarUnit.week.index;
                final onName = hasWheels ? turn : header.zoomOut;
                // Months side by side share one pair of arrows: back over the
                // first, on over the last.
                final head = _head(
                  part,
                  header.label,
                  back: header.index == 0
                      ? HyperFieldButton(
                          icon: const HyperIcon(HyperIcons.chevronStart),
                          semanticLabel: header.previousLabel,
                          onPressed: header.previous,
                        )
                      : null,
                  on: header.index == months - 1
                      ? HyperFieldButton(
                          icon: const HyperIcon(HyperIcons.chevronEnd),
                          semanticLabel: header.nextLabel,
                          onPressed: header.next,
                        )
                      : null,
                  isOpen: hasWheels ? false : null,
                  onName: onName,
                );
                // A name that is a button names only itself: the days, which
                // take the focus together, get theirs here.
                return onName == null
                    ? head
                    : Semantics(label: header.label, child: head);
              },
              weekdayBuilder: (context, weekday, label) => SizedBox(
                height: _names,
                child: Center(
                  child: Text(
                    words.formatNarrowWeekday(weekday),
                    semanticsLabel: label,
                    style: part.theme.textTheme.secondary.copyWith(
                      fontSize: 12.5,
                      height: 1.3,
                      color: part.colors.inkMuted,
                    ),
                  ),
                ),
              ),
              weekNumberBuilder: (context, number, label) => SizedBox(
                height: week,
                child: Center(
                  child: Text(
                    label,
                    maxLines: 1,
                    style: part.theme.textTheme.secondary.copyWith(
                      fontSize: 12.5,
                      color: part.colors.inkMuted,
                    ),
                  ),
                ),
              ),
              weekBuilder: (context, details, states, days) => Stack(
                alignment: Alignment.center,
                children: [
                  // The whole of a week, for the pointer and the focus.
                  HyperPart(context, layers, states).surface(
                    HyperFace(
                      fill: part.colors.wash.withValues(alpha: 0),
                      radius: 9,
                      smooth: HyperFace.softer,
                    ),
                    rim: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: math.min(day, 44) - 4,
                    ),
                  ),
                  days,
                ],
              ),
              monthsBuilder: (context, list) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HyperMonths._gap,
                children: [for (final month in list) Expanded(child: month)],
              ),
              dayBuilder: (context, details, states) {
                final own = HyperPart(context, layers, {
                  // A week shows as one where the pointer or the focus is.
                  if (details.unit != RawCalendarUnit.week) ...states,
                  if (!details.enabled) WidgetState.disabled,
                });
                return details.unit.index <= RawCalendarUnit.week.index
                    ? _day(own, details, math.min(day, 44) - 4, week)
                    : _period(own, details, math.max(week, 48));
              },
            ),
    );
  }

  // The month's name in the middle, an arrow over the first day and one over
  // the last. The name opens the wheels or leads to the months and the years.
  Widget _head(
    HyperPart part,
    String label, {
    Widget? back,
    Widget? on,
    bool? isOpen,
    VoidCallback? onName,
  }) {
    final style = part.text(
      part.theme.textTheme.body,
      part.ink(part.colors.ink),
    );
    final name = Text(label, textAlign: TextAlign.center, style: style);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(child: Center(child: back)),
            Expanded(
              flex: 5,
              child: Center(
                child: onName == null
                    ? name
                    : _MonthButton(
                        name: name,
                        isOpen: isOpen,
                        onPressed: onName,
                      ),
              ),
            ),
            Expanded(child: Center(child: on)),
          ],
        ),
      ),
    );
  }

  // Two wheels, in the order the reader writes a month and a year.
  Widget _monthAndYear(RawWidgetsLocalizations words, double height) {
    final month = controller.month;
    final first = controller.firstDate.year;
    final years = controller.lastDate.year - first + 1;
    final yearFirst = words
        .formatMonthYear(month)
        .startsWith(words.formatYear(month));
    final columns = [
      HyperWheelColumn(
        itemCount: 12,
        itemLabel: (index) => words.formatMonth(DateTime(2024, index + 1)),
      ),
      HyperWheelColumn(
        itemCount: years,
        itemLabel: (index) => words.formatYear(DateTime(first + index)),
      ),
    ];
    final turned = [month.month - 1, month.year - first];
    return HyperWheelPicker(
      semanticLabel: words.selectYearSemanticsLabel,
      visibleItemCount: height < 228 ? 3 : 5,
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
        setState(() => controller.turn(_placeOf(next)));
      },
    );
  }

  // A day: [size] is its face, [week] the height it stands in.
  Widget _day(
    HyperPart part,
    RawCalendarDayDetails day,
    double size,
    double week,
  ) {
    final c = part.colors;
    final isWeek = day.unit == RawCalendarUnit.week;
    // A week is drawn as a span from its first day to its last.
    final first = isWeek ? day.isChosen && day.isRowStart : day.isRangeStart;
    final last = isWeek
        ? day.isChosen && day.isRowEnd
        : day.isRangeEnd || day.isPreviewEnd;
    final chosen = isWeek ? first || last : day.isChosen;
    final spans = day.inBand || isWeek && day.isChosen;
    final ink = part.isDisabled
        ? c.inkOff
        : chosen
        ? part.onAccent
        : day.inMonth
        ? c.ink
        : c.inkMuted;
    final face = HyperFace(
      fill: part.accent.withValues(alpha: chosen ? 1 : 0),
      radius: 9,
      smooth: HyperFace.softer,
    );
    final above = (week - size) / 2;
    final figure = part.surface(
      face,
      rim: false,
      foreground: ink,
      builder: (context, ink) => Center(
        child: Text(
          day.label,
          style: part.text(
            part.theme.textTheme.body.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            ink,
          ),
        ),
      ),
    );
    return SizedBox(
      height: week,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (spans)
            Positioned.fill(
              top: above,
              bottom: above,
              child: _band(part, first: first, last: last),
            ),
          SizedBox.square(
            dimension: size,
            child: isWeek
                ? figure
                : HyperPressable(minSize: Size.zero, child: figure),
          ),
          if (day.isToday) _dot(part, above, isChosen: chosen),
        ],
      ),
    );
  }

  // Today: a dot under its figure.
  static Widget _dot(HyperPart part, double above, {required bool isChosen}) =>
      Positioned(
        bottom: above + 3,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isChosen ? part.onAccent : part.accent,
              shape: BoxShape.circle,
            ),
            child: const SizedBox.square(dimension: 4),
          ),
        ),
      );

  // A cell's share of the band behind a span, from the [first] to the [last].
  static Widget _band(
    HyperPart part, {
    required bool first,
    required bool last,
  }) => CustomPaint(
    painter: _BandPainter(
      color: part.accent.withValues(alpha: 0.14),
      left: !(part.direction == TextDirection.ltr ? first : last),
      right: !(part.direction == TextDirection.ltr ? last : first),
    ),
  );

  // A month, a quarter or a year, in a row that is [height] high.
  Widget _period(HyperPart part, RawCalendarDayDetails day, double height) {
    final c = part.colors;
    final chosen = day.isChosen;
    const size = 40.0;
    return Center(
      // Where the page is as high as that of the days, it keeps its own height.
      heightFactor: 1,
      child: SizedBox(
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (day.inBand)
              Positioned.fill(
                top: (height - size) / 2,
                bottom: (height - size) / 2,
                child: _band(
                  part,
                  first: day.isRangeStart,
                  last: day.isRangeEnd || day.isPreviewEnd,
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: HyperPressable(
                minSize: Size.zero,
                child: part.surface(
                  HyperFace(
                    fill: part.accent.withValues(alpha: chosen ? 1 : 0),
                    radius: 12,
                    smooth: HyperFace.softer,
                  ),
                  rim: false,
                  foreground: part.isDisabled
                      ? c.inkOff
                      : chosen
                      ? part.onAccent
                      : c.ink,
                  builder: (context, ink) => Container(
                    width: double.infinity,
                    height: size,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      day.label,
                      maxLines: 1,
                      softWrap: false,
                      style: part.text(
                        part.theme.textTheme.body.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (day.isToday) _dot(part, (height - size) / 2, isChosen: chosen),
          ],
        ),
      ),
    );
  }
}

// The name of the month, which opens the wheels for it and the year, or leads
// to the months or the years.
class _MonthButton extends StatelessWidget {
  const _MonthButton({
    required this.name,
    required this.isOpen,
    required this.onPressed,
  });

  final Widget name;

  // Whether the wheels show; null where it opens none.
  final bool? isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    expanded: isOpen,
    semanticHint: isOpen == null
        ? null
        : RawWidgetsLocalizations.of(context).selectYearSemanticsLabel,
    builder: (context, states, _) {
      final part = HyperPart(context, [
        HyperTheme.of(context).calendarStyle,
      ], states);
      return HyperPressable(
        child: part.surface(
          HyperFace(
            fill: part.colors.wash.withValues(alpha: 0),
            radius: 12,
            smooth: HyperFace.softer,
          ),
          rim: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Flexible(child: name),
                if (isOpen case final isOpen?)
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: rawReduceMotionOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    child: CustomPaint(
                      size: const Size(10, 6),
                      painter: _PointPainter(part.ink(part.colors.ink)),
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

// A small filled point, down.
class _PointPainter extends CustomPainter {
  const _PointPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_PointPainter old) => old.color != color;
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
