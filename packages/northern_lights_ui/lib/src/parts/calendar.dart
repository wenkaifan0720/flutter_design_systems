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

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// A calendar for choosing a day or, with [AuroraCalendar.range], a range of
/// days.
///
/// With a keyboard, the arrow keys move by a day, and Page Up and Page Down by
/// a month.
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
    this.currentDate,
    this.selectableDayPredicate,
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
    this.currentDate,
    this.selectableDayPredicate,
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
      widget.onRangeChanged?.call(AuroraDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final calendar = AuroraMonths(
      controller: _controller,
      months: widget.months,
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
            width: AuroraMonths.widthOf(context, months: widget.months),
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
    this.autofocus = false,
    this.onChanged,
    this.style,
  });

  /// What is shown and chosen.
  final RawCalendarController controller;

  /// How many are beside each other.
  final int months;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// Called with the day that is pressed.
  final ValueChanged<DateTime>? onChanged;

  /// Its style, over [AuroraThemeData.calendarStyle].
  final AuroraStyle? style;

  static const double _gap = 24;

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
        .scale(15);
    final touch = auroraForFingers(context);
    return (touch ? 44.0 : 36.0) + math.max(0, figures - 17);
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

  Widget _build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).calendarStyle];
    final part = AuroraPart(context, layers, const {});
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
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 10),
                    child: Text(
                      header.label,
                      style: part.text(text.label, part.ink(c.ink)),
                    ),
                  ),
                ),
                // Months side by side share one pair of arrows: back over the
                // first, on over the last.
                if (place <= 0)
                  AuroraFieldButton(
                    icon: const AuroraIcon(AuroraIcons.chevronStart),
                    semanticLabel: words.previousMonthTooltip,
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
                      semanticLabel: words.nextMonthTooltip,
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
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [for (final month in list) Expanded(child: month)],
        ),
        dayBuilder: (context, details, states) => _day(
          AuroraPart(context, layers, {
            ...states,
            if (!details.enabled) WidgetState.disabled,
          }),
          details,
          day,
        ),
      ),
    );
  }

  Widget _day(AuroraPart part, RawCalendarDayDetails day, double size) {
    final c = part.colors;
    final chosen =
        day.selected || day.isRangeStart || day.isRangeEnd || day.isPreviewEnd;
    final whole = switch (controller.selectedRange) {
      RawDateRange(:final start, :final end?) => start != end,
      _ => false,
    };
    final before = (day.inRange || day.inPreview) && !day.isRangeStart;
    final after =
        (day.inRange || day.inPreview) &&
        !day.isRangeEnd &&
        !day.isPreviewEnd &&
        (whole || day.inPreview || !day.isRangeStart);
    final lit = chosen && !part.isPlain;
    final ink = part.isDisabled
        ? c.inkOff
        : chosen && part.isPlain
        ? c.onInk
        : day.inMonth
        ? c.ink
        : c.inkFaint;
    final face = AuroraFace(
      fill: chosen
          ? (part.isPlain ? c.ink : c.lit)
          : part.isPressed
          ? c.chosen
          : part.raisedOver,
      hairline: lit ? 0.14 : 0.05,
      radius: 11,
      reach: chosen ? 1 : 0,
      opacity: chosen || part.isOver || part.isFocused ? 1 : 0,
      flare: lit
          ? const AuroraFlare(strength: 0.85, width: 0.95, height: 18)
          : null,
    );
    return SizedBox(
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (before || after)
            Positioned.fill(
              top: 3,
              bottom: 3,
              child: CustomPaint(
                painter: _BandPainter(
                  color: c.chosen,
                  left: part.direction == TextDirection.ltr ? before : after,
                  right: part.direction == TextDirection.ltr ? after : before,
                ),
              ),
            ),
          SizedBox.square(
            dimension: size - 4,
            child: AuroraPressable(
              minSize: Size.zero,
              child: AuroraSurface(
                states: part.states,
                effects: part.effects,
                face: part.face(face, rim: false),
                child: Center(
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
              ),
            ),
          ),
          // Today: a short line under its figure.
          if (day.isToday)
            Positioned(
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
            ),
        ],
      ),
    );
  }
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
