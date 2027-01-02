import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'arrow_button.dart';
import 'common.dart';
import 'menu.dart';
import 'repeat.dart';
import 'spin.dart';
import 'title_bar.dart';
import 'unroll.dart';

final Win95Bitmap _back = Win95Bitmap(const [
  '...#..',
  '..##..',
  '.###..',
  '####..',
  '.###..',
  '..##..',
  '...#..',
]);
final Win95Bitmap _forward = Win95Bitmap(const [
  '#...',
  '##..',
  '###.',
  '####',
  '###.',
  '##..',
  '#...',
]);
final Win95Bitmap _largeBack = Win95Bitmap(const [
  '....#',
  '...##',
  '..###',
  '.####',
  '#####',
  '.####',
  '..###',
  '...##',
  '....#',
]);
final Win95Bitmap _largeForward = Win95Bitmap(const [
  '#....',
  '##...',
  '###..',
  '####.',
  '#####',
  '####.',
  '###..',
  '##...',
  '#....',
]);
// On the two small buttons beside the year.
final Win95Bitmap _dot = Win95Bitmap(const ['#']);

// Each row of the disc behind a chosen day, 23 pixels wide and 11 high.
const List<int> _disc = [9, 15, 19, 21, 23, 23, 23, 23, 21, 17, 11];

// The ring round today. In dark mode it has the colour of an error.
const Color _ring = Color(0xFFFF0000);

/// The month, the day with the keyboard and what is chosen in a [Win95Month].
class Win95MonthController extends RawCalendarController {
  /// A month with [selectedDate] or [selectedRange].
  Win95MonthController({
    DateTime? firstDate,
    DateTime? lastDate,
    super.mode,
    super.selectedDate,
    super.selectedRange,
    super.selectable,
    super.currentDate,
    this.onMoved,
  }) : super(
         firstDate: firstDate ?? DateTime(1753),
         lastDate: lastDate ?? DateTime(9999, 12, 31),
       );

  /// Called with the day that is chosen as the keyboard or the month moves.
  final ValueChanged<DateTime>? onMoved;

  /// Whether a month that begins with a week has a week of the month before it.
  bool hasWeekBefore = true;

  @override
  void focus(DateTime day, {int months = 1}) {
    super.focus(day, months: months);
    final chosen = selectedDate;
    if (mode != RawCalendarMode.single ||
        chosen == null ||
        chosen == focusedDay ||
        !isSelectable(focusedDay)) {
      return;
    }
    select(focusedDay);
    onMoved?.call(focusedDay);
  }

  /// Shows the month of [day], which is chosen already.
  void show(DateTime day) => super.focus(day);

  // Always six weeks, so that its height stays.
  @override
  List<List<DateTime>> weeksOf(DateTime month, int firstWeekday) {
    final first = DateTime(month.year, month.month);
    final before = (first.weekday - firstWeekday) % 7;
    final start = before == 0 && hasWeekBefore ? -6 : 1 - before;
    return [
      for (var week = 0; week < 6; week++)
        [
          for (var day = 0; day < 7; day++)
            DateTime(month.year, month.month, start + 7 * week + day),
        ],
    ];
  }
}

/// A month with its title, without an edge. With a mouse it has the size that
/// its text needs; with a finger it fills the width up to that of a phone.
class Win95Month extends StatefulWidget {
  /// Shows what [controller] has.
  const Win95Month({
    super.key,
    required this.controller,
    required this.onPicked,
    this.isList = false,
    this.autofocus = false,
    this.style,
  });

  /// What it shows.
  final Win95MonthController controller;

  /// Called with a day that was pressed, or chosen with Enter.
  final ValueChanged<DateTime> onPicked;

  /// Whether a field opened it. Then it always has the keyboard, and doesn't
  /// show it.
  final bool isList;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [Win95ThemeData.calendarStyle].
  final Win95Style? style;

  @override
  State<Win95Month> createState() => _Win95MonthState();
}

class _Win95MonthState extends State<Win95Month> {
  final FocusNode _node = FocusNode(debugLabel: 'Win95Month');

  // Whether the mouse was pressed on a day, and the day under it now.
  bool _isHeld = false;
  DateTime? _held;

  // Whether the year has its buttons.
  bool _yearOpen = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_key);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_key);
    _node.dispose();
    super.dispose();
  }

  // Home and End go to the first and the last day of the month.
  KeyEventResult _key(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        !_node.hasPrimaryFocus ||
        keys.isAltPressed ||
        keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final month = widget.controller.month;
    final day = switch (event.logicalKey) {
      LogicalKeyboardKey.home => month,
      LogicalKeyboardKey.end => DateTime(month.year, month.month + 1, 0),
      _ => null,
    };
    if (day == null) return KeyEventResult.ignored;
    widget.controller.focus(day);
    return KeyEventResult.handled;
  }

  void _pick(DateTime day) {
    widget.controller.show(day);
    widget.onPicked(day);
  }

  static DateTime? _dayAt(PointerEvent event) {
    final under = HitTestResult();
    WidgetsBinding.instance.hitTestInView(under, event.position, event.viewId);
    for (final entry in under.path) {
      if (entry.target case RenderMetaData(metaData: _Day(:final date))) {
        return date;
      }
    }
    return null;
  }

  void _hold(PointerEvent event) {
    final day = _dayAt(event);
    if (day == _held && _isHeld) return;
    setState(() {
      _isHeld = true;
      _held = day;
    });
  }

  void _letGo({bool choose = false}) {
    final day = _held;
    if (!_isHeld) return;
    setState(() {
      _isHeld = false;
      _held = null;
    });
    if (!choose || day == null || !widget.controller.isSelectable(day)) return;
    widget.controller.select(day);
    _pick(day);
  }

  @override
  Widget build(BuildContext context) => Win95Theme.isTouched(context)
      ? LayoutBuilder(
          builder: (context, constraints) => _build(
            context,
            Win95Grid.of(context).round(
              math.min(constraints.maxWidth, Win95Grid.of(context).size(378)),
            ),
          ),
        )
      : _build(context, null);

  Widget _build(BuildContext context, int? room) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final layers = [widget.style, theme.calendarStyle];
    final touched = room != null;
    final days = Win95StyleOf(layers, const {}).text(theme.textTheme.body);
    final heads = touched
        ? theme.textTheme.caption.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.body;
    final firstWeekday = words.firstDayOfWeek;
    final names = [
      for (var i = 0; i < 7; i++)
        _weekday(context, (firstWeekday - 1 + i) % 7 + 1, touched),
    ];
    final widest = [
      for (final name in names) win95WidthOf(context, name, heads),
    ].reduce(math.max);
    final line = win95LineOf(context, days);
    final cell = touched
        ? (room - 12) ~/ 7
        : math.max(win95WidthOf(context, '00', days) + 15, widest + 2);
    final width = touched ? room : 7 * cell - 1;
    final row = touched ? win95RowHeight(context, line) : line + 2;
    final title = touched
        ? win95RowHeight(context, 40)
        : win95LineOf(context, theme.textTheme.title) + 17;
    final top = touched ? 0 : 1;
    final headLine = win95LineOf(context, heads);
    final head = touched ? headLine + 9 : headLine + 1;
    final left = touched ? (width - 7 * cell) ~/ 2 : 1;
    final weeks = top + title + head + 1 + (touched ? 3 : 0);
    final end = weeks + 6 * row;
    final height = touched ? end + 2 : end + line + 2;
    widget.controller.hasWeekBefore = !touched;

    final picker = RawCalendarDatePicker(
      controller: widget.controller,
      focusNode: _node,
      autofocus: widget.autofocus,
      showOutsideDays: !touched,
      firstWeekday: firstWeekday,
      mouseCursor: win95Cursor(layers),
      onChanged: _pick,
      // The title itself is above it: it is wider than the days.
      headerBuilder: (context, header) => Semantics(
        label: header.label,
        child: SizedBox(height: grid.size(title), width: double.infinity),
      ),
      weekdayBuilder: (context, weekday, _) => SizedBox(
        height: grid.size(head + 1 + (touched ? 3 : 0)),
        child: win95Padding(
          context,
          Win95Align(
            alignment: Alignment.topCenter,
            child: win95Label(
              context,
              Text(names[(weekday - firstWeekday) % 7]),
              style: heads,
              color: touched || c.isDark ? c.link : c.title,
            ),
          ),
          top: touched ? 5 : 1,
        ),
      ),
      dayBuilder: (context, day, states) => MetaData(
        metaData: _Day(day.date),
        child: RawGestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          // The mouse is followed from day to day until it is let go.
          gestures: {
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                  () => EagerGestureRecognizer(
                    supportedDevices: {PointerDeviceKind.mouse},
                    allowedButtonsFilter: (buttons) =>
                        buttons == kPrimaryButton,
                  ),
                  (_) {},
                ),
          },
          child: _DayFace(
            day: day,
            height: row,
            states: states,
            isHeld: _isHeld && day.date == _held,
            showsFocus: !widget.isList,
            layers: layers,
          ),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: widget.controller,
      child: Listener(
        onPointerDown: (event) {
          if (event.kind != PointerDeviceKind.mouse ||
              event.buttons != kPrimaryButton ||
              _dayAt(event) == null) {
            return;
          }
          _node.requestFocus();
          _hold(event);
        },
        onPointerMove: (event) {
          if (_isHeld) _hold(event);
        },
        onPointerUp: (_) => _letGo(choose: true),
        onPointerCancel: (_) => _letGo(),
        child: picker,
      ),
      builder: (context, picker) => Win95Paint(
        painter: (canvas) => canvas.rect(
          touched ? 8 : 5,
          top + title + head,
          width - (touched ? 16 : 7),
          1,
          c.fieldText,
        ),
        child: SizedBox(
          width: grid.size(width),
          height: grid.size(height),
          child: Stack(
            children: [
              PositionedDirectional(
                top: grid.size(top),
                start: grid.size(left),
                width: grid.size(7 * cell),
                child: picker!,
              ),
              PositionedDirectional(
                top: grid.size(top),
                start: grid.size(top),
                width: grid.size(width - top),
                height: grid.size(title),
                child: _Title(
                  controller: widget.controller,
                  width: width - top,
                  height: title,
                  isTouched: touched,
                  yearOpen: _yearOpen,
                  onYear: (open) => setState(() => _yearOpen = open),
                ),
              ),
              if (!touched)
                PositionedDirectional(
                  top: grid.size(end),
                  start: 0,
                  end: 0,
                  height: grid.size(line + 2),
                  child: _Today(
                    day: widget.controller.currentDate,
                    onPressed:
                        widget.controller.isSelectable(
                          widget.controller.currentDate,
                        )
                        ? () {
                            final today = widget.controller.currentDate;
                            widget.controller.select(today);
                            _pick(today);
                          }
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// That desktop has three letters in English, where others have two.
String _weekday(BuildContext context, int weekday, bool touched) {
  final words = RawWidgetsLocalizations.of(context);
  if (touched) return words.formatNarrowWeekday(weekday);
  final name = words.formatWeekday(weekday);
  final language = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
  return language == 'en'
      ? name.substring(0, 3)
      : words.formatShortWeekday(weekday);
}

// The day at a place, for a mouse that is held.
class _Day {
  const _Day(this.date);

  final DateTime date;
}

class _DayFace extends StatelessWidget {
  const _DayFace({
    required this.day,
    required this.height,
    required this.states,
    required this.isHeld,
    required this.showsFocus,
    required this.layers,
  });

  final RawCalendarDayDetails day;
  final int height;
  final Set<WidgetState> states;
  final bool isHeld;
  final bool showsFocus;
  final List<Win95Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final touched = Win95Theme.isTouched(context);
    final inMonth = day.inMonth;
    final isEnd =
        inMonth &&
        (day.selected || (day.isPreviewEnd && !day.isRangeStart) || false);
    final inRange = inMonth && (day.inRange || day.inPreview);
    final look = Win95StyleOf(layers, {
      ...states.difference({WidgetState.selected}),
      if (isEnd) WidgetState.selected,
    });
    final chosen = look.backgroundColor ?? c.selection;
    final words = look.text(theme.textTheme.body);
    final held = isHeld || (touched && states.contains(WidgetState.pressed));
    final focused = showsFocus && states.contains(WidgetState.focused);
    final lit = isEnd || (inRange && !touched);
    final ink =
        look.foregroundColor ??
        (lit
            ? c.onSelection
            : day.enabled && inMonth
            ? c.fieldText
            : c.disabledText);
    final starts = day.isRangeStart, ends = day.isRangeEnd || day.isPreviewEnd;
    return Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (touched) {
          final y = (h - 30) ~/ 2;
          if (inRange) canvas.rect(0, y, w, 30, c.rangeField);
          if (isEnd) canvas.rect(0, y, w, 30, chosen);
          if (day.isToday && inMonth) {
            _oval(
              canvas,
              (w - 30) ~/ 2,
              y,
              30,
              30,
              isEnd ? const Color(0xFFFF6060) : c.error,
              2,
            );
          }
        } else {
          final discWidth = (w - 4) | 1, discHeight = h - 4;
          final x = (w - discWidth + 1) ~/ 2;
          if (inRange) {
            final from = starts ? w ~/ 2 : 0;
            canvas.rect(
              from,
              2,
              (ends ? w ~/ 2 : w) - from,
              discHeight,
              chosen,
            );
          }
          if (isEnd) _oval(canvas, x, 2, discWidth, discHeight, chosen);
          if (day.isToday && inMonth) {
            _oval(canvas, 0, 1, w, h - 2, c.isDark ? c.error : _ring, 2);
          }
        }
        if (held || focused) {
          canvas.dots(0, 0, w, h, lit ? c.onSelection : c.fieldText);
        }
      },
      child: SizedBox(
        height: Win95Grid.of(context).size(height),
        width: double.infinity,
        child: ExcludeSemantics(
          child: Win95Align(
            child: win95Label(
              context,
              Text(day.label),
              style: words,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }
}

// An oval, or with [line] a ring of that many pixels.
void _oval(
  Win95Canvas canvas,
  int x,
  int y,
  int w,
  int h,
  Color color, [
  int? line,
]) {
  for (var row = 0; row < h; row++) {
    final wide = _rowOf(w, h, row);
    final inside = line == null || row < line || row >= h - line
        ? 0
        : _rowOf(w - 2 * line, h - 2 * line, row - line);
    final from = x + (w - wide) ~/ 2, side = (wide - inside) ~/ 2;
    if (inside == 0) {
      canvas.rect(from, y + row, wide, 1, color);
    } else {
      canvas
        ..rect(from, y + row, side, 1, color)
        ..rect(from + wide - side, y + row, side, 1, color);
    }
  }
}

// How wide [row] of an oval is, in pixels: as many more or less than [w] on both
// sides.
int _rowOf(int w, int h, int row) {
  if (w == 23 && h == 11) return _disc[row];
  final up = (2 * row + 1 - h) / h;
  final wide = w * math.sqrt(1 - up * up);
  return w - 2 * ((w - wide) / 2).round();
}

// Today under the days.
class _Today extends StatelessWidget {
  const _Today({required this.day, required this.onPressed});

  final DateTime day;
  final VoidCallback? onPressed;

  // In the order of a date field, such as 1/16/2027.
  static String _write(BuildContext context, DateTime day) {
    final words = RawWidgetsLocalizations.of(context);
    String number(int value, String letters) =>
        (letters.length == 2 && value < 10 ? words.formatDecimal(0) : '') +
        words.formatDecimal(value);
    return words.dateFieldPattern.replaceAllMapped(
      RegExp('M+|d+|y+'),
      (match) => switch (match[0]!) {
        final m when m.startsWith('M') => number(day.month, m),
        final d when d.startsWith('d') => number(day.day, d),
        _ => words.formatYear(day),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final label = RawWidgetsLocalizations.of(context).currentDateLabel;
    final text = '$label: ${_write(context, day)}';
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: text,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: onPressed == null ? null : (_) => onPressed!(),
        child: Win95Paint(
          painter: (canvas) => _oval(
            canvas,
            3,
            2,
            27,
            canvas.height - 3,
            c.isDark ? c.error : _ring,
            2,
          ),
          child: win95Padding(
            context,
            win95Label(
              context,
              Text(text),
              style: theme.textTheme.title,
              color: onPressed == null ? c.disabledText : c.fieldText,
              alignment: AlignmentDirectional.topStart,
            ),
            start: 32,
            top: 2,
          ),
        ),
      ),
    );
  }
}

// The month and the year over the days, with a button on each side.
class _Title extends StatelessWidget {
  const _Title({
    required this.controller,
    required this.width,
    required this.height,
    required this.isTouched,
    required this.yearOpen,
    required this.onYear,
  });

  final Win95MonthController controller;
  final int width;
  final int height;
  final bool isTouched;
  final bool yearOpen;
  final ValueChanged<bool> onYear;

  // With a mouse the chosen day goes to the other month. A finger only looks at
  // it.
  void _go(int months) =>
      isTouched ? controller.turn(months) : controller.moveFocusMonths(months);

  bool _has(DateTime month) =>
      !month.isAfter(controller.lastDate) &&
      !DateTime(month.year, month.month + 1, 0).isBefore(controller.firstDate);

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final style = theme.textTheme.title;
    final times = win95TimesOf(context, style);
    final line = win95LineOf(context, style);
    final month = controller.month;

    // Some languages write the year first.
    final label = words.formatMonthYear(month), year = words.formatYear(month);
    final at = label.indexOf(year);
    final after = at < 0 ? '' : label.substring(at + year.length).trim();
    final name =
        (at < 0
                ? label
                : at == 0
                ? after
                : label.substring(0, at))
            .trim();
    final whole = win95WidthOf(context, label, style);
    final start = (width - whole) ~/ 2;
    final yearWidth = at < 0 ? 0 : win95WidthOf(context, year, style);
    final nameWidth = win95WidthOf(context, name, style);
    final yearAt = at == 0
        ? start
        : start +
              win95WidthOf(
                context,
                label.substring(0, at + year.length),
                style,
              ) -
              yearWidth;
    final nameAt = at == 0 ? start + whole - nameWidth : start;
    final textTop = (height - line) ~/ 2;

    final buttonWidth = isTouched ? 40 : 21 * times;
    final buttonHeight = isTouched ? 34 : 16 * times;
    final buttonTop = isTouched
        ? (height - buttonHeight) ~/ 2
        : (height - buttonHeight - 1) ~/ 2;

    Widget turn({required bool isNext}) {
      final can = isNext ? controller.canGoForward() : controller.canGoBack;
      void step() => _go(isNext ? 1 : -1);
      return PositionedDirectional(
        top: 0,
        bottom: 0,
        start: isNext ? null : 0,
        end: isNext ? 0 : null,
        child: Semantics(
          container: true,
          button: true,
          enabled: can,
          label: isNext ? words.nextMonthTooltip : words.previousMonthTooltip,
          onTap: can ? step : null,
          child: Win95Repeat(
            onStep: can ? step : null,
            first: const Duration(milliseconds: 385),
            next: const Duration(milliseconds: 385),
            builder: (context, states) => win95Padding(
              context,
              SizedBox(
                width: grid.size(buttonWidth),
                child: Win95ArrowFace(
                  arrow: switch ((isTouched, isNext)) {
                    (true, true) => _largeForward,
                    (true, false) => _largeBack,
                    (false, true) => _forward,
                    (false, false) => _back,
                  },
                  times: times,
                  states: states,
                ),
              ),
              start: isNext || isTouched ? 3 : 4,
              end: 3,
              top: buttonTop,
              bottom: height - buttonTop - buttonHeight,
            ),
          ),
        ),
      );
    }

    Widget word(String text, {Color? color}) => win95Label(
      context,
      Text(text),
      style: style,
      color: color ?? c.onTitle,
      alignment: AlignmentDirectional.topStart,
    );

    Widget years() {
      final boxWidth = yearWidth + 7, boxHeight = line + 4;
      final spinWidth = isTouched ? 80 : 18 * times;
      final room = width - (isTouched ? 46 : 3 + buttonWidth);
      final box = math.min(yearAt - 1, room - boxWidth - 1 - spinWidth);
      final spinTop = isTouched ? buttonTop : textTop - 3;
      final spinHeight = isTouched ? buttonHeight : boxHeight;
      Widget spin({required bool isNext}) {
        final to = DateTime(month.year + (isNext ? 1 : -1), month.month);
        return Win95Repeat(
          onStep: _has(to) ? () => _go(isNext ? 12 : -12) : null,
          first: const Duration(milliseconds: 600),
          next: const Duration(milliseconds: 100),
          builder: (context, states) => isTouched
              ? Win95SpinFace(isIncrement: isNext, states: states)
              : Win95ArrowFace(
                  arrow: _dot,
                  times: times,
                  at: 3,
                  sinks: true,
                  states: states,
                ),
        );
      }

      return PositionedDirectional(
        start: grid.size(box),
        top: 0,
        bottom: 0,
        width: grid.size(boxWidth + 1 + spinWidth),
        child: TapRegion(
          onTapOutside: (_) => onYear(false),
          child: Semantics(
            container: true,
            label: words.dateFieldYearLabel,
            value: year,
            increasedValue: words.formatYear(DateTime(month.year + 1)),
            decreasedValue: words.formatYear(DateTime(month.year - 1)),
            onIncrease: () => _go(12),
            onDecrease: () => _go(-12),
            excludeSemantics: true,
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  top: grid.size(textTop - 3),
                  width: grid.size(boxWidth),
                  height: grid.size(boxHeight),
                  child: Win95Paint(
                    painter: (canvas) => canvas
                      ..rect(0, 0, canvas.width, canvas.height, c.face)
                      ..outline(
                        0,
                        0,
                        canvas.width,
                        canvas.height,
                        c.darkShadow,
                      ),
                    child: win95Padding(
                      context,
                      word(year, color: c.text),
                      start: 3,
                      top: 2,
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 0,
                  top: grid.size(spinTop),
                  width: grid.size(spinWidth),
                  height: grid.size(spinHeight),
                  child: isTouched
                      ? Row(
                          children: [
                            Expanded(child: spin(isNext: false)),
                            Expanded(child: spin(isNext: true)),
                          ],
                        )
                      : Win95Paint(
                          painter: (canvas) => canvas
                            ..rect(0, 0, canvas.width, canvas.height, c.face)
                            ..outline(
                              0,
                              0,
                              canvas.width,
                              canvas.height,
                              c.darkShadow,
                            ),
                          child: Padding(
                            padding: EdgeInsets.all(grid.unit),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: grid.size((line + 1) ~/ 2),
                                  child: spin(isNext: true),
                                ),
                                const Spacer(),
                                SizedBox(
                                  height: grid.size((line + 1) ~/ 2),
                                  child: spin(isNext: false),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Win95Paint(
      painter: (canvas) => isTouched && win95IsLate(context)
          ? win95TitleGround(canvas, c.title, c.titleEnd, canvas.width)
          : canvas.rect(0, 0, canvas.width, canvas.height, c.title),
      child: Stack(
        children: [
          PositionedDirectional(
            start: grid.size(nameAt),
            top: 0,
            bottom: 0,
            child: _MonthName(
              entries: [
                for (var i = 1; i <= 12; i++)
                  Win95MenuEntry(
                    label: words.formatMonth(DateTime(month.year, i)),
                    onPressed: _has(DateTime(month.year, i))
                        ? () => _go(i - month.month)
                        : null,
                  ),
              ],
              semanticLabel: name,
              child: win95Padding(context, word(name), top: textTop),
            ),
          ),
          if (at >= 0 && !yearOpen)
            PositionedDirectional(
              start: grid.size(yearAt),
              top: 0,
              bottom: 0,
              child: Semantics(
                container: true,
                button: true,
                label: year,
                onTap: () => onYear(true),
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (press) {
                    if (press.kind == PointerDeviceKind.mouse) onYear(true);
                  },
                  onTap: () => onYear(true),
                  child: win95Padding(context, word(year), top: textTop),
                ),
              ),
            ),
          turn(isNext: false),
          turn(isNext: true),
          if (at >= 0 && yearOpen) years(),
        ],
      ),
    );
  }
}

// The name of the month, which opens a menu of all months where it is pressed.
class _MonthName extends StatelessWidget {
  const _MonthName({
    required this.entries,
    required this.semanticLabel,
    required this.child,
  });

  final List<Win95MenuEntry> entries;
  final String semanticLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) => Win95MenuAnchor(
    isAtPointer: true,
    menu: Win95Menu(
      entries: entries,
      semanticLabel: RawWidgetsLocalizations.of(context).dateFieldMonthLabel,
      builder: (context, anchor) => Semantics(
        container: true,
        button: true,
        expanded: anchor.isOpen,
        label: semanticLabel,
        onTap: anchor.toggle,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (tap) => switch (tap.kind) {
            // It has opened it already.
            PointerDeviceKind.mouse => null,
            _ when anchor.isOpen => anchor.close(),
            _ => anchor.controller.open(position: tap.localPosition),
          },
          child: child,
        ),
      ),
    ),
  );
}
