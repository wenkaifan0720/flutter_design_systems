import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'light_paint.dart';
import 'menu.dart' show HologramPanel;
import 'text_field.dart' show HologramField;

/// A time of day: an hour, a minute, a second.
///
/// {@category Parts}
typedef HologramTime = RawTimeOfDay;

/// A span of days, [start] to [end], both in it.
///
/// {@category Parts}
@immutable
class HologramDateRange {
  /// The days from [start] to [end], each at midnight.
  HologramDateRange({required DateTime start, required DateTime end})
    : assert(!end.isBefore(start), 'end is not before start'),
      start = _day(start),
      end = _day(end);

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is HologramDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'HologramDateRange($start – $end)';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

// A day's square: the figures' line with room round it, never smaller than
// a control is tall. The calendar's type stops at 1.3 times, as Material's
// does, so a month keeps its seven columns on a phone.
double _cell(BuildContext context) {
  final theme = HologramTheme.of(context);
  final line = TextPainter(
    text: TextSpan(text: '0', style: theme.textTheme.body),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final cell = math.max(theme.controlHeight, (line.height + 16).ceilToDouble());
  line.dispose();
  return cell;
}

const double _monthGap = 20;

/// A month calendar: the month and two keys that turn it, the weekdays, the
/// days as figures. The chosen day is the densest light (by day, its vivid
/// body with dark figures); today stands in a lit edge; a span is a band of
/// light between its two ends. Under a pointer a day lights faintly; held by
/// the keys, its emitter beam lights under it. The arrows move the day, Page
/// Up and Page Down the month.
///
/// ```dart
/// HologramCalendar(firstDate: DateTime(2026), lastDate: DateTime(2027), selectedDate: day, onDateChanged: (d) => setState(() => day = d))
/// ```
///
/// {@category Parts}
class HologramCalendar extends StatefulWidget {
  /// A calendar choosing one day.
  const HologramCalendar({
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
  const HologramCalendar.range({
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
  final HologramDateRange? selectedRange;

  /// Called with the span once both ends are chosen; null turns it off.
  final ValueChanged<HologramDateRange>? onRangeChanged;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: every day between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months show side by side.
  final int months;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [HologramThemeData.calendarStyle], for each day's state
  /// (selected for a chosen day or a span's end, hovered, pressed, focused,
  /// disabled): the light (`sideColor`), the figures (`foregroundColor`,
  /// `textStyle`) and the days' corners (`borderRadius`).
  final RawStyle? style;

  final bool _range;

  @override
  State<HologramCalendar> createState() => _HologramCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(
        DiagnosticsProperty<HologramDateRange>('selectedRange', selectedRange),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

class _HologramCalendarState extends State<HologramCalendar> {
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
  void didUpdateWidget(HologramCalendar old) {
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
      widget.onRangeChanged?.call(
        HologramDateRange(start: r.start, end: r.end!),
      );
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

// The calendar's face over [controller]: a [HologramCalendar]'s and a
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
  final RawStyle? style;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final cell = _cell(context);
    final layers = [style, theme.calendarStyle];
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: months * cell * 7 + (months - 1) * _monthGap,
      ),
      child: RawCalendarDatePicker(
        controller: controller,
        months: months,
        autofocus: autofocus,
        onChanged: onChanged,
        minDayWidth: cell,
        headerBuilder: (context, header) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: Text(
                    header.label,
                    style: t.bodyStrong.copyWith(color: c.ink),
                  ),
                ),
              ),
              // Months side by side turn from their outer keys: a key that
              // does nothing there is left out, not shown off.
              _MonthKey(
                shown: months == 1 || header.previous != null,
                onPressed: header.previous,
                label: words.previousMonthTooltip,
                glyph: RawGlyph.chevronStart,
              ),
              if (months == 1) const SizedBox(width: 4),
              _MonthKey(
                shown: months == 1 || header.next != null,
                onPressed: header.next,
                label: words.nextMonthTooltip,
                glyph: RawGlyph.chevronEnd,
              ),
            ],
          ),
        ),
        weekdayBuilder: (context, weekday, label) => SizedBox(
          height: 28,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: t.caption.copyWith(color: c.inkMuted),
            ),
          ),
        ),
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in list.indexed) ...[
              if (i > 0) const SizedBox(width: _monthGap),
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

/// A key that turns a calendar's month; not [shown], its height alone, so the
/// weeks of months side by side stand level.
class _MonthKey extends StatelessWidget {
  const _MonthKey({
    required this.shown,
    required this.onPressed,
    required this.label,
    required this.glyph,
  });

  final bool shown;
  final VoidCallback? onPressed;
  final String label;
  final RawGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final key = HologramIconButton(
      onPressed: onPressed,
      semanticLabel: label,
      icon: HologramTheme.glyph(context, glyph),
    );
    if (shown) return key;
    return Visibility(
      visible: false,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      child: Align(widthFactor: 0, heightFactor: 1, child: key),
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
  final double cell;
  final bool range;
  final bool finished;
  final List<RawStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final chosen =
        day.isRangeStart ||
        day.isRangeEnd ||
        day.isPreviewEnd ||
        (states.contains(WidgetState.selected) && !range);
    final within = (day.inRange || day.inPreview) && !chosen;
    final bandFrom = day.isRangeStart && (finished || day.inPreview);
    final bandTo = (day.isRangeEnd && finished) || day.isPreviewEnd;
    final lit = {
      ...states.where((s) => s != WidgetState.selected),
      if (chosen) WidgetState.selected,
      if (!day.enabled) WidgetState.disabled,
    };
    final look = RawStyleOf(layers, lit);
    final side = cell - 4;
    final radius = hologramRadiusOf(
      look,
      math.min(theme.controlRadius, side / 2),
    );
    final today = day.isToday && day.inMonth;
    final kind = chosen
        ? HologramSurfaceKind.primary
        : today
        ? HologramSurfaceKind.control
        : HologramSurfaceKind.quiet;
    final figure =
        look.foregroundColor ??
        (!day.enabled
            ? hologramWords(theme, {WidgetState.disabled}, c.inkFaint)
            : chosen
            ? (c.isNight ? c.ink : c.onSolid)
            : !day.inMonth
            ? c.inkFaint
            : c.ink);
    // The band of a span: a faint plane lit along its top and its foot, in
    // plain paint cut square at each day's sides, so day after day it joins
    // into one band.
    final night = theme.isNight;
    Widget band() => HologramLightPaint(
      painter: (canvas, rect, pen) {
        pen.plane(
          canvas,
          Path()..addRect(rect),
          c.light,
          emitterY: rect.bottom,
          farY: rect.top,
          fill: night ? 0.08 : 0.4,
        );
        for (final y in [rect.top + 0.5, rect.bottom - 0.5]) {
          pen.line(
            canvas,
            Path()
              ..moveTo(rect.left, y)
              ..lineTo(rect.right, y),
            c.light,
            width: 1,
            strength: night ? 0.55 : 0.7,
            cap: StrokeCap.butt,
          );
        }
      },
    );
    Widget piece({required bool start}) => PositionedDirectional(
      start: start ? cell / 2 : 0,
      end: start ? 0 : cell / 2,
      top: 2,
      bottom: 2,
      child: band(),
    );
    return SizedBox(
      height: cell,
      child: Stack(
        children: [
          if (within)
            Positioned.fill(top: 2, bottom: 2, child: band())
          else if (bandFrom != bandTo)
            piece(start: bandFrom),
          Center(
            child: SizedBox.square(
              dimension: side,
              child: HologramSurface(
                kind: kind,
                states: lit,
                color: look.sideColor,
                radius: radius,
                child: Center(
                  child: Text(
                    day.label,
                    maxLines: 1,
                    style: (look.textStyle ?? theme.textTheme.body).copyWith(
                      color: figure,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
RawPopoverPlacement _placement(BuildContext context, {int months = 1}) =>
    RawPopoverPlacement(
      gap: 6,
      margin: 8,
      fit: RawPopoverFit.whole,
      matchAnchorWidth: false,
      maxWidth: months * 7 * _cell(context) + (months - 1) * _monthGap + 32,
    );

// A picker window's content: [body] (the calendar, and the time) scrolling
// where the window is held short, and [keys] (Clear, or Cancel and OK) under
// it, always in view.
Widget _windowBody(Widget body, {Widget? keys}) {
  final scrolled = _ScrollWhenShort(child: body);
  return Padding(
    padding: const EdgeInsets.all(12),
    child: keys == null
        ? scrolled
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(child: scrolled),
              const SizedBox(height: 10),
              keys,
            ],
          ),
  );
}

// A picker's window: a raised panel building from its emitter toward the
// field's far side.
Widget _window(RawPopoverInfo info, Widget child) => HologramPanel(
  animation: info.animation,
  buildDown: info.side == RawPopoverSide.below,
  child: child,
);

// [calendar] in a picker's window, a Clear key under it, at its end, when
// [clear] is given.
Widget _clearable(BuildContext context, Widget calendar, VoidCallback? clear) =>
    _windowBody(
      calendar,
      keys: clear == null
          ? null
          : HologramButton.text(
              onPressed: clear,
              child: Text(
                RawWidgetsLocalizations.of(context).clearButtonTooltip,
              ),
            ),
    );

// A picker's field: a control's plane showing [text] (or [hint], faint),
// [glyph] at its end; pressed, it opens what it picks from, and stays lit
// while that is open.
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
  final RawGlyph glyph;
  final List<RawStyle?> layers;
  final String? text;
  final String? spoken;
  final String? hint;
  final bool isError;
  final bool open;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    return RawButton(
      focusNode: focusNode,
      onPressed: onPressed,
      expanded: open,
      // The frame's label names the field.
      semanticValue: spoken ?? text,
      isError: isError,
      mouseCursor: hologramCursor(layers),
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final look = RawStyleOf(layers, states);
        return HologramSurface(
          kind: HologramSurfaceKind.control,
          states: {
            ...states,
            if (open) WidgetState.hovered,
            if (isError) WidgetState.error,
          },
          color: look.sideColor,
          radius: hologramRadiusOf(look, theme.controlRadius),
          child: RawControlBox(
            minHeight: look.minimumSize?.height ?? theme.controlHeight,
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsetsDirectional.fromSTEB(14, 8, 10, 8),
              child: Row(
                children: [
                  // A value takes the lines it needs, so a date never loses
                  // its time or its end; a hint keeps to one.
                  Expanded(
                    // The frame says the value once, in full: the shorter
                    // words drawn here aren't said again before it.
                    child: ExcludeSemantics(
                      excluding: text != null,
                      child: Text(
                        text ?? hint ?? '',
                        maxLines: text == null ? 1 : null,
                        overflow: text == null ? TextOverflow.ellipsis : null,
                        style: (look.textStyle ?? theme.textTheme.body)
                            .copyWith(
                              color: disabled || text == null
                                  ? c.inkFaint
                                  : (look.foregroundColor ?? c.ink),
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconTheme.merge(
                    data: IconThemeData(
                      color: isError
                          ? c.danger
                          : disabled
                          ? c.inkFaint
                          : (look.iconColor ?? c.inkMuted),
                      size: look.iconSize ?? hologramGlyphSize(context, 18),
                    ),
                    child: HologramTheme.glyph(context, glyph),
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

/// A date field: a control showing the chosen day as the app's locale
/// writes it ("Nov 23, 2026" in English), a calendar glyph at its end.
/// Pressed, it opens a [HologramCalendar] in a panel under it; choosing a day
/// closes it and calls [onChanged]. With [clearable], while a day is chosen a
/// Clear key stands under the calendar and calls [onChanged] with null.
///
/// ```dart
/// HologramDatePicker(labelText: 'Due', value: due, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (d) => setState(() => due = d))
/// ```
///
/// {@category Parts}
class HologramDatePicker extends StatefulWidget {
  /// A date field at [value].
  const HologramDatePicker({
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

  /// Overrides for the field, over [HologramThemeData.datePickerStyle]: the
  /// light (`sideColor`), the words (`foregroundColor`, `textStyle`), the
  /// glyph (`iconColor`, `iconSize`), the room and height (`padding`,
  /// `minimumSize`), the corners (`borderRadius`) and the cursor
  /// (`mouseCursor`).
  final RawStyle? style;

  /// Overrides for the calendar it opens, as [HologramCalendar.style] reads
  /// them.
  final RawStyle? calendarStyle;

  @override
  State<HologramDatePicker> createState() => _HologramDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

class _HologramDatePickerState extends State<HologramDatePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final change = widget.onChanged;
    final value = widget.value;
    return HologramField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.materialize,
        semanticLabel: widget.labelText,
        placement: _placement(context),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: RawGlyph.calendar,
          layers: [widget.style, theme.datePickerStyle],
          text: value == null ? null : words.formatMediumDate(value),
          spoken: value == null ? null : words.formatFullDate(value),
          hint: widget.hintText,
          isError:
              widget.errorText != null || RawInputDecorator.isErrorOf(context),
          open: anchor.isOpen,
        ),
        overlayBuilder: (context, info) => _window(
          info,
          _clearable(
            context,
            HologramCalendar(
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

/// A date-range field: its two ends as the app's locale writes them. It
/// opens a range calendar (two months side by side where there is room); a
/// first day and a last close it and give the span to [onChanged]. With
/// [clearable], while a span is chosen a Clear key stands under the calendar
/// and calls [onChanged] with null.
///
/// ```dart
/// HologramDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (r) => setState(() => away = r))
/// ```
///
/// {@category Parts}
class HologramDateRangePicker extends StatefulWidget {
  /// A date-range field at [value].
  const HologramDateRangePicker({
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
  final HologramDateRange? value;

  /// Called with the span chosen, or null when it is cleared; null turns
  /// the field off.
  final ValueChanged<HologramDateRange?>? onChanged;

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

  /// Overrides for the field, as [HologramDatePicker.style] reads them.
  final RawStyle? style;

  /// Overrides for the calendar it opens, as [HologramCalendar.style] reads
  /// them.
  final RawStyle? calendarStyle;

  @override
  State<HologramDateRangePicker> createState() =>
      _HologramDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<HologramDateRange>('value', value));
  }
}

class _HologramDateRangePickerState extends State<HologramDateRangePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final change = widget.onChanged;
    final span = widget.value;
    // Two months side by side when the view holds them and their window.
    final wide =
        MediaQuery.sizeOf(context).width >=
        2 * 7 * _cell(context) + _monthGap + 48;
    final months = wide ? 2 : 1;
    return HologramField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.materialize,
        semanticLabel: widget.labelText,
        placement: _placement(context, months: months),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: RawGlyph.calendar,
          layers: [widget.style, theme.datePickerStyle],
          text: span == null
              ? null
              : [
                  words.formatMediumDate(span.start),
                  words.formatMediumDate(span.end),
                ].join(' – '),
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
        overlayBuilder: (context, info) => _window(
          info,
          _clearable(
            context,
            HologramCalendar.range(
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              selectedRange: span,
              currentDate: widget.currentDate,
              months: months,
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

// A time field's control round its [segments].
Widget _timeWell(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments, {
  required List<RawStyle?> layers,
  required bool isError,
}) {
  final theme = HologramTheme.of(context);
  final look = RawStyleOf(layers, states);
  return HologramSurface(
    kind: HologramSurfaceKind.control,
    states: {...states, if (isError) WidgetState.error},
    color: look.sideColor,
    radius: hologramRadiusOf(look, theme.controlRadius),
    child: RawControlBox(
      minHeight: look.minimumSize?.height ?? theme.controlHeight,
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsetsDirectional.symmetric(horizontal: 4),
        child: segments,
      ),
    ),
  );
}

// A time segment: its figures, the one the keys are on lit as a chosen
// segment is. Each takes a finger's room (the field's height, and as wide),
// its light only round its figures.
Widget _timeSegment(
  BuildContext context,
  RawDateSegmentDetails segment, {
  required List<RawStyle?> layers,
  required bool enabled,
}) {
  final theme = HologramTheme.of(context);
  final c = theme.colors;
  final look = RawStyleOf(layers, segment.states);
  final on = segment.states.contains(WidgetState.focused);
  final words = Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    child: Text(
      segment.text,
      style: (look.textStyle ?? theme.textTheme.body).copyWith(
        color: !enabled
            ? c.inkFaint
            : segment.isPlaceholder
            ? c.inkFaint
            : (look.foregroundColor ?? c.ink),
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
  return ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: theme.controlHeight,
      minHeight: theme.controlHeight,
    ),
    child: Center(
      widthFactor: 1,
      child: on
          ? HologramSurface(
              kind: HologramSurfaceKind.segment,
              states: const {WidgetState.selected},
              radius: 6,
              child: words,
            )
          : words,
    ),
  );
}

Widget _timeLiteral(BuildContext context, String literal, bool enabled) {
  final theme = HologramTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Text(
      literal,
      style: theme.textTheme.body.copyWith(
        color: enabled ? theme.colors.inkMuted : theme.colors.inkFaint,
      ),
    ),
  );
}

/// A time typed in a control: the hour, the minute (and the half of the day
/// where the locale's clock has one) as segments, written as the reader's
/// clock writes them. The segment the keys are on is lit; Up and Down step
/// it; typing fills it and moves on.
///
/// ```dart
/// HologramTimeField(labelText: 'Remind me at', value: const HologramTime(hour: 20, minute: 30), onChanged: (t) => setState(() => at = t))
/// ```
///
/// {@category Parts}
class HologramTimeField extends StatelessWidget {
  /// A time field at [value].
  const HologramTimeField({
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
  final HologramTime? value;

  /// Called with the new time; null turns it off.
  final ValueChanged<HologramTime?>? onChanged;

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

  /// Overrides, over [HologramThemeData.timeFieldStyle]: the light
  /// (`sideColor`), the figures (`foregroundColor`, `textStyle`), the room
  /// and height (`padding`, `minimumSize`) and the corners
  /// (`borderRadius`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final enabled = onChanged != null;
    final layers = [style, theme.timeFieldStyle];
    final field = HologramField(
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
    // Beside other widgets in a row, with no width to fill, it is as wide as
    // its figures.
    return LayoutBuilder(
      builder: (context, box) =>
          box.hasBoundedWidth ? field : IntrinsicWidth(child: field),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<HologramTime>('value', value));
  }
}

/// A date-time field: a control showing a day and a time as the app's
/// locale writes them, a calendar glyph at its end. Pressed, it opens a
/// panel with a calendar, a time field and Cancel and OK keys; the day and
/// the time are a draft until OK (or Enter in the time field) gives them to
/// [onChanged] as one [DateTime]. Escape or Cancel drops the draft.
///
/// ```dart
/// HologramDateTimePicker(labelText: 'Starts', value: at, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (t) => setState(() => at = t))
/// ```
///
/// {@category Parts}
class HologramDateTimePicker extends StatefulWidget {
  /// A date-time field at [value].
  const HologramDateTimePicker({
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

  /// Overrides for the field and the time, as [HologramDatePicker.style]
  /// reads them, over [HologramThemeData.datePickerStyle].
  final RawStyle? style;

  /// Overrides for the calendar, as [HologramCalendar.style] reads them.
  final RawStyle? calendarStyle;

  @override
  State<HologramDateTimePicker> createState() => _HologramDateTimePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateTime>('value', value));
  }
}

class _HologramDateTimePickerState extends State<HologramDateTimePicker> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final h24 =
        widget.alwaysUse24HourFormat ??
        MediaQuery.alwaysUse24HourFormatOf(context);
    final change = widget.onChanged;
    final at = widget.value;
    String clock(DateTime t) => words.formatTimeOfDay(
      HologramTime(hour: t.hour, minute: t.minute),
      alwaysUse24HourFormat: h24,
    );
    final layers = [widget.style, theme.datePickerStyle];
    return HologramField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      focusNode: _focus,
      child: RawPopover(
        motion: theme.motion.materialize,
        semanticLabel: widget.labelText,
        placement: _placement(context),
        anchorBuilder: (context, anchor) => _PickerWell(
          focusNode: _focus,
          onPressed: change == null ? null : anchor.toggle,
          glyph: RawGlyph.calendar,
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
        overlayBuilder: (context, info) => _window(
          info,
          // As wide as the calendar, its type no larger than 1.3 times.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Builder(
              builder: (context) => SizedBox(
                width: 7 * _cell(context) + 24,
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
                    // The time and the keys stay in view under a calendar
                    // that scrolls, on one line where it holds them.
                    keys: OverflowBar(
                      alignment: MainAxisAlignment.spaceBetween,
                      overflowAlignment: OverflowBarAlignment.end,
                      overflowSpacing: 10,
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
                                layers: [theme.timeFieldStyle],
                                isError: false,
                              ),
                          literalBuilder: (context, literal) =>
                              _timeLiteral(context, literal, true),
                          segmentBuilder: (context, segment) => _timeSegment(
                            context,
                            segment,
                            layers: [theme.timeFieldStyle],
                            enabled: true,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HologramButton.text(
                              onPressed: picker.cancel,
                              child: Text(words.cancelButtonLabel),
                            ),
                            const SizedBox(width: 8),
                            HologramButton.primary(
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

// [child] scrolling only while it is taller than its room. A scroll view a
// touch could drag holds every press under it for the press timeout (100
// ms), in case the touch is a drag: where nothing scrolls, it takes no
// drags, so a day lights at the touch.
class _ScrollWhenShort extends StatefulWidget {
  const _ScrollWhenShort({required this.child});

  final Widget child;

  @override
  State<_ScrollWhenShort> createState() => _ScrollWhenShortState();
}

class _ScrollWhenShortState extends State<_ScrollWhenShort> {
  bool _scrolls = false;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) {
          final scrolls = n.metrics.maxScrollExtent > n.metrics.minScrollExtent;
          if (scrolls != _scrolls) setState(() => _scrolls = scrolls);
          return false;
        },
        child: ScrollConfiguration(
          behavior: _scrolls
              ? ScrollConfiguration.of(context)
              : ScrollConfiguration.of(context)
                    .copyWith(dragDevices: const <PointerDeviceKind>{}),
          child: SingleChildScrollView(primary: false, child: widget.child),
        ),
      );
}
