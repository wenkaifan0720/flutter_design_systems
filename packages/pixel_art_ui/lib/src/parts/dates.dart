import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'focus.dart';
import 'overlays.dart';

/// A time of day: an hour, a minute, a second.
///
/// {@category Forms}
typedef PixelTime = RawTimeOfDay;

/// A span of days, [start] to [end], both in it.
///
/// {@category Forms}
@immutable
class PixelDateRange {
  /// The days from [start] to [end], each at midnight.
  PixelDateRange({required DateTime start, required DateTime end})
    : assert(!end.isBefore(start), 'end is not before start'),
      start = _day(start),
      end = _day(end);

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is PixelDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'PixelDateRange($start – $end)';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

// A day's square, in art pixels: the figures' line and 3 above and under,
// at least 18. The calendar's type stops at 1.3 times, as Material's does.
int _cell(BuildContext context) {
  final grid = PixelGrid.of(context);
  final line = TextPainter(
    text: TextSpan(text: '0', style: PixelTheme.of(context).textTheme.body),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final cell = math.max(18, grid.ceil(line.height) + 6);
  line.dispose();
  return cell;
}

/// A month calendar: the month and two keys that turn it, the weekdays, the
/// days as figures in squares. The chosen day is a raised tile in the fill
/// colour; today is ringed in it; a span is washed in the selection colour
/// between its two tiles. Under a pointer a day is dithered; held by the keys,
/// bracketed. The arrows move the day, Page Up and Page Down the month.
///
/// ```dart
/// PixelCalendar(firstDate: DateTime(2026), lastDate: DateTime(2027), selectedDate: day, onDateChanged: (d) => setState(() => day = d))
/// ```
///
/// {@category Forms}
class PixelCalendar extends StatefulWidget {
  /// A calendar choosing one day.
  const PixelCalendar({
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
       onRangeChanged = null,
       months = 1,
       _range = false;

  /// A calendar choosing a span: a first press its start, a second its end.
  const PixelCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.autofocus = false,
    this.style,
  }) : selectedDate = null,
       onDateChanged = null,
       _range = true;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The chosen day.
  final DateTime? selectedDate;

  /// Called with the day chosen; null turns it off.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen span.
  final PixelDateRange? selectedRange;

  /// Called with the span once both ends are chosen; null turns it off.
  final ValueChanged<PixelDateRange>? onRangeChanged;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: every day between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months show side by side.
  final int months;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.calendarStyle], for each day's state
  /// (selected for a chosen day or a span's end, hovered, pressed, focused,
  /// disabled): the chosen tile (`backgroundColor`, or a whole
  /// `PixelStyleSlots.ramp`), the figures (`foregroundColor`,
  /// `textStyle`) and today's ring (`sideColor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `textStyle` and `slots`.
  final PixelStyle? style;

  final bool _range;

  @override
  State<PixelCalendar> createState() => _PixelCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(DiagnosticsProperty<PixelDateRange>('selectedRange', selectedRange))
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

class _PixelCalendarState extends State<PixelCalendar> {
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
      final r? => RawDateRange(r.start, r.end),
      null => null,
    },
    currentDate: widget.currentDate,
    selectable: (d) =>
        _enabled && (widget.selectableDayPredicate?.call(d) ?? true),
  );

  @override
  void didUpdateWidget(PixelCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old._range != widget._range;
    final moved = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              _day(widget.selectedDate!) != _controller.selectedDate;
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
    final r = _controller.selectedRange;
    if (r != null && r.end != null) {
      widget.onRangeChanged?.call(PixelDateRange(start: r.start, end: r.end!));
    }
  }

  @override
  Widget build(BuildContext context) => _CalendarView(
    controller: _controller,
    range: widget._range,
    months: widget.months,
    autofocus: widget.autofocus,
    onChanged: _changed,
    style: widget.style,
  );
}

// The calendar's face over [controller]: a [PixelCalendar]'s and a
// date-time picker's.
class _CalendarView extends StatelessWidget {
  const _CalendarView({
    required this.controller,
    required this.range,
    this.months = 1,
    this.autofocus = false,
    this.onChanged,
    this.style,
  });

  final RawCalendarController controller;
  final bool range;
  final int months;
  final bool autofocus;
  final ValueChanged<DateTime>? onChanged;
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) => PixelTheme.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final cell = _cell(context);
    final layers = [style, theme.calendarStyle];
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: grid.art(months * cell * 7 + (months - 1) * 12),
      ),
      child: RawCalendarDatePicker(
        controller: controller,
        months: months,
        autofocus: autofocus,
        onChanged: onChanged,
        // A day overhangs its seventh only below the reach a finger or a
        // pointer needs; above it the drawn square fits its column.
        minDayWidth: RawTapTargets.of(context).sizeOn().width,
        headerBuilder: (context, header) => Padding(
          padding: EdgeInsets.only(bottom: grid.art(4)),
          // The title stands level with the chevrons' faces, not with their
          // whole keys (a face and the band under it).
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: grid.art(18)),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: grid.art(2)),
                    child: pixelLabel(
                      Text(header.label),
                      style: theme.textTheme.body,
                      color: c.text,
                    ),
                  ),
                ),
              ),
              PixelIconButton(
                flat: true,
                onPressed: header.previous,
                semanticLabel: words.previousMonthTooltip,
                icon: const PixelIcon(PixelIcons.chevronStart),
              ),
              const PixelGapX(2),
              PixelIconButton(
                flat: true,
                onPressed: header.next,
                semanticLabel: words.nextMonthTooltip,
                icon: const PixelIcon(PixelIcons.chevronEnd),
              ),
            ],
          ),
        ),
        weekdayBuilder: (context, weekday, label) => SizedBox(
          height: grid.art(12),
          child: pixelLabel(
            Text(label),
            style: theme.textTheme.caption,
            color: c.textMuted,
            alignment: AlignmentDirectional.center,
          ),
        ),
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in list.indexed) ...[
              if (i > 0) const PixelGapX(12),
              Expanded(child: m),
            ],
          ],
        ),
        dayBuilder: (context, day, states) => _Day(
          day: day,
          states: states,
          cell: cell,
          range: range,
          finished: switch (controller.selectedRange) {
            final r? => range && r.end != null && r.start != r.end,
            null => false,
          },
          layers: layers,
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.states,
    required this.cell,
    required this.range,
    required this.finished,
    required this.layers,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final int cell;
  final bool range;
  final bool finished;
  final List<PixelStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final chosen =
        day.isRangeStart ||
        day.isRangeEnd ||
        day.isPreviewEnd ||
        (states.contains(WidgetState.selected) && !range);
    final within = (day.inRange || day.inPreview) && !chosen;
    final bandFrom = day.isRangeStart && (finished || day.inPreview);
    final bandTo = (day.isRangeEnd && finished) || day.isPreviewEnd;
    final hovered = day.enabled && states.contains(WidgetState.hovered);
    final pressed = day.enabled && states.contains(WidgetState.pressed);
    final look = PixelStyleOf(layers, {
      ...states,
      if (chosen) WidgetState.selected,
    });
    final ramp = look.ramp(c.fill);
    final figure = !day.enabled
        ? c.textFaint
        : chosen
        ? look.words(ramp.onFace)
        : !day.inMonth
        ? c.textMuted
        : look.words(c.text);
    final wash = pixelSelectionWash(c);
    return SizedBox(
      height: grid.art(cell),
      child: Stack(
        children: [
          if (within || bandFrom != bandTo)
            Positioned.fill(
              child: PixelPaint(
                painter: (canvas) {
                  final w = canvas.width, h = canvas.height, half = w ~/ 2;
                  if (within) {
                    canvas.rect(0, 2, w, h - 4, wash);
                  } else if (bandFrom) {
                    canvas.startRect(half, 2, w - half, h - 4, wash);
                  } else {
                    canvas.startRect(0, 2, half, h - 4, wash);
                  }
                },
              ),
            ),
          Center(
            child: PixelFocusMark(
              shown: states.contains(WidgetState.focused),
              // A narrow month (a long weekday line, a large text size)
              // gives a day less than its square: the square fits its
              // column, so what a tap reaches is what is drawn.
              child: LayoutBuilder(
                builder: (context, box) => SizedBox.square(
                  dimension: grid.art(math.min(cell, grid.floor(box.maxWidth))),
                  child: PixelPaint(
                    painter: (canvas) {
                      final s = PixelShape.box(
                        canvas.width - 2,
                        canvas.height - 2,
                        PixelCorners.medium,
                      );
                      if (chosen && day.enabled) {
                        canvas.shape(
                          s,
                          pressed
                              ? ramp.shade
                              : hovered
                              ? Color.lerp(ramp.face, ramp.light, 0.5)!
                              : ramp.face,
                          dx: 1,
                          dy: 1,
                        );
                        if (theme.effects.bevels && !pressed) {
                          final (light, shade) = s.erode().bevel(
                            rtl: canvas.rtl,
                          );
                          canvas
                            ..runs(light, ramp.light, dx: 1, dy: 1)
                            ..runs(shade, ramp.shade, dx: 1, dy: 1);
                        }
                        canvas.runs(s.outline(), ramp.edge, dx: 1, dy: 1);
                        return;
                      }
                      if (hovered || pressed) {
                        canvas.ditherShape(
                          s,
                          c.well.band,
                          pressed ? 16 : 8,
                          dx: 1,
                          dy: 1,
                        );
                      }
                      if (day.isToday && day.inMonth) {
                        canvas.runs(
                          s.outline(),
                          look.sideColor ?? c.fill.face,
                          dx: 1,
                          dy: 1,
                        );
                      }
                    },
                    child: pixelLabel(
                      Text(day.label),
                      style: look.text(theme.textTheme.body),
                      color: figure,
                      alignment: AlignmentDirectional.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Where a picker's window opens: under its field, at its start, or over the
// field when only that side holds the whole window. Where neither does, it
// takes the roomier side and its calendar scrolls.
RawPopoverPlacement _placement(BuildContext context) {
  final grid = PixelGrid.of(context);
  return RawPopoverPlacement(
    gap: grid.art(2),
    margin: grid.art(4),
    fit: RawPopoverFit.whole,
    matchAnchorWidth: false,
    maxWidth: grid.art(2 * 7 * 28 + 12 + 16),
  );
}

// A picker window's content: [body] (the calendar, and the time) scrolling
// where the window is held short, and [keys] (Clear, or Cancel and OK) under
// it, [gap] art pixels down, always in view.
Widget _windowBody(Widget body, {Widget? keys, int gap = 4}) {
  final scrolled = SingleChildScrollView(child: body);
  if (keys == null) return scrolled;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Flexible(child: scrolled),
      PixelGapY(gap),
      keys,
    ],
  );
}

// [calendar] in a picker's window, a Clear key under it, at its end, when
// [clear] is given.
Widget _clearable(BuildContext context, Widget calendar, VoidCallback? clear) =>
    _windowBody(
      calendar,
      keys: clear == null
          ? null
          : PixelButton.text(
              onPressed: clear,
              child: Text(
                RawWidgetsLocalizations.of(context).clearButtonTooltip,
              ),
            ),
    );

// A picker's field: a well showing [text] (or [hint], muted), [glyph] at its
// end; pressed, it opens what it picks from.
class _PickerWell extends StatelessWidget {
  const _PickerWell({
    required this.onPressed,
    required this.glyph,
    required this.layers,
    this.text,
    this.spoken,
    this.hint,
    this.isError = false,
    this.open = false,
    this.focusNode,
  });

  final VoidCallback? onPressed;
  final PixelIconData glyph;
  final List<PixelStyle?> layers;
  final String? text;
  final String? spoken;
  final String? hint;
  final bool isError;
  final bool open;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    return RawButton(
      focusNode: focusNode,
      onPressed: onPressed,
      expanded: open,
      // The frame's label names the field.
      semanticValue: spoken ?? text,
      isError: isError,
      mouseCursor: pixelPressCursor(layers),
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final look = PixelStyleOf(layers, states);
        final room =
            look.artPadding(grid, Directionality.of(context)) ??
            pixelInsetsFor(Directionality.of(context), 5, 3, 4, 3);
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            minSize: look.artMinimumSize(grid) ?? (24, 20),
            painter: (canvas) => canvas.well(
              colors: c,
              effects: theme.effects,
              hovered: states.contains(WidgetState.hovered) || open,
              disabled: disabled,
              error: isError,
              fill: disabled ? null : look.backgroundColor,
              edge: look.sideColor,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                room.left * u,
                room.top * u,
                room.right * u,
                room.bottom * u,
              ),
              child: Row(
                children: [
                  Expanded(
                    // A value takes the lines it needs, so a date never loses
                    // its time or its end; a hint keeps to one. The frame says
                    // the value once, in full: the shorter words drawn here
                    // aren't said again before it.
                    child: ExcludeSemantics(
                      excluding: text != null,
                      child: pixelLabel(
                        Text(text ?? hint ?? ''),
                        maxLines: text == null ? 1 : null,
                        style: look.text(theme.textTheme.body),
                        color: disabled
                            ? c.textFaint
                            : (text == null ? c.textMuted : look.words(c.text)),
                      ),
                    ),
                  ),
                  const PixelGapX(2),
                  PixelIcon(
                    glyph,
                    color: isError
                        ? c.danger.face
                        : (disabled ? c.textFaint : look.glyph(c.textMuted)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A date field: a well showing the chosen day as the app's locale writes
/// it ("Nov 23, 2026" in English), a calendar glyph at its end. Pressed, it
/// opens a [PixelCalendar] in a window under it; choosing a day closes it
/// and calls [onChanged]. With [clearable], while a day is chosen a Clear key
/// stands under the calendar and calls [onChanged] with null.
///
/// ```dart
/// PixelDatePicker(labelText: 'Due back', value: due, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (d) => setState(() => due = d))
/// ```
///
/// {@category Forms}
class PixelDatePicker extends StatefulWidget {
  /// A date field at [value].
  const PixelDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.clearable = false,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The chosen day; null shows [hintText].
  final DateTime? value;

  /// Called with the day chosen, or null when it is cleared; null turns the
  /// field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What it asks for, over it.
  final String? labelText;

  /// Words shown while no day is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it, in place of [helperText].
  final String? errorText;

  /// Whether a day is required: a star after the label, and said.
  final bool required;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: every day between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether a Clear key stands under the calendar while a day is chosen.
  final bool clearable;

  /// Its focus; null: its own.
  final FocusNode? focusNode;

  /// Overrides for the field, over [PixelThemeData.datePickerStyle] (then
  /// [PixelThemeData.textFieldStyle]): the well (`backgroundColor`,
  /// `sideColor`), the words (`foregroundColor`, `textStyle`), the glyph
  /// (`iconColor`), the room and size (`padding`, `minimumSize`) and the
  /// cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `sideColor`, `textStyle`, `padding`, `minimumSize` and
  /// `mouseCursor`.
  final PixelStyle? style;

  /// Overrides for the calendar it opens, as [PixelCalendar.style] reads
  /// them; its window takes [PixelThemeData.popoverStyle].
  final PixelStyle? calendarStyle;

  @override
  State<PixelDatePicker> createState() => _PixelDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

class _PixelDatePickerState extends State<PixelDatePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final change = widget.onChanged;
    final value = widget.value;
    return PixelField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.travel(3),
        semanticLabel: widget.labelText,
        placement: _placement(context),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: PixelIcons.calendar,
          layers: [widget.style, theme.datePickerStyle, theme.textFieldStyle],
          text: value == null ? null : words.formatMediumDate(value),
          spoken: value == null ? null : words.formatFullDate(value),
          hint: widget.hintText,
          isError:
              widget.errorText != null || RawInputDecorator.isErrorOf(context),
          open: anchor.isOpen,
        ),
        overlayBuilder: (context, info) => PixelPopoverWindow(
          animation: info.animation,
          side: info.side,
          child: _clearable(
            context,
            PixelCalendar(
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              selectedDate: value,
              currentDate: widget.currentDate,
              selectableDayPredicate: widget.selectableDayPredicate,
              autofocus: true,
              style: widget.calendarStyle,
              onDateChanged: (day) {
                info.close();
                change?.call(day);
              },
            ),
            value == null || !widget.clearable
                ? null
                : () {
                    info.close();
                    change?.call(null);
                  },
          ),
        ),
      ),
    );
  }
}

// The span as Flutter's Material range picker writes it: a year the two days
// share once, at the end, and none when that year is this one ("Sep 7 – Dec
// 18"; "Mar 1 – Apr 2, 2027"; "Dec 28, 2026 – Jan 3, 2027"). Pixel's letters
// are wide: two whole dates broke onto a second line in a phone's field in
// Arabic.
String _spanText(
  RawWidgetsLocalizations words,
  PixelDateRange span,
  DateTime today,
) {
  final a = span.start;
  final b = span.end;
  final shared = a.year == b.year;
  final first = shared
      ? words.formatShortMonthDay(a)
      : words.formatMediumDate(a);
  final last = shared && b.year == today.year
      ? words.formatShortMonthDay(b)
      : words.formatMediumDate(b);
  return '$first – $last';
}

/// A date-range field: its two ends as the app's locale writes them, a year
/// they share once and this year's left off. It opens a range calendar (two
/// months side by side where there is room); a first day and a last close it
/// and give the span to [onChanged]. With [clearable], while a span is chosen
/// a Clear key stands under the calendar and calls [onChanged] with null.
///
/// ```dart
/// PixelDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (r) => setState(() => away = r))
/// ```
///
/// {@category Forms}
class PixelDateRangePicker extends StatefulWidget {
  /// A date-range field at [value].
  const PixelDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.clearable = false,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The chosen span; null shows [hintText].
  final PixelDateRange? value;

  /// Called with the span chosen, or null when it is cleared; null turns
  /// the field off.
  final ValueChanged<PixelDateRange?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What it asks for, over it.
  final String? labelText;

  /// Words shown while no span is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it, in place of [helperText].
  final String? errorText;

  /// Whether a span is required: a star after the label, and said.
  final bool required;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a Clear key stands under the calendar while a span is chosen.
  final bool clearable;

  /// Its focus; null: its own.
  final FocusNode? focusNode;

  /// Overrides for the field, as [PixelDatePicker.style] reads them.
  final PixelStyle? style;

  /// Overrides for the calendar it opens, as [PixelCalendar.style] reads
  /// them; its window takes [PixelThemeData.popoverStyle].
  final PixelStyle? calendarStyle;

  @override
  State<PixelDateRangePicker> createState() => _PixelDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelDateRange>('value', value));
  }
}

class _PixelDateRangePickerState extends State<PixelDateRangePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final change = widget.onChanged;
    final span = widget.value;
    // Two months side by side when the view holds them and their window.
    final wide =
        MediaQuery.sizeOf(context).width >=
        PixelGrid.of(context).art(2 * 7 * _cell(context) + 12 + 28);
    return PixelField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.travel(3),
        semanticLabel: widget.labelText,
        placement: _placement(context),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: PixelIcons.calendar,
          layers: [widget.style, theme.datePickerStyle, theme.textFieldStyle],
          text: span == null
              ? null
              : _spanText(words, span, widget.currentDate ?? DateTime.now()),
          spoken: span == null
              ? null
              : [
                  words.formatFullDate(span.start),
                  words.formatFullDate(span.end),
                ].join(' – '),
          hint: widget.hintText,
          isError:
              widget.errorText != null || RawInputDecorator.isErrorOf(context),
          open: anchor.isOpen,
        ),
        overlayBuilder: (context, info) => PixelPopoverWindow(
          animation: info.animation,
          side: info.side,
          child: _clearable(
            context,
            PixelCalendar.range(
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              selectedRange: span,
              currentDate: widget.currentDate,
              months: wide ? 2 : 1,
              autofocus: true,
              style: widget.calendarStyle,
              onRangeChanged: (range) {
                info.close();
                change?.call(range);
              },
            ),
            span == null || !widget.clearable
                ? null
                : () {
                    info.close();
                    change?.call(null);
                  },
          ),
        ),
      ),
    );
  }
}

// A time field's well round its [segments].
Widget _timeWell(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments, {
  required List<PixelStyle?> layers,
  required bool isError,
}) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  final grid = PixelGrid.of(context);
  final u = grid.unit;
  final look = PixelStyleOf(layers, states);
  final room =
      look.artPadding(grid, Directionality.of(context)) ??
      pixelInsetsFor(Directionality.of(context), 4, 3, 4, 3);
  return PixelFocusMark(
    shown: states.contains(WidgetState.focused),
    child: PixelPaint(
      minSize: look.artMinimumSize(grid) ?? (24, 20),
      painter: (canvas) => canvas.well(
        colors: c,
        effects: theme.effects,
        hovered: states.contains(WidgetState.hovered),
        disabled: states.contains(WidgetState.disabled),
        error: isError,
        fill: states.contains(WidgetState.disabled)
            ? null
            : look.backgroundColor,
        edge: look.sideColor,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          room.left * u,
          room.top * u,
          room.right * u,
          room.bottom * u,
        ),
        child: segments,
      ),
    ),
  );
}

// A time segment: its figures, the one the keys are on washed in the
// selection colour as typed-over text is.
Widget _timeSegment(
  BuildContext context,
  RawDateSegmentDetails segment, {
  required List<PixelStyle?> layers,
  required bool enabled,
}) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  final grid = PixelGrid.of(context);
  final look = PixelStyleOf(layers, segment.states);
  final on = segment.states.contains(WidgetState.focused);
  return RawTapTargetPadding(
    child: PixelPaint(
      painter: (canvas) {
        if (!on) return;
        canvas.shape(
          PixelShape.box(canvas.width, canvas.height, PixelCorners.small),
          c.selection,
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: grid.art(1)),
        child: pixelLabel(
          Text(segment.text),
          style: look.text(theme.textTheme.body),
          color: !enabled
              ? c.textFaint
              : segment.isPlaceholder
              ? c.textMuted
              : look.words(c.text),
        ),
      ),
    ),
  );
}

Widget _timeLiteral(BuildContext context, String literal, bool enabled) {
  final theme = PixelTheme.of(context);
  return pixelLabel(
    Text(literal),
    style: theme.textTheme.body,
    color: enabled ? theme.colors.textMuted : theme.colors.textFaint,
  );
}

/// A time typed in a well: the hour, the minute (and the half of the day
/// where the locale's clock has one) as segments, written as the reader's
/// clock writes them. The segment the keys are on is washed in the
/// selection colour; Up and Down step it; typing fills it and moves on.
///
/// ```dart
/// PixelTimeField(labelText: 'Remind me at', value: const PixelTime(hour: 20, minute: 30), onChanged: (t) => setState(() => at = t))
/// ```
///
/// {@category Forms}
class PixelTimeField extends StatelessWidget {
  /// A time field at [value].
  const PixelTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.style,
  });

  /// The time; null is empty.
  final PixelTime? value;

  /// Called with the new time; null turns it off.
  final ValueChanged<PixelTime?>? onChanged;

  /// What it asks for, over it.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it, in place of [helperText].
  final String? errorText;

  /// Whether a time is required: a star after the label, and said.
  final bool required;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// What a screen reader calls it when there is no [labelText].
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.timeFieldStyle] (then
  /// [PixelThemeData.textFieldStyle]): the well (`backgroundColor`,
  /// `sideColor`), the figures (`foregroundColor`, `textStyle`) and the
  /// room and size (`padding`, `minimumSize`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `textStyle`, `padding` and `minimumSize`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final enabled = onChanged != null;
    final layers = [style, theme.timeFieldStyle, theme.textFieldStyle];
    return PixelField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RawTimeField(
          value: value,
          onChanged: onChanged,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          semanticLabel: labelText ?? semanticLabel,
          frameBuilder: (context, states, segments) => _timeWell(
            context,
            states,
            segments,
            layers: layers,
            isError: errorText != null || RawInputDecorator.isErrorOf(context),
          ),
          literalBuilder: (context, literal) =>
              _timeLiteral(context, literal, enabled),
          segmentBuilder: (context, segment) =>
              _timeSegment(context, segment, layers: layers, enabled: enabled),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelTime>('value', value));
  }
}

/// A date-time field: a well showing a day and a time as the app's locale
/// writes them, a calendar glyph at its end. Pressed, it opens a window with
/// a calendar, a time field and Cancel and OK keys; the day and the time
/// are a draft until OK (or Enter in the time field) gives them to
/// [onChanged] as one [DateTime]. Escape or Cancel drops the draft.
///
/// ```dart
/// PixelDateTimePicker(labelText: 'Starts', value: at, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (t) => setState(() => at = t))
/// ```
///
/// {@category Forms}
class PixelDateTimePicker extends StatefulWidget {
  /// A date-time field at [value].
  const PixelDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.alwaysUse24HourFormat,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The chosen moment; null shows [hintText].
  final DateTime? value;

  /// Called with the moment committed; null turns the field off.
  final ValueChanged<DateTime>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What it asks for, over it.
  final String? labelText;

  /// Words shown while nothing is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it, in place of [helperText].
  final String? errorText;

  /// Whether a moment is required: a star after the label, and said.
  final bool required;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: every day between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// Its focus; null: its own.
  final FocusNode? focusNode;

  /// Overrides for the field and the time, as [PixelDatePicker.style] reads
  /// them, over [PixelThemeData.datePickerStyle].
  final PixelStyle? style;

  /// Overrides for the calendar, as [PixelCalendar.style] reads them; its
  /// window takes [PixelThemeData.popoverStyle].
  final PixelStyle? calendarStyle;

  @override
  State<PixelDateTimePicker> createState() => _PixelDateTimePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateTime>('value', value));
  }
}

class _PixelDateTimePickerState extends State<PixelDateTimePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final h24 =
        widget.alwaysUse24HourFormat ??
        MediaQuery.alwaysUse24HourFormatOf(context);
    final change = widget.onChanged;
    final at = widget.value;
    String clock(DateTime t) => words.formatTimeOfDay(
      PixelTime(hour: t.hour, minute: t.minute),
      alwaysUse24HourFormat: h24,
    );
    final layers = [widget.style, theme.datePickerStyle, theme.textFieldStyle];
    return PixelField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.travel(3),
        semanticLabel: widget.labelText,
        placement: _placement(context),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: PixelIcons.calendar,
          layers: layers,
          text: at == null
              ? null
              : [words.formatMediumDate(at), clock(at)].join(' '),
          spoken: at == null
              ? null
              : [words.formatFullDate(at), clock(at)].join(' '),
          hint: widget.hintText,
          isError:
              widget.errorText != null || RawInputDecorator.isErrorOf(context),
          open: anchor.isOpen,
        ),
        overlayBuilder: (context, info) => PixelPopoverWindow(
          animation: info.animation,
          side: info.side,
          // As wide as the calendar, its type no larger than 1.3 times.
          child: PixelTheme.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Builder(
              builder: (context) => SizedBox(
                width: PixelGrid.of(context).art(7 * _cell(context)),
                child: RawDateTimePicker(
                  initialValue: at,
                  firstDate: widget.firstDate,
                  lastDate: widget.lastDate,
                  currentDate: widget.currentDate,
                  selectable: widget.selectableDayPredicate,
                  onCommit: (when) {
                    info.close();
                    change?.call(when);
                  },
                  onCancel: info.close,
                  builder: (context, picker) => _windowBody(
                    _CalendarView(
                      controller: picker.calendar,
                      range: false,
                      autofocus: true,
                      style: widget.calendarStyle,
                    ),
                    gap: 6,
                    // The time and the keys stay in view under a calendar that scrolls, on
                    // one line where it holds them.
                    keys: OverflowBar(
                      alignment: MainAxisAlignment.spaceBetween,
                      overflowAlignment: OverflowBarAlignment.end,
                      overflowSpacing: PixelGrid.of(context).art(4),
                      children: [
                        RawTimeField(
                          value: picker.time,
                          onChanged: picker.onTimeChanged,
                          onEditingComplete: picker.commit,
                          alwaysUse24HourFormat: h24,
                          semanticLabel: words.timePickerInputHelpText,
                          frameBuilder: (context, states, segments) =>
                              _timeWell(
                                context,
                                states,
                                segments,
                                layers: layers,
                                isError: false,
                              ),
                          literalBuilder: (context, literal) =>
                              _timeLiteral(context, literal, true),
                          segmentBuilder: (context, segment) => _timeSegment(
                            context,
                            segment,
                            layers: layers,
                            enabled: true,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PixelButton.text(
                              onPressed: picker.cancel,
                              child: Text(words.cancelButtonLabel),
                            ),
                            const PixelGapX(4),
                            PixelButton.primary(
                              onPressed: picker.commit,
                              child: Text(words.okButtonLabel),
                            ),
                          ],
                        ),
                      ],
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
}
