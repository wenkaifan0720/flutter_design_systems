import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'named_ranges.dart';
import 'outset.dart';

/// A range of days, from [start] to [end], including both.
///
/// {@category Inputs}
@immutable
class AntDateRange {
  /// The days from [start] to [end].
  const AntDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is AntDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'AntDateRange($start, $end)';
}

/// A month to choose a day from, or a range of days with [AntCalendar.range].
///
/// With another [unit] a press chooses a whole week, month, quarter or year. The
/// name of the month leads to the other months and years.
///
/// The arrow keys move between the days, Page Up and Page Down between the
/// months.
///
/// ```dart
/// AntCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class AntCalendar extends StatefulWidget {
  /// A calendar to choose one day.
  const AntCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.selectedDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       namedRanges = const [],
       onRangeChanged = null,
       _range = false;

  /// A calendar to choose a range, with a press on its first day and one on its
  /// last.
  const AntCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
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

  /// The selected day, or any day of the selected [unit]; null for none.
  final DateTime? selectedDate;

  /// Called with the selected day, or the first day of the selected [unit]; null
  /// disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The selected range; null for none.
  final AntDateRange? selectedRange;

  /// Called with the range when both days are selected; null disables it.
  final ValueChanged<AntDateRange>? onRangeChanged;

  /// What a press chooses: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null. Of a month, a quarter or a
  /// year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months are side by side. With months or quarters to choose, how many
  /// years.
  final int months;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// The style of the days, over [AntThemeData.calendarStyle]. A
  /// `backgroundColor` that isn't set per state is for every day.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `padding`, `minimumSize` and
  /// `mouseCursor`.
  final AntStyle? style;

  final bool _range;

  @override
  State<AntCalendar> createState() => _AntCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(DiagnosticsProperty<AntDateRange>('selectedRange', selectedRange))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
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
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntCalendarState extends State<AntCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  bool get _showsDays =>
      widget.unit == RawCalendarUnit.day || widget.unit == RawCalendarUnit.week;

  bool get _numbersWeeks =>
      _showsDays &&
      (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week);

  int get _firstWeekday =>
      widget.firstWeekday ?? RawWidgetsLocalizations.of(context).firstDayOfWeek;

  bool _isSelected(DateTime day) {
    final details = _controller.dayOf(day, inMonth: day);
    return details.selected || details.inRange;
  }

  RawCalendarController _make() => _SixWeeks(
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
  void didUpdateWidget(AntCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.unit != widget.unit ||
        old._range != widget._range;
    final moved = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null && !_isSelected(widget.selectedDate!);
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
      widget.onRangeChanged?.call(AntDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Seven days have to fit a phone, so past 130 % the figures stay as they
    // are.
    const most = 1.3;
    final part = AntPart(context, const [], const {});
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: most);
    final day = part.isMobile
        ? null
        : part.metrics.controlHeightSmall * scaler.scale(14) / 14;
    final whole = day == null
        ? null
        : widget.months * (day * 1.5 * 7 + 2 * _side(part));
    final calendar = MediaQuery.withClampedTextScaling(
      maxScaleFactor: most,
      child: SizedBox(
        width: whole,
        child: Builder(builder: (context) => _build(context, day)),
      ),
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : AntNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: whole,
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }

  static double _side(AntPart part) => part.metrics.base + 2;

  // A computer's days are squares of the side [day]; a phone's fill the width.
  Widget _build(BuildContext context, double? day) {
    final layers = [widget.style, AntTheme.of(context).calendarStyle];
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final first = widget.firstWeekday ?? words.firstDayOfWeek;
    final phone = day == null;
    final side = phone
        ? 8.0
        : !_showsDays
        ? part.metrics.xs
        : _numbersWeeks
        ? part.metrics.sm
        : _side(part);
    return _Margin(
      head: phone ? 38 : 41,
      padding: phone
          ? const EdgeInsets.fromLTRB(8, 0, 8, 4)
          : EdgeInsets.fromLTRB(
              side,
              0,
              side,
              _showsDays ? part.metrics.xs : 0,
            ),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: _numbersWeeks,
        autofocus: widget.autofocus,
        onChanged: _changed,
        minDayWidth: 0,
        headerBuilder: (context, header) => Padding(
          padding: EdgeInsets.only(
            bottom: phone == _showsDays ? 0 : part.metrics.xs,
          ),
          child: AntOutset(
            start: side,
            end: side,
            child: _Head(part, header, _controller, months: widget.months),
          ),
        ),
        weekdayBuilder: (context, weekday, label) => phone
            ? Container(
                height: 45,
                margin: const EdgeInsets.only(bottom: 8),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // The line goes from edge to edge.
                    Positioned(
                      left: -side,
                      right: -side,
                      bottom: 0,
                      child: AntHairline(color: c.border),
                    ),
                    // And over the numbers of the weeks, as wide as a day.
                    if (_numbersWeeks && weekday == first)
                      PositionedDirectional(
                        start: 0,
                        end: -side,
                        bottom: 0,
                        child: FractionalTranslation(
                          translation: Offset(isRtl ? 1 : -1, 0),
                          child: AntHairline(color: c.border),
                        ),
                      ),
                    _weekday(part, words.formatShortWeekday(weekday)),
                  ],
                ),
              )
            : SizedBox(
                height: day + 12,
                child: Center(
                  child: _weekday(part, words.formatShortWeekday(weekday)),
                ),
              ),
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2 * side,
          children: [for (final month in list) Expanded(child: month)],
        ),
        weekNumberBuilder: (context, week, label) => day == null
            ? _phoneWeekNumber(part, label)
            : _weekNumber(part, week, label, day),
        weekBuilder: (context, states, days) =>
            _week(AntPart(context, layers, states), days, day),
        dayBuilder: (context, details, states) {
          final part = AntPart(context, layers, {
            ...states,
            if (!details.enabled) WidgetState.disabled,
          });
          return day == null
              ? _phoneDay(part, details)
              : details.unit == RawCalendarUnit.week
              ? _weekDay(part, details, day)
              : _day(part, details, day);
        },
      ),
    );
  }

  // The height of a row with months, quarters or years. They take the place of the
  // days when the user goes through them to a day.
  double _periodHeight(RawCalendarUnit unit, double day) => _showsDays
      ? (day + 12) * 7 / 4
      : unit == RawCalendarUnit.quarter
      ? day * 7 / 3
      : day * 2.75;

  static Widget _weekday(AntPart part, String words) => Text(
    words,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.visible,
    style: part.type.base.copyWith(height: 1, color: part.colors.text),
  );

  // A day, or a month, a quarter or a year.
  Widget _day(AntPart part, RawCalendarDayDetails day, double size) {
    final c = part.colors;
    final isDay = day.unit == RawCalendarUnit.day;
    final isStart = day.isRangeStart;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    final chosen = (day.selected || isStart || isEnd) && day.inMonth;
    final whole = switch (_controller.selectedRange) {
      RawDateRange(:final start, :final end?) => start != end,
      _ => false,
    };
    final banded =
        (day.inRange || day.inPreview) &&
        day.inMonth &&
        (whole || day.inPreview);
    final off = part.isDisabled;
    final corner = Radius.circular(part.corners.sm);
    final joins = banded && chosen;
    final face = AntFace(
      fill: chosen && !off
          ? c.primary.base
          : chosen
          ? c.fill
          : (part.isHovered || part.isPressed) && !off
          ? c.fillTertiary
          : c.fillTertiary.withValues(alpha: 0),
      line: day.isToday && isDay && day.inMonth && !chosen
          ? (off ? c.textQuaternary : c.primary.base)
          : null,
      corners: BorderRadiusDirectional.horizontal(
        start: joins && isEnd ? Radius.zero : corner,
        end: joins && isStart ? Radius.zero : corner,
      ).resolve(part.direction),
    );
    final ink = part.ink(
      chosen && !off
          ? c.onSolid
          : off || !day.inMonth
          ? c.textQuaternary
          : c.text,
    );
    final name = Text(
      day.label,
      maxLines: 1,
      softWrap: isDay,
      style: part.text(part.type.base.copyWith(height: 1), ink),
    );
    final box = AntPressable(
      minSize: Size.zero,
      child: part.surface(
        face,
        child: isDay
            ? SizedBox.square(
                dimension: size,
                child: Center(child: name),
              )
            : Container(
                height: size,
                constraints: BoxConstraints(minWidth: size * 2.5),
                padding: EdgeInsets.symmetric(horizontal: part.metrics.xs),
                child: Center(widthFactor: 1, child: name),
              ),
      ),
    );
    return SizedBox(
      height: isDay ? size + 12 : _periodHeight(day.unit, size),
      child: CustomPaint(
        painter: _Band(
          color: banded
              ? c.primary.bg
              : off
              ? c.fillTertiary
              : null,
          height: size,
          fromStart: banded && isStart ? 0.5 : 0,
          toEnd: banded && isEnd ? 0.5 : 1,
          leftToRight: part.direction == TextDirection.ltr,
        ),
        child: Center(child: box),
      ),
    );
  }

  // Whether [day] is in a week that is chosen, or of a range in its first or last.
  bool _isInChosenWeek(DateTime day) {
    bool isWeekOf(DateTime first) =>
        !day.isBefore(first) &&
        day.isBefore(DateTime(first.year, first.month, first.day + 7));
    if (!widget._range) return _isSelected(day);
    return switch (_controller.preview ?? _controller.selectedRange) {
      null => false,
      RawDateRange(:final start, :final end) =>
        isWeekOf(start) ||
            end != null && isWeekOf(DateTime(end.year, end.month, end.day - 6)),
    };
  }

  // A day of a week that is chosen as a whole.
  Widget _weekDay(AntPart part, RawCalendarDayDetails day, double size) {
    final c = part.colors;
    final off = part.isDisabled;
    final chosen = _isInChosenWeek(day.date);
    final place = (day.date.weekday - _firstWeekday) % 7;
    return _banded(
      part,
      color: off
          ? null
          : chosen
          ? c.primary.base
          : day.inRange || day.inPreview
          ? c.primary.bg
          : null,
      isFirst: place == 0 && !_numbersWeeks,
      isLast: place == 6,
      size: size,
      child: CustomPaint(
        painter: _Band(
          color: off ? c.fillTertiary : null,
          height: size,
          fromStart: 0,
          toEnd: 1,
          leftToRight: part.direction == TextDirection.ltr,
        ),
        child: Center(
          child: part.surface(
            AntFace(
              line: day.isToday && day.inMonth && !chosen
                  ? (off ? c.textQuaternary : c.primary.base)
                  : null,
              radius: part.corners.sm,
            ),
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: Text(
                  day.label,
                  maxLines: 1,
                  style: part.text(
                    part.type.base.copyWith(height: 1),
                    part.ink(
                      off
                          ? c.textQuaternary
                          : chosen
                          ? c.onSolid
                          : day.inMonth
                          ? c.text
                          : c.textQuaternary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // A piece of the band behind a whole week.
  static Widget _banded(
    AntPart part, {
    required Color? color,
    required bool isFirst,
    required bool isLast,
    required double size,
    required Widget child,
  }) => SizedBox(
    height: size + 12,
    child: CustomPaint(
      painter: _WeekBand(
        color: color,
        height: size,
        corner: part.corners.sm,
        isFirst: isFirst,
        isLast: isLast,
        leftToRight: part.direction == TextDirection.ltr,
      ),
      child: child,
    ),
  );

  // The days of a whole week, in one piece under the pointer and for the focus.
  Widget _week(AntPart part, Widget days, double? size) {
    final c = part.colors;
    final over =
        size != null &&
        (part.isHovered || part.isPressed) &&
        !part.isSelected &&
        !part.isDisabled;
    final face = Positioned.fill(
      child: IgnorePointer(
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerEnd,
          // On a desktop it has the number too.
          widthFactor: size != null && _numbersWeeks ? 8 / 7 : 1,
          child: Align(
            alignment: size == null ? Alignment.topCenter : Alignment.center,
            child: part.surface(
              AntFace(
                fill: c.fillTertiary.withValues(alpha: over ? null : 0),
                radius: size == null ? part.corner(4) : part.corners.sm,
                focusGap: size == null ? -3 : 1,
              ),
              child: SizedBox(height: size ?? 48, width: double.infinity),
            ),
          ),
        ),
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: size == null ? [days, face] : [face, days],
    );
  }

  // The first day of the week with [number] that is shown.
  DateTime? _weekNumbered(int number) {
    final first = _controller.month;
    for (var i = 0; i < widget.months; i++) {
      final month = DateTime(first.year, first.month + i);
      for (final week in _controller.weeksOf(month, _firstWeekday)) {
        final own = rawWeekOf(week.first, firstWeekday: _firstWeekday);
        if (own.number == number) return week.first;
      }
    }
    return null;
  }

  Widget _weekNumber(AntPart part, int number, String label, double size) {
    final c = part.colors;
    final first = widget.unit == RawCalendarUnit.week
        ? _weekNumbered(number)
        : null;
    final day = first == null ? null : _controller.dayOf(first, inMonth: first);
    final chosen = first != null && _isInChosenWeek(first);
    return _banded(
      part,
      color: chosen
          ? c.primary.base
          : day != null && (day.inRange || day.inPreview)
          ? c.primary.bg
          : null,
      isFirst: true,
      isLast: false,
      size: size,
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          style: part.type.base.copyWith(
            height: 1,
            color: chosen ? c.onSolid.withValues(alpha: 0.5) : c.textQuaternary,
          ),
        ),
      ),
    );
  }

  static Widget _phoneWeekNumber(AntPart part, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Center(
      child: Text(
        label,
        maxLines: 1,
        style: part.type.base.copyWith(
          height: 1,
          color: part.colors.textQuaternary,
        ),
      ),
    ),
  );

  Widget _phoneDay(AntPart part, RawCalendarDayDetails day) {
    final c = part.colors;
    final isStart = day.isRangeStart;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    final isWeek = day.unit == RawCalendarUnit.week;
    final chosen =
        (day.inMonth || isWeek) &&
        (day.selected || isStart || isEnd || day.inRange || day.inPreview);
    final off = part.isDisabled || !day.inMonth && !(isWeek && chosen);
    final corner = Radius.circular(part.corner(4));
    final open = day.inRange || day.inPreview;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      // Under the days' own colour, on whole pixels: a week's band is one piece.
      child: CustomPaint(
        painter: _Band(
          color: chosen && open ? c.primary.base : null,
          height: 48,
          fromStart: isStart ? 0.5 : 0,
          toEnd: isEnd ? 0.5 : 1,
          leftToRight: part.direction == TextDirection.ltr,
        ),
        child: part.surface(
          AntFace(
            fill: chosen ? c.primary.base : c.primary.base.withValues(alpha: 0),
            corners: BorderRadiusDirectional.horizontal(
              start: chosen && (isStart || !open) ? corner : Radius.zero,
              end: chosen && (isEnd || !open) ? corner : Radius.zero,
            ).resolve(part.direction),
            focusGap: -3,
          ),
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                day.label,
                maxLines: 1,
                style: part.text(
                  part.type.large.copyWith(fontSize: 18, height: 1),
                  part.ink(
                    off
                        ? c.textQuaternary
                        : chosen
                        ? c.onSolid
                        : day.isToday
                        ? c.primary.base
                        : c.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A month always shows six weeks, so that the panel keeps its height.
class _SixWeeks extends RawCalendarController {
  _SixWeeks({
    required super.firstDate,
    required super.lastDate,
    super.mode,
    super.unit,
    super.selectedDate,
    super.selectedRange,
    super.currentDate,
    super.selectable,
  });

  @override
  List<List<DateTime>> weeksOf(DateTime month, int firstWeekday) {
    final weeks = [...super.weeksOf(month, firstWeekday)];
    while (weeks.length < 6) {
      final last = weeks.last.last;
      weeks.add([
        for (var i = 1; i <= 7; i++)
          DateTime(last.year, last.month, last.day + i),
      ]);
    }
    return weeks;
  }
}

// The band behind the days of a span, or behind days that can't be chosen.
class _Band extends CustomPainter {
  const _Band({
    required this.color,
    required this.height,
    required this.fromStart,
    required this.toEnd,
    required this.leftToRight,
  });

  final Color? color;
  final double height, fromStart, toEnd;
  final bool leftToRight;

  @override
  void paint(Canvas canvas, Size size) {
    final own = color;
    if (own == null) return;
    final left = leftToRight ? fromStart : 1 - toEnd;
    final right = leftToRight ? toEnd : 1 - fromStart;
    canvas.drawRect(
      Rect.fromLTRB(
        left * size.width,
        (size.height - height) / 2,
        right * size.width,
        (size.height + height) / 2,
      ),
      Paint()
        ..color = own
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_Band old) =>
      old.color != color ||
      old.height != height ||
      old.fromStart != fromStart ||
      old.toEnd != toEnd ||
      old.leftToRight != leftToRight;
}

// A piece of the band behind a whole week, with round corners at its ends.
class _WeekBand extends CustomPainter {
  const _WeekBand({
    required this.color,
    required this.height,
    required this.corner,
    required this.isFirst,
    required this.isLast,
    required this.leftToRight,
  });

  final Color? color;
  final double height, corner;
  final bool isFirst, isLast, leftToRight;

  @override
  void paint(Canvas canvas, Size size) {
    final own = color;
    if (own == null) return;
    final left = Radius.circular((leftToRight ? isFirst : isLast) ? corner : 0);
    final right = Radius.circular(
      (leftToRight ? isLast : isFirst) ? corner : 0,
    );
    // Over the edge of the piece before, so that no line shows between them.
    final lap = isFirst ? 0.0 : 1.0;
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        leftToRight ? -lap : 0,
        (size.height - height) / 2,
        leftToRight ? size.width : size.width + lap,
        (size.height + height) / 2,
        topLeft: left,
        bottomLeft: left,
        topRight: right,
        bottomRight: right,
      ),
      Paint()..color = own,
    );
  }

  @override
  bool shouldRepaint(_WeekBand old) =>
      old.color != color ||
      old.height != height ||
      old.corner != corner ||
      old.isFirst != isFirst ||
      old.isLast != isLast ||
      old.leftToRight != leftToRight;
}

// The room round the days. The arrows over them stand out into it, and take
// presses there too.
class _Margin extends Padding {
  const _Margin({
    required this.head,
    required super.padding,
    required Widget super.child,
  });

  // How high the row of the arrows is.
  final double head;

  @override
  RenderPadding createRenderObject(BuildContext context) => _RenderMargin(
    head: head,
    padding: padding,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    super.updateRenderObject(context, renderObject as RenderPadding);
    (renderObject as _RenderMargin).head = head;
  }
}

class _RenderMargin extends RenderPadding {
  _RenderMargin({
    required this.head,
    required super.padding,
    super.textDirection,
  });

  double head;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final box = child;
    if (box == null || position.dy >= head) {
      return super.hitTestChildren(result, position: position);
    }
    final at = position - (box.parentData! as BoxParentData).offset;
    return antHit(
      result,
      box,
      Offset(at.dx.clamp(0, box.size.width - 0.1), at.dy),
    );
  }
}

// The month's name between the arrows, which go by a year and by a month. Over the
// months of a year, and over years, there is one arrow to each side.
class _Head extends StatelessWidget {
  const _Head(this.part, this.header, this.controller, {required this.months});

  final AntPart part;
  final RawCalendarHeaderDetails header;
  final RawCalendarController controller;
  final int months;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final phone = part.isMobile;
    final c = part.colors;
    final showsDays =
        header.unit == RawCalendarUnit.day ||
        header.unit == RawCalendarUnit.week;
    final first = controller.month;
    bool within(int by) {
      final to = DateTime(first.year, first.month + by);
      final low = DateTime(
        controller.firstDate.year,
        controller.firstDate.month,
      );
      return !to.isBefore(low) &&
          !DateTime(
            to.year,
            to.month + months - 1,
          ).isAfter(controller.lastDate);
    }

    Widget arrow(int by) {
      final back = by < 0;
      final single = by.abs() == 1;
      final VoidCallback? go = single
          ? (back ? header.previous : header.next)
          : within(by)
          ? () => controller.turn(by)
          : null;
      return _Arrow(
        back: back,
        twice: !single,
        label: single
            ? (back ? words.previousMonthTooltip : words.nextMonthTooltip)
            : words.formatYear(DateTime(header.month.year + by.sign)),
        onPressed: go,
      );
    }

    Widget turn({required bool back}) => _Arrow(
      back: back,
      twice: true,
      label: back ? header.previousLabel : header.nextLabel,
      onPressed: back ? header.previous : header.next,
    );

    Widget name(Color color) => Text(
      header.label,
      textAlign: TextAlign.center,
      style: phone
          ? part.text(part.type.large.copyWith(fontSize: 18, height: 1), color)
          : part.type.base.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
              height: 1,
            ),
    );
    final zoomOut = header.zoomOut;
    final row = Row(
      children: [
        // Months side by side share their arrows: back over the first, on over
        // the last.
        if (header.index == 0)
          if (showsDays) ...[arrow(-12), arrow(-1)] else turn(back: true),
        Expanded(
          child: zoomOut == null
              ? name(c.text)
              : Center(
                  heightFactor: 1,
                  child: AntReach(
                    child: RawButton(
                      onPressed: zoomOut,
                      mouseCursor: SystemMouseCursors.click,
                      builder: (context, states, _) {
                        final part = AntPart(context, const [], states);
                        return part.surface(
                          AntFace(
                            radius: part.corners.sm,
                            focusGap: phone ? -2 : -4,
                          ),
                          child: Container(
                            constraints: BoxConstraints(
                              minHeight: phone ? 33 : 40,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: part.metrics.xs,
                            ),
                            child: Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: name(
                                part.pick(
                                  c.text,
                                  c.primary.base,
                                  c.primary.active,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
        ),
        if (header.index == months - 1)
          if (showsDays) ...[arrow(1), arrow(12)] else turn(back: false),
      ],
    );
    return phone
        ? Padding(padding: const EdgeInsets.only(top: 4), child: row)
        : Container(
            constraints: const BoxConstraints(minHeight: 41),
            padding: EdgeInsets.symmetric(horizontal: part.metrics.xs),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.split)),
            ),
            child: row,
          );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.back,
    required this.twice,
    required this.label,
    required this.onPressed,
  });

  final bool back, twice;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    mouseCursor: AntPart.cursor(const [], enabled: onPressed != null),
    builder: (context, states, _) {
      final part = AntPart(context, const [], states);
      final c = part.colors;
      if (part.isMobile) {
        return AntPressable(
          minSize: Size.zero,
          child: part.surface(
            AntFace(radius: part.corners.sm, focusGap: -2),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 7),
              child: twice
                  ? CustomPaint(
                      size: const Size.square(22),
                      painter: _Chevrons(
                        color: part.isDisabled
                            ? c.textQuaternary
                            : c.primary.base,
                        left: back == (part.direction == TextDirection.ltr),
                        side: 11,
                        width: 1.4,
                        twice: true,
                      ),
                    )
                  : AntIcon(
                      back ? AntMarks.left : AntMarks.right,
                      size: 22,
                      color: part.isDisabled
                          ? c.textQuaternary
                          : c.primary.base,
                    ),
            ),
          ),
        );
      }
      return AntPressable(
        minSize: Size.zero,
        child: Opacity(
          opacity: part.isDisabled ? 0.25 : 1,
          child: part.surface(
            AntFace(radius: part.corners.sm, focusGap: -4),
            child: CustomPaint(
              painter: _Chevrons(
                color: part.isHovered || part.isPressed
                    ? c.text
                    : c.textTertiary,
                left: back == (part.direction == TextDirection.ltr),
                side: 7,
                width: 1.5,
                twice: twice,
              ),
              size: const Size(22.4, 40),
            ),
          ),
        ),
      );
    },
  );
}

// One corner of a turned square, or two of them.
class _Chevrons extends CustomPainter {
  const _Chevrons({
    required this.color,
    required this.left,
    required this.side,
    required this.width,
    required this.twice,
  });

  final Color color;
  final bool left, twice;
  final double side, width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    // Half the diagonal of the square.
    final arm = (side - width / 2) * 0.7071;
    canvas.translate(size.width / 2, size.height / 2);
    if (!left) canvas.scale(-1, 1);
    void one(double tip) => canvas.drawPath(
      Path()
        ..moveTo(tip + arm, -arm)
        ..lineTo(tip, 0)
        ..lineTo(tip + arm, arm),
      paint,
    );
    final from = -side * 0.7071 + width * 0.7071;
    one(from);
    if (twice) one(from + 4 * 1.4142);
  }

  @override
  bool shouldRepaint(_Chevrons old) =>
      old.color != color ||
      old.left != left ||
      old.twice != twice ||
      old.side != side ||
      old.width != width;
}
