import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/device.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'named_ranges.dart';
import 'page.dart';
import 'well.dart';

/// A range of days, from [start] to [end], with both of them.
///
/// {@category Inputs}
@immutable
class WeDateRange {
  /// The days from [start] to [end].
  const WeDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is WeDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'WeDateRange($start, $end)';
}

/// A calendar to choose a day, or with [WeCalendar.range] a range of days. With
/// [unit] it is for whole weeks, months, quarters or years.
///
/// For a field that opens a calendar, use a [WeDatePicker].
///
/// ```dart
/// WeCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class WeCalendar extends StatefulWidget {
  /// A calendar to choose one day.
  const WeCalendar({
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

  /// A calendar to choose a range, with a press on its first day and one on its
  /// last.
  const WeCalendar.range({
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
  final WeDateRange? selectedRange;

  /// Called with the range when both days are selected; null disables it.
  final ValueChanged<WeDateRange>? onRangeChanged;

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

  /// How many months are side by side; where months, quarters or years
  /// are chosen, how many pages of them.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [WeThemeData.calendarStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `borderRadius`, those of a
  /// day, `textStyle`, and `foregroundColor` for the title. Set the colours for
  /// [WidgetState.selected] to change only the selected day.
  final WeStyle? style;

  final bool _range;

  @override
  State<WeCalendar> createState() => _WeCalendarState();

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
        DiagnosticsProperty<WeDateRange>(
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeCalendarState extends State<WeCalendar> {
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
  void didUpdateWidget(WeCalendar old) {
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
      widget.onRangeChanged?.call(WeDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final numbers =
        (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week) &&
        widget.unit.index <= RawCalendarUnit.week.index;
    final calendar = WeMonths(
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
        : WeNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: WeMonths.widthOf(
              context,
              months: widget.months,
              showWeekNumbers: numbers,
            ),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

/// Makes the months in it take all the width there is, as in a sheet.
class WeSpread extends InheritedWidget {
  /// Makes the months in [child] wide.
  const WeSpread({super.key, required super.child});

  /// Whether the months at [context] are wide.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WeSpread>() != null;

  @override
  bool updateShouldNotify(WeSpread oldWidget) => false;
}

/// The months of a [controller].
class WeMonths extends StatelessWidget {
  /// The months of [controller].
  const WeMonths({
    super.key,
    required this.controller,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers = false,
    this.autofocus = false,
    this.onChanged,
    this.style,
  });

  /// The controller with the visible months and the selected days.
  final RawCalendarController controller;

  /// How many months are side by side.
  final int months;

  /// The first day of a week; that of the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it.
  final bool showWeekNumbers;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// Called with the pressed day.
  final ValueChanged<DateTime>? onChanged;

  /// The style of the days, over [WeThemeData.calendarStyle].
  final WeStyle? style;

  static const double _gap = 32;

  /// The largest width of [months].
  static double widthOf(
    BuildContext context, {
    int months = 1,
    bool showWeekNumbers = false,
  }) =>
      months * dayOf(context) * (showWeekNumbers ? 8 : 7) + (months - 1) * _gap;

  /// The width and the height of a day.
  static double dayOf(BuildContext context) =>
      (WeTheme.of(context).device == WeDevice.desktop ? 36 : 44) +
      // Seven days have to fit a phone, so past 130 % the figures stay as they
      // are.
      math.max(
        0,
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(17) -
            20,
      );

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final layers = [style, WeTheme.of(context).calendarStyle];
    final part = WePart(context, layers, const {});
    final c = part.colors;
    final text = part.type;
    final words = RawWidgetsLocalizations.of(context);
    final day = dayOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: WeSpread.of(context) || weIsPhone(context)
            ? double.infinity
            : widthOf(
                context,
                months: months,
                showWeekNumbers: showWeekNumbers,
              ),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final reach = math.min(day, 44.0);
          final column =
              (box.maxWidth - (months - 1) * _gap) /
              ((showWeekNumbers ? 8 : 7) * months);
          // What a finger's room is wider than the day's own column.
          final over = math.max(0.0, (reach - column) / 2);
          final ground = Color.alphaBlend(c.fill, WeGround.colorOf(context));
          return RawCalendarDatePicker(
            controller: controller,
            months: months,
            firstWeekday: firstWeekday,
            showWeekNumbers: showWeekNumbers,
            autofocus: autofocus,
            onChanged: onChanged,
            // A week is chosen whole, also where it is in two months.
            showOutsideDays: controller.unit == RawCalendarUnit.week,
            // Where seven days do not fit, a finger still finds each.
            minDayWidth: reach,
            headerBuilder: (context, header) {
              final place = header.index;
              final name = Text(
                header.label,
                textAlign: TextAlign.center,
                style: part.text(text.title, part.ink(c.ink)),
              );
              return ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: part.isDesktop ? 40 : 48,
                ),
                // Months side by side share one pair of arrows, each over the
                // middle of a column of days: back over the first month, on over
                // the last.
                child: Row(
                  children: [
                    Expanded(
                      child: place > 0
                          ? const SizedBox()
                          : Center(
                              child: WeFieldButton(
                                icon: const WeIcon(WeIcons.chevronStart),
                                semanticLabel: header.previousLabel,
                                onPressed: header.previous,
                              ),
                            ),
                    ),
                    Expanded(
                      flex: 5,
                      child: switch (header.zoomOut) {
                        final zoomOut? => Center(
                          heightFactor: 1,
                          child: _NameButton(
                            name: name,
                            style: style,
                            onPressed: zoomOut,
                          ),
                        ),
                        null => name,
                      },
                    ),
                    Expanded(
                      child: place < months - 1
                          ? const SizedBox()
                          : Center(
                              child: WeFieldButton(
                                icon: const WeIcon(WeIcons.arrow),
                                semanticLabel: header.nextLabel,
                                onPressed: header.next,
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
            weekdayBuilder: (context, weekday, label) => SizedBox(
              height: 24,
              child: Center(
                child: Text(
                  words.formatNarrowWeekday(weekday),
                  style: text.caption.copyWith(color: c.inkMuted),
                ),
              ),
            ),
            weekNumberBuilder: (context, number, label) => SizedBox(
              height: day + 4,
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  style: text.caption.copyWith(color: c.inkMuted),
                ),
              ),
            ),
            weekBuilder: (context, week, states, days) =>
                _week(WePart(context, layers, states), week, days, ground),
            monthsBuilder: (context, list) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [for (final month in list) Expanded(child: month)],
            ),
            dayBuilder: (context, details, states) {
              final own = WePart(context, layers, {
                ...states,
                if (!details.enabled) WidgetState.disabled,
              });
              return switch (details.unit) {
                RawCalendarUnit.day => _day(ground, own, details, day, over),
                RawCalendarUnit.week => SizedBox(
                  height: day + 4,
                  child: _figure(own, details, isChosen: details.isChosen),
                ),
                _ => _period(ground, own, details, day),
              };
            },
          );
        },
      ),
    );
  }

  Widget _day(
    Color ground,
    WePart part,
    RawCalendarDayDetails day,
    double size,
    double over,
  ) => Padding(
    padding: EdgeInsets.symmetric(horizontal: over, vertical: 2),
    child: SizedBox(
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (day.inBand) Positioned.fill(child: _block(ground, part, day)),
          Positioned.fill(
            child: WePressable(
              minSize: Size.zero,
              child: _surface(
                part,
                isChosen: day.isChosen,
                child: _figure(part, day, isChosen: day.isChosen),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // A month, a quarter or a year.
  Widget _period(
    Color ground,
    WePart part,
    RawCalendarDayDetails day,
    double size,
  ) => Center(
    // Where the page is as high as that of the days, it keeps its own height.
    heightFactor: 1,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (day.inBand) Positioned.fill(child: _block(ground, part, day)),
          WePressable(
            minSize: Size.zero,
            child: _surface(
              part,
              isChosen: day.isChosen,
              child: Container(
                width: double.infinity,
                height: size,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _figure(part, day, isChosen: day.isChosen),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // The whole of a week, with its ground and for the pointer and the focus.
  Widget _week(
    WePart part,
    RawCalendarDayDetails week,
    Widget days,
    Color ground,
  ) => Stack(
    children: [
      Positioned.fill(
        top: 2,
        bottom: 2,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: week.inBand && !week.isChosen ? ground : null,
            borderRadius: BorderRadius.circular(part.corners.control),
          ),
          child: _surface(part, isChosen: week.isChosen),
        ),
      ),
      days,
    ],
  );

  static Widget _surface(
    WePart part, {
    required bool isChosen,
    Widget? child,
  }) => WeSurface(
    face: part.face(
      WeFace(
        fill: isChosen ? part.colors.accent : const Color(0x00000000),
        veil: isChosen ? part.mask : part.veil,
        radius: part.corners.control,
        focusGap: isChosen ? 2 : -2,
      ),
      rim: false,
    ),
    child: child,
  );

  // A cell's share of the block behind a span, which is one of its own in each
  // row.
  static Widget _block(Color ground, WePart part, RawCalendarDayDetails day) {
    final begins = day.isRangeStart || day.isRowStart;
    final ends = day.isRangeEnd || day.isPreviewEnd || day.isRowEnd;
    return CustomPaint(
      painter: _BlockPainter(
        color: ground,
        radius: part.corners.control,
        left: part.direction == TextDirection.ltr ? begins : ends,
        right: part.direction == TextDirection.ltr ? ends : begins,
      ),
    );
  }

  // The number or the name of [day], with a dot under today's.
  static Widget _figure(
    WePart part,
    RawCalendarDayDetails day, {
    required bool isChosen,
  }) {
    final c = part.colors;
    final ink = part.isDisabled
        ? c.inkOff
        : isChosen
        ? c.onAccent
        : day.inMonth
        ? c.ink
        : c.inkMuted;
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          day.label,
          maxLines: 1,
          softWrap: false,
          style: part.text(
            part.type.body.copyWith(
              fontWeight: isChosen ? FontWeight.w500 : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            ink,
          ),
        ),
        if (day.isToday)
          Positioned(
            bottom: part.isDesktop ? 3 : 6,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ink.withValues(alpha: ink.a / 2),
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(dimension: 4),
            ),
          ),
      ],
    );
  }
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
  final WeStyle? style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    builder: (context, states, _) => WePressable(
      child: WeMonths._surface(
        WePart(context, [style, WeTheme.of(context).calendarStyle], states),
        isChosen: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: name,
        ),
      ),
    ),
  );
}

// A day's share of the block behind a span of days. It reaches half a pixel
// into the next day, so that no seam shows between two.
class _BlockPainter extends CustomPainter {
  const _BlockPainter({
    required this.color,
    required this.radius,
    required this.left,
    required this.right,
  });

  final Color color;
  final double radius;

  // Whether the block ends at that side.
  final bool left, right;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromLTRBAndCorners(
      left ? 0 : -0.5,
      0,
      right ? size.width : size.width + 0.5,
      size.height,
      topLeft: Radius.circular(left ? radius : 0),
      bottomLeft: Radius.circular(left ? radius : 0),
      topRight: Radius.circular(right ? radius : 0),
      bottomRight: Radius.circular(right ? radius : 0),
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_BlockPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.left != left ||
      old.right != right;
}
