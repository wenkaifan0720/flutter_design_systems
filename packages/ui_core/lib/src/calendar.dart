/// A calendar in which the user selects a day, several days or a range of days.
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
import 'localizations.dart';
import 'pressable.dart';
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
/// The days are counted from [RawCalendarController.currentDate].
///
/// ```dart
/// final ranges = [
///   const RawNamedDateRange.today('Today'),
///   RawNamedDateRange.lastDays(7, 'Last 7 days'),
///   const RawNamedDateRange.thisMonth('This month'),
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
  const RawNamedDateRange(this.label, this.rangeOf);

  /// Today.
  const RawNamedDateRange.today(this.label) : rangeOf = _today;

  /// Yesterday.
  const RawNamedDateRange.yesterday(this.label) : rangeOf = _yesterday;

  /// The last [days] days, including today.
  RawNamedDateRange.lastDays(int days, this.label)
    : assert(days > 0),
      rangeOf = ((today, _) => RawDateRange(_addDays(today, 1 - days), today));

  /// This whole week.
  const RawNamedDateRange.thisWeek(this.label) : rangeOf = _thisWeek;

  /// The whole week before this one.
  const RawNamedDateRange.lastWeek(this.label) : rangeOf = _lastWeek;

  /// This whole month.
  const RawNamedDateRange.thisMonth(this.label) : rangeOf = _thisMonth;

  /// The whole month before this one.
  const RawNamedDateRange.lastMonth(this.label) : rangeOf = _lastMonth;

  /// This whole quarter, such as January to March.
  const RawNamedDateRange.thisQuarter(this.label) : rangeOf = _thisQuarter;

  /// The whole quarter before this one.
  const RawNamedDateRange.lastQuarter(this.label) : rangeOf = _lastQuarter;

  /// This whole year.
  const RawNamedDateRange.thisYear(this.label) : rangeOf = _thisYear;

  /// The whole year before this one.
  const RawNamedDateRange.lastYear(this.label) : rangeOf = _lastYear;

  /// The name.
  final String label;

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
  /// button is disabled.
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
///         RawNamedDateRange.today('Today'),
///         RawNamedDateRange.thisMonth('This month'),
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

  // Shows a range the arrow keys went to, where they scroll.
  static void _reveal(FocusNode node) {
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(node.context!, alignmentPolicy: policy).ignore();
    }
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
    final offered = [
      for (final range in ranges)
        c._offered(range.rangeOf(c.currentDate, firstWeekday)),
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
      final label = ranges[i].label;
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
        onMovedTo: () => _reveal(node),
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

/// Holds what a calendar shows and what is selected in it. You create it and
/// dispose it.
///
/// ```dart
/// RawCalendarController(firstDate: DateTime(2026), lastDate: DateTime(2030))
/// ```
///
/// {@category Forms & fields}
class RawCalendarController extends ChangeNotifier {
  /// A calendar from [firstDate] to [lastDate]. It opens on `initialMonth`, or
  /// else on the month of the selection or of [currentDate].
  RawCalendarController({
    required DateTime firstDate,
    required DateTime lastDate,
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
    _month = _monthOf(_focused);
  }

  /// The first day that can be selected.
  final DateTime firstDate;

  /// The last day that can be selected.
  final DateTime lastDate;

  /// What the user can select.
  final RawCalendarMode mode;

  /// Which days can be selected, within the limits; null allows all.
  final bool Function(DateTime day)? selectable;

  /// Today.
  final DateTime currentDate;

  late DateTime _month;
  late DateTime _focused;
  DateTime? _selected;
  RawDateRange? _range;
  final Set<DateTime> _days;
  DateTime? _hovered;

  DateTime _clamp(DateTime d) => d.isBefore(firstDate)
      ? firstDate
      : d.isAfter(lastDate)
      ? lastDate
      : d;

  /// The first day of the month shown, or of the first one of several.
  DateTime get month => _month;

  /// The day the keyboard is on.
  DateTime get focusedDay => _focused;

  /// The selected day, with [RawCalendarMode.single]; null for none.
  DateTime? get selectedDate => _selected;

  /// The selected range, with [RawCalendarMode.range]; null for none.
  RawDateRange? get selectedRange => _range;

  /// The selected days in order, with [RawCalendarMode.multiple].
  List<DateTime> get selectedDates => _days.toList()..sort();

  /// The day under the pointer or the keyboard in a calendar for ranges. The
  /// [preview] ends on it.
  DateTime? get hovered => _hovered;

  /// Whether [day] can be selected: it is within the limits and [selectable].
  bool isSelectable(DateTime day) {
    final d = dateOnly(day);
    if (d.isBefore(firstDate) || d.isAfter(lastDate)) return false;
    return selectable?.call(d) ?? true;
  }

  /// Whether there is an earlier month to show.
  bool get canGoBack => _month.isAfter(_monthOf(firstDate));

  /// Whether there is a later month to show, when the calendar shows [months]
  /// at once.
  bool canGoForward([int months = 1]) =>
      _addMonths(_month, months - 1).isBefore(_monthOf(lastDate));

  // Opens [months] at once on ones with days to choose: none stands after the
  // last day's month while an earlier one could be shown.
  void _open(int months) {
    final latest = _monthOf(_addMonths(_monthOf(lastDate), 1 - months));
    if (!_month.isAfter(latest)) return;
    final earliest = _monthOf(firstDate);
    _month = latest.isBefore(earliest) ? earliest : latest;
  }

  /// Moves on by [delta] months, or back when it is negative. Does nothing past
  /// the limits.
  void turn(int delta) {
    final next = _monthOf(_addMonths(_month, delta));
    if (next.isBefore(_monthOf(firstDate)) ||
        next.isAfter(_monthOf(lastDate))) {
      return;
    }
    _month = next;
    _focused = _clamp(_addMonths(_focused, delta));
    notifyListeners();
  }

  /// Moves the keyboard to [day] and shows its month. [months] is how many the
  /// calendar shows at once.
  void focus(DateTime day, {int months = 1}) {
    final d = _clamp(dateOnly(day));
    _focused = d;
    final m = _monthOf(d);
    if (m.isBefore(_month)) {
      _month = m;
    } else if (!m.isBefore(_monthOf(_addMonths(_month, months)))) {
      _month = _monthOf(_addMonths(m, -(months - 1)));
    }
    notifyListeners();
  }

  /// Moves the keyboard by [days].
  void moveFocus(int days, {int months = 1}) =>
      focus(_addDays(_focused, days), months: months);

  /// Moves the keyboard by [delta] months.
  void moveFocusMonths(int delta, {int months = 1}) =>
      focus(_addMonths(_focused, delta), months: months);

  // The day a pointer rests on, for a range's preview; null when it leaves.
  void _hover(DateTime? day) {
    final d = day == null ? null : dateOnly(day);
    if (_sameDay(d, _hovered) || (d == null && _hovered == null)) return;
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
        if (r == null || r.isComplete || d.isBefore(r.start)) {
          _range = RawDateRange(d);
        } else {
          _range = RawDateRange(r.start, d);
          _hovered = null;
        }
      case RawCalendarMode.multiple:
        if (!_days.remove(d)) _days.add(d);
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
    final offered = RawDateRange(_clamp(start), _clamp(end));
    return isSelectable(offered.start) && isSelectable(offered.end!)
        ? offered
        : null;
  }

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
    if (h == null || h.isBefore(r.start)) return null;
    return RawDateRange(r.start, h);
  }

  /// What the day builder gets for [day] in the month of [inMonth]. [label] is
  /// its number as text; null writes it with the digits 0 to 9.
  RawCalendarDayDetails dayOf(
    DateTime day, {
    required DateTime inMonth,
    String? label,
  }) {
    final d = dateOnly(day);
    final r = _range;
    final p = preview;
    final chosen = switch (mode) {
      RawCalendarMode.single => _sameDay(d, _selected),
      RawCalendarMode.range =>
        r != null && (_sameDay(d, r.start) || _sameDay(d, r.end)),
      RawCalendarMode.multiple => _days.contains(d),
    };
    return RawCalendarDayDetails(
      date: d,
      inMonth: d.month == inMonth.month && d.year == inMonth.year,
      isToday: _sameDay(d, currentDate),
      selected: chosen,
      isRangeStart: r != null && _sameDay(d, r.start),
      isRangeEnd: r != null && _sameDay(d, r.end),
      inRange: r != null && r.isComplete && r.contains(d),
      inPreview: p != null && p.contains(d),
      isPreviewEnd: p != null && _sameDay(d, p.end),
      enabled: isSelectable(d),
      focused: _sameDay(d, _focused),
      label: label,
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

/// What [RawCalendarDatePicker.dayBuilder] gets to draw a day.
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
    this._label,
  });

  /// The date.
  final DateTime date;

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

  /// Whether it can be selected.
  final bool enabled;

  /// Whether the keyboard is on it, also while the calendar doesn't have the
  /// focus. For a focus ring, use [WidgetState.focused].
  final bool focused;

  /// The number of the day, in the digits of the user's language. Show this and
  /// not `'${date.day}'`.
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
  });

  /// The first day of the month.
  final DateTime month;

  /// The name of the month, such as "March 2026".
  final String label;

  /// Shows the month before. Null when there is none, and for all but the first
  /// of several months.
  final VoidCallback? previous;

  /// Shows the month after. Null when there is none, and for all but the last
  /// of several months.
  final VoidCallback? next;
}

/// A calendar of one or more months in which the user selects days;
/// [controller] holds the selection.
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
    this.monthsBuilder,
    this.months = 1,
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

  /// Lays out several months; null puts them side by side.
  final Widget Function(BuildContext context, List<Widget> months)?
  monthsBuilder;

  /// How many months show at once, such as two for a range on a wide screen.
  final int months;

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
  /// screen reader skips those.
  final bool showOutsideDays;

  /// The smallest width of a day. When seven don't fit in the width, they
  /// overlap. 0 keeps each day in its column.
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
      ..addListener(_changed);
    _month = widget.controller.month;
    _turn = MonthTurn(
      vsync: this,
      canTurn: (way) => way < 0
          ? widget.controller.canGoBack
          : widget.controller.canGoForward(widget.months),
      turn: (way) => widget.controller.turn(way),
      changed: () => setState(() {}),
    );
    _node.addListener(_focusMoved);
  }

  @override
  void didUpdateWidget(RawCalendarDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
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
    widget.controller.removeListener(_changed);
    (widget.focusNode ?? _own)?.removeListener(_focusMoved);
    _focus.dispose();
    _turn.dispose();
    _own?.dispose();
    super.dispose();
  }

  void _changed() {
    if (widget.controller.month != _month) {
      _month = widget.controller.month;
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
      rawAnnounce(context, _dayLabel(widget.controller.focusedDay));
    }
    _onDays = onDays;
    _changed();
  }

  void _select(DateTime day) {
    // The keyboard's day can be one that can't be chosen: Enter does nothing there.
    if (!widget.controller.isSelectable(day)) return;
    widget.controller.select(day);
    widget.onChanged?.call(day);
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
    final c = widget.controller;
    final n = widget.months;
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    final day = c.focusedDay;
    final weekStart = (day.weekday - _firstWeekday) % 7;
    void move(int days) => c.moveFocus(days, months: n);
    if (key == LogicalKeyboardKey.arrowLeft) {
      move(rtl ? 1 : -1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      move(rtl ? -1 : 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      move(-7);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      move(7);
    } else if (key == LogicalKeyboardKey.home) {
      move(-weekStart);
    } else if (key == LogicalKeyboardKey.end) {
      move(6 - weekStart);
    } else if (key == LogicalKeyboardKey.pageUp) {
      c.moveFocusMonths(shift ? -12 : -1, months: n);
    } else if (key == LogicalKeyboardKey.pageDown) {
      c.moveFocusMonths(shift ? 12 : 1, months: n);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) _select(day);
    } else {
      return KeyEventResult.ignored;
    }
    if (c.mode == RawCalendarMode.range) c._hover(c.focusedDay);
    // The keyboard's day is no node's focus: a screen reader is told it,
    // and what scrolls round the grid shows it.
    if (c.focusedDay != day) {
      rawAnnounce(context, _dayLabel(c.focusedDay));
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
    return KeyEventResult.handled;
  }

  // The keyboard's day as last built, in its own month.
  BuildContext? _focusedCell;

  // Scrolls each scroll view round the grid (a popup's, the page's) the
  // least that shows the keyboard's day whole.
  void _reveal() {
    final cell = _focusedCell;
    if (!mounted || cell == null || !cell.mounted) return;
    cell.findRenderObject()?.showOnScreen();
  }

  Widget _monthGrid(BuildContext context, int index) {
    final c = widget.controller;
    final month = DateTime(c.month.year, c.month.month + index);
    final header = RawCalendarHeaderDetails(
      month: month,
      label: _monthLabel(month),
      previous: index == 0 && c.canGoBack ? () => c.turn(-1) : null,
      next: index == widget.months - 1 && c.canGoForward(widget.months)
          ? () => c.turn(1)
          : null,
    );
    final weekdays = [
      for (var i = 0; i < 7; i++) (_firstWeekday - 1 + i) % 7 + 1,
    ];
    // The keyboard's day is lit while the grid itself holds the focus, not
    // while a part inside it does (a header's arrow, which shows its own):
    // one part reads focused, as in Material's CalendarDatePicker.
    final focusShows = _keyboard && _node.hasPrimaryFocus;
    Widget cell(DateTime date, DateTime month) {
      final day = c.dayOf(
        date,
        inMonth: month,
        label: RawWidgetsLocalizations.of(context).formatDecimal(date.day),
      );
      if (!day.inMonth && !widget.showOutsideDays) {
        return const SizedBox.shrink();
      }
      final lit = day.focused && day.inMonth && focusShows;
      // The day is a tap target at the floor: a face smaller than it stands
      // in a target as tall as the floor and as wide as its column.
      Widget face = RawTapTargetPadding(
        child: RawButton(
          onPressed: day.enabled ? () => _select(date) : null,
          mouseCursor: widget.mouseCursor,
          selected: day.selected,
          semanticLabel: _dayLabel(date),
          semanticSelected: day.selected || day.inRange,
          enableFeedback: false,
          excludeSemantics: true,
          builder: (context, states, _) => widget.dayBuilder(context, day, {
            ...states,
            if (lit) WidgetState.focused,
          }),
        ),
      );
      // Above the target, so a neighbour's day leaves no empty node.
      if (!day.inMonth) face = ExcludeSemantics(child: face);
      if (c.mode == RawCalendarMode.range && day.enabled) {
        face = MouseRegion(onEnter: (_) => c._hover(date), child: face);
      }
      final shown = face;
      // The grid holds the focus and lights the keyboard's day: a day takes
      // none, and does not tell assistive technology it could.
      return RawNoFocusSemantics(
        child: ExcludeFocus(
          child: Builder(
            builder: (context) {
              if (day.focused && day.inMonth) _focusedCell = context;
              return shown;
            },
          ),
        ),
      );
    }

    Widget weeksOf(DateTime month) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final week in c.weeksOf(month, _firstWeekday))
          Row(
            children: [
              for (final d in week)
                Expanded(
                  child: widget.minDayWidth > 0
                      ? _AtLeastWide(
                          width: widget.minDayWidth,
                          child: cell(d, month),
                        )
                      : cell(d, month),
                ),
            ],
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
        ExcludeSemantics(
          child: Row(
            children: [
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
                key: ValueKey(DateTime(month.year, month.month + way)),
                isMoving: beside != 0,
                child: ExcludeSemantics(
                  excluding: way != 0,
                  child: weeksOf(DateTime(month.year, month.month + way)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    _focusedCell = null;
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
    );
  }
}

/// Makes [child] at least [width] wide, and centres it when that is more than
/// there is.
class _AtLeastWide extends SingleChildRenderObjectWidget {
  const _AtLeastWide({required this.width, required super.child});

  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAtLeastWide(width);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAtLeastWide renderObject,
  ) => renderObject.width = width;
}

class _RenderAtLeastWide extends RenderShiftedBox {
  _RenderAtLeastWide(this._width) : super(null);

  double _width;

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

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
