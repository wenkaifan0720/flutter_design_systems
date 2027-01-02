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
import 'common.dart';
import 'looks.dart';
import 'menu.dart';
import 'panel_looks.dart';
import 'repeat.dart';
import 'spin.dart';

/// The month, the day with the keyboard and what is chosen in a [WinXpMonth].
class WinXpMonthController extends RawCalendarController {
  /// A month with [selectedDate] or [selectedRange].
  WinXpMonthController({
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
class WinXpMonth extends StatefulWidget {
  /// Shows what [controller] has.
  const WinXpMonth({
    super.key,
    required this.controller,
    required this.onPicked,
    this.isList = false,
    this.autofocus = false,
    this.style,
  });

  /// What it shows.
  final WinXpMonthController controller;

  /// Called with a day that was pressed, or chosen with Enter.
  final ValueChanged<DateTime> onPicked;

  /// Whether a field opened it. Then it always has the keyboard, and doesn't
  /// show it.
  final bool isList;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [WinXpThemeData.calendarStyle].
  final WinXpStyle? style;

  @override
  State<WinXpMonth> createState() => _WinXpMonthState();
}

class _WinXpMonthState extends State<WinXpMonth> {
  final FocusNode _node = FocusNode(debugLabel: 'WinXpMonth');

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
  Widget build(BuildContext context) => WinXpTheme.isTouched(context)
      ? LayoutBuilder(
          builder: (context, constraints) => _build(
            context,
            WinXpGrid.of(context).round(
              math.min(constraints.maxWidth, WinXpGrid.of(context).size(378)),
            ),
          ),
        )
      : _build(context, null);

  Widget _build(BuildContext context, int? room) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final layers = [widget.style, theme.calendarStyle];
    final touched = room != null;
    final days = WinXpStyleOf(layers, const {}).text(theme.textTheme.body);
    final heads = touched
        ? theme.textTheme.caption.copyWith(fontWeight: FontWeight.w700)
        : days.copyWith(fontWeight: FontWeight.w700);
    final firstWeekday = words.firstDayOfWeek;
    final names = [
      for (var i = 0; i < 7; i++)
        _weekday(context, (firstWeekday - 1 + i) % 7 + 1, touched),
    ];
    final widest = [
      for (final name in names) winXpWidthOf(context, name, heads),
    ].reduce(math.max);
    final line = winXpLineOf(context, days);
    final cell = touched
        ? (room - 12) ~/ 7
        : math.max(winXpWidthOf(context, '00', days) + 15, widest + 6);
    final width = touched ? room : 7 * cell + 8;
    final row = touched ? winXpRowHeight(context, line) : line + 5;
    final title = touched
        ? winXpRowHeight(context, 40)
        : winXpLineOf(context, theme.textTheme.title) + 13;
    const top = 0;
    final headLine = winXpLineOf(context, heads);
    final head = touched ? headLine + 9 : headLine + 4;
    final left = touched ? (width - 7 * cell) ~/ 2 : 4;
    final weeks = top + title + head + 1 + (touched ? 3 : 0);
    final end = weeks + 6 * row;
    final height = touched ? end + 2 : end + line + 8;
    widget.controller.hasWeekBefore = !touched;

    final picker = RawCalendarDatePicker(
      controller: widget.controller,
      focusNode: _node,
      autofocus: widget.autofocus,
      showOutsideDays: !touched,
      firstWeekday: firstWeekday,
      mouseCursor: winXpCursor(layers),
      onChanged: _pick,
      // The title itself is above it: it is wider than the days.
      headerBuilder: (context, header) => Semantics(
        label: header.label,
        child: SizedBox(height: grid.size(title), width: double.infinity),
      ),
      weekdayBuilder: (context, weekday, _) => SizedBox(
        height: grid.size(head + 1 + (touched ? 3 : 0)),
        child: winXpPadding(
          context,
          WinXpAlign(
            alignment: Alignment.topCenter,
            child: winXpLabel(
              context,
              Text(names[(weekday - firstWeekday) % 7]),
              style: heads,
              color: c.heading,
            ),
          ),
          top: touched ? 5 : 3,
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
      builder: (context, picker) => WinXpPaint(
        painter: (canvas) {
          final side = touched ? 8 : 4;
          canvas.rect(side, top + title + head, width - 2 * side, 1, c.line);
          if (!touched) canvas.rect(4, end + 1, width - 8, 1, c.line);
        },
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
                start: 0,
                width: grid.size(width),
                height: grid.size(title),
                child: _Title(
                  controller: widget.controller,
                  width: width,
                  height: title,
                  isTouched: touched,
                  yearOpen: _yearOpen,
                  onYear: (open) => setState(() => _yearOpen = open),
                ),
              ),
              if (!touched)
                PositionedDirectional(
                  top: grid.size(end + 2),
                  start: 0,
                  end: 0,
                  height: grid.size(line + 6),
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

// With a mouse there is room for three letters in English, where others have two.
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
  final List<WinXpStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final touched = WinXpTheme.isTouched(context);
    final inMonth = day.inMonth;
    final isEnd =
        inMonth &&
        (day.selected || (day.isPreviewEnd && !day.isRangeStart) || false);
    final inRange = inMonth && (day.inRange || day.inPreview);
    final look = WinXpStyleOf(layers, {
      ...states.difference({WidgetState.selected}),
      if (isEnd) WidgetState.selected,
    });
    final chosen = look.backgroundColor ?? c.selection;
    final words = look.text(theme.textTheme.body);
    final held = isHeld || (touched && states.contains(WidgetState.pressed));
    final focused = showsFocus && states.contains(WidgetState.focused);
    final ink =
        look.foregroundColor ??
        (isEnd
            ? c.onSelection
            : day.enabled && inMonth
            ? c.fieldText
            : c.disabledText);
    return WinXpPaint(
      painter: (canvas) {
        final w = canvas.width;
        final y = touched ? (canvas.height - 33) ~/ 2 : 1;
        final h = touched ? 33 : canvas.height - 2;
        final ground = isEnd
            ? chosen
            : inRange
            ? winXpRangeGround(c)
            : null;
        if (ground != null) canvas.rect(0, y, w, h, ground);
        if (day.isToday && inMonth) {
          final ring = winXpTodayRing(c);
          final color = isEnd ? Color.lerp(ring, c.onSelection, .4)! : ring;
          for (var i = 0; i < (touched ? 2 : 1); i++) {
            canvas.outline(i, y + i, w - 2 * i, h - 2 * i, color);
          }
        }
        if (held || focused) {
          final dot = winXpDotOn(ground ?? c.field);
          canvas.dots(1, y + 1, w - 2, h - 2, (_, _) => dot);
        }
      },
      child: SizedBox(
        height: WinXpGrid.of(context).size(height),
        width: double.infinity,
        child: ExcludeSemantics(
          child: WinXpAlign(
            child: winXpLabel(
              context,
              Text(day.label),
              style: isEnd
                  ? words.copyWith(fontWeight: FontWeight.w700)
                  : words,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }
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
    final theme = WinXpTheme.of(context);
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
        child: WinXpPaint(
          painter: (canvas) =>
              canvas.outline(8, 3, 20, canvas.height - 6, winXpTodayRing(c)),
          child: winXpPadding(
            context,
            winXpLabel(
              context,
              Text(text),
              style: theme.textTheme.title,
              color: onPressed == null ? c.disabledText : c.fieldText,
              alignment: AlignmentDirectional.topStart,
            ),
            start: 34,
            top: 3,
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

  final WinXpMonthController controller;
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
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final style = theme.textTheme.title;
    final times = winXpTimesOf(context, style);
    final line = winXpLineOf(context, style);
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
    final whole = winXpWidthOf(context, label, style);
    final start = (width - whole) ~/ 2;
    final yearWidth = at < 0 ? 0 : winXpWidthOf(context, year, style);
    final nameWidth = winXpWidthOf(context, name, style);
    final yearAt = at == 0
        ? start
        : start +
              winXpWidthOf(
                context,
                label.substring(0, at + year.length),
                style,
              ) -
              yearWidth;
    final nameAt = at == 0 ? start + whole - nameWidth : start;
    final textTop = (height - line) ~/ 2;

    final buttonWidth = isTouched ? 40 : 20 * times;
    final (signWidth, signHeight) = isTouched ? (6, 11) : (4, 7);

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
          child: WinXpRepeat(
            onStep: can ? step : null,
            first: const Duration(milliseconds: 385),
            next: const Duration(milliseconds: 385),
            builder: (context, states) => WinXpPaint(
              painter: (canvas) {
                final w = canvas.width, h = canvas.height;
                final lit = states.contains(WidgetState.pressed)
                    ? .32
                    : states.contains(WidgetState.hovered)
                    ? .18
                    : .0;
                if (lit > 0) {
                  canvas.rect(0, 0, w, h, c.onSelection.withValues(alpha: lit));
                }
                canvas.surface(
                  winXpTurnSign(
                    can ? c.onSelection : c.onSelection.withValues(alpha: .4),
                    isNext: isNext,
                    large: isTouched,
                  ),
                  area: (
                    x: (w - signWidth * times) ~/ 2,
                    y: (h - signHeight * times) ~/ 2,
                    w: signWidth,
                    h: signHeight,
                  ),
                  times: times,
                );
              },
              child: SizedBox(
                width: grid.size(buttonWidth),
                height: double.infinity,
              ),
            ),
          ),
        ),
      );
    }

    Widget word(String text, {Color? color}) => winXpLabel(
      context,
      Text(text),
      style: style,
      color: color ?? c.onSelection,
      alignment: AlignmentDirectional.topStart,
    );

    Widget years() {
      final spins = WinXpSpin.widthOf(context);
      final boxWidth = yearWidth + 9 + grid.ceil(spins);
      final boxHeight = math.min(height, isTouched ? 36 : line + 9);
      final room = width - buttonWidth - 3;
      final box = math.min(yearAt - 5, room - boxWidth);
      Widget spin({required bool isNext}) {
        final to = DateTime(month.year + (isNext ? 1 : -1), month.month);
        return WinXpSpinButton(
          isIncrement: isNext,
          onStep: _has(to) ? () => _go(isNext ? 12 : -12) : null,
        );
      }

      return PositionedDirectional(
        start: grid.size(box),
        top: grid.size((height - boxHeight) ~/ 2),
        width: grid.size(boxWidth),
        height: grid.size(boxHeight),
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
            child: WinXpSpin(
              onPressed: null,
              decrement: spin(isNext: false),
              increment: spin(isNext: true),
              field: WinXpPaint(
                painter: (canvas) => winXpFieldBox(canvas, c),
                child: SizedBox.expand(
                  child: winXpPadding(
                    context,
                    word(year, color: c.fieldText),
                    start: 5,
                    top: (boxHeight - line) ~/ 2,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return WinXpPaint(
      painter: (canvas) => canvas.surface(winXpMonthHeadLook(c, canvas.height)),
      child: Stack(
        children: [
          PositionedDirectional(
            start: grid.size(nameAt),
            top: 0,
            bottom: 0,
            child: _MonthName(
              entries: [
                for (var i = 1; i <= 12; i++)
                  WinXpMenuEntry(
                    label: words.formatMonth(DateTime(month.year, i)),
                    onPressed: _has(DateTime(month.year, i))
                        ? () => _go(i - month.month)
                        : null,
                  ),
              ],
              semanticLabel: name,
              child: winXpPadding(context, word(name), top: textTop),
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
                  child: winXpPadding(context, word(year), top: textTop),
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

// The name of the month, which opens a menu of all months.
class _MonthName extends StatelessWidget {
  const _MonthName({
    required this.entries,
    required this.semanticLabel,
    required this.child,
  });

  final List<WinXpMenuEntry> entries;
  final String semanticLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) => WinXpMenu(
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
        onTap: anchor.toggle,
        child: child,
      ),
    ),
  );
}
