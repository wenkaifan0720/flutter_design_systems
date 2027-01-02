import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chip.dart';
import 'common.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'list.dart';
import 'menu_surface.dart';
import 'pane.dart';
import 'window_scope.dart';

/// A range of days, with its first and its last one.
///
/// {@category Forms}
@immutable
class MacOs9DateRange {
  /// The days from [start] to [end].
  const MacOs9DateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is MacOs9DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'MacOs9DateRange($start, $end)';
}

/// A calendar to choose a day, or with [MacOs9Calendar.range] a range of days.
///
/// With another [unit] it is a whole week, month, quarter or year, and the value
/// its first day.
///
/// A press on the name of the month shows the months of the year, and another
/// one the years. To type a date use a [MacOs9DateField].
///
/// ```dart
/// MacOs9Calendar(
///   selectedDate: due,
///   onDateChanged: (day) => setState(() => due = day),
/// )
/// ```
///
/// {@category Forms}
class MacOs9Calendar extends StatefulWidget {
  /// A calendar to choose one day.
  const MacOs9Calendar({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    this.unit = RawCalendarUnit.day,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.style,
  }) : namedRanges = const [],
       selectedRange = null,
       onRangeChanged = null,
       _isRange = false;

  /// A calendar to choose a range, with a press on its first day and one on its
  /// last.
  const MacOs9Calendar.range({
    super.key,
    required this.selectedRange,
    required this.onRangeChanged,
    this.unit = RawCalendarUnit.day,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.namedRanges = const [],
    this.autofocus = false,
    this.style,
  }) : selectedDate = null,
       onDateChanged = null,
       _isRange = true;

  /// The chosen day; null for none.
  final DateTime? selectedDate;

  /// Called with the new day; null disables the calendar.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range; null for none.
  final MacOs9DateRange? selectedRange;

  /// Called with the range when both its days are chosen; null disables the
  /// calendar.
  final ValueChanged<MacOs9DateRange>? onRangeChanged;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The first day that can be chosen; null for the year 1.
  final DateTime? firstDate;

  /// The last day that can be chosen; null for the year 9999.
  final DateTime? lastDate;

  /// The day with a ring; null for the device's date.
  final DateTime? currentDate;

  /// The first day of a week, such as [DateTime.monday]; null for the language's.
  final int? firstWeekday;

  /// Whether the weeks have their numbers; null for weeks from Monday on that are
  /// chosen whole.
  final bool? showWeekNumbers;

  /// Whether a day can be chosen; null allows all. With another [unit] it gets the
  /// first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Ranges that the user chooses by their name, such as the last 7 days. They
  /// stand beside the days, or above them where there is no room.
  final List<RawNamedDateRange> namedRanges;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style of its days, over [MacOs9ThemeData.calendarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`, each also
  /// for a day that is chosen.
  final MacOs9Style? style;

  final bool _isRange;

  bool get _isEnabled => (_isRange ? onRangeChanged : onDateChanged) != null;

  @override
  State<MacOs9Calendar> createState() => _MacOs9CalendarState();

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
        DiagnosticsProperty<MacOs9DateRange>(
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
      ..add(FlagProperty('enabled', value: _isEnabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

class _MacOs9CalendarState extends State<MacOs9Calendar> {
  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate ?? DateTime(1),
    lastDate: widget.lastDate ?? DateTime(9999, 12, 31),
    currentDate: widget.currentDate,
    unit: widget.unit,
    mode: widget._isRange ? RawCalendarMode.range : RawCalendarMode.single,
    selectedDate: widget.selectedDate,
    selectedRange: switch (widget.selectedRange) {
      final range? => RawDateRange(range.start, range.end),
      null => null,
    },
    selectable: (day) =>
        widget._isEnabled && (widget.selectableDayPredicate?.call(day) ?? true),
  );

  // What is chosen in the controller, as the widget is given it.
  Object? get _chosen {
    if (!widget._isRange) return _controller.selectedDate;
    return switch (_controller.selectedRange) {
      RawDateRange(:final start, :final end?) => MacOs9DateRange(
        start: start,
        end: end,
      ),
      _ => null,
    };
  }

  static Object? _given(MacOs9Calendar widget) {
    DateTime day(DateTime time) => DateTime(time.year, time.month, time.day);
    return switch (widget.selectedRange) {
      final range? => MacOs9DateRange(
        start: day(range.start),
        end: day(range.end),
      ),
      null => widget.selectedDate == null ? null : day(widget.selectedDate!),
    };
  }

  @override
  void didUpdateWidget(MacOs9Calendar old) {
    super.didUpdateWidget(old);
    final given = _given(widget);
    // The first day of a new range is chosen, and the app doesn't know it yet.
    final stays = given == _given(old) || given == _chosen;
    if (widget.firstDate == old.firstDate &&
        widget.lastDate == old.lastDate &&
        widget.currentDate == old.currentDate &&
        widget.unit == old.unit &&
        widget._isRange == old._isRange &&
        stays) {
      return;
    }
    final before = _controller;
    _controller = _make();
    WidgetsBinding.instance.addPostFrameCallback((_) => before.dispose());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(DateTime _) {
    switch (_chosen) {
      case final MacOs9DateRange range:
        widget.onRangeChanged?.call(range);
      case final DateTime day:
        widget.onDateChanged?.call(day);
    }
  }

  @override
  Widget build(BuildContext context) {
    final month = _month(context);
    if (widget.namedRanges.isEmpty) return month;
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final wide =
        (touched ? 170 : 130) * macOs9TimesOf(context, theme.textTheme.body);
    final days = touched ? _widest : _width(context);
    return LayoutBuilder(
      builder: (context, box) {
        final beside = box.maxWidth >= grid.size(wide + days + 24);
        final names = RawNamedDateRanges(
          controller: _controller,
          ranges: widget.namedRanges,
          onChanged: (_) => _changed(DateTime(0)),
          mouseCursor: SystemMouseCursors.basic,
          direction: beside ? Axis.vertical : Axis.horizontal,
          spacing: beside ? 0 : grid.size(6),
          rangeBuilder: beside
              ? _row
              : (context, range) => MacOs9Chip(
                  label: Text(range.label),
                  selected: range.selected,
                  enabled: range.onPressed != null,
                  onSelected: (_) => range.onPressed?.call(),
                  focusNode: range.focusNode,
                ),
        );
        return MacOs9Pane(
          layers: const [],
          child: beside
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: grid.size(8),
                  children: [
                    // The first name is on the line of the month's.
                    macOs9Padding(
                      context,
                      SizedBox(width: grid.size(wide), child: names),
                      top: math.max(
                        0,
                        2 +
                            (_top(context) -
                                    MacOs9MenuRow.heightOf(
                                      context,
                                      null,
                                      hasIcon: false,
                                    )) ~/
                                2,
                      ),
                    ),
                    month,
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: grid.size(8),
                  children: [names, month],
                ),
        );
      },
    );
  }

  static Widget _row(BuildContext context, RawNamedDateRangeDetails range) =>
      RawButton(
        focusNode: range.focusNode,
        onPressed: range.onPressed,
        selected: range.selected,
        semanticSelected: range.selected,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) => MacOs9MenuRow(
          label: range.label,
          isChecked: range.selected,
          states: states.difference(const {WidgetState.selected}),
        ),
      );

  // A page has the days of a month, and not its months or years.
  bool get _hasDays => widget.unit.index <= RawCalendarUnit.week.index;

  // The days of a week, and a column for its number.
  int _columns(BuildContext context) {
    final first =
        widget.firstWeekday ??
        RawWidgetsLocalizations.of(context).firstDayOfWeek;
    final isNumbered =
        widget.showWeekNumbers ??
        widget.unit == RawCalendarUnit.week && first == DateTime.monday;
    return _hasDays && isNumbered ? 8 : 7;
  }

  // How wide the days stand with a mouse.
  int _width(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final days = MacOs9StyleOf([
      widget.style,
      theme.calendarStyle,
    ], const {}).text(theme.textTheme.list);
    return _inside(
          context,
          math.max(26, macOs9WidthOf(context, '00', days) + 12),
        ) +
        6;
  }

  // How wide the days of [cell] pixels are, or the months or years, which divide
  // it by three or four.
  int _inside(BuildContext context, int cell, {bool isMost = false}) => _hasDays
      ? _columns(context) * cell
      : (7 * cell + (isMost ? 0 : 11)) ~/ 12 * 12;

  // How wide the days stand with a finger at most.
  static const int _widest = 400;

  // The height of the bar with the month.
  int _top(BuildContext context) {
    final body = MacOs9Theme.of(context).textTheme.body;
    return math.max(
      // The buttons in it grow with the letters.
      16 * macOs9TimesOf(context, body) +
          (MacOs9Theme.isTouched(context) ? 24 : 8),
      macOs9LineOf(context, body) + 8,
    );
  }

  Widget _month(BuildContext context) => MacOs9Theme.isTouched(context)
      ? LayoutBuilder(
          builder: (context, constraints) {
            final grid = MacOs9Grid.of(context);
            final room = math.min(constraints.maxWidth, grid.size(_widest));
            return _build(context, (room / grid.unit + 1e-6).floor());
          },
        )
      : _build(context, null);

  // With a finger it is [room] pixels wide, and with a mouse as its days need.
  Widget _build(BuildContext context, int? room) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final layers = [widget.style, theme.calendarStyle];
    final days = MacOs9StyleOf(layers, const {}).text(theme.textTheme.list);
    final heads = macOs9SmallTitle(context);
    final line = macOs9LineOf(context, days);
    final touched = room != null;
    final columns = _columns(context);
    final cell = touched
        ? (room - 6) ~/ columns
        : math.max(26, macOs9WidthOf(context, '00', days) + 12);
    final inside = _inside(context, cell, isMost: touched);
    final width = touched ? room : inside + 6;
    final beside = (width - inside) ~/ 2;
    final row = touched
        ? macOs9RowHeight(context, line)
        : line + (_hasDays ? 4 : 12);
    final top = _top(context);
    final head = macOs9LineOf(context, heads) + (touched ? 10 : 6);
    return MacOs9Paint(
      painter: (canvas) {
        final s = c.shades;
        macOs9ListFrame(canvas, c);
        // The bar with the month.
        canvas
          ..rect(2, 2, width - 4, top, c.frame)
          ..rect(2, 2, width - 5, 1, s[15])
          ..rect(2, 2, 1, top - 1, s[15])
          ..rect(3, top + 1, width - 5, 1, s[9])
          ..rect(width - 3, 3, 1, top - 2, s[9])
          ..rect(2, top + 2, width - 4, 1, s[0]);
      },
      child: SizedBox(
        width: grid.size(width),
        // As high as a month of six weeks, so that nothing below it moves.
        height: _hasDays
            ? grid.size(top + 3 + head + 6 * row + (touched ? 4 : 3))
            : null,
        child: macOs9Padding(
          context,
          MacOs9Align(
            alignment: Alignment.topCenter,
            child: RawCalendarDatePicker(
              controller: _controller,
              autofocus: widget.autofocus,
              firstWeekday: widget.firstWeekday,
              showWeekNumbers: columns == 8,
              // A week is chosen whole, also where it is in two months.
              showOutsideDays: widget.unit == RawCalendarUnit.week,
              mouseCursor: macOs9Cursor(layers),
              onChanged: _changed,
              headerBuilder: (context, header) => macOs9Padding(
                context,
                _Header(header, height: top),
                start: touched ? 0 : 1,
                end: touched ? 0 : 1,
                bottom: _hasDays || touched ? 0 : 3,
              ),
              weekdayBuilder: (context, weekday, _) => SizedBox(
                height: grid.size(head + 1),
                child: macOs9Padding(
                  context,
                  macOs9Label(
                    Text(l.formatNarrowWeekday(weekday)),
                    style: heads,
                    color: c.secondaryText,
                    alignment: Alignment.topCenter,
                  ),
                  top: touched ? 7 : 4,
                ),
              ),
              weekNumberBuilder: (context, _, label) => SizedBox(
                height: grid.size(row),
                child: MacOs9Align(
                  child: macOs9Label(
                    Text(label),
                    style: heads,
                    color: c.secondaryText,
                  ),
                ),
              ),
              weekBuilder: (context, week, states, days) =>
                  _WeekFace(states: states, child: days),
              dayBuilder: (context, day, states) => _DayFace(
                day: day,
                height: row,
                states: states,
                layers: layers,
              ),
            ),
          ),
          start: beside,
          top: 2,
          end: width - inside - beside,
          bottom: _hasDays ? 0 : 5,
        ),
      ),
    );
  }
}

// The name of the month between the two buttons that change it.
class _Header extends StatelessWidget {
  const _Header(this.header, {required this.height});

  final RawCalendarHeaderDetails header;
  final int height;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final times = macOs9TimesOf(context, theme.textTheme.body);
    final (start, end) = (touched ? 8 : 5, (touched ? 14 : 9) + 7 * times);
    Widget turn(MacOs9IconData icon, String label, VoidCallback? press) =>
        MacOs9IconButton(
          icon: MacOs9Icon(icon),
          semanticLabel: label,
          onPressed: press,
        );
    final zoom = header.zoomOut;
    return SizedBox(
      height: grid.size(height),
      child: MacOs9Row(
        children: [
          turn(MacOs9Icons.previous, header.previousLabel, header.previous),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final room = (constraints.maxWidth / grid.unit).floor();
                // In large letters a long name gets smaller ones.
                final words = macOs9Fitting(context, header.label, [
                  theme.textTheme.body,
                  macOs9SmallTitle(context),
                  macOs9LettersAt(context, macOs9FontFamily, 12),
                ], zoom == null ? room : room - start - end);
                Widget name(Color color) => macOs9Label(
                  Text(header.label),
                  style: words,
                  color: color,
                  alignment: Alignment.center,
                );
                return MacOs9Align(
                  child: Semantics(
                    header: true,
                    child: zoom == null
                        ? name(c.text)
                        : RawTapTargetPadding(
                            child: RawButton(
                              onPressed: zoom,
                              mouseCursor: SystemMouseCursors.basic,
                              builder: (context, own, _) {
                                final states = macOs9Shown(context, own);
                                final lit = states.contains(
                                  WidgetState.pressed,
                                );
                                return MacOs9Paint(
                                  minSize: (0, touched ? 30 : 20),
                                  painter: (canvas) {
                                    final w = canvas.width, h = canvas.height;
                                    if (states.contains(WidgetState.focused)) {
                                      macOs9FocusLines(
                                        canvas,
                                        0,
                                        0,
                                        w,
                                        h,
                                        c.focus,
                                      );
                                    }
                                    if (lit) {
                                      canvas.rect(0, 0, w, h, c.highlight);
                                    }
                                    canvas.picture(
                                      macOs9ArrowDown,
                                      w - (touched ? 8 : 5) - 7 * times,
                                      (h -
                                              macOs9ArrowDown.height * times +
                                              1) ~/
                                          2,
                                      c,
                                      color: lit
                                          ? c.onPressed
                                          : c.secondaryText,
                                      times: times,
                                    );
                                  },
                                  child: macOs9Padding(
                                    context,
                                    MacOs9Align(
                                      height: touched ? 30 : 20,
                                      child: name(lit ? c.onPressed : c.text),
                                    ),
                                    start: start,
                                    end: end,
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
          turn(MacOs9Icons.next, header.nextLabel, header.next),
        ],
      ),
    );
  }
}

// The days of a week that is chosen whole.
class _WeekFace extends StatelessWidget {
  const _WeekFace({required this.states, required this.child});

  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final shown = macOs9Shown(context, states);
    final gap = MacOs9Theme.isTouched(context) ? 4 : 1;
    return MacOs9Paint(
      painter: (canvas) {
        if (!shown.contains(WidgetState.pressed)) return;
        canvas.rect(0, gap, canvas.width, canvas.height - 2 * gap, c.selection);
      },
      foregroundPainter: (canvas) {
        if (!shown.contains(WidgetState.focused)) return;
        macOs9FocusLines(
          canvas,
          2,
          gap + 2,
          canvas.width - 4,
          canvas.height - 2 * gap - 4,
          c.focus,
        );
      },
      child: child,
    );
  }
}

// A day, or a month or a year where those are shown instead.
class _DayFace extends StatelessWidget {
  const _DayFace({
    required this.day,
    required this.height,
    required this.states,
    required this.layers,
  });

  final RawCalendarDayDetails day;
  final int height;
  final Set<WidgetState> states;
  final List<MacOs9Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final shown = macOs9Shown(context, states);
    final inMonth = day.inMonth;
    final isWeek = day.unit == RawCalendarUnit.week;
    final isDay = isWeek || day.unit == RawCalendarUnit.day;
    final isEnd = isWeek
        ? day.isChosen
        : inMonth && (day.selected || day.isRangeStart || day.isRangeEnd);
    final inRange = isWeek
        ? day.inBand
        : inMonth && (day.inRange || day.inPreview);
    final held = shown.contains(WidgetState.pressed) && day.enabled;
    final lit = isEnd || held;
    final look = MacOs9StyleOf(layers, {
      ...shown.difference({WidgetState.selected}),
      if (isEnd) WidgetState.selected,
    });
    final chosen = look.backgroundColor ?? c.highlight;
    final words = look.text(lit ? theme.textTheme.body : theme.textTheme.list);
    final ink =
        look.foregroundColor ??
        (lit
            ? c.onPressed
            : day.enabled && inMonth
            ? c.fieldText
            : c.disabledText);
    final touched = MacOs9Theme.isTouched(context);
    final gap = touched ? 4 : 1;
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, high = canvas.height - 2 * gap;
        if (inRange && !lit) canvas.rect(0, gap, w, high, c.selection);
        if (lit) {
          canvas
            ..rect(0, gap, w, high, chosen)
            ..rect(0, gap, w, 1, Color.lerp(chosen, c.accent.base, .6)!);
        }
        if (day.isToday && inMonth && isDay) {
          final ink = lit
              ? c.onPressed
              : c.isDark
              ? c.accent.light
              : c.accent.deep;
          if (touched) {
            macOs9Ring(canvas, (w - high) ~/ 2, gap, high, ink, 2);
          } else {
            // A ring would run through its figures.
            canvas.outline(1, gap + 1, w - 2, high - 2, ink);
          }
        }
        if (shown.contains(WidgetState.focused)) {
          macOs9FocusLines(canvas, 2, gap + 2, w - 4, high - 4, c.focus);
        }
      },
      child: SizedBox(
        height: MacOs9Grid.of(context).size(height),
        width: double.infinity,
        child: ExcludeSemantics(
          child: MacOs9Align(
            child: macOs9Label(Text(day.label), style: words, color: ink),
          ),
        ),
      ),
    );
  }
}
