import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'common.dart';
import 'named_ranges.dart';

/// A range of days, from [start] to [end], with both of them.
///
/// {@category Inputs}
@immutable
class SpectrumDateRange {
  /// The days from [start] to [end].
  const SpectrumDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is SpectrumDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'SpectrumDateRange($start, $end)';
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// A calendar to choose a day, or with [SpectrumCalendar.range] a range of
/// days. With [unit] it is for whole weeks, months, quarters or years.
///
/// For a field that opens a calendar, use a [SpectrumDatePicker].
///
/// ```dart
/// SpectrumCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumCalendar extends StatefulWidget {
  /// A calendar to choose one day.
  const SpectrumCalendar({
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
    this.months = 1,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       onRangeChanged = null,
       namedRanges = const [],
       _range = false;

  /// A calendar to choose a range, with a press on its first day and one on its
  /// last.
  const SpectrumCalendar.range({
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

  /// The selected day; null for none.
  final DateTime? selectedDate;

  /// Called with the selected day; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The selected range; null for none.
  final SpectrumDateRange? selectedRange;

  /// Called with the range when both days are selected; null disables it.
  final ValueChanged<SpectrumDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null. Of a month, a quarter or a
  /// year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months are side by side; where months, quarters or years are
  /// chosen, how many pages of them.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// The style of the days, over [SpectrumThemeData.calendarStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `padding`, `minimumSize` and
  /// `mouseCursor`.
  final SpectrumStyle? style;

  final bool _range;

  @override
  State<SpectrumCalendar> createState() => _SpectrumCalendarState();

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
        DiagnosticsProperty<SpectrumDateRange>(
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumCalendarState extends State<SpectrumCalendar> {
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
  void didUpdateWidget(SpectrumCalendar old) {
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
      widget.onRangeChanged?.call(SpectrumDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final numbers =
        (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week) &&
        widget.unit.index <= RawCalendarUnit.week.index;
    final calendar = SpectrumMonths(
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
        : SpectrumNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: SpectrumMonths.widthOf(
              context,
              months: widget.months,
              showWeekNumbers: numbers,
            ),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

/// The months of [controller].
class SpectrumMonths extends StatelessWidget {
  /// The months of [controller], from the one it shows.
  const SpectrumMonths({
    super.key,
    required this.controller,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers = false,
    this.autofocus = false,
    this.isError = false,
    this.onChanged,
    this.style,
  });

  /// The selected days and the month that is shown.
  final RawCalendarController controller;

  /// How many months are shown.
  final int months;

  /// The first day of a week; that of the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it.
  final bool showWeekNumbers;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// Whether the selection is an error, which makes it red.
  final bool isError;

  /// Called with the day that was pressed.
  final ValueChanged<DateTime>? onChanged;

  /// The style of the days, over [SpectrumThemeData.calendarStyle].
  final SpectrumStyle? style;

  static const double _gap = 24;

  // The room between two days beside one another, and over one another.
  static const double _beside = 8, _under = 4;

  /// The greatest width of [months]; on a phone, the width of the window.
  static double widthOf(
    BuildContext context, {
    int months = 1,
    bool showWeekNumbers = false,
  }) {
    final window = MediaQuery.sizeOf(context).width;
    if (window < 480) return window;
    final day = 32 * SpectrumTheme.of(context).textTheme.scale.factor;
    final week = 7 * day + 6 * _beside;
    return months * (showWeekNumbers ? week * 8 / 7 : week) +
        (months - 1) * _gap;
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // Seven days have to fit a phone, so past 130 % the figures stay as they
    // are.
    maxScaleFactor: 1.3,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widthOf(
          context,
          months: months,
          showWeekNumbers: showWeekNumbers,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, room) {
          final whole = (room.maxWidth - (months - 1) * _gap) / months;
          // The numbers have a column as wide as one of the seven.
          final month = showWeekNumbers ? whole * 7 / 8 : whole;
          final day = math.min(
            32 * SpectrumTheme.of(context).textTheme.scale.factor,
            (month - 6 * _beside) / 7,
          );
          return _build(context, day, beside: (month - 7 * day) / 6);
        },
      ),
    ),
  );

  // Days of the side [day], [beside] apart.
  Widget _build(BuildContext context, double day, {required double beside}) {
    final layers = [style, SpectrumTheme.of(context).calendarStyle];
    final part = SpectrumPart(context, layers, const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final first = firstWeekday ?? words.firstDayOfWeek;
    return RawCalendarDatePicker(
      controller: controller,
      months: months,
      firstWeekday: firstWeekday,
      showWeekNumbers: showWeekNumbers,
      autofocus: autofocus,
      onChanged: onChanged,
      // A week is chosen whole, also where it is in two months.
      showOutsideDays: controller.unit == RawCalendarUnit.week,
      headerBuilder: (context, header) {
        final name = Text(
          header.label,
          textAlign: TextAlign.center,
          style: part.text(part.type.title.l, part.ink(c.heading)),
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Row(
            children: [
              // Months side by side share one pair of arrows: back over the
              // first, on over the last. The others keep the room, so that
              // each name is in the middle and the weeks stand level.
              _arrow(
                SpectrumIcons.chevronLeft,
                header.previousLabel,
                header.previous,
                shown: header.index == 0,
              ),
              Expanded(
                child: header.zoomOut == null
                    ? name
                    : Center(
                        child: SpectrumActionButton(
                          quiet: true,
                          onPressed: header.zoomOut,
                          child: name,
                        ),
                      ),
              ),
              _arrow(
                SpectrumIcons.chevronRight,
                header.nextLabel,
                header.next,
                shown: header.index == months - 1,
              ),
            ],
          ),
        );
      },
      weekdayBuilder: (context, weekday, label) => Padding(
        padding: const EdgeInsets.only(bottom: 12 - _under / 2),
        child: _inColumn(
          (weekday - first) % 7,
          SizedBox(
            width: day,
            child: Text(
              words.formatNarrowWeekday(weekday),
              textAlign: TextAlign.center,
              style: part.type.title.s,
            ),
          ),
        ),
      ),
      monthsBuilder: (context, list) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [for (final month in list) Expanded(child: month)],
      ),
      weekNumberBuilder: (context, week, label) => SizedBox(
        height: day + _under,
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            style: part.type.body.xs.copyWith(color: c.detail),
          ),
        ),
      ),
      weekBuilder: (context, week, states, days) =>
          _week(SpectrumPart(context, layers, states), days, size: day),
      dayBuilder: (context, details, states) {
        final part = SpectrumPart(context, layers, {
          ...states,
          if (!details.enabled) WidgetState.disabled,
        });
        final column = (details.date.weekday - first) % 7;
        return switch (details.unit) {
          RawCalendarUnit.day => _day(
            part,
            details,
            words: words,
            size: day,
            beside: beside,
            column: column,
          ),
          RawCalendarUnit.week => _weekDay(
            part,
            details,
            size: day,
            beside: beside,
            column: column,
          ),
          _ => _period(part, details, size: day),
        };
      },
    );
  }

  static Widget _arrow(
    SpectrumIconData icon,
    String label,
    VoidCallback? go, {
    required bool shown,
  }) => Visibility(
    visible: shown,
    maintainState: true,
    maintainAnimation: true,
    maintainSize: true,
    child: SpectrumActionButton.icon(
      icon: SpectrumIcon(icon),
      quiet: true,
      semanticLabel: label,
      onPressed: go,
    ),
  );

  // The columns are as wide as one another and the first and the last day stand
  // on the month's edges, so each stands a little further along in its own.
  static Widget _inColumn(int column, Widget child) =>
      Align(alignment: AlignmentDirectional(-1 + column / 3, 0), child: child);

  // The whole of a week, for the pointer and the focus.
  Widget _week(SpectrumPart part, Widget days, {required double size}) {
    final c = part.colors;
    final over =
        part.isActive &&
        !part.isFocused &&
        !part.isSelected &&
        !part.isDisabled;
    return Stack(
      children: [
        Positioned.fill(
          child: Center(
            child: part.surface(
              SpectrumFace(
                fill: c.gray[100].withValues(alpha: over ? 1 : 0),
                radius: double.infinity,
                focusGap: 2,
              ),
              child: SizedBox(height: size, width: double.infinity),
            ),
          ),
        ),
        days,
      ],
    );
  }

  // A day of a week that is chosen whole.
  Widget _weekDay(
    SpectrumPart part,
    RawCalendarDayDetails day, {
    required double size,
    required double beside,
    required int column,
  }) {
    final c = part.colors;
    final chosen = day.isChosen && !part.isDisabled;
    final (fill, _) = c.strongFill(isError ? c.negative : c.accent);
    return _inBand(
      part,
      day,
      height: size + _under,
      closesStart: day.isRowStart,
      closesEnd: day.isRowEnd,
      reach: beside / 2,
      fill: chosen ? fill : null,
      column: column,
      child: SizedBox.square(
        dimension: size,
        child: _words(
          part,
          day,
          ink: part.ink(
            part.isDisabled || !day.inMonth && !chosen
                ? c.disabled
                : chosen
                ? const Color(0xFFFFFFFF)
                : c.body,
          ),
          size: size,
        ),
      ),
    );
  }

  // A month, a quarter or a year.
  Widget _period(
    SpectrumPart part,
    RawCalendarDayDetails day, {
    required double size,
  }) {
    final c = part.colors;
    final chosen = day.isChosen;
    final (fill, active) = c.strongFill(isError ? c.negative : c.accent);
    final off = c.gray[100].withValues(alpha: 0);
    return Center(
      child: _inBand(
        part,
        day,
        height: size + 12,
        closesStart: day.isRowStart || day.isRangeStart,
        closesEnd: day.isRowEnd || day.isRangeEnd || day.isPreviewEnd,
        reach: 0,
        child: SpectrumPressable(
          minSize: Size.zero,
          child: part.surface(
            SpectrumFace(
              fill: part.isDisabled
                  ? off
                  : chosen
                  ? part.isActive
                        ? active
                        : fill
                  : part.isHovered || part.isPressed
                  ? day.inBand
                        ? (isError
                              ? c.negative
                              : c.palette[SpectrumHue.blue])[500]
                        : c.gray[100]
                  : off,
              radius: double.infinity,
              focusGap: chosen ? 2 : -2,
            ),
            child: Container(
              width: double.infinity,
              height: size,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: _words(
                part,
                day,
                ink: part.ink(
                  part.isDisabled
                      ? c.disabled
                      : chosen
                      ? const Color(0xFFFFFFFF)
                      : part.isActive
                      ? c.heading
                      : c.body,
                ),
                size: size,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The number or the name of [day], with a dot under today's.
  static Widget _words(
    SpectrumPart part,
    RawCalendarDayDetails day, {
    required Color ink,
    required double size,
  }) => Stack(
    alignment: Alignment.center,
    children: [
      Text(
        day.label,
        maxLines: 1,
        softWrap: false,
        style: part.text(part.type.body.s, ink),
      ),
      if (day.isToday)
        Positioned(
          bottom: size / 8,
          child: DecoratedBox(
            decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
            child: SizedBox.square(dimension: part.px(4)),
          ),
        ),
    ],
  );

  // [child] before its share of a range's band, or of a week's own [fill].
  Widget _inBand(
    SpectrumPart part,
    RawCalendarDayDetails day, {
    required double height,
    required bool closesStart,
    required bool closesEnd,
    required double reach,
    Color? fill,
    int? column,
    required Widget child,
  }) {
    final c = part.colors;
    final band = isError ? c.negative : c.palette[SpectrumHue.blue];
    final ltr = part.direction == TextDirection.ltr;
    _Band paint(Color color, {bool isEdge = false}) => _Band(
      color,
      isEdge: isEdge,
      closesLeft: ltr ? closesStart : closesEnd,
      closesRight: ltr ? closesEnd : closesStart,
      reach: reach,
    );
    final piece = fill == null && !day.inBand
        ? child
        : CustomPaint(
            painter: paint(fill ?? c.subtle(band)),
            foregroundPainter: fill == null
                ? paint(isError ? band[900] : band[800], isEdge: true)
                : null,
            child: child,
          );
    return SizedBox(
      height: height,
      child: column == null ? Center(child: piece) : _inColumn(column, piece),
    );
  }

  Widget _day(
    SpectrumPart part,
    RawCalendarDayDetails day, {
    required RawWidgetsLocalizations words,
    required double size,
    required double beside,
    required int column,
  }) {
    final c = part.colors;
    final isStart = day.isRangeStart;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    final chosen = day.isChosen;
    final banded = day.inBand;
    final date = day.date;
    final closesStart = isStart || day.isRowStart;
    final closesEnd = isEnd || day.isRowEnd;
    final ltr = part.direction == TextDirection.ltr;
    final blue = c.palette[SpectrumHue.blue];
    final band = isError ? c.negative : blue;
    final (fill, active) = c.strongFill(isError ? c.negative : c.accent);
    final off = c.gray[100].withValues(alpha: 0);
    final face = SpectrumFace(
      fill: part.isDisabled
          ? off
          : chosen
          ? part.isActive
                ? active
                : fill
          : part.isHovered || part.isPressed
          ? banded
                ? band[500]
                : c.gray[100]
          : off,
      radius: double.infinity,
      focusGap: chosen ? 2 : -2,
    );
    final ink = part.ink(
      part.isDisabled
          ? c.disabled
          : chosen
          ? const Color(0xFFFFFFFF)
          : part.isActive
          ? c.heading
          : c.body,
    );
    // A day that is within the first and the last one and still can't be
    // chosen is struck through.
    final struck =
        part.isDisabled &&
        onChanged != null &&
        !date.isBefore(controller.firstDate) &&
        !date.isAfter(controller.lastDate);
    final disc = SizedBox.square(
      dimension: size,
      child: SpectrumPressable(
        minSize: Size.zero,
        child: part.surface(
          face,
          child: SpectrumWords(
            style: part.text(part.type.body.s, ink),
            child: Builder(
              builder: (context) => Stack(
                alignment: Alignment.center,
                children: [
                  Text(words.formatDecimal(date.day)),
                  if (day.isToday)
                    Positioned(
                      bottom: size / 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: DefaultTextStyle.of(context).style.color,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(dimension: part.px(4)),
                      ),
                    ),
                  if (struck)
                    Transform.rotate(
                      angle: -16 * math.pi / 180,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: ink,
                          shape: const StadiumBorder(),
                        ),
                        child: SizedBox(width: size / 2 + 2, height: 2),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return SizedBox(
      height: size + _under,
      child: _inColumn(
        column,
        !banded
            ? disc
            : CustomPaint(
                painter: _Band(
                  c.subtle(band),
                  closesLeft: ltr ? closesStart : closesEnd,
                  closesRight: ltr ? closesEnd : closesStart,
                  reach: beside / 2,
                ),
                foregroundPainter: _Band(
                  isError ? c.negative[900] : blue[800],
                  isEdge: true,
                  closesLeft: ltr ? closesStart : closesEnd,
                  closesRight: ltr ? closesEnd : closesStart,
                  reach: beside / 2,
                ),
                child: disc,
              ),
      ),
    );
  }
}

// A day's share of the band behind a span of days, or of its edge: round where
// the span or the week ends, and up to the next day where it goes on.
class _Band extends CustomPainter {
  const _Band(
    this.color, {
    this.isEdge = false,
    required this.closesLeft,
    required this.closesRight,
    required this.reach,
  });

  final Color color;
  final bool isEdge, closesLeft, closesRight;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height;
    final middle = size.width / 2;
    final paint = Paint()..color = color;
    // The round ends, each a half of a capsule.
    final inset = isEdge ? 0.5 : 0.0;
    final capsule = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(inset),
      Radius.circular(height / 2),
    );
    for (final (closes, half) in [
      (closesLeft, Rect.fromLTRB(-1, -1, middle + 1, height + 1)),
      (closesRight, Rect.fromLTRB(middle - 1, -1, size.width + 1, height + 1)),
    ]) {
      if (!closes) continue;
      canvas
        ..save()
        ..clipRect(half, doAntiAlias: false)
        ..drawRRect(
          capsule,
          isEdge
              ? (Paint()
                  ..color = color
                  ..strokeWidth = 1
                  ..style = PaintingStyle.stroke)
              : paint,
        )
        ..restore();
    }
    // Straight on to the next day, its edges on whole pixels, so that a week's
    // band is one piece.
    paint.isAntiAlias = false;
    for (final (closes, left, right) in [
      (closesLeft, -reach, middle),
      (closesRight, middle, size.width + reach),
    ]) {
      if (closes) continue;
      if (isEdge) {
        canvas
          ..drawRect(Rect.fromLTRB(left, 0, right, 1), paint)
          ..drawRect(Rect.fromLTRB(left, height - 1, right, height), paint);
      } else {
        canvas.drawRect(Rect.fromLTRB(left, 0, right, height), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Band old) =>
      old.color != color ||
      old.isEdge != isEdge ||
      old.closesLeft != closesLeft ||
      old.closesRight != closesRight ||
      old.reach != reach;
}
