import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'named_ranges.dart';
import 'well.dart';

/// The days from [start] to [end], with both of them.
///
/// {@category Inputs}
@immutable
class AuroraDateRange {
  /// The days from [start] to [end].
  const AuroraDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is AuroraDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'AuroraDateRange($start, $end)';
}

/// A calendar for choosing a day or, with [AuroraCalendar.range], a range of
/// days. With [unit] it is for
/// whole weeks, months, quarters or years.
///
/// With a keyboard, the arrow keys move by a day, and Page Up and Page Down by
/// a month. With [unit]
/// it is for whole weeks, months, quarters or years.
///
/// ```dart
/// AuroraCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraCalendar extends StatefulWidget {
  /// A calendar for one day.
  const AuroraCalendar({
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
       namedRanges = const [],
       onRangeChanged = null,
       months = 1,
       _range = false;

  /// A calendar for a range of days: press the first one and the last one.
  const AuroraCalendar.range({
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
  final AuroraDateRange? selectedRange;

  /// Called with the new range when both ends are chosen; null disables it.
  final ValueChanged<AuroraDateRange>? onRangeChanged;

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

  /// Its style, over [AuroraThemeData.calendarStyle]: the light of the chosen
  /// day, the backgrounds and the numbers.
  final AuroraStyle? style;

  final bool _range;

  @override
  State<AuroraCalendar> createState() => _AuroraCalendarState();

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
        DiagnosticsProperty<AuroraDateRange>(
          'selectedRange',
          selectedRange,
          defaultValue: null,
        ),
      )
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
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _AuroraCalendarState extends State<AuroraCalendar> {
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
  void didUpdateWidget(AuroraCalendar old) {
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
      widget.onRangeChanged?.call(AuroraDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final numbers =
        (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week) &&
        widget.unit.index <= RawCalendarUnit.week.index;
    final calendar = AuroraMonths(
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
        : AuroraNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: AuroraMonths.widthOf(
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
class AuroraMonths extends StatelessWidget {
  /// The months of [controller].
  const AuroraMonths({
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

  /// Its style, over [AuroraThemeData.calendarStyle].
  final AuroraStyle? style;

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
        .scale(15);
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    return (touch ? 44.0 : 36.0) + math.max(0, figures - 17);
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).calendarStyle];
    final part = AuroraPart(context, layers, const {});
    final c = part.colors;
    final text = part.theme.textTheme;
    final day = dayOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widthOf(
          context,
          months: months,
          showWeekNumbers: showWeekNumbers,
        ),
      ),
      child: RawCalendarDatePicker(
        controller: controller,
        months: months,
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        autofocus: autofocus,
        onChanged: onChanged,
        // Where seven days do not fit, a finger still finds each.
        minDayWidth: math.min(day, 44),
        headerBuilder: (context, header) {
          final place = header.index;
          final name = Text(
            header.label,
            style: part.text(text.label, part.ink(c.ink)),
          );
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: switch (header.zoomOut) {
                    final zoomOut? => Align(
                      alignment: AlignmentDirectional.centerStart,
                      heightFactor: 1,
                      child: _NameButton(
                        name: name,
                        style: style,
                        onPressed: zoomOut,
                      ),
                    ),
                    null => Padding(
                      padding: const EdgeInsetsDirectional.only(start: 10),
                      child: name,
                    ),
                  },
                ),
                // Months side by side share one pair of arrows: back over the
                // first, on over the last.
                if (place == 0)
                  AuroraFieldButton(
                    icon: const AuroraIcon(AuroraIcons.chevronStart),
                    semanticLabel: header.previousLabel,
                    onPressed: header.previous,
                  ),
                // A middle one keeps the room of one, so that the weeks stand level.
                if (place > 0 || months == 1)
                  Visibility(
                    visible: place == months - 1,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: AuroraFieldButton(
                      icon: const AuroraIcon(AuroraIcons.chevronEnd),
                      semanticLabel: header.nextLabel,
                      onPressed: header.next,
                    ),
                  ),
              ],
            ),
          );
        },
        weekdayBuilder: (context, weekday, label) => SizedBox(
          height: 28,
          child: Center(
            child: Text(label, style: text.caption.copyWith(color: c.inkMuted)),
          ),
        ),
        weekNumberBuilder: (context, number, label) => SizedBox(
          height: day,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: text.caption.copyWith(color: c.inkMuted),
            ),
          ),
        ),
        weekBuilder: (context, details, states, days) => Stack(
          children: [
            // The whole of a week, for the pointer and the focus.
            Positioned.fill(
              top: 2,
              bottom: 2,
              child: _surface(AuroraPart(context, layers, states)),
            ),
            days,
          ],
        ),
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [for (final month in list) Expanded(child: month)],
        ),
        dayBuilder: (context, details, states) {
          final own = AuroraPart(context, layers, {
            // A week shows as one where the pointer or the focus is.
            if (details.unit != RawCalendarUnit.week) ...states,
            if (!details.enabled) WidgetState.disabled,
          });
          return details.unit.index <= RawCalendarUnit.week.index
              ? _day(own, details, day)
              : _period(own, details, math.max(day, 44));
        },
      ),
    );
  }

  Widget _day(AuroraPart part, RawCalendarDayDetails day, double size) {
    final isWeek = day.unit == RawCalendarUnit.week;
    // A week is drawn as a span from its first day to its last.
    final first = isWeek ? day.isChosen && day.isRowStart : day.isRangeStart;
    final last = isWeek
        ? day.isChosen && day.isRowEnd
        : day.isRangeEnd || day.isPreviewEnd;
    final chosen = isWeek ? first || last : day.isChosen;
    final spans = day.inBand || isWeek && day.isChosen;
    final ink = _ink(part, day, isChosen: chosen);
    final figure = _surface(
      part,
      isChosen: chosen,
      child: Center(child: _words(part, day, ink)),
    );
    return SizedBox(
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (spans)
            Positioned.fill(
              top: 3,
              bottom: 3,
              child: _band(part, first: first, last: last),
            ),
          SizedBox.square(
            dimension: size - 4,
            child: isWeek
                ? figure
                : AuroraPressable(minSize: Size.zero, child: figure),
          ),
          if (day.isToday) _line(ink),
        ],
      ),
    );
  }

  // A month, a quarter or a year, in a row that is [height] high.
  Widget _period(AuroraPart part, RawCalendarDayDetails day, double height) {
    final ink = _ink(part, day, isChosen: day.isChosen);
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
                top: 3,
                bottom: 3,
                child: _band(
                  part,
                  first: day.isRangeStart,
                  last: day.isRangeEnd || day.isPreviewEnd,
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AuroraPressable(
                minSize: Size.zero,
                child: _surface(
                  part,
                  isChosen: day.isChosen,
                  child: Container(
                    width: double.infinity,
                    height: height - 4,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _words(part, day, ink),
                  ),
                ),
              ),
            ),
            if (day.isToday) _line(ink),
          ],
        ),
      ),
    );
  }

  static Color _ink(
    AuroraPart part,
    RawCalendarDayDetails day, {
    required bool isChosen,
  }) {
    final c = part.colors;
    return part.isDisabled
        ? c.inkOff
        : isChosen && part.isPlain
        ? c.onInk
        : day.inMonth
        ? c.ink
        : c.inkFaint;
  }

  static Widget _words(AuroraPart part, RawCalendarDayDetails day, Color ink) =>
      Text(
        day.label,
        maxLines: 1,
        softWrap: false,
        style: part.text(
          part.theme.textTheme.body.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          ink,
        ),
      );

  // The ground of a day, a week or a month: lit where it is chosen, and else
  // only there for the pointer and the focus.
  static Widget _surface(
    AuroraPart part, {
    bool isChosen = false,
    Widget? child,
  }) {
    final c = part.colors;
    final lit = isChosen && !part.isPlain;
    return AuroraSurface(
      states: part.states,
      effects: part.effects,
      face: part.face(
        AuroraFace(
          fill: isChosen
              ? (part.isPlain ? c.ink : c.lit)
              : part.isPressed
              ? c.chosen
              : part.raisedOver,
          hairline: lit ? 0.14 : 0.05,
          radius: 11,
          reach: isChosen ? 1 : 0,
          opacity: isChosen || part.isOver || part.isFocused ? 1 : 0,
          flare: lit
              ? const AuroraFlare(strength: 0.85, width: 0.95, height: 18)
              : null,
        ),
        rim: false,
      ),
      child: child,
    );
  }

  // Today: a short line under its figure.
  static Widget _line(Color ink) => Positioned(
    bottom: 7,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(1),
        ),
        child: const SizedBox(width: 10, height: 1.5),
      ),
    ),
  );

  // A cell's share of the band behind a span, from the [first] to the [last].
  static Widget _band(
    AuroraPart part, {
    required bool first,
    required bool last,
  }) => CustomPaint(
    painter: _BandPainter(
      color: part.colors.chosen,
      left: !(part.direction == TextDirection.ltr ? first : last),
      right: !(part.direction == TextDirection.ltr ? last : first),
    ),
  );
}

// The name of the month, which leads to the months, or of the year, which
// leads to the years.
class _NameButton extends StatelessWidget {
  const _NameButton({
    required this.name,
    required this.style,
    required this.onPressed,
  });

  final Widget name;
  final AuroraStyle? style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    builder: (context, states, _) {
      final part = AuroraPart(context, [
        style,
        AuroraTheme.of(context).calendarStyle,
      ], states);
      return AuroraPressable(
        minSize: Size.square(
          RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30,
        ),
        child: AuroraMonths._surface(
          part,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: name,
          ),
        ),
      );
    },
  );
}

// A day's share of the band behind a span of days. It reaches half a pixel
// into the next day, so that no seam shows between two.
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
      left ? -0.5 : size.width / 2,
      0,
      right ? size.width + 0.5 : size.width / 2,
      size.height,
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color || old.left != left || old.right != right;
}
