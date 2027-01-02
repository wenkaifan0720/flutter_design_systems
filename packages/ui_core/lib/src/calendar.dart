/// A calendar in which the user selects a day, several days or a range of days,
/// or whole weeks, months, quarters or years.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/announce.dart';
import 'internal/browser_menu.dart';
import 'internal/dates.dart';
import 'internal/focus_held_for.dart';
import 'internal/focus_semantics.dart';
import 'internal/key_owner.dart';
import 'internal/month_turn.dart';
import 'internal/period_cells.dart';
import 'internal/period_names.dart';
import 'internal/semantics_proxy.dart';
import 'localizations.dart';
import 'period_words.dart';
import 'pressable.dart';
import 'range_words.dart';
import 'roving_focus.dart';
import 'tap_target.dart';

DateTime _addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

DateTime? _earliest(Iterable<DateTime> days) =>
    days.isEmpty ? null : days.reduce((a, b) => a.isBefore(b) ? a : b);

DateTime _addMonths(DateTime d, int months) {
  final first = DateTime(d.year, d.month + months);
  final last = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, d.day > last ? last : d.day);
}

bool _sameDay(DateTime? a, DateTime? b) =>
    a != null &&
    b != null &&
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day;

/// A range of days from [start] to [end], both included. [end] is null while
/// the user has selected only the start.
///
/// {@category Forms & fields}
@immutable
class RawDateRange {
  /// A range from [start] to [end].
  RawDateRange(DateTime start, [DateTime? end])
    : start = dateOnly(start),
      end = end == null ? null : dateOnly(end);

  /// The first day.
  final DateTime start;

  /// The last day; null while only the start is selected.
  final DateTime? end;

  /// Whether both ends are selected.
  bool get isComplete => end != null;

  /// Whether [day] is in the range. Without an [end], only [start] is.
  bool contains(DateTime day) {
    final d = dateOnly(day);
    final e = end ?? start;
    return !d.isBefore(start) && !d.isAfter(e);
  }

  /// The number of days.
  int get dayCount {
    final e = end ?? start;
    return DateTime.utc(
          e.year,
          e.month,
          e.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
        1;
  }

  @override
  bool operator ==(Object other) =>
      other is RawDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'RawDateRange($start, $end)';
}

/// A range of days with a name, such as "Last 7 days", for
/// [RawNamedDateRanges].
///
/// The days are counted from [RawCalendarController.currentDate]. Without a
/// [label] it has the name it has in a `RawFilter`, in the app's language.
///
/// ```dart
/// final ranges = [
///   const RawNamedDateRange.today(),
///   RawNamedDateRange.lastDays(7),
///   const RawNamedDateRange.thisMonth(),
///   RawNamedDateRange(
///     'Since the launch',
///     (today, firstWeekday) => RawDateRange(DateTime(2026, 3, 2), today),
///   ),
/// ];
/// ```
///
/// {@category Forms & fields}
@immutable
class RawNamedDateRange {
  /// A range named [label], with the days that [rangeOf] returns.
  const RawNamedDateRange(this.label, this.rangeOf) : _name = '', _count = 0;

  /// Today.
  const RawNamedDateRange.today([this.label = ''])
    : rangeOf = _today,
      _name = 'today',
      _count = 0;

  /// Yesterday.
  const RawNamedDateRange.yesterday([this.label = ''])
    : rangeOf = _yesterday,
      _name = 'yesterday',
      _count = 0;

  /// The last [days] days, including today.
  RawNamedDateRange.lastDays(int days, [this.label = ''])
    : assert(days > 0),
      rangeOf = ((today, _) => RawDateRange(_addDays(today, 1 - days), today)),
      _name = 'lastDays',
      _count = days;

  /// This whole week.
  const RawNamedDateRange.thisWeek([this.label = ''])
    : rangeOf = _thisWeek,
      _name = 'thisWeek',
      _count = 0;

  /// The whole week before this one.
  const RawNamedDateRange.lastWeek([this.label = ''])
    : rangeOf = _lastWeek,
      _name = 'lastWeek',
      _count = 0;

  /// This whole month.
  const RawNamedDateRange.thisMonth([this.label = ''])
    : rangeOf = _thisMonth,
      _name = 'thisMonth',
      _count = 0;

  /// The whole month before this one.
  const RawNamedDateRange.lastMonth([this.label = ''])
    : rangeOf = _lastMonth,
      _name = 'lastMonth',
      _count = 0;

  /// This whole quarter, such as January to March.
  const RawNamedDateRange.thisQuarter([this.label = ''])
    : rangeOf = _thisQuarter,
      _name = 'thisQuarter',
      _count = 0;

  /// The whole quarter before this one.
  const RawNamedDateRange.lastQuarter([this.label = ''])
    : rangeOf = _lastQuarter,
      _name = 'lastQuarter',
      _count = 0;

  /// This whole year.
  const RawNamedDateRange.thisYear([this.label = ''])
    : rangeOf = _thisYear,
      _name = 'thisYear',
      _count = 0;

  /// The whole year before this one.
  const RawNamedDateRange.lastYear([this.label = ''])
    : rangeOf = _lastYear,
      _name = 'lastYear',
      _count = 0;

  /// The name. Empty for the one in the app's language, such as "Last month",
  /// which [RawNamedDateRangeDetails.label] has.
  final String label;

  // What period_texts.dart calls it, and how many days.
  final String _name;
  final int _count;

  String _labelIn(BuildContext context) {
    if (label.isNotEmpty || _name.isEmpty) return label;
    final names = PeriodNames.of(context);
    return _count > 0
        ? names.titleOf(names.counted(_name, _count))
        : names.titled(_name);
  }

  /// Returns the days, from today and the first day of the week
  /// ([DateTime.monday] to [DateTime.sunday]).
  ///
  /// Days outside the calendar's limits are left out: when today is its last
  /// day, "This month" ends today.
  final RawDateRange Function(DateTime today, int firstWeekday) rangeOf;

  static RawDateRange _today(DateTime today, int _) =>
      RawDateRange(today, today);

  static RawDateRange _yesterday(DateTime today, int _) {
    final day = _addDays(today, -1);
    return RawDateRange(day, day);
  }

  static RawDateRange _week(DateTime day, int firstWeekday) {
    final first = _addDays(day, -((day.weekday - firstWeekday) % 7));
    return RawDateRange(first, _addDays(first, 6));
  }

  static RawDateRange _thisWeek(DateTime today, int firstWeekday) =>
      _week(today, firstWeekday);

  static RawDateRange _lastWeek(DateTime today, int firstWeekday) =>
      _week(_addDays(today, -7), firstWeekday);

  // The [count] months from [month] of [year] on; day 0 is the last of the
  // month before.
  static RawDateRange _months(int year, int month, int count) =>
      RawDateRange(DateTime(year, month), DateTime(year, month + count, 0));

  static int _quarterOf(DateTime day) => (day.month - 1) ~/ 3 * 3 + 1;

  static RawDateRange _thisMonth(DateTime today, int _) =>
      _months(today.year, today.month, 1);

  static RawDateRange _lastMonth(DateTime today, int _) =>
      _months(today.year, today.month - 1, 1);

  static RawDateRange _thisQuarter(DateTime today, int _) =>
      _months(today.year, _quarterOf(today), 3);

  static RawDateRange _lastQuarter(DateTime today, int _) =>
      _months(today.year, _quarterOf(today) - 3, 3);

  static RawDateRange _thisYear(DateTime today, int _) =>
      _months(today.year, 1, 12);

  static RawDateRange _lastYear(DateTime today, int _) =>
      _months(today.year - 1, 1, 12);
}

/// What [RawNamedDateRanges.rangeBuilder] gets to build the button of a range.
///
/// {@category Forms & fields}
@immutable
class RawNamedDateRangeDetails {
  /// Made by [RawNamedDateRanges].
  const RawNamedDateRangeDetails({
    required this.label,
    required this.range,
    required this.selected,
    required this.onPressed,
    required this.focusNode,
  });

  /// The name of the range.
  final String label;

  /// The days that a press selects; null when they can't be selected, and the
  /// button is disabled. In a calendar of months that is a range that doesn't end
  /// with a month, such as the last 7 days.
  final RawDateRange? range;

  /// Whether it is the selected range, also when its days were selected in the
  /// calendar.
  final bool selected;

  /// Selects the range; null when it is disabled.
  final VoidCallback? onPressed;

  /// The focus node for the button, which the arrow keys need.
  final FocusNode focusNode;
}

/// Builds the button of a range. Give it [RawNamedDateRangeDetails.onPressed]
/// and [RawNamedDateRangeDetails.focusNode], and tell a screen reader whether
/// it is selected.
///
/// {@category Forms & fields}
typedef RawNamedDateRangeBuilder = Widget Function(
  BuildContext context,
  RawNamedDateRangeDetails range,
);

/// Buttons for ranges with a name, such as "Last 7 days", beside a
/// [RawCalendarDatePicker] with the same [controller].
///
/// A press selects the range in the calendar. The [controller] must have
/// [RawCalendarMode.range].
///
/// ```dart
/// Row(
///   crossAxisAlignment: CrossAxisAlignment.start,
///   children: [
///     RawNamedDateRanges(
///       controller: calendar,
///       ranges: const [
///         RawNamedDateRange.today(),
///         RawNamedDateRange.thisMonth(),
///       ],
///     ),
///     Expanded(
///       child: RawCalendarDatePicker(
///         controller: calendar,
///         dayBuilder: (context, day, states) => Text(day.label),
///       ),
///     ),
///   ],
/// )
/// ```
///
/// {@category Forms & fields}
class RawNamedDateRanges extends StatefulWidget {
  /// Buttons for the [ranges].
  const RawNamedDateRanges({
    super.key,
    required this.controller,
    required this.ranges,
    this.onChanged,
    this.months = 1,
    this.firstWeekday,
    this.dayLabel,
    this.mouseCursor,
    this.rangeBuilder,
    this.direction = Axis.vertical,
    this.spacing = 0,
    this.layoutBuilder,
  });

  /// The calendar's controller, with [RawCalendarMode.range].
  final RawCalendarController controller;

  /// The ranges, in order.
  final List<RawNamedDateRange> ranges;

  /// Called with the range that was pressed, after [controller] has taken it.
  final ValueChanged<RawDateRange>? onChanged;

  /// How many months the calendar shows ([RawCalendarDatePicker.months]).
  final int months;

  /// The first day of the week, as in the calendar: [DateTime.monday] to
  /// [DateTime.sunday]. Null uses [RawWidgetsLocalizations.firstDayOfWeek].
  final int? firstWeekday;

  /// The name of a day for a screen reader; null uses
  /// [RawWidgetsLocalizations.formatFullDate].
  final String Function(DateTime day)? dayLabel;

  /// The mouse cursor over a button; null uses [RawButton]'s.
  final MouseCursor? mouseCursor;

  /// Builds the button of a range; null shows only its name.
  final RawNamedDateRangeBuilder? rangeBuilder;

  /// Whether the buttons stand in a column, each as wide as the widest, or in a
  /// row that scrolls.
  final Axis direction;

  /// The space between two buttons.
  final double spacing;

  /// Lays out the buttons, in place of [direction] and [spacing].
  final Widget Function(BuildContext context, List<Widget> ranges)?
  layoutBuilder;

  @override
  State<RawNamedDateRanges> createState() => _RawNamedDateRangesState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>('controller', controller),
      )
      ..add(
        IterableProperty<String>('ranges', [
          for (final range in ranges) range.label,
        ]),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(DateTime day)>.has(
          'dayLabel',
          dayLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<RawNamedDateRangeBuilder>.has(
          'rangeBuilder',
          rangeBuilder,
        ),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Widget> ranges)
        >.has('layoutBuilder', layoutBuilder),
      );
  }
}

class _RawNamedDateRangesState extends State<RawNamedDateRanges> {
  final List<FocusNode> _nodes = [];

  // The one last pressed: marked where another has the same days.
  int? _pressed;

  // The place of the one marked; -1 for none, null before the first build.
  int? _marked;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(RawNamedDateRanges oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  void _press(int index, RawDateRange range) {
    _pressed = index;
    widget.controller.selectRange(range, months: widget.months);
    widget.onChanged?.call(range);
  }

  // Shows the one marked in a row that scrolls: in the middle of it at first,
  // and later no further than it needs. What is round the row stays.
  void _marks(int index) {
    final first = _marked == null;
    if (index == _marked) return;
    _marked = index;
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || index >= _nodes.length) return;
      final button = _nodes[index].context;
      final row = button == null ? null : Scrollable.maybeOf(button);
      if (row == null || row == Scrollable.maybeOf(context)) return;
      final box = button!.findRenderObject();
      if (box == null) return;
      if (first) {
        row.position.ensureVisible(box, alignment: .5).ignore();
        return;
      }
      for (final policy in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        row.position.ensureVisible(box, alignmentPolicy: policy).ignore();
      }
    });
  }

  Widget _layout(BuildContext context, List<Widget> items) {
    if (widget.direction == Axis.vertical) {
      return IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: widget.spacing,
          children: items,
        ),
      );
    }
    // No scrollbar lies over the row, so a mouse drags it too.
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: _RunsOut(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(spacing: widget.spacing, children: items),
        ),
      ),
    );
  }

  Widget _button(BuildContext context, RawNamedDateRangeDetails range) =>
      RawButton(
        focusNode: range.focusNode,
        onPressed: range.onPressed,
        mouseCursor: widget.mouseCursor,
        selected: range.selected,
        semanticSelected: range.selected,
        builder: (context, states, _) => Text(range.label),
      );

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final ranges = widget.ranges;
    while (_nodes.length < ranges.length) {
      _nodes.add(FocusNode(debugLabel: 'RawNamedDateRange'));
    }
    final c = widget.controller;
    final firstWeekday = widget.firstWeekday ?? words.firstDayOfWeek;
    c._startWeeksOn(firstWeekday);
    final offered = [
      for (final range in ranges)
        switch (range.rangeOf(c.currentDate, firstWeekday)) {
          final days when c._isWhole(days) => c._offered(days),
          _ => null,
        },
    ];
    final value = c.selectedRange;
    final pressed = _pressed;
    final marked = value == null
        ? -1
        : pressed != null &&
              pressed < offered.length &&
              offered[pressed] == value
        ? pressed
        : offered.indexOf(value);
    _marks(marked);
    final dayLabel = widget.dayLabel ?? words.formatFullDate;
    Widget item(int i) {
      final range = offered[i];
      final node = _nodes[i];
      final label = ranges[i]._labelIn(context);
      final details = RawNamedDateRangeDetails(
        label: label,
        range: range,
        selected: i == marked,
        onPressed: range == null ? null : () => _press(i, range),
        focusNode: node,
      );
      return RawRovingFocusItem(
        focusNode: node,
        enabled: range != null,
        selected: i == marked,
        order: i,
        // The days join what the button says.
        child: MergeSemantics(
          child: Semantics(
            hint: range == null
                ? null
                : range.start == range.end
                ? dayLabel(range.start)
                : words.chartRangeLabel(
                    dayLabel(range.start),
                    dayLabel(range.end!),
                  ),
            child:
                widget.rangeBuilder?.call(context, details) ??
                _button(context, details),
          ),
        ),
      );
    }

    final items = [for (var i = 0; i < ranges.length; i++) item(i)];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: words.dateRangePickerHelpText,
      child: RawRovingFocusGroup(
        child:
            widget.layoutBuilder?.call(context, items) ??
            _layout(context, items),
      ),
    );
  }
}

// Cuts a row that scrolls where the padding round it ends: it runs out to the
// edge of the screen, the card or the panel it stands on. Without padding it is
// cut a little outside, so that a focus ring round a button there is whole.
class _RunsOut extends SingleChildRenderObjectWidget {
  const _RunsOut({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRunsOut();
}

class _RenderRunsOut extends RenderProxyBox {
  static const double _ring = 5;

  Rect get _cut {
    final (left, right) = _padding();
    // Nothing scrolls out over and under it: a shadow there is whole.
    return Rect.fromLTRB(
      -math.max(left, _ring),
      -size.height,
      size.width + math.max(right, _ring),
      2 * size.height,
    );
  }

  // The nearest padding on each side, where the row reaches up to it, less the
  // lines of a decoration round it: a frame stays whole.
  (double, double) _padding() {
    double? left, right;
    var outer = 0.0;
    RenderObject inner = this;
    for (var box = parent; box != null; inner = box, box = box.parent) {
      if (left != null && right != null) {
        if (box is! RenderBox) continue;
        if ((box.size.width - outer).abs() > 0.5) break;
        if (box case RenderDecoratedBox(
          :final decoration,
          :final configuration,
        )) {
          final lines = decoration.padding.resolve(configuration.textDirection);
          left = math.max(0, left - lines.left);
          right = math.max(0, right - lines.right);
        }
        continue;
      }
      final (padding, width) = switch (box) {
        RenderPadding(:final child?) => (
          box.padding.resolve(box.textDirection),
          child.size.width,
        ),
        RenderSliverPadding(:final child?, :final resolvedPadding?)
            when box.constraints.axis == Axis.vertical =>
          (resolvedPadding, child.constraints.crossAxisExtent),
        _ => (EdgeInsets.zero, 0.0),
      };
      if (padding.horizontal == 0) continue;
      outer = width + padding.horizontal;
      final row = MatrixUtils.transformRect(
        getTransformTo(inner),
        Offset.zero & size,
      );
      if (padding.left > 0) left ??= row.left.abs() < 0.5 ? padding.left : 0;
      if (padding.right > 0) {
        right ??= (row.right - width).abs() < 0.5 ? padding.right : 0;
      }
    }
    return (left ?? 0, right ?? 0);
  }

  @override
  Rect describeApproximatePaintClip(RenderObject child) => _cut;

  @override
  void paint(PaintingContext context, Offset offset) {
    layer = context.pushClipRect(
      needsCompositing,
      offset,
      _cut,
      super.paint,
      oldLayer: layer as ClipRectLayer?,
    );
  }
}

/// What the user can select in a calendar.
///
/// {@category Forms & fields}
enum RawCalendarMode {
  /// One day.
  single,

  /// A range: the first press sets the start, the second the end.
  range,

  /// Several days: a press adds or removes one.
  multiple,
}

/// What a press in a calendar selects, and with it what the calendar shows.
///
/// {@category Forms & fields}
enum RawCalendarUnit {
  /// A day. The calendar shows a month.
  day,

  /// A whole week. The calendar shows a month.
  week,

  /// A month. The calendar shows a year.
  month,

  /// A quarter, such as January to March. The calendar shows a year.
  quarter,

  /// A year. The calendar shows twelve.
  year;

  // How many months a page of the calendar has.
  int get _pageMonths => switch (this) {
    RawCalendarUnit.day || RawCalendarUnit.week => 1,
    RawCalendarUnit.month || RawCalendarUnit.quarter => 12,
    RawCalendarUnit.year => 144,
  };

  // Whether a page has the days of a month.
  bool get _showsDays => _pageMonths == 1;

  DateTime _add(DateTime date, int count) => switch (this) {
    RawCalendarUnit.day => _addDays(date, count),
    RawCalendarUnit.week => _addDays(date, 7 * count),
    RawCalendarUnit.month => _addMonths(date, count),
    RawCalendarUnit.quarter => _addMonths(date, 3 * count),
    RawCalendarUnit.year => _addMonths(date, 12 * count),
  };

  // The first day of the one that [date] is in.
  DateTime _startOf(DateTime date, int firstWeekday) => switch (this) {
    RawCalendarUnit.day => dateOnly(date),
    RawCalendarUnit.week => _addDays(
      dateOnly(date),
      -((date.weekday - firstWeekday) % 7),
    ),
    RawCalendarUnit.month => _monthOf(date),
    RawCalendarUnit.quarter => DateTime(
      date.year,
      (date.month - 1) ~/ 3 * 3 + 1,
    ),
    RawCalendarUnit.year => DateTime(date.year),
  };

  // The first day of the page that [date] is on.
  DateTime _pageOf(DateTime date) => switch (this) {
    RawCalendarUnit.day || RawCalendarUnit.week => _monthOf(date),
    RawCalendarUnit.month || RawCalendarUnit.quarter => DateTime(date.year),
    RawCalendarUnit.year => DateTime(date.year - date.year % 12),
  };
}

/// The number of the week that [day] is in, and the year it is counted in.
///
/// Weeks that begin on Monday are counted as in ISO 8601: the first has at least
/// four days of the new year, so that 1 January 2027 is in week 53 of 2026. Of
/// weeks that begin on another day, the first has 1 January in it.
///
/// ```dart
/// final (:year, :number) = rawWeekOf(DateTime(2026, 11, 16)); // 2026, 47
/// ```
///
/// {@category Forms & fields}
({int year, int number}) rawWeekOf(
  DateTime day, {
  int firstWeekday = DateTime.monday,
}) {
  final start = RawCalendarUnit.week._startOf(day, firstWeekday);
  // The week belongs to the year of its Thursday, or of its last day.
  final counted = _addDays(start, firstWeekday == DateTime.monday ? 3 : 6);
  final days = DateTime.utc(
    counted.year,
    counted.month,
    counted.day,
  ).difference(DateTime.utc(counted.year)).inDays;
  return (year: counted.year, number: days ~/ 7 + 1);
}

/// Holds what a calendar shows and what is selected in it. You create it and
/// dispose it.
///
/// ```dart
/// RawCalendarController(firstDate: DateTime(2026), lastDate: DateTime(2030))
/// ```
///
/// With another [unit] the user selects whole weeks, months, quarters or years. A
/// month is then the [DateTime] of its first day, and a range of months runs from
/// the first day of the first to the last day of the last.
///
/// {@category Forms & fields}
class RawCalendarController extends ChangeNotifier {
  /// A calendar from [firstDate] to [lastDate]. It opens on `initialMonth`, or
  /// else on the month of the selection or of [currentDate].
  ///
  /// With [RawCalendarMode.range] and several months, where nothing is selected, the
  /// month of [currentDate] is the last one when more days can be selected before
  /// it than after it, as for a report. Otherwise it is the first one.
  RawCalendarController({
    required DateTime firstDate,
    required DateTime lastDate,
    this.unit = RawCalendarUnit.day,
    this.mode = RawCalendarMode.single,
    DateTime? initialMonth,
    DateTime? selectedDate,
    RawDateRange? selectedRange,
    Iterable<DateTime> selectedDates = const [],
    this.selectable,
    DateTime? currentDate,
  }) : firstDate = dateOnly(firstDate),
       lastDate = dateOnly(lastDate),
       currentDate = dateOnly(currentDate ?? DateTime.now()),
       _selected = selectedDate == null ? null : dateOnly(selectedDate),
       _range = selectedRange,
       _days = {for (final d in selectedDates) dateOnly(d)} {
    assert(!this.lastDate.isBefore(this.firstDate));
    final start =
        initialMonth ??
        _selected ??
        _range?.start ??
        _earliest(_days) ??
        this.currentDate;
    _focused = _clamp(dateOnly(start));
    _month = unit._pageOf(_focused);
    if (mode == RawCalendarMode.range &&
        initialMonth == null &&
        _range == null) {
      _opening = _month;
    }
  }

  /// The first day that can be selected. A month can be selected when one of its
  /// days can.
  final DateTime firstDate;

  /// The last day that can be selected.
  final DateTime lastDate;

  /// Whether a press selects a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// What the user can select.
  final RawCalendarMode mode;

  /// Which days can be selected, within the limits; null allows all. With another
  /// [unit] it gets the first day of each.
  final bool Function(DateTime day)? selectable;

  /// Today.
  final DateTime currentDate;

  late DateTime _month;
  // The month it opened on by itself for a range, until the user turns to another.
  DateTime? _opening;
  late DateTime _focused;
  DateTime? _selected;
  RawDateRange? _range;
  final Set<DateTime> _days;
  DateTime? _hovered;
  // The language's, from the calendar that shows it.
  int? _firstWeekday, _toldWeekday;

  void _startWeeksOn(int day) {
    if (unit != RawCalendarUnit.week || day == _firstWeekday) return;
    _firstWeekday = day;
    // The calendar and the named ranges may both be building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!hasListeners || _toldWeekday == _firstWeekday) return;
      _toldWeekday = _firstWeekday;
      notifyListeners();
    });
  }

  // Whether it is known where a selected period begins: until a calendar shows
  // it, a week is the day that was given.
  bool get _knowsStarts =>
      unit != RawCalendarUnit.week || _firstWeekday != null;

  DateTime _startOf(DateTime date) =>
      unit._startOf(date, _firstWeekday ?? DateTime.monday);

  DateTime _endOf(DateTime date) => _addDays(unit._add(_startOf(date), 1), -1);

  // Whether a press selects both of them at once.
  bool _isSame(DateTime? a, DateTime? b) =>
      a != null && b != null && _sameDay(_startOf(a), _startOf(b));

  DateTime _clamp(DateTime d) => d.isBefore(firstDate)
      ? firstDate
      : d.isAfter(lastDate)
      ? lastDate
      : d;

  /// The first day of the month shown, or of the first one of several. Where the
  /// calendar shows years, the first day of the first one.
  DateTime get month => _month;

  /// The day the keyboard is on.
  DateTime get focusedDay => _focused;

  /// The selected day, with [RawCalendarMode.single]; null for none. With another
  /// [unit], the first day of the selected one. Weeks don't begin on the same day
  /// in all languages, so a week is the day that was given until a calendar shows
  /// it.
  DateTime? get selectedDate => switch (_selected) {
    final day? when _knowsStarts => _startOf(day),
    final day => day,
  };

  /// The selected range, with [RawCalendarMode.range]; null for none.
  RawDateRange? get selectedRange => _knowsStarts ? _wholeRange : _range;

  RawDateRange? get _wholeRange => switch (_range) {
    final range? when unit != RawCalendarUnit.day => RawDateRange(
      _startOf(range.start),
      range.end == null ? null : _endOf(range.end!),
    ),
    final range => range,
  };

  /// The selected days in order, with [RawCalendarMode.multiple]. With another
  /// [unit], the first day of each selected one.
  List<DateTime> get selectedDates =>
      {for (final day in _days) _knowsStarts ? _startOf(day) : day}.toList()
        ..sort();

  /// The day under the pointer or the keyboard in a calendar for ranges. The
  /// [preview] ends on it.
  DateTime? get hovered => _hovered;

  /// Whether [day] can be selected: it is within the limits and [selectable].
  bool isSelectable(DateTime day) {
    final start = _startOf(day);
    if (_endOf(day).isBefore(firstDate) || start.isAfter(lastDate)) {
      return false;
    }
    return selectable?.call(start) ?? true;
  }

  /// Whether there is an earlier month to show.
  bool get canGoBack => _month.isAfter(unit._pageOf(firstDate));

  /// Whether there is a later month to show, when the calendar shows [months]
  /// at once.
  bool canGoForward([int months = 1]) =>
      _pagesOn(_month, months - 1).isBefore(unit._pageOf(lastDate));

  DateTime _pagesOn(DateTime date, int count) =>
      _addMonths(date, count * unit._pageMonths);

  // Opens [months] at once on ones with days to choose: none stands after the
  // last day's month while an earlier one could be shown. For a range, today's
  // month is the last of them where there is more to choose before today.
  void _open(int months) {
    final opens = _month == _opening && _range == null;
    if (opens) {
      final looksBack =
          lastDate.difference(currentDate) < currentDate.difference(firstDate);
      _month = _pagesOn(
        unit._pageOf(_clamp(currentDate)),
        looksBack ? 1 - months : 0,
      );
    }
    final earliest = unit._pageOf(firstDate);
    final latest = _pagesOn(unit._pageOf(lastDate), 1 - months);
    if (_month.isAfter(latest)) _month = latest;
    if (_month.isBefore(earliest)) _month = earliest;
    if (opens) _opening = _month;
  }

  /// Moves on by [delta] months, or back when it is negative. Does nothing past
  /// the limits. Where the calendar shows a year or twelve years, it moves on by
  /// that.
  void turn(int delta) {
    final next = _pagesOn(_month, delta);
    if (next.isBefore(unit._pageOf(firstDate)) ||
        next.isAfter(unit._pageOf(lastDate))) {
      return;
    }
    _month = next;
    _focused = _clamp(_pagesOn(_focused, delta));
    notifyListeners();
  }

  /// Moves the keyboard to [day] and shows its month. [months] is how many the
  /// calendar shows at once.
  void focus(DateTime day, {int months = 1}) {
    final d = _clamp(dateOnly(day));
    _focused = d;
    final page = unit._pageOf(d);
    if (page.isBefore(_month)) {
      _month = page;
    } else if (!page.isBefore(_pagesOn(_month, months))) {
      _month = _pagesOn(page, 1 - months);
    }
    notifyListeners();
  }

  /// Moves the keyboard by [days], or by that many of another [unit].
  void moveFocus(int days, {int months = 1}) =>
      focus(unit._add(_focused, days), months: months);

  /// Moves the keyboard by [delta] months.
  void moveFocusMonths(int delta, {int months = 1}) =>
      focus(_addMonths(_focused, delta), months: months);

  // The day a pointer rests on, for a range's preview; null when it leaves.
  void _hover(DateTime? day) {
    final d = day == null ? null : dateOnly(day);
    if (_isSame(d, _hovered) || (d == null && _hovered == null)) return;
    _hovered = d;
    notifyListeners();
  }

  /// Does what a press on [day] does: selects it, sets the start or the end of
  /// a range, or adds or removes the day. A day before the start becomes the
  /// new start.
  ///
  /// Does nothing when the day can't be selected.
  void select(DateTime day) {
    final d = dateOnly(day);
    if (!isSelectable(d)) return;
    _focused = d;
    switch (mode) {
      case RawCalendarMode.single:
        _selected = d;
      case RawCalendarMode.range:
        final r = _range;
        if (r == null || r.isComplete || d.isBefore(_startOf(r.start))) {
          _range = RawDateRange(d);
        } else {
          _range = RawDateRange(r.start, d);
          _hovered = null;
        }
      case RawCalendarMode.multiple:
        final count = _days.length;
        _days.removeWhere((other) => _isSame(other, d));
        if (_days.length == count) _days.add(d);
    }
    notifyListeners();
  }

  /// Selects [range], without days outside the limits, and shows it. [months]
  /// is how many the calendar shows at once.
  ///
  /// Does nothing when the first or the last day can't be selected.
  void selectRange(RawDateRange range, {int months = 1}) {
    assert(mode == RawCalendarMode.range, 'This calendar chooses no range.');
    final offered = _offered(range);
    if (offered == null) return;
    _range = offered;
    _hovered = null;
    focus(offered.start, months: months);
    focus(offered.end!, months: months);
  }

  // [range] within the bounds; null where nothing is left of it, or an end
  // can't be chosen.
  RawDateRange? _offered(RawDateRange range) {
    final start = dateOnly(range.start);
    final end = dateOnly(range.end ?? range.start);
    if (end.isBefore(start) ||
        end.isBefore(firstDate) ||
        start.isAfter(lastDate)) {
      return null;
    }
    final offered = RawDateRange(_startOf(_clamp(start)), _endOf(_clamp(end)));
    return isSelectable(offered.start) && isSelectable(offered.end!)
        ? offered
        : null;
  }

  // Whether [range] is from the start of one to the end of another.
  bool _isWhole(RawDateRange range) =>
      _sameDay(range.start, _startOf(range.start)) &&
      _sameDay(range.end, _endOf(range.end ?? range.start));

  /// Clears the selection.
  void clear() {
    _selected = null;
    _range = null;
    _days.clear();
    notifyListeners();
  }

  /// The days from the start of a range to the day under the pointer or the
  /// keyboard, while the range has no end; otherwise null.
  RawDateRange? get preview {
    final r = _range;
    final h = _hovered;
    if (mode != RawCalendarMode.range || r == null || r.isComplete) {
      return null;
    }
    final start = _startOf(r.start);
    if (h == null || h.isBefore(start)) return null;
    return RawDateRange(start, _endOf(h));
  }

  /// Whether [date] is selected, or is in the week, month, quarter or year that is.
  /// Of a range, also what is between its ends is.
  bool isSelected(DateTime date) => switch (mode) {
    RawCalendarMode.single => _isSame(date, _selected),
    RawCalendarMode.multiple => _days.any((other) => _isSame(date, other)),
    RawCalendarMode.range => switch (_wholeRange) {
      null => false,
      final r =>
        r.isComplete ? r.contains(dateOnly(date)) : _isSame(date, r.start),
    },
  };

  // What is selected where [day] is: of weeks, each is a range by itself.
  RawDateRange? _selectedAt(DateTime day) {
    if (mode == RawCalendarMode.range) {
      final r = selectedRange;
      return unit == RawCalendarUnit.week && r != null && !r.isComplete
          ? RawDateRange(r.start, _endOf(r.start))
          : r;
    }
    if (unit != RawCalendarUnit.week) return null;
    return _isSame(day, _selected) || _days.any((other) => _isSame(day, other))
        ? RawDateRange(_startOf(day), _endOf(day))
        : null;
  }

  // The first days of what the page of [page] shows, where it isn't days.
  List<DateTime> _cellsOf(DateTime page) => [
    for (
      var day = unit._pageOf(page);
      day.isBefore(_pagesOn(unit._pageOf(page), 1));
      day = unit._add(day, 1)
    )
      day,
  ];

  /// What the day builder gets for [day] in the month of [inMonth]. [label] is
  /// its number as text; null writes it with the digits 0 to 9. [isRowStart] and
  /// [isRowEnd] are as in [RawCalendarDayDetails].
  RawCalendarDayDetails dayOf(
    DateTime day, {
    required DateTime inMonth,
    String? label,
    bool isRowStart = false,
    bool isRowEnd = false,
  }) {
    // A week is drawn by its days, all else as one.
    final d = unit._showsDays ? dateOnly(day) : _startOf(day);
    final last = unit._showsDays ? d : _endOf(d);
    final r = _selectedAt(d);
    final p = preview;
    final isStart = r != null && _sameDay(d, r.start);
    final isEnd = r != null && _sameDay(last, r.end);
    return RawCalendarDayDetails(
      date: d,
      unit: unit,
      inMonth:
          !unit._showsDays ||
          d.month == inMonth.month && d.year == inMonth.year,
      isToday: !currentDate.isBefore(d) && !currentDate.isAfter(last),
      selected:
          isStart ||
          isEnd ||
          r == null &&
              switch (mode) {
                RawCalendarMode.single => _isSame(d, _selected),
                RawCalendarMode.range => false,
                RawCalendarMode.multiple => _days.any(
                  (other) => _isSame(d, other),
                ),
              },
      isRangeStart: isStart,
      isRangeEnd: isEnd,
      inRange: r != null && r.isComplete && r.contains(d),
      inPreview: p != null && p.contains(d),
      isPreviewEnd: p != null && _sameDay(last, p.end),
      enabled: isSelectable(d),
      focused: _isSame(d, _focused),
      label: label,
      isChosen: switch (p ?? r) {
        final ends? => _isSame(d, ends.start) || _isSame(d, ends.end),
        null => null,
      },
      inBand: switch (p ?? r) {
        final band? =>
          band.isComplete && band.contains(d) && !_isSame(band.start, band.end),
        null => false,
      },
      isRowStart: isRowStart,
      isRowEnd: isRowEnd,
    );
  }

  /// The weeks of [month], seven days each, filled with days of the months
  /// beside it. A week starts on [firstWeekday], from [DateTime.monday] to
  /// [DateTime.sunday].
  List<List<DateTime>> weeksOf(DateTime month, int firstWeekday) {
    final first = _monthOf(month);
    final lead = (first.weekday - firstWeekday) % 7;
    var day = _addDays(first, -lead);
    final weeks = <List<DateTime>>[];
    final next = DateTime(first.year, first.month + 1);
    while (day.isBefore(next)) {
      weeks.add([for (var i = 0; i < 7; i++) _addDays(day, i)]);
      day = _addDays(day, 7);
    }
    return weeks;
  }
}

/// What [RawCalendarDatePicker.dayBuilder] gets to draw a day, or a month, a
/// quarter or a year: see [RawCalendarController.unit].
///
/// {@category Forms & fields}
@immutable
class RawCalendarDayDetails {
  /// Made by the calendar.
  const RawCalendarDayDetails({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.selected,
    required this.isRangeStart,
    required this.isRangeEnd,
    required this.inRange,
    required this.inPreview,
    required this.isPreviewEnd,
    required this.enabled,
    required this.focused,
    this.unit = RawCalendarUnit.day,
    this._label,
    bool? isChosen,
    bool? inBand,
    this.isRowStart = false,
    this.isRowEnd = false,
  }) : isChosen =
           isChosen ?? (selected || isRangeStart || isRangeEnd || isPreviewEnd),
       inBand = inBand ?? (inRange || inPreview);

  /// The date. Of a month, a quarter or a year, its first day.
  final DateTime date;

  /// What it is. Of a [RawCalendarUnit.week] it is one of the days. Also where the
  /// user selects days they go through months and years
  /// ([RawCalendarHeaderDetails.zoomOut]).
  final RawCalendarUnit unit;

  /// Whether it belongs to the month shown, and not to the one before or after.
  final bool inMonth;

  /// Whether it is today.
  final bool isToday;

  /// Whether it is selected. Of a range, only the first and the last day are;
  /// see [inRange].
  final bool selected;

  /// Whether it is the first day of the range, also while the range has no end.
  final bool isRangeStart;

  /// Whether it is the last day of the range.
  final bool isRangeEnd;

  /// Whether it is in a range that has both ends, or is one of them.
  final bool inRange;

  /// Whether it is in the preview of a range that has no end yet, from
  /// [isRangeStart] to [isPreviewEnd].
  final bool inPreview;

  /// Whether the preview ends on it. Draw it as the end of a range. On a
  /// preview of one day it is also [isRangeStart].
  final bool isPreviewEnd;

  /// Whether to draw it as chosen, and not only as part of a range: it is selected,
  /// or the range or its preview begins or ends with it. Each day of a chosen week
  /// is, and each of a range's first and last week.
  final bool isChosen;

  /// Whether the band of a range is behind it: the range, or its preview, has it
  /// and more than one day, or more than one week, month, quarter or year.
  final bool inBand;

  /// Whether nothing shown is before it in its row. The band of a range that goes
  /// on from the row above begins here.
  final bool isRowStart;

  /// Whether nothing shown is after it in its row.
  final bool isRowEnd;

  /// Whether it can be selected.
  final bool enabled;

  /// Whether the keyboard is on it, also while the calendar doesn't have the
  /// focus. For a focus ring, use [WidgetState.focused].
  final bool focused;

  /// The number of the day, in the digits of the user's language. Show this and
  /// not `'${date.day}'`. Of a month its short name, such as "Nov", and of a
  /// quarter "Q4".
  String get label => _label ?? '${date.day}';
  final String? _label;
}

/// Builds a day for its [states]: selected, focused (by the keyboard), hovered,
/// pressed or disabled.
///
/// {@category Forms & fields}
typedef RawCalendarDayBuilder = Widget Function(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
);

/// What [RawCalendarDatePicker.headerBuilder] gets to draw the header of a
/// month.
///
/// {@category Forms & fields}
@immutable
class RawCalendarHeaderDetails {
  /// Made by the calendar.
  const RawCalendarHeaderDetails({
    required this.month,
    required this.label,
    required this.previous,
    required this.next,
    this.unit = RawCalendarUnit.day,
    this.index = 0,
    this.turnBack,
    this.turnForward,
    this.previousLabel = '',
    this.nextLabel = '',
    this.zoomOut,
  });

  /// The first day of the month, or of the years shown.
  final DateTime month;

  /// The name of the month, such as "March 2026". Over months or quarters it is
  /// the year, and over years "2016 – 2027".
  final String label;

  /// Shows the month before. Null when there is none, and for all but the first
  /// of several months.
  final VoidCallback? previous;

  /// Shows the month after. Null when there is none, and for all but the last
  /// of several months.
  final VoidCallback? next;

  /// What is under it: days, weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// Its place among the months shown at once, from 0.
  final int index;

  /// As [previous], but for each of several months: for a header with both
  /// buttons.
  final VoidCallback? turnBack;

  /// As [next], but for each of several months.
  final VoidCallback? turnForward;

  /// The name of the button for [previous], such as "Previous month", or "Previous
  /// year" over months.
  final String previousLabel;

  /// The name of the button for [next].
  final String nextLabel;

  /// Shows the months of the year in place of the days, and the years in place of
  /// the months. The one that the user selects there opens, which is the short way
  /// to a date of birth. Make [label] a button for it, or leave it out. Null when
  /// there is no more than one to go to.
  final VoidCallback? zoomOut;
}

/// A calendar of one or more months in which the user selects days;
/// [controller] holds the selection. With another [RawCalendarController.unit] the
/// user selects whole weeks, or months, quarters or years on a page of their own.
///
/// With the keyboard, the arrow keys move by a day or a week, and Page Up and
/// Page Down by a month. A finger turns the month by pulling the days to the
/// side ([swipeToTurn]).
///
/// ```dart
/// RawCalendarDatePicker(
///   controller: controller,
///   dayBuilder: (context, day, states) => Text(day.label),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawCalendarDatePicker extends StatefulWidget {
  /// A calendar with [controller].
  const RawCalendarDatePicker({
    super.key,
    required this.controller,
    required this.dayBuilder,
    this.headerBuilder,
    this.weekdayBuilder,
    this.weekBuilder,
    this.showWeekNumbers,
    this.weekNumberBuilder,
    this.monthsBuilder,
    this.months = 1,
    this.periodColumns = 3,
    this.firstWeekday,
    this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.dayLabel,
    this.monthLabel,
    this.weekdayLabel,
    this.showOutsideDays = true,
    this.minDayWidth = 0,
    this.mouseCursor,
    this.swipeToTurn = true,
  }) : assert(months > 0),
       assert(periodColumns > 0 && 12 % periodColumns == 0, 'divides 12'),
       assert(
         firstWeekday == null || (firstWeekday >= 1 && firstWeekday <= 7),
         'firstWeekday is DateTime.monday … DateTime.sunday',
       ),
       assert(minDayWidth >= 0);

  /// Holds the month shown and the selection. You create it and dispose it.
  final RawCalendarController controller;

  /// The mouse cursor over a day; a [WidgetStateMouseCursor] can differ by
  /// state. Null uses the click cursor over days that can be selected.
  final MouseCursor? mouseCursor;

  /// Builds a day.
  ///
  /// It is centred in its tap target, which is as wide as the column and at
  /// least as high as the smallest tap target ([RawTapTargets.sizeOn]). Build
  /// it that high if the borders of two weeks should meet.
  final RawCalendarDayBuilder dayBuilder;

  /// Builds the header of a month; null shows only its name, without buttons to
  /// change the month.
  final Widget Function(BuildContext context, RawCalendarHeaderDetails header)?
  headerBuilder;

  /// Builds the heading of a weekday, from [DateTime.monday] on; null shows its
  /// label.
  final Widget Function(BuildContext context, int weekday, String label)?
  weekdayBuilder;

  /// Draws round the seven days of a week, with [RawCalendarUnit.week]. `week` is
  /// its first day, and the states are the whole week's: hovered, pressed, focused,
  /// selected or disabled. Each day is drawn as in a range. Null shows only the
  /// days.
  final Widget Function(
    BuildContext context,
    RawCalendarDayDetails week,
    Set<WidgetState> states,
    Widget days,
  )?
  weekBuilder;

  /// Whether the number of each week stands beside it ([rawWeekOf]). Null shows
  /// them where the user selects weeks that begin on Monday.
  final bool? showWeekNumbers;

  /// Builds the number of a week, which its `label` has in the digits of the
  /// user's language; null shows only that.
  final Widget Function(BuildContext context, int week, String label)?
  weekNumberBuilder;

  /// Lays out several months; null puts them side by side.
  final Widget Function(BuildContext context, List<Widget> months)?
  monthsBuilder;

  /// How many months show at once, such as two for a range on a wide screen. Where
  /// the calendar shows a year, how many years.
  final int months;

  /// How many months or years stand in a row, such as 4; it divides 12. Fewer do
  /// where their names don't fit. Quarters have a row of their own.
  final int periodColumns;

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday];
  /// null uses [RawWidgetsLocalizations.firstDayOfWeek].
  final int? firstWeekday;

  /// Called with the day the user selected, after [controller] has taken it.
  /// Read the new selection from [controller].
  final ValueChanged<DateTime>? onChanged;

  /// The calendar's focus node.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name of a day for a screen reader; null uses
  /// [RawWidgetsLocalizations.formatFullDate].
  final String Function(DateTime day)? dayLabel;

  /// The name of a month; null uses [RawWidgetsLocalizations.formatMonthYear].
  final String Function(DateTime month)? monthLabel;

  /// The heading of a weekday; null uses
  /// [RawWidgetsLocalizations.formatShortWeekday].
  final String Function(int weekday)? weekdayLabel;

  /// Whether the first and last week also show days of the months beside. A
  /// screen reader skips those. With [RawCalendarUnit.week] they always show.
  final bool showOutsideDays;

  /// The smallest width of a day. When seven don't fit in the width, they
  /// overlap: today and the selected days lie over the ones beside them. Put the
  /// band behind a range in a [RawCalendarBand] then. 0 keeps each day in its
  /// column, as the days of a whole week are.
  final double minDayWidth;

  /// Whether a finger turns the month by pulling the days to the side. In a
  /// list that scrolls sideways the list takes the pull.
  final bool swipeToTurn;

  @override
  State<RawCalendarDatePicker> createState() => _RawCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>('controller', controller),
      )
      ..add(
        ObjectFlagProperty<RawCalendarDayBuilder>.has('dayBuilder', dayBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawCalendarHeaderDetails header)
        >.has('headerBuilder', headerBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, int weekday, String label)
        >.has('weekdayBuilder', weekdayBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Widget> months)
        >.has('monthsBuilder', monthsBuilder),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(IntProperty('periodColumns', periodColumns, defaultValue: 3))
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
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
      )
      ..add(
        ObjectFlagProperty<String Function(DateTime day)>.has(
          'dayLabel',
          dayLabel,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(DateTime month)>.has(
          'monthLabel',
          monthLabel,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(int weekday)>.has(
          'weekdayLabel',
          weekdayLabel,
        ),
      )
      ..add(
        FlagProperty(
          'showOutsideDays',
          value: showOutsideDays,
          ifFalse: 'showOutsideDays: false',
          defaultValue: true,
        ),
      )
      ..add(DoubleProperty('minDayWidth', minDayWidth, defaultValue: 0))
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawCalendarDayDetails week,
            Set<WidgetState> states,
            Widget days,
          )
        >.has('weekBuilder', weekBuilder),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, int week, String label)
        >.has('weekNumberBuilder', weekNumberBuilder),
      )
      ..add(
        FlagProperty(
          'swipeToTurn',
          value: swipeToTurn,
          ifFalse: 'swipeToTurn: false',
          defaultValue: true,
        ),
      );
  }
}

class _RawCalendarState extends State<RawCalendarDatePicker>
    with SingleTickerProviderStateMixin {
  String _dayLabel(DateTime day) =>
      (widget.dayLabel ?? RawWidgetsLocalizations.of(context).formatFullDate)(
        day,
      );

  String _monthLabel(DateTime month) =>
      (widget.monthLabel ??
      RawWidgetsLocalizations.of(context).formatMonthYear)(month);

  int get _firstWeekday =>
      widget.firstWeekday ?? RawWidgetsLocalizations.of(context).firstDayOfWeek;

  String _weekdayLabel(int weekday) =>
      (widget.weekdayLabel ??
      RawWidgetsLocalizations.of(context).formatShortWeekday)(weekday);

  // The months, or the years, that the user goes through to a page far away. Null
  // while the calendar shows its own.
  RawCalendarController? _wider;
  RawCalendarController get _shown => _wider ?? widget.controller;
  late final PeriodColumns _columns = PeriodColumns(_othersInRow);
  // How many months or years stand in a row, as far as known while building, and
  // what they are.
  int _inRow = 1;
  RawCalendarUnit? _inRowOf;
  bool _rebuilds = false;
  final GlobalKey _page = GlobalKey();
  // How high the calendar's own page is, which the wider one keeps.
  double _height = 0;

  FocusNode? _own;
  // Whether the keyboard's day is lit: the calendar's focus, shown as a
  // browser's :focus-visible shows it (a popover a click opened lights no
  // day until a key).
  bool _keyboard = false;
  late final RawFocusShown _focus;

  FocusNode get _node =>
      widget.focusNode ??
      (_own ??= FocusNode(debugLabel: 'RawCalendarDatePicker'));

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) => setState(() => _keyboard = on));
    widget.controller
      .._open(widget.months)
      ..addListener(_moved);
    _month = widget.controller.month;
    _turn = MonthTurn(
      vsync: this,
      canTurn: (way) =>
          way < 0 ? _shown.canGoBack : _shown.canGoForward(widget.months),
      turn: (way) => _shown.turn(way),
      changed: () => setState(() {}),
    );
    _node.addListener(_focusMoved);
  }

  @override
  void didUpdateWidget(RawCalendarDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_moved);
      widget.controller.addListener(_moved);
      _setWider(null);
    }
    if (oldWidget.controller != widget.controller ||
        oldWidget.months != widget.months) {
      widget.controller._open(widget.months);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _own)?.removeListener(_focusMoved);
      _node.addListener(_focusMoved);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_moved);
    _wider?.dispose();
    (widget.focusNode ?? _own)?.removeListener(_focusMoved);
    _focus.dispose();
    _turn.dispose();
    _own?.dispose();
    super.dispose();
  }

  // The calendar's own controller moved: a range by name was pressed beside it.
  void _moved() {
    _setWider(null);
    _changed();
  }

  void _setWider(RawCalendarController? wider) {
    _wider?.dispose();
    _wider = wider?..addListener(_changed);
  }

  void _showWider(RawCalendarUnit unit, DateTime at) {
    // A mouse that leaves the calendar then changes nothing in it.
    final c = widget.controller.._hover(null);
    if (_wider == null) _height = _page.currentContext?.size?.height ?? 0;
    _setWider(
      RawCalendarController(
        firstDate: c.firstDate,
        lastDate: c.lastDate,
        currentDate: c.currentDate,
        unit: unit,
        initialMonth: at,
        selectedDate: c.selectedDate ?? c.selectedRange?.start,
      ).._open(widget.months),
    );
    _changed();
    if (_onDays) {
      rawAnnounce(context, _labelOf(unit, _shown.focusedDay));
    } else {
      _node.requestFocus();
    }
  }

  // Goes on from [day] of the wider page: from the years to the months of one, or
  // back to the calendar's own page.
  void _narrow(DateTime day) {
    final c = widget.controller;
    final f = c.focusedDay;
    final years = _wider!.unit == RawCalendarUnit.year;
    if (years && c.unit._showsDays) {
      _showWider(RawCalendarUnit.month, DateTime(day.year, f.month));
      return;
    }
    final months = 12 * (day.year - f.year) + (years ? 0 : day.month - f.month);
    _setWider(null);
    c.moveFocusMonths(months, months: widget.months);
    rawAnnounce(context, _labelOf(c.unit, c.focusedDay));
  }

  void _changed() {
    if (_shown.month != _month) {
      _month = _shown.month;
      // Turned by an arrow or a key: it is there at once.
      _turn.rest();
    }
    setState(() {});
  }

  // The month shown, to tell when it changes.
  late DateTime _month;
  late final MonthTurn _turn;

  // Whether the days hold the focus themselves, not a part inside (a header's
  // arrow, which a screen reader reads by itself).
  bool _onDays = false;

  void _focusMoved() {
    final onDays = _node.hasPrimaryFocus;
    if (onDays && !_onDays) {
      rawAnnounce(context, _labelOf(_shown.unit, _shown.focusedDay));
    }
    _onDays = onDays;
    _changed();
  }

  void _select(DateTime day) {
    // The keyboard's day can be one that can't be chosen: Enter does nothing there.
    if (!_shown.isSelectable(day)) return;
    if (_wider != null) return _narrow(day);
    widget.controller.select(day);
    widget.onChanged?.call(widget.controller._startOf(day));
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    // The keys are the grid's while it holds the focus itself: on a part
    // inside it (a header's arrow) they are that part's, and move no day
    // out of sight, as Material's day grid leaves its header's keys alone.
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    final c = _shown;
    final n = widget.months;
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    final day = c.focusedDay;
    // How long a row is, the day's place in it, and its last place.
    final (row, at, last) = switch (c.unit) {
      RawCalendarUnit.day => (7, (day.weekday - _firstWeekday) % 7, 6),
      RawCalendarUnit.week => (1, 0, 0),
      _ => _placeOf(c, day),
    };
    final page =
        c.unit._pageMonths *
        switch (c.unit) {
          RawCalendarUnit.day || RawCalendarUnit.week when shift => 12,
          RawCalendarUnit.month || RawCalendarUnit.quarter when shift => 10,
          _ => 1,
        };
    void move(int days) => c.moveFocus(days, months: n);
    if (key == LogicalKeyboardKey.arrowLeft) {
      move(rtl ? 1 : -1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      move(rtl ? -1 : 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      move(-row);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      move(row);
    } else if (key == LogicalKeyboardKey.home) {
      move(-at);
    } else if (key == LogicalKeyboardKey.end) {
      move(last - at);
    } else if (key == LogicalKeyboardKey.pageUp) {
      c.moveFocusMonths(-page, months: n);
    } else if (key == LogicalKeyboardKey.pageDown) {
      c.moveFocusMonths(page, months: n);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) _select(day);
    } else {
      return KeyEventResult.ignored;
    }
    if (c == widget.controller && c.mode == RawCalendarMode.range) {
      c._hover(c.focusedDay);
    }
    // The keyboard's day is no node's focus: a screen reader is told it,
    // and what scrolls round the grid shows it.
    if (c == _shown && c.focusedDay != day) {
      rawAnnounce(context, _labelOf(c.unit, c.focusedDay));
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
    return KeyEventResult.handled;
  }

  // How many cells a row has, the place of [day] in its row, and the last place
  // there.
  (int, int, int) _placeOf(RawCalendarController c, DateTime day) {
    final cells = c._cellsOf(day);
    final i = cells.indexWhere((cell) => c._isSame(cell, day));
    final row = _columns.count;
    return (row, i % row, math.min(row, cells.length - i ~/ row * row) - 1);
  }

  // What a screen reader says of the day, week, month or year that [day] is in.
  // Large text has fewer in a row than thought: the cells learn it once they are
  // laid out.
  void _othersInRow() {
    if (_rebuilds) return;
    _rebuilds = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rebuilds = false;
      if (mounted && _columns.count != _inRow) {
        setState(() => _inRow = _columns.count);
      }
    });
  }

  String _labelOf(RawCalendarUnit unit, DateTime day) {
    final words = RawWidgetsLocalizations.of(context);
    switch (unit) {
      case RawCalendarUnit.day:
        return _dayLabel(day);
      case RawCalendarUnit.week:
        final start = unit._startOf(day, _firstWeekday);
        final days = words.chartRangeLabel(
          words.formatMediumDate(start),
          words.formatMediumDate(_addDays(start, 6)),
        );
        return _numbersWeeks ? '${_weekLabel(start)}, $days' : days;
      case RawCalendarUnit.month:
        return _monthLabel(day);
      case RawCalendarUnit.quarter:
        return RawPeriodWords.of(context).quarterYearLabel(day);
      case RawCalendarUnit.year:
        return words.formatYear(day);
    }
  }

  String _weekLabel(DateTime day) =>
      RawPeriodWords.of(context)
          .weekYearLabel(day, firstWeekday: _firstWeekday);

  bool get _numbersWeeks =>
      widget.showWeekNumbers ??
      widget.controller.unit == RawCalendarUnit.week &&
          _firstWeekday == DateTime.monday;

  // The header over [page], the page at [index] of those shown.
  RawCalendarHeaderDetails _headerOf(int index, DateTime page) {
    final c = _shown;
    final words = RawWidgetsLocalizations.of(context);
    final names = RawPeriodWords.of(context);
    final showsYear =
        c.unit == RawCalendarUnit.month || c.unit == RawCalendarUnit.quarter;
    final back = c.canGoBack ? () => c.turn(-1) : null;
    final forward = c.canGoForward(widget.months) ? () => c.turn(1) : null;
    return RawCalendarHeaderDetails(
      month: page,
      label: c.unit._showsDays
          ? _monthLabel(page)
          : showsYear
          ? words.formatYear(page)
          : rangeWords(
              context,
              words.formatYear(page),
              words.formatYear(DateTime(page.year + 11)),
            ),
      previous: index == 0 ? back : null,
      next: index == widget.months - 1 ? forward : null,
      unit: c.unit,
      index: index,
      turnBack: back,
      turnForward: forward,
      previousLabel: c.unit._showsDays
          ? words.previousMonthTooltip
          : showsYear
          ? names.previousYearLabel
          : words.previousPageTooltip,
      nextLabel: c.unit._showsDays
          ? words.nextMonthTooltip
          : showsYear
          ? names.nextYearLabel
          : words.nextPageTooltip,
      zoomOut:
          c.unit == RawCalendarUnit.year ||
              _sameDay(c.unit._pageOf(c.firstDate), c.unit._pageOf(c.lastDate))
          ? null
          : () => _showWider(
              c.unit._showsDays ? RawCalendarUnit.month : RawCalendarUnit.year,
              page,
            ),
    );
  }

  // The keyboard's day as last built, in its own month.
  BuildContext? _focusedCell;

  // What the header of each month says, as last built.
  final List<String> _names = [];

  // Scrolls each scroll view round the grid (a popup's, the page's) the
  // least that shows the keyboard's day whole.
  void _reveal() {
    final cell = _focusedCell;
    if (!mounted || cell == null || !cell.mounted) return;
    cell.findRenderObject()?.showOnScreen();
  }

  Widget _monthGrid(BuildContext context, int index) {
    final c = _shown;
    final month = c._pagesOn(c.month, index);
    final header = _headerOf(index, month);
    _names.add(header.label);
    final weekdays = [
      for (var i = 0; i < 7; i++) (_firstWeekday - 1 + i) % 7 + 1,
    ];
    final numbers = c.unit._showsDays && _numbersWeeks;
    final words = RawWidgetsLocalizations.of(context);
    String labelOf(DateTime date) => switch (c.unit) {
      RawCalendarUnit.day ||
      RawCalendarUnit.week => words.formatDecimal(date.day),
      RawCalendarUnit.month => words.formatShortMonth(date),
      RawCalendarUnit.quarter => RawPeriodWords.of(context).quarterLabel(date),
      RawCalendarUnit.year => words.formatYear(date),
    };
    // The keyboard's day is lit while the grid itself holds the focus, not
    // while a part inside it does (a header's arrow, which shows its own):
    // one part reads focused, as in Material's CalendarDatePicker.
    final focusShows = _keyboard && _node.hasPrimaryFocus;
    Widget button({
      required DateTime date,
      required bool enabled,
      required bool selected,
      required bool isFocused,
      required Widget Function(BuildContext context, Set<WidgetState> states)
      builder,
      bool inMonth = true,
      bool inRange = false,
    }) {
      // The day is a tap target at the floor: a face smaller than it stands
      // in a target as tall as the floor and as wide as its column.
      Widget face = RawTapTargetPadding(
        child: RawButton(
          onPressed: enabled ? () => _select(date) : null,
          mouseCursor: widget.mouseCursor,
          selected: selected,
          semanticLabel: _labelOf(c.unit, date),
          semanticSelected: selected || inRange,
          enableFeedback: false,
          excludeSemantics: true,
          builder: (context, states, _) => builder(context, {
            ...states,
            if (isFocused && focusShows) WidgetState.focused,
          }),
        ),
      );
      // Above the target, so a neighbour's day leaves no empty node.
      if (!inMonth) face = ExcludeSemantics(child: face);
      if (c.mode == RawCalendarMode.range && enabled) {
        face = MouseRegion(onEnter: (_) => c._hover(date), child: face);
      }
      final shown = face;
      // The grid holds the focus and lights the keyboard's day: a day takes
      // none, and does not tell assistive technology it could.
      return RawNoFocusSemantics(
        child: ExcludeFocus(
          child: Builder(
            builder: (context) {
              if (isFocused) _focusedCell = context;
              return shown;
            },
          ),
        ),
      );
    }

    Widget cell(
      DateTime date,
      DateTime month, {
      required bool isRowStart,
      required bool isRowEnd,
    }) {
      final day = c.dayOf(
        date,
        inMonth: month,
        label: labelOf(date),
        isRowStart: isRowStart,
        isRowEnd: isRowEnd,
      );
      if (!day.inMonth && !widget.showOutsideDays) {
        return const SizedBox.shrink();
      }
      final shown = button(
        date: date,
        enabled: day.enabled,
        selected: day.selected,
        isFocused: day.focused && day.inMonth,
        inMonth: day.inMonth,
        inRange: day.inRange,
        builder: (context, states) => widget.dayBuilder(context, day, states),
      );
      // Only days stand seven in a row.
      if (day.unit != RawCalendarUnit.day || widget.minDayWidth == 0) {
        return shown;
      }
      return _AtLeastWide(
        width: widget.minDayWidth,
        level: day.isChosen || day.isPreviewEnd
            ? 2
            : day.isToday || day.focused
            ? 1
            : 0,
        child: shown,
      );
    }

    Widget sevenOf(Iterable<Widget> days) =>
        _Days(children: [for (final day in days) Expanded(child: day)]);

    // [days] with the number of their week beside them.
    Widget numbered(DateTime week, Widget days) {
      if (!numbers) return days;
      final number = rawWeekOf(week, firstWeekday: _firstWeekday).number;
      final label = words.formatDecimal(number);
      return Row(
        children: [
          Expanded(
            child: Semantics(
              label: _weekLabel(week),
              excludeSemantics: true,
              child:
                  widget.weekNumberBuilder?.call(context, number, label) ??
                  Center(child: Text(label)),
            ),
          ),
          Expanded(flex: 7, child: days),
        ],
      );
    }

    // A whole week, which is one button.
    Widget wholeWeek(List<DateTime> week, DateTime month) {
      final days = [
        for (final (i, date) in week.indexed)
          c.dayOf(
            date,
            inMonth: month,
            label: labelOf(date),
            isRowStart: i == 0,
            isRowEnd: i == 6,
          ),
      ];
      return button(
        date: week.first,
        enabled: days.first.enabled,
        selected: days.first.inRange,
        isFocused:
            days.first.focused && _sameDay(c.unit._pageOf(c.focusedDay), month),
        builder: (context, states) {
          final seven = sevenOf([
            for (final day in days)
              widget.dayBuilder(context, day, {
                if (day.selected) WidgetState.selected,
                if (!day.enabled) WidgetState.disabled,
              }),
          ]);
          return numbered(
            week.first,
            widget.weekBuilder?.call(context, days.first, states, seven) ??
                seven,
          );
        },
      );
    }

    final counts = c.unit == RawCalendarUnit.quarter
        ? const [4, 2, 1]
        : [
            for (var i = widget.periodColumns; i > 0; i--)
              if (12 % i == 0) i,
          ];
    if (_inRowOf != c.unit || !counts.contains(_inRow)) {
      _inRowOf = c.unit;
      _inRow = counts.first;
    }

    Widget pageOf(DateTime month) => c.unit._showsDays
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final week in c.weeksOf(month, _firstWeekday))
                c.unit == RawCalendarUnit.week
                    ? wholeWeek(week, month)
                    : numbered(
                        week.first,
                        sevenOf([
                          for (final (i, d) in week.indexed)
                            cell(
                              d,
                              month,
                              isRowStart:
                                  i == 0 ||
                                  !widget.showOutsideDays && d.day == 1,
                              isRowEnd:
                                  i == 6 ||
                                  !widget.showOutsideDays &&
                                      _addDays(d, 1).day == 1,
                            ),
                        ]),
                      ),
            ],
          )
        : PeriodCells(
            counts: counts,
            builtFor: _inRow,
            columns: _columns,
            minHeight: _wider == null ? 0 : _height,
            children: [
              for (final (i, d) in c._cellsOf(month).indexed)
                cell(
                  d,
                  month,
                  isRowStart: i % _inRow == 0,
                  isRowEnd: (i + 1) % _inRow == 0,
                ),
            ],
          );

    final beside = _turn.beside;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Before the days, though the grid's focus spans the header too.
        FocusTraversalOrder(
          order: const NumericFocusOrder(0),
          child: Semantics(
            // The name joins the grid's node, which takes the focus: a web
            // page would make that one node its banner, so there the month
            // only names the grid.
            header: RawBrowserMenu.inBrowser ? null : true,
            liveRegion: true,
            child:
                widget.headerBuilder?.call(context, header) ??
                Text(header.label),
          ),
        ),
        Column(
          key: index == 0 ? _page : null,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (c.unit._showsDays)
              ExcludeSemantics(
                child: Row(
                  children: [
                    if (numbers) const Expanded(child: SizedBox.shrink()),
                    for (final w in weekdays)
                      Expanded(
                        child:
                            widget.weekdayBuilder?.call(
                              context,
                              w,
                              _weekdayLabel(w),
                            ) ??
                            Center(child: Text(_weekdayLabel(w))),
                      ),
                  ],
                ),
              ),
            PulledWeeks(
              turn: _turn,
              enabled: widget.swipeToTurn,
              children: [
                for (final way in [0, if (beside != 0) beside])
                  MonthLayer(
                    key: ValueKey((c.unit, c._pagesOn(month, way))),
                    isMoving: beside != 0,
                    child: ExcludeSemantics(
                      excluding: way != 0,
                      child: pageOf(c._pagesOn(month, way)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    _focusedCell = null;
    _names.clear();
    widget.controller._startWeeksOn(_firstWeekday);
    final months = [
      for (var i = 0; i < widget.months; i++) _monthGrid(context, i),
    ];
    final body =
        widget.monthsBuilder?.call(context, months) ??
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final m in months) Expanded(child: m)],
        );
    // Tab reaches a month's arrows, then the days, as in Material's date
    // picker: by reading order alone the grid, whose focus spans the
    // headers, would come first.
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: FocusTraversalOrder(
        order: const NumericFocusOrder(1),
        child: FocusHeldFor(
          node: _node,
          part: () {
            final cell = _focusedCell;
            return cell != null && cell.mounted
                ? cell.findRenderObject()
                : null;
          },
          child: _GridNode(
            name: _names.join('\n'),
            direction: Directionality.of(context),
            child: Focus(
              focusNode: _node,
              autofocus: widget.autofocus,
              onKeyEvent: _key,
              onFocusChange: _focus.onFocusChange,
              child: MouseRegion(
                onExit: (_) => widget.controller._hover(null),
                child: body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The node of the days, which takes the focus. Its name is its header's words,
// or the [name] of its months where the header has none outside its buttons.
class _GridNode extends SingleChildRenderObjectWidget {
  const _GridNode({
    required this.name,
    required this.direction,
    required super.child,
  });

  final String name;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGridNode(name, direction);

  @override
  void updateRenderObject(BuildContext context, _RenderGridNode renderObject) =>
      renderObject.call(name, direction);
}

class _RenderGridNode extends RenderSemanticsProxy {
  _RenderGridNode(this._name, this._direction);

  String _name;
  TextDirection _direction;

  void call(String name, TextDirection direction) {
    if (name == _name && direction == _direction) return;
    _name = name;
    _direction = direction;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) => super.assembleSemanticsNode(
    node,
    config.label.isNotEmpty
        ? config
        : (config.copy()
            ..label = _name
            ..textDirection = _direction),
    children,
  );
}

/// Makes [child] at least [width] wide, and centres it when that is more than
/// there is.
class _AtLeastWide extends SingleChildRenderObjectWidget {
  const _AtLeastWide({
    required this.width,
    required this.level,
    required super.child,
  });

  final double width;

  // A day lies over the ones beside it that have a lower level.
  final int level;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAtLeastWide(width, level);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAtLeastWide renderObject,
  ) => renderObject
    ..width = width
    ..level = level;
}

class _RenderAtLeastWide extends RenderShiftedBox {
  _RenderAtLeastWide(this._width, this._level) : super(null);

  double _width;

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  int get level => _level;
  int _level;

  set level(int value) {
    if (value == _level) return;
    _level = value;
    parent?.markNeedsPaint();
  }

  /// Whether the day is wider than its column.
  bool get isOver => child != null && child!.size.width > size.width;

  BoxConstraints _inner(BoxConstraints c) =>
      c.maxWidth >= _width ? c : c.copyWith(minWidth: _width, maxWidth: _width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(child.getDryLayout(_inner(constraints)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }
}

// The seven days of a week. Where they overlap, those of a higher level lie over
// the ones beside them.
class _Days extends Row {
  const _Days({super.children});

  @override
  RenderFlex createRenderObject(BuildContext context) =>
      _RenderDays(textDirection: getEffectiveTextDirection(context));
}

class _RenderDays extends RenderFlex {
  _RenderDays({super.textDirection});

  @override
  void paint(PaintingContext context, Offset offset) {
    for (var level = 0; level < 3; level++) {
      visitChildren((child) {
        if ((child is _RenderAtLeastWide ? child.level : 0) != level) return;
        final place = (child.parentData! as FlexParentData).offset;
        context.paintChild(child, place + offset);
      });
    }
  }
}

/// Cuts the band behind a range of days at the sides of a day's column.
///
/// Where the days of a [RawCalendarDatePicker] are wider than their columns, as
/// [RawCalendarDatePicker.minDayWidth] makes them on a narrow phone, the bands of
/// two days lie over each other. A translucent one would show darker lines there.
///
/// ```dart
/// RawCalendarBand(child: ColoredBox(color: accent.withValues(alpha: 0.16)))
/// ```
///
/// {@category Forms & fields}
class RawCalendarBand extends SingleChildRenderObjectWidget {
  /// Cuts [child] at the sides of the column of the day that it is in.
  const RawCalendarBand({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCalendarBand();
}

class _RenderCalendarBand extends RenderProxyBox {
  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    RenderObject? day = parent;
    while (day != null && day is! _RenderAtLeastWide) {
      day = day.parent;
    }
    if (day is! _RenderAtLeastWide || !day.isOver) {
      _clip.layer = null;
      return super.paint(context, offset);
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      MatrixUtils.inverseTransformRect(
        getTransformTo(day),
        Offset.zero & day.size,
      ),
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
