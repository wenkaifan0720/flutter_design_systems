import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;

import 'fields_more.dart' show RetroDesktopFormField;
import 'parts/face.dart'
    show
        retroDesktopErrorEdge,
        retroDesktopErrorLine,
        retroDesktopFieldNote,
        retroDesktopSurface;

import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'acts.dart';
import 'controls.dart';
import 'entries.dart';

import 'glyphs.dart';
import 'parts/caps.dart';
import 'parts/face.dart' show retroDesktopEdgeWidth;
import 'parts/common.dart' show retroDesktopHeldWell, retroDesktopSunkenBox;
import 'parts/layout.dart' show RetroDesktopReach;
import 'parts/month_name.dart';
import 'localizations.dart';
import 'pickers_more.dart' show RetroDesktopCalendar;
import 'press.dart';
import 'raised.dart';
import 'theme.dart';
import 'tokens.dart';

export 'package:ui_core/ui_core.dart' show RawCalendarUnit, RawTimeRange;

// The space on both sides of a figure, for its highlight.
const double _figureRoom = 1;

DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);
DateTime _month(DateTime date) => DateTime(date.year, date.month);

/// A calendar to choose a day from.
///
/// With a keyboard, the arrow keys move by a day or a week, and Page Up and Page Down by a month. A press on the month's
/// name shows the months of the year. In a form, use a [RetroDesktopDateField].
///
/// With [unit] it is for a whole week, month, quarter or year, and [value] is its first day.
///
/// ```dart
/// RetroDesktopDatePicker(value: DateTime(2026, 11, 6), onChanged: (_) {})
/// ```
class RetroDesktopDatePicker extends StatefulWidget {
  /// A calendar that shows [value].
  const RetroDesktopDatePicker({
    super.key,
    this.value,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.today,
    this.firstWeekday,
    this.showWeekNumbers,
    this.style,
    this.autofocus = false,
    this.errorText,
  });

  /// The error text under it. In a [RetroDesktopFormField] give the error to that instead.
  final String? errorText;

  /// The chosen day.
  final DateTime? value;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day that is marked as today; null takes the device's date.
  final DateTime? today;

  /// The first day of the week, such as `DateTime.monday`; null follows the language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// The first day that can be chosen; null is 1 January 1900.
  final DateTime? firstDate;

  /// The last day that can be chosen; null is 31 December 2100.
  final DateTime? lastDate;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<DateTime>? onChanged;

  /// {@macro retro_desktop.style}
  ///
  /// `minimumSize` sets the height of a day.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize` and `textStyle`.
  final RetroDesktopStyle? style;

  /// Whether the chosen day takes the focus when the calendar first appears.
  final bool autofocus;
  @override
  State<RetroDesktopDatePicker> createState() => _DatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(DiagnosticsProperty<DateTime>('today', today, defaultValue: null))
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
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _DatePickerState extends State<RetroDesktopDatePicker> {
  late DateTime _showing;
  final List<FocusNode> _nodes = List.generate(31, (_) => FocusNode());
  DateTime get _first => _day(widget.firstDate ?? DateTime(1900));
  DateTime get _last => _day(widget.lastDate ?? DateTime(2100, 12, 31));
  bool _available(DateTime date) =>
      !date.isBefore(_first) && !date.isAfter(_last);
  DateTime _clamp(DateTime date) => date.isBefore(_first)
      ? _first
      : date.isAfter(_last)
      ? _last
      : date;
  DateTime get _today => _day(widget.today ?? DateTime.now());
  DateTime get _value => _clamp(_day(widget.value ?? _today));

  // The calendar of whole weeks, months, quarters or years, and of days with the numbers of their weeks.
  RawCalendarController? _periods;

  // The months of the year, which a press on the month's name shows in place of the days, as high as they were.
  RawCalendarController? _months;
  double _height = 0;
  final _daysKey = GlobalKey();

  RawCalendarController? _newPeriods() =>
      widget.unit == RawCalendarUnit.day && !(widget.showWeekNumbers ?? false)
      ? null
      : _calendarOf(widget.unit, widget.value);

  RawCalendarController _calendarOf(RawCalendarUnit unit, DateTime? chosen) =>
      RawCalendarController(
        unit: unit,
        firstDate: _first,
        lastDate: _last,
        selectedDate: chosen,
        currentDate: widget.today,
        selectable: widget.onChanged == null ? (_) => false : null,
      );

  void _showMonths() => setState(() {
    _height = _daysKey.currentContext?.size?.height ?? 0;
    _months = _calendarOf(RawCalendarUnit.month, _showing);
  });

  void _showDaysOf(DateTime month) {
    _months?.dispose();
    setState(() {
      _months = null;
      _showing = _month(month);
    });
  }

  @override
  void initState() {
    super.initState();
    assert(!_last.isBefore(_first));
    _showing = _month(_value);
    _periods = _newPeriods();
  }

  @override
  void didUpdateWidget(RetroDesktopDatePicker old) {
    super.didUpdateWidget(old);
    assert(!_last.isBefore(_first));
    if (old.value != widget.value ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate) {
      _showing = _month(_value);
    }
    final value = widget.value;
    if (old.unit != widget.unit ||
        old.showWeekNumbers != widget.showWeekNumbers ||
        (old.onChanged == null) != (widget.onChanged == null) ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        (old.value != value &&
            !(value != null && (_periods?.isSelected(value) ?? true)))) {
      _periods?.dispose();
      _periods = _newPeriods();
      _months?.dispose();
      _months = null;
    }
  }

  @override
  void dispose() {
    _periods?.dispose();
    _months?.dispose();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _moveMonth(int by) => setState(
    () =>
        _showing = _month(_clamp(DateTime(_showing.year, _showing.month + by))),
  );
  KeyEventResult _keys(DateTime date, KeyEvent event) {
    if (widget.onChanged == null ||
        (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    DateTime? next;
    if (key == LogicalKeyboardKey.arrowLeft) {
      next = DateTime(date.year, date.month, date.day + (rtl ? 1 : -1));
    } else if (key == LogicalKeyboardKey.arrowRight) {
      next = DateTime(date.year, date.month, date.day + (rtl ? -1 : 1));
    } else if (key == LogicalKeyboardKey.arrowUp) {
      next = DateTime(date.year, date.month, date.day - 7);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      next = DateTime(date.year, date.month, date.day + 7);
    } else if (key == LogicalKeyboardKey.home) {
      next = DateTime(date.year, date.month, 1);
    } else if (key == LogicalKeyboardKey.end) {
      next = DateTime(date.year, date.month + 1, 0);
    } else if (key == LogicalKeyboardKey.pageUp ||
        key == LogicalKeyboardKey.pageDown) {
      final month = date.month + (key == LogicalKeyboardKey.pageUp ? -1 : 1);
      next = DateTime(
        date.year,
        month,
        math.min(date.day, DateTime(date.year, month + 1, 0).day),
      );
    }
    if (next == null) return KeyEventResult.ignored;
    final picked = _clamp(next);
    setState(() => _showing = _month(picked));
    widget.onChanged!(picked);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final target = _nodes[picked.day - 1];
        target.requestFocus();
        if (target.context != null) Scrollable.ensureVisible(target.context!);
      }
    });
    return KeyEventResult.handled;
  }

  @override
  // The part says the failure as its hint and is heard as invalid.
  Widget build(BuildContext context) => RawErrorBelow(
    errorText: widget.errorText,
    errorBuilder: retroDesktopErrorLine,
    enabled: widget.onChanged != null,
    mergeSemantics: false,
    child: Semantics(
      validationResult: widget.errorText == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      child: Builder(builder: _edged),
    ),
  );

  // The part's box takes the heavier edge while it is wrong (its own error, or a field's round it), as a field's box
  // does.
  Widget _edged(BuildContext context) => retroDesktopErrorEdge(
    RetroDesktopTheme.of(context),
    RetroDesktopTheme.of(context).shapes.small,
    on: RawInputDecorator.isErrorOf(context),
    child: _built(context),
  );

  Widget _built(BuildContext context) {
    if (_months ?? _periods case final calendar?) {
      final change = widget.onChanged;
      final isOfMonths = calendar == _months;
      return RetroDesktopPeriodHeight(
        // Four rows of months, as high as the weeks with the names of the days.
        height: isOfMonths
            ? math.max(0, (_height - RetroDesktopSpacing.s4) / 4)
            : 0,
        child: RetroDesktopCalendar(
          key: ObjectKey(calendar),
          controller: calendar,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          autofocus: isOfMonths || widget.autofocus,
          onChanged: isOfMonths
              ? _showDaysOf
              : (date) => change?.call(calendar.selectedDate ?? date),
        ),
      );
    }
    final words = RetroDesktopLocalizations.of(context);
    final t = RetroDesktopTheme.of(context);
    final month = _showing;
    final count = DateTime(month.year, month.month + 1, 0).day;
    // The week starts where the locale's does, as the calendar's does.
    final first =
        widget.firstWeekday ??
        RawWidgetsLocalizations.of(context).firstDayOfWeek;
    final before = (month.weekday - first + 7) % 7;
    final rows = ((before + count) / 7).ceil();
    final canBack = _month(_first).isBefore(month);
    final canNext = _month(_last).isAfter(month);
    final target = widget.value != null && _month(_value) == month
        ? _value.day
        : (month == _month(_first) ? _first.day : 1);
    final dayStyle =
        RetroDesktopStyle.first(
          [widget.style, t.datePickerTheme],
          (s) => s.textStyle,
          const {},
        ) ??
        t.textTheme.body;
    final minimum =
        RetroDesktopStyle.first(
          [widget.style, t.datePickerTheme],
          (s) => s.minimumSize,
          const {},
        ) ??
        Size.zero;
    final (:slot, :side, :frame) = _monthMeasures(context, widget.style);
    final week = 7 * slot;
    final height = math.max(
      math.max(slot, minimum.height),
      MediaQuery.textScalerOf(context).scale(dayStyle.fontSize ?? 16) +
          24 * t.density.vertical,
    );
    // The month's head, its weekdays and its days are written as
    // RetroDesktopCalendar writes them (ui_core's words): in an Arabic app,
    // Arabic names and Arabic-Indic digits, never half of each.
    final title = RawWidgetsLocalizations.of(context).formatMonthYear(month);
    // Seven days a whole reach wide each. The month stands in the calendar's sunken
    // box, as "A calendar" does: one face for both, its edge on the column's.
    // A slot a little short of the box takes the shortfall from the box's side
    // padding, so its face stays on the column's edges and every day keeps its
    // whole target; narrower slots share out the week. Nothing overhangs the
    // column: a day past its edge would be drawn where no tap reaches it. From 600
    // up a month keeps its own width at its column's start, not the column's.
    const pad = 4.0;
    final h = t.density.horizontal;
    Widget boxed(Widget picker, {double give = 0}) => retroDesktopSunkenBox(
      context,
      states: const {},
      padding: EdgeInsets.symmetric(
        horizontal: (side - give / 2) / h,
        vertical: pad,
      ),
      child: picker,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        var over = constraints.hasBoundedWidth
            ? week + frame - constraints.maxWidth
            : 0.0;
        var give = over > 0
            ? 2.0 * math.min((over / 2).ceilToDouble(), side - 1)
            : 0.0;
        var short = over - give;
        // A column too narrow for seven whole targets (a window inside a phone's page, 268) narrows the days to share
        // it, down to the calendar's 36 a day, rather than scroll the weekend out of sight: each day keeps its height.
        var days = week;
        if (short > 0) {
          days = math.max(
            7 * 36.0,
            7 * ((constraints.maxWidth - frame) / 7).floorToDouble(),
          );
          over = days + frame - constraints.maxWidth;
          give = 0;
          short = over;
        }
        if (MediaQuery.widthOf(context) >= 600 && over < 0) {
          return Align(
            alignment: AlignmentDirectional.topStart,
            widthFactor: 1,
            heightFactor: 1,
            child: SizedBox(
              width: week + frame,
              child: boxed(
                _picker(
                  context,
                  words,
                  t,
                  month,
                  count,
                  before,
                  first,
                  rows,
                  canBack,
                  canNext,
                  target,
                  dayStyle,
                  height,
                  week,
                  title,
                ),
              ),
            ),
          );
        }
        final picker = boxed(
          give: give,
          _picker(
            context,
            words,
            t,
            month,
            count,
            before,
            first,
            rows,
            canBack,
            canNext,
            target,
            dayStyle,
            height,
            days,
            title,
          ),
        );
        // Only a column narrower than seven of the calendar's 36-wide days leaves the week wider than it, centred.
        if (short <= 0) return picker;
        return OverflowBox(
          fit: OverflowBoxFit.deferToChild,
          minWidth: days + frame - give,
          maxWidth: days + frame - give,
          child: picker,
        );
      },
    );
  }

  Widget _picker(
    BuildContext context,
    RetroDesktopLocalizations words,
    RetroDesktopThemeData t,
    DateTime month,
    int count,
    int before,
    int first,
    int rows,
    bool canBack,
    bool canNext,
    int target,
    TextStyle dayStyle,
    double height,
    double week,
    String title,
  ) {
    final today = _today;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The month between its two steps, one group in the middle: not a
        // step at each edge of a wide calendar.
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RetroDesktopIconButton(
                // The arrows point the way the months run: the other way right to left.
                const RetroDesktopGlyph(RawGlyph.chevronStart),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .previousMonthTooltip,
                onPressed: widget.onChanged != null && canBack
                    ? () => _moveMonth(-1)
                    : null,
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: RetroDesktopSpacing.s6,
                  ),
                  // The calendar's month head and weekday names, one style for both pickers.
                  child: RetroDesktopMonthName(
                    title,
                    onPressed: widget.onChanged == null ? null : _showMonths,
                  ),
                ),
              ),
              RetroDesktopIconButton(
                const RetroDesktopGlyph(RawGlyph.chevronEnd),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .nextMonthTooltip,
                onPressed: widget.onChanged != null && canNext
                    ? () => _moveMonth(1)
                    : null,
              ),
            ],
          ),
        ),
        LayoutBuilder(
          key: _daysKey,
          builder: (context, constraints) {
            // The weekday heads keep a gap between them: where the widest short name fills its column (twice the
            // text size on a phone ran "SuMoTuWe" together), each shows its narrow name ("S", Chinese's 一), as a
            // narrow calendar does.
            final column =
                math.max(
                  week - 1,
                  constraints.hasBoundedWidth ? constraints.maxWidth : week,
                ) /
                7;
            final headStyle = t.textTheme.small.copyWith(
              color: t.colors.textSecondary,
            );
            final names = RawWidgetsLocalizations.of(context);
            final weekdays = [
              for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                names.formatShortWeekday(day),
            ];
            final widest = weekdays.fold(0.0, (w, name) {
              final p = TextPainter(
                text: TextSpan(text: name, style: headStyle),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
                maxLines: 1,
              )..layout();
              final width = p.width;
              p.dispose();
              return math.max(w, width);
            });
            final heads = [
              for (final (i, name) in weekdays.indexed)
                widest > column - 6
                    ? names.formatNarrowWeekday(DateTime.monday + i)
                    : name,
            ];
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              // Seven columns sharing the slot; only one narrower than seven
              // 36 px days scrolls the week.
              child: SizedBox(
                width: math.max(
                  week - 1,
                  constraints.hasBoundedWidth ? constraints.maxWidth : week,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        for (var col = 0; col < 7; col++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: RetroDesktopSpacing.s8,
                              ),
                              child: Text(
                                heads[(first - 1 + col) % 7],
                                textAlign: TextAlign.center,
                                style: headStyle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    for (var row = 0; row < rows; row++)
                      Row(
                        children: [
                          for (var col = 0; col < 7; col++)
                            Expanded(
                              child: Builder(
                                builder: (context) {
                                  final day = row * 7 + col - before + 1;
                                  if (day < 1 || day > count) {
                                    return SizedBox(height: height);
                                  }
                                  final date = DateTime(
                                    month.year,
                                    month.month,
                                    day,
                                  );
                                  final chosen =
                                      widget.value != null &&
                                      _day(widget.value!) == date;
                                  _nodes[day - 1].skipTraversal = day != target;
                                  return Focus(
                                    canRequestFocus: false,
                                    skipTraversal: true,
                                    includeSemantics: false,
                                    onKeyEvent: (_, event) =>
                                        _keys(date, event),
                                    child: RetroDesktopPressable(
                                      label: words.formatDate(date),
                                      selected: chosen,
                                      focusNode: _nodes[day - 1],
                                      autofocus:
                                          widget.autofocus && day == target,
                                      onPressed:
                                          widget.onChanged != null &&
                                              _available(date)
                                          ? () {
                                              _nodes[day - 1].requestFocus();
                                              widget.onChanged!(date);
                                            }
                                          : null,
                                      builder: (context, states) {
                                        T? slot<T>(
                                          WidgetStateProperty<T?>? Function(
                                            RetroDesktopStyle,
                                          )
                                          read,
                                        ) => RetroDesktopStyle.first(
                                          [widget.style, t.datePickerTheme],
                                          read,
                                          states,
                                        );
                                        // The calendar's day: plain on the
                                        // paper, the chosen day lit in the
                                        // highlight, today outlined, a held day
                                        // greyed; the whole slot is the target.
                                        final isToday = date == today;
                                        final fill =
                                            slot((s) => s.backgroundColor) ??
                                            (chosen
                                                ? t.colors.highlight
                                                : null);
                                        final ink =
                                            slot((s) => s.foregroundColor) ??
                                            (chosen
                                                ? t.colors.onHighlight
                                                : t.colors.text);
                                        final shape = t.shapes
                                            .styled(
                                              slot((s) => s.shape),
                                              t.shapes.small,
                                              radius: slot(
                                                (s) => s.borderRadius,
                                              ),
                                              corners: slot((s) => s.corners),
                                              textDirection: Directionality.of(
                                                context,
                                              ),
                                            )
                                            .copyWith(
                                              side:
                                                  slot((s) => s.side) ??
                                                  (isToday && !chosen
                                                      ? BorderSide(
                                                          color:
                                                              slot(
                                                                (s) =>
                                                                    s.sideColor,
                                                              ) ??
                                                              t.colors.text,
                                                          width:
                                                              t.strokes.regular,
                                                        )
                                                      : BorderSide.none),
                                            );
                                        // The face draws its own focus ring,
                                        // inside its slot, as a calendar day's.
                                        return SizedBox(
                                          height: height,
                                          child: Builder(
                                            builder: (context) {
                                              RetroDesktopHighlightClaim.maybeOf(
                                                context,
                                              )?.claim(context, states);
                                              return RetroDesktopHighlight(
                                                shape: shape,
                                                inside: true,
                                                insideColor: chosen
                                                    ? ink
                                                    : null,
                                                focused: states.contains(
                                                  WidgetState.focused,
                                                ),
                                                child: retroDesktopHeldWell(
                                                  t,
                                                  held:
                                                      !chosen &&
                                                      states.contains(
                                                        WidgetState.pressed,
                                                      ),
                                                  child: DecoratedBox(
                                                    decoration: ShapeDecoration(
                                                      color: fill,
                                                      shape: shape,
                                                    ),
                                                    // A number shrinks to its slot rather than run into the next day's
                                                    // (a phone column at twice the text size).
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 2,
                                                          ),
                                                      child: Center(
                                                        child: FittedBox(
                                                          fit: BoxFit.scaleDown,
                                                          child: RetroDesktopCaps(
                                                            Text(
                                                              // The app's digits, as ui_core's calendar writes a day
                                                              // (RawCalendarDayDetails.label): Arabic-Indic in Arabic.
                                                              RawWidgetsLocalizations.of(
                                                                context,
                                                              ).formatDecimal(
                                                                day,
                                                              ),
                                                              style:
                                                                  (slot(
                                                                            (
                                                                              s,
                                                                            ) =>
                                                                                s.textStyle,
                                                                          ) ??
                                                                          t.textTheme.body)
                                                                      .copyWith(
                                                                        color:
                                                                            ink,
                                                                      ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// The size of a day, the space at the sides, and the width of the frame.
({double slot, double side, double frame}) _monthMeasures(
  BuildContext context,
  RetroDesktopStyle? style,
) {
  final t = RetroDesktopTheme.of(context);
  final minimum =
      RetroDesktopStyle.first(
        [style, t.datePickerTheme],
        (s) => s.minimumSize,
        const {},
      ) ??
      Size.zero;
  final slot = math.max(
    RetroDesktopReach.padsAcross(context)
        ? RawTapTargets.of(context).sizeOn().width
        : RetroDesktopReach.least(context),
    minimum.width,
  );
  const pad = 4.0;
  // The density rounds a padding to whole pixels: the side is reckoned in them, so what the box takes is what it is
  // asked for.
  final side = (pad * t.density.horizontal).roundToDouble();
  return (slot: slot, side: side, frame: 2 * (side + retroDesktopEdgeWidth(t)));
}

/// Opens a dialog with a calendar and returns the chosen day, or null when it is cancelled. With [unit] it is for a
/// whole week, month, quarter or year.
///
/// [today] is the day that is marked; null takes the device's date.
Future<DateTime?> showRetroDesktopDatePicker(
  BuildContext context, {
  DateTime? value,
  DateTime? firstDate,
  DateTime? lastDate,
  RawCalendarUnit unit = RawCalendarUnit.day,
  DateTime? today,
  int? firstWeekday,
  bool? showWeekNumbers,
  String? title,
}) {
  final words = RetroDesktopLocalizations.of(context);
  final begin = _day(firstDate ?? DateTime(1900));
  final end = _day(lastDate ?? DateTime(2100, 12, 31));
  assert(!end.isBefore(begin));
  final initial = _day(value ?? today ?? DateTime.now());
  var selected = initial.isBefore(begin)
      ? begin
      : initial.isAfter(end)
      ? end
      : initial;
  return showRetroDesktopDialog<DateTime>(
    context,
    builder: (context) {
      // The window is as wide as its month and the window's own margins, as Material's date dialog is its calendar's:
      // at the alert's 520 a month took three fifths of it, the rest empty. The month stands on its middle, so a
      // margin a theme widens stays even on both sides.
      final measures = _monthMeasures(context, null);
      final hasNumbers = showWeekNumbers ?? unit == RawCalendarUnit.week;
      final month = (hasNumbers ? 8 : 7) * measures.slot + measures.frame;
      return StatefulBuilder(
        builder: (context, change) => RetroDesktopDialog(
          title: Text(title ?? words.chooseDate),
          constraints: BoxConstraints(
            maxWidth: month + 2 * RetroDesktopSpacing.s16,
          ),
          content: [
            Center(
              child: SizedBox(
                width: month,
                child: RetroDesktopDatePicker(
                  value: selected,
                  firstDate: firstDate,
                  lastDate: lastDate,
                  unit: unit,
                  today: today,
                  firstWeekday: firstWeekday,
                  showWeekNumbers: showWeekNumbers,
                  // The dialog opens on the chosen day, where the arrows go on.
                  autofocus: true,
                  onChanged: (date) => change(() => selected = date),
                ),
              ),
            ),
          ],
          actions: [
            RetroDesktopButton(
              Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
              onPressed: () => Navigator.pop(context),
            ),
            RetroDesktopButton(
              Text(words.choose),
              isDefaultAction: true,
              onPressed: () => Navigator.pop(context, selected),
            ),
          ],
        ),
      );
    },
  );
}

/// A field for a day and a time, which can be typed or chosen from a calendar.
///
/// ```dart
/// RetroDesktopDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (next) => setState(() => callAt = next))
/// ```
class RetroDesktopDateTimePicker extends StatelessWidget {
  /// A field that shows [value].
  const RetroDesktopDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.currentDate,
    this.selectable,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.style,
  });

  /// The day and the time; null while one of the numbers is empty.
  final DateTime? value;

  /// Called with the new day and time, or with null when a number is emptied; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The time that the calendar offers without a [value]; null leaves it empty.
  final RawTimeOfDay? initialTime;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The name for a screen reader, for a field without a [labelText].
  final String? semanticLabel;

  /// The day that is marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether a day between [firstDate] and [lastDate] can be chosen; null for all.
  final bool Function(DateTime day)? selectable;

  /// Whether the time is written with 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [RetroDesktopThemeData.textFieldTheme].
  final RetroDesktopStyle? style;

  Future<void> _open(BuildContext context) async {
    final words = RetroDesktopLocalizations.of(context);
    final raw = RawWidgetsLocalizations.of(context);
    final when = await showRetroDesktopDialog<DateTime>(
      context,
      builder: (context) {
        final measures = _monthMeasures(context, null);
        final month = 7 * measures.slot + measures.frame;
        return RawDateTimePicker(
          initialValue: value,
          initialTime: initialTime,
          firstDate: firstDate,
          lastDate: lastDate,
          currentDate: currentDate,
          selectable: selectable,
          onCancel: () => Navigator.pop(context),
          onCommit: (when) => Navigator.pop(context, when),
          builder: (context, picker) {
            final time = _sunk(
              context,
              enabled: true,
              style: style,
              isError: errorText != null,
              trailing: RetroDesktopGlyph(
                RawGlyph.clock,
                size: MediaQuery.textScalerOf(context).scale(15),
                color: RetroDesktopTheme.of(context).colors.text,
              ),
            );
            return RetroDesktopDialog(
              title: Text(labelText ?? semanticLabel ?? words.chooseDate),
              constraints: BoxConstraints(
                maxWidth: month + 2 * RetroDesktopSpacing.s16,
              ),
              content: [
                Center(
                  child: SizedBox(
                    width: month,
                    child: RetroDesktopDatePicker(
                      value: picker.calendar.selectedDate,
                      firstDate: firstDate,
                      lastDate: lastDate,
                      today: currentDate,
                      autofocus: true,
                      onChanged: picker.calendar.select,
                    ),
                  ),
                ),
                Center(
                  child: SizedBox(
                    width: month,
                    child: RawTimeField(
                      value: picker.time,
                      onChanged: picker.onTimeChanged,
                      onEditingComplete: picker.commit,
                      alwaysUse24HourFormat: alwaysUse24HourFormat,
                      semanticLabel: raw.timePickerInputHelpText,
                      frameBuilder: time.frame,
                      literalBuilder: time.literal,
                      segmentBuilder: time.segment,
                    ),
                  ),
                ),
              ],
              actions: [
                RetroDesktopButton(
                  Text(raw.cancelButtonLabel),
                  onPressed: picker.cancel,
                ),
                RetroDesktopButton(
                  Text(raw.okButtonLabel),
                  isDefaultAction: true,
                  onPressed: picker.commit,
                ),
              ],
            );
          },
        );
      },
    );
    if (when != null) onChanged?.call(when);
  }

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final enabled = onChanged != null;
    final box = _sunk(
      context,
      enabled: enabled,
      style: style,
      isError: errorText != null,
      trailing: RetroDesktopIconButton(
        RetroDesktopGlyph(
          RawGlyph.calendar,
          size: MediaQuery.textScalerOf(context).scale(15),
          color: t.colors.text,
        ),
        semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
        size: RetroDesktopButtonSize.small,
        onPressed: enabled ? () => _open(context) : null,
      ),
    );
    return _labelled(
      context,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      child: RawDateTimeField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: labelText ?? semanticLabel,
        autofocus: autofocus,
        // As much room round it as round the other fields, on a desk. Without
        // keepsPoint a screen reader hears its parts and its button as one.
        frameBuilder: (context, states, parts) => RetroDesktopReach(
          keepsPoint: true,
          child: box.frame(context, states, parts),
        ),
        literalBuilder: box.literal,
        segmentBuilder: box.segment,
        // The time's line under the day's, where both do not fit.
        runSpacing: RetroDesktopSpacing.s4,
        separatorBuilder: (context) =>
            const SizedBox(width: RetroDesktopSpacing.s12),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<RawTimeOfDay>(
          'initialTime',
          initialTime,
          defaultValue: const RawTimeOfDay(hour: 9, minute: 0),
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime)>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour',
          ifFalse: '12-hour',
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A time of day.
@immutable
class RetroDesktopTime {
  /// The time [hour] : [minute].
  const RetroDesktopTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  /// A copy with the given values replaced.
  RetroDesktopTime copyWith({int? hour, int? minute}) =>
      RetroDesktopTime(hour ?? this.hour, minute ?? this.minute);

  /// The time as text in the app's language, such as "00:05". Without [use24Hour] it is "12:05 AM" in English.
  String format(BuildContext context, {bool use24Hour = true}) =>
      RawWidgetsLocalizations.of(context).formatTimeOfDay(
        RawTimeOfDay(hour: hour, minute: minute),
        alwaysUse24HourFormat: use24Hour,
      );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopTime && hour == other.hour && minute == other.minute;
  @override
  int get hashCode => Object.hash(hour, minute);
  @override
  String toString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// Two or three selects for a time: the hour, the minute, and AM or PM. In a form, use a [RetroDesktopTimeField].
///
/// ```dart
/// RetroDesktopTimePicker(value: const RetroDesktopTime(9, 30), onChanged: (_) {})
/// ```
class RetroDesktopTimePicker extends StatelessWidget {
  /// A picker that shows [value].
  const RetroDesktopTimePicker({
    super.key,
    this.value,
    this.onChanged,
    this.use24Hour,
    this.style,
    this.errorText,
  });

  /// The error text under it. In a [RetroDesktopFormField] give the error to that instead.
  final String? errorText;

  /// The chosen time; null shows 12:00.
  final RetroDesktopTime? value;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<RetroDesktopTime>? onChanged;

  /// Whether the time is written with 24 hours; null follows the device.
  final bool? use24Hour;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  // The part says the failure as its hint and is heard as invalid.
  Widget build(BuildContext context) => RawErrorBelow(
    errorText: errorText,
    errorBuilder: retroDesktopErrorLine,
    enabled: onChanged != null,
    mergeSemantics: false,
    child: Semantics(
      validationResult: errorText == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      child: Builder(builder: _edged),
    ),
  );

  // The part's box takes the heavier edge while it is wrong (its own error, or a field's round it), as a field's box
  // does.
  Widget _edged(BuildContext context) => retroDesktopErrorEdge(
    RetroDesktopTheme.of(context),
    RetroDesktopTheme.of(context).shapes.small,
    on: RawInputDecorator.isErrorOf(context),
    child: _built(context),
  );

  Widget _built(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final appearance = (style ?? const RetroDesktopStyle()).over(
      t.timePickerTheme,
    );
    final words = RetroDesktopLocalizations.of(context);
    final time = value ?? const RetroDesktopTime(12, 0);
    final twentyFour = use24Hour ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final hours = twentyFour
        ? List.generate(24, (i) => i)
        : List.generate(12, (i) => i == 0 ? 12 : i);
    final hour = twentyFour
        ? time.hour
        : time.hour % 12 == 0
        ? 12
        : time.hour % 12;
    // The three fields stand on one line by their feet: a name that breaks
    // onto a second line ("Morning or evening" in Chisel's wider face) rises
    // above its field rather than pushing it below its neighbours'.
    return Wrap(
      spacing: RetroDesktopSpacing.s12 * t.density.horizontal,
      runSpacing: RetroDesktopSpacing.s12 * t.density.vertical,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        SizedBox(
          width: 128,
          child: RetroDesktopSelect<int>(
            labelText: words.hour,
            value: hour,
            style: appearance,
            options: [
              for (final hour in hours)
                RetroDesktopOption(hour, words.formatInteger(hour, digits: 2)),
            ],
            onChanged: onChanged == null
                ? null
                : (hour) => onChanged!(
                    time.copyWith(
                      hour: twentyFour
                          ? hour
                          : hour % 12 + (time.hour >= 12 ? 12 : 0),
                    ),
                  ),
          ),
        ),
        SizedBox(
          width: 128,
          child: RetroDesktopSelect<int>(
            labelText: words.minute,
            value: time.minute,
            style: appearance,
            options: [
              for (var minute = 0; minute < 60; minute++)
                RetroDesktopOption(
                  minute,
                  words.formatInteger(minute, digits: 2),
                ),
            ],
            onChanged: onChanged == null
                ? null
                : (minute) => onChanged!(time.copyWith(minute: minute)),
          ),
        ),
        if (!twentyFour)
          SizedBox(
            width: 128,
            child: RetroDesktopSelect<bool>(
              labelText: words.period,
              value: time.hour >= 12,
              style: appearance,
              options: [
                RetroDesktopOption(false, words.am),
                RetroDesktopOption(true, words.pm),
              ],
              onChanged: onChanged == null
                  ? null
                  : (pm) => onChanged!(
                      time.copyWith(hour: time.hour % 12 + (pm ? 12 : 0)),
                    ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopTime>(
          'value',
          value,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RetroDesktopTime>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('use24Hour', use24Hour, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A field to type a start and an end into, such as opening hours, with a button
/// that opens a dialog with both. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// RetroDesktopTimeRangePicker(labelText: 'Doors', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
class RetroDesktopTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const RetroDesktopTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, where there is no [labelText].
  final String? semanticLabel;

  /// Whether times have 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [RetroDesktopThemeData.textFieldTheme].
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final t = RetroDesktopTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    final errorText =
        this.errorText ?? (isWrong ? periods.sameTimesLabel : null);
    Future<void> open() async {
      final next = await showRetroDesktopDialog<RawTimeRange>(
        context,
        builder: (context) => _TimesDialog(
          title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
          value: range,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
        ),
      );
      if (next != null) change?.call(next);
    }

    final box = _sunk(
      context,
      enabled: enabled,
      style: style,
      isError: errorText != null,
      trailing: RetroDesktopIconButton(
        RetroDesktopGlyph(
          RawGlyph.clock,
          size: MediaQuery.textScalerOf(context).scale(15),
          color: t.colors.text,
        ),
        semanticLabel: words.timePickerDialHelpText,
        size: RetroDesktopButtonSize.small,
        onPressed: enabled ? open : null,
      ),
    );
    return _labelled(
      context,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      child: RawTimeRangeField(
        value: range,
        onChanged: change,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: labelText ?? semanticLabel,
        frameBuilder: (context, states, times) => RetroDesktopReach(
          keepsPoint: true,
          child: box.frame(
            context,
            states,
            // On one line, or under one another where that is too long.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: RetroDesktopSpacing.s8,
              children: [
                times,
                if (range != null && !isWrong)
                  // A screen reader hears it with the range.
                  ExcludeSemantics(
                    child: Padding(
                      // Where the figures begin, on a line of its own.
                      padding: const EdgeInsets.symmetric(
                        horizontal: _figureRoom,
                        vertical: RetroDesktopSpacing.s4,
                      ),
                      child: Text(
                        [
                          periods.durationLabel(range.duration),
                          if (range.endsNextDay) periods.nextDayLabel,
                        ].join(' · '),
                        style: t.textTheme.small.copyWith(
                          color: t.colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        separatorBuilder: (context) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: RetroDesktopSpacing.s4,
          ),
          child: box.literal(context, '–'),
        ),
        literalBuilder: box.literal,
        segmentBuilder: box.segment,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTimeRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24 hours',
          ifFalse: '12 hours',
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The start and the end. They change a draft until Choose takes it.
class _TimesDialog extends StatefulWidget {
  const _TimesDialog({
    required this.title,
    required this.value,
    required this.alwaysUse24HourFormat,
  });

  final String title;
  final RawTimeRange? value;
  final bool? alwaysUse24HourFormat;

  @override
  State<_TimesDialog> createState() => _TimesDialogState();
}

class _TimesDialogState extends State<_TimesDialog> {
  late RawTimeRange _draft;

  @override
  void initState() {
    super.initState();
    // Without a range the hour that comes.
    final next = DateTime.now().hour + 1;
    _draft =
        widget.value ??
        RawTimeRange(
          RawTimeOfDay(hour: next % 24, minute: 0),
          RawTimeOfDay(hour: (next + 1) % 24, minute: 0),
        );
  }

  @override
  Widget build(BuildContext context) {
    final periods = RawPeriodWords.of(context);
    Widget times(
      String label,
      RawTimeOfDay time,
      RawTimeRange Function(RawTimeOfDay time) to, {
      String? errorText,
    }) => Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: RetroDesktopSpacing.s6,
        children: [
          ExcludeSemantics(
            child: Text(
              label,
              style: retroDesktopThemeHere(context).textTheme.chrome,
            ),
          ),
          RetroDesktopTimePicker(
            value: RetroDesktopTime(time.hour, time.minute),
            use24Hour: widget.alwaysUse24HourFormat,
            errorText: errorText,
            onChanged: (next) => setState(
              () => _draft = to(
                RawTimeOfDay(hour: next.hour, minute: next.minute),
              ),
            ),
          ),
        ],
      ),
    );

    return RetroDesktopDialog(
      title: Text(widget.title),
      content: [
        times(
          periods.startTimeLabel,
          _draft.start,
          (time) => RawTimeRange(time, _draft.end),
        ),
        times(
          periods.endTimeLabel,
          _draft.end,
          (time) => RawTimeRange(_draft.start, time),
          errorText: _draft.isEmpty ? periods.sameTimesLabel : null,
        ),
      ],
      actions: [
        RetroDesktopButton(
          Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
          onPressed: () => Navigator.pop(context),
        ),
        RetroDesktopButton(
          Text(RetroDesktopLocalizations.of(context).choose),
          isDefaultAction: true,
          onPressed: _draft.isEmpty
              ? null
              : () => Navigator.pop(context, _draft),
        ),
      ],
    );
  }
}

// A field with its label over it and its help or its error under it.
Widget _labelled(
  BuildContext context, {
  required String? labelText,
  required String? helperText,
  required String? errorText,
  required Widget child,
}) {
  final t = retroDesktopThemeHere(context);
  final note = errorText ?? helperText;
  return RawErrorAnnouncer(
    errorText: errorText,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The box speaks its name, so the line above it is drawn only.
        if (labelText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s6),
            child: ExcludeSemantics(
              child: Text(labelText, style: t.textTheme.body),
            ),
          ),
        child,
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
            child: retroDesktopFieldNote(
              t,
              Text(note),
              error: errorText != null,
            ),
          ),
      ],
    ),
  );
}

// The box a text field sinks, the figures in it; [trailing] at its end.
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_sunk(
  BuildContext context, {
  required bool enabled,
  required RetroDesktopStyle? style,
  bool isError = false,
  required Widget trailing,
}) {
  final t = RetroDesktopTheme.of(context);
  final c = t.colors;
  // The look's own figures, as its date field's: tabular figures would
  // turn its zeros slashed.
  final body = t.textTheme.body;
  final lineHeight =
      MediaQuery.textScalerOf(context).scale(body.fontSize ?? 14) *
      (body.height ?? 1.3);
  final tall = RetroDesktopReach.padsAcross(context)
      ? math.max(lineHeight + 12, RetroDesktopReach.least(context))
      : lineHeight + 12;
  final shape = t.shapes.styled(
    t.textFieldTheme.shape?.resolve(const {}),
    t.shapes.small,
    radius: t.textFieldTheme.borderRadius?.resolve(const {}),
    corners: t.textFieldTheme.corners?.resolve(const {}),
    textDirection: Directionality.of(context),
  );
  return (
    frame: (context, states, segments) {
      final wrong =
          isError ||
          states.contains(WidgetState.error) ||
          RawInputDecorator.isErrorOf(context);
      final face = retroDesktopSurface(
        states: states,
        sunken: true,
        component: t.textFieldTheme.over(
          RetroDesktopStyle(backgroundColor: WidgetStatePropertyAll(c.paper)),
        ),
        style: style,
        padding: const EdgeInsetsDirectional.only(end: RetroDesktopSpacing.s2),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tall),
          child: Row(
            children: [
              // The first figure stands where a text field's text starts, and
              // its highlight reaches past it.
              SizedBox(width: retroDesktopFieldStart(t) - _figureRoom),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: segments,
                ),
              ),
              const SizedBox(width: RetroDesktopSpacing.s6),
              // As high as the field at most, whatever its target.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: tall),
                child: trailing,
              ),
            ],
          ),
        ),
      );
      return Opacity(
        opacity: enabled ? 1 : .5,
        child: retroDesktopErrorEdge(t, shape, on: wrong, child: face),
      );
    },
    literal: (context, literal) =>
        Text(literal, style: body.copyWith(color: c.text)),
    segment: (context, segment) {
      final on = enabled && segment.states.contains(WidgetState.focused);
      return ColoredBox(
        color: on ? c.highlight : const Color(0x00000000),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _figureRoom),
          child: Text(
            segment.text,
            style: body.copyWith(
              color: on
                  ? c.onHighlight
                  : segment.isPlaceholder
                  ? c.textTertiary
                  : c.text,
            ),
          ),
        ),
      );
    },
  );
}

/// Opens a dialog to choose a time and returns it, or null when it is cancelled.
Future<RetroDesktopTime?> showRetroDesktopTimePicker(
  BuildContext context, {
  RetroDesktopTime? value,
  String? title,
  bool? use24Hour,
}) {
  final words = RetroDesktopLocalizations.of(context);
  var selected =
      value ?? RetroDesktopTime(DateTime.now().hour, DateTime.now().minute);
  return showRetroDesktopDialog<RetroDesktopTime>(
    context,
    builder: (context) => StatefulBuilder(
      builder: (context, change) => RetroDesktopDialog(
        title: Text(title ?? words.chooseTime),
        content: [
          RetroDesktopTimePicker(
            value: selected,
            use24Hour: use24Hour,
            onChanged: (time) => change(() => selected = time),
          ),
        ],
        actions: [
          RetroDesktopButton(
            Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
            onPressed: () => Navigator.pop(context),
          ),
          RetroDesktopButton(
            Text(words.choose),
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, selected),
          ),
        ],
      ),
    ),
  );
}
