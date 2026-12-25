/// Sketch's pickers: a month calendar, a date field and a range field that
/// open it, a time field, a wheel, a colour picker and a rating. Days and
/// times are written as the app's locale writes them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'text_field.dart';
import 'theme.dart';

/// A span of days, both ends counted.
///
/// ```dart
/// SketchDateRange(start: DateTime(2026, 12, 20), end: DateTime(2027, 1, 3))
/// ```
///
/// {@category Forms}
@immutable
class SketchDateRange {
  /// The days from [start] to [end], each at midnight.
  SketchDateRange({required DateTime start, required DateTime end})
    : assert(!end.isBefore(start), 'end is not before start'),
      start = DateTime(start.year, start.month, start.day),
      end = DateTime(end.year, end.month, end.day);

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  /// How many days it spans, both ends counted.
  int get days => end.difference(start).inDays + 1;

  @override
  bool operator ==(Object other) =>
      other is SketchDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'SketchDateRange($start – $end)';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// A time of day (hour 0 to 23, minute); the reader's clock writes it with
/// `RawWidgetsLocalizations.of(context).formatTimeOfDay(time)`.
///
/// {@category Forms}
typedef SketchTime = RawTimeOfDay;

/// A month calendar on paper: the month in the hand and two keys that turn
/// it, the weekdays, the days as figures. The chosen day is inked in a
/// drawn circle; today's figure is in the accent, circled in pencil; a range
/// runs as a pale overlay between its two inked ends. The arrows walk the
/// days (the zigzag under the one the keys are on); Enter chooses.
///
/// ```dart
/// SketchCalendar(firstDate: DateTime(2026), lastDate: DateTime(2027), selectedDate: day, onDateChanged: setDay)
/// ```
///
/// {@category Forms}
class SketchCalendar extends StatefulWidget {
  /// A calendar choosing one day.
  const SketchCalendar({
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
  const SketchCalendar.range({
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
  final SketchDateRange? selectedRange;

  /// Called with the span once both ends are chosen; null turns it off.
  final ValueChanged<SketchDateRange>? onRangeChanged;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: every day between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months show side by side.
  final int months;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [SketchThemeData.calendarStyle], for each day's state
  /// (selected for a chosen day or a span's end, hovered, pressed, focused,
  /// disabled): its paper ([RawStyle.backgroundColor]; the colour on a chosen day of its
  /// own), its figure ([RawStyle.foregroundColor], [RawStyle.textStyle]), its
  /// line ([RawStyle.side], else [RawStyle.sideColor]), its outline (a circle
  /// unless [RawStyle.shape], [RawStyle.borderRadius] or [RawStyle.corners]
  /// give another), [RawStyle.shadows], its overlay ([RawStyle.overlayColor]) and
  /// its size; the month keys' glyphs ([RawStyle.iconColor],
  /// [RawStyle.iconSize]) and the space round it all ([RawStyle.padding]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize` and `shadows`.
  final SketchStyle? style;

  final bool _range;

  @override
  State<SketchCalendar> createState() => _SketchCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(
        DiagnosticsProperty<SketchDateRange>('selectedRange', selectedRange),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

class _SketchCalendarState extends State<SketchCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: widget._range ? RawCalendarMode.range : RawCalendarMode.single,
    selectedDate: widget.selectedDate,
    selectedRange: widget.selectedRange == null
        ? null
        : RawDateRange(widget.selectedRange!.start, widget.selectedRange!.end),
    currentDate: widget.currentDate,
    selectable: (d) =>
        _enabled && (widget.selectableDayPredicate?.call(d) ?? true),
  );

  @override
  void didUpdateWidget(SketchCalendar old) {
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
      widget.onRangeChanged?.call(SketchDateRange(start: r.start, end: r.end!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    // A day's figures grow with the text up to 1.3 times, as material_ui's
    // calendar caps them: two figures always fit their circle.
    final dayScaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final dayHeight = math.max(
      RawTapTargets.of(context).touch.height,
      dayScaler.scale(15) * 1.4 + 12,
    );
    final wash = SketchColors.mix(c.accent, 0.16, c.surface);
    final layers = [widget.style, theme.calendarStyle];
    final rest = RawStyleOf(layers, const {});
    final room = rest.padding(Directionality.of(context));
    final calendar = ConstrainedBox(
      constraints: sketchConstraints(
        rest,
        maxWidth:
            widget.months * 360.0 + (widget.months - 1) * SketchSpacing.large,
      ),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        autofocus: widget.autofocus,
        onChanged: _changed,
        minDayWidth: 40,
        headerBuilder: (context, header) => Padding(
          padding: const EdgeInsets.only(bottom: SketchSpacing.small),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: SketchSpacing.small,
                  ),
                  child: Text(
                    header.label,
                    style: theme.textTheme.label.copyWith(color: c.text),
                  ),
                ),
              ),
              SketchIconButton(
                onPressed: header.previous,
                semanticLabel: words.previousMonthTooltip,
                icon: sketchGlyph(
                  context,
                  RawGlyph.chevronStart,
                  size: rest.iconSize,
                  color: rest.iconColor,
                ),
              ),
              SketchIconButton(
                onPressed: header.next,
                semanticLabel: words.nextMonthTooltip,
                icon: sketchGlyph(
                  context,
                  RawGlyph.chevronEnd,
                  size: rest.iconSize,
                  color: rest.iconColor,
                ),
              ),
            ],
          ),
        ),
        weekdayBuilder: (context, weekday, label) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 28),
          // A day's name stays whole in its column ("Mo", never "M" over
          // "o"), drawn smaller where large text outgrows it.
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: theme.textTheme.bodySmall.copyWith(color: c.textMuted),
              ),
            ),
          ),
        ),
        monthsBuilder: (context, months) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in months.indexed) ...[
              if (i > 0) const SizedBox(width: SketchSpacing.large),
              Expanded(child: m),
            ],
          ],
        ),
        dayBuilder: (context, day, states) {
          final chosen =
              day.isRangeStart ||
              day.isRangeEnd ||
              day.isPreviewEnd ||
              (states.contains(WidgetState.selected) && !widget._range);
          final within = (day.inRange || day.inPreview) && !chosen;
          final range = _controller.selectedRange;
          final finished =
              widget._range && range?.end != null && range!.start != range.end;
          final bandFrom = day.isRangeStart && (finished || day.inPreview);
          final bandTo = (day.isRangeEnd && finished) || day.isPreviewEnd;
          final figure = !day.enabled
              ? c.disabledText
              : chosen
              ? c.onAccent
              : !day.inMonth
              ? c.textMuted
              : day.isToday
              ? c.accent
              : c.text;
          final hover =
              day.enabled &&
              !chosen &&
              (states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed));
          final dayStates = {...states, if (chosen) WidgetState.selected};
          final layered = RawStyleOf(layers, dayStates);
          final face = sketchControlSize(
            layered,
            Size.square(math.min(dayHeight - 4, 40)),
          );
          final cell = SizedBox(
            height: dayHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (within || bandFrom || bandTo)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: 6,
                      bottom: 6,
                      start: bandFrom ? dayHeight / 2 : 0,
                      end: bandTo && !bandFrom ? dayHeight / 2 : 0,
                    ),
                    child: ColoredBox(color: wash),
                  ),
                Center(
                  child: SizedBox.fromSize(
                    size: face,
                    child: SketchStateLayer(
                      color:
                          layered.overlayColor?.resolve(dayStates) ??
                          (hover ? c.hoverOverlay : null),
                      child: SketchFrame(
                        seed: day.date.day * 31 + day.date.month,
                        decoration: sketchDecoration(
                          theme,
                          layered,
                          SketchDecoration(
                            round: true,
                            fill: chosen && day.enabled ? c.accent : null,
                            edge: chosen
                                ? c.accent
                                : day.isToday && day.inMonth
                                ? c.pencil
                                : null,
                            stroke: theme.stroke,
                          ),
                          corners: const RawCorners.all(RawCorner.full),
                          size: face,
                        ),
                        child: Center(
                          child: SketchScribble(
                            shown: states.contains(WidgetState.focused),
                            seed: day.date.day,
                            color: chosen ? c.onAccent : null,
                            child: Text(
                              day.label,
                              maxLines: 1,
                              softWrap: false,
                              textScaler: dayScaler,
                              style: theme.textTheme.figure
                                  .copyWith(fontSize: 15)
                                  .merge(layered.textStyle)
                                  .copyWith(
                                    color: day.enabled
                                        ? layered.foregroundColor ?? figure
                                        : figure,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
          final opens = _controller.selectedDate == null && range == null
              ? day.isToday
              : widget._range
              ? day.isRangeStart
              : chosen;
          return opens && day.inMonth ? _OpeningDay(child: cell) : cell;
        },
      ),
    );
    return room == null ? calendar : Padding(padding: room, child: calendar);
  }
}

const _calendarPlacement = RawPopoverPlacement(
  gap: SketchSpacing.tight,
  margin: SketchSpacing.small,
  matchAnchorWidth: false,
  maxWidth: 760,
  // The side that holds the month whole, else the roomier one, where it
  // scrolls.
  fit: RawPopoverFit.whole,
);

// A calendar with a Clear key under it, at its end, while the field holds a
// day and the app takes [clear]: pressing it closes the calendar and empties
// the field. [clear] null shows the calendar alone.
Widget _clearable(BuildContext context, Widget calendar, VoidCallback? clear) {
  if (clear == null) return calendar;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      calendar,
      const SizedBox(height: SketchSpacing.small),
      SketchButton.text(
        small: true,
        onPressed: clear,
        child: Text(RawWidgetsLocalizations.of(context).clearButtonTooltip),
      ),
    ],
  );
}

// The sheet of paper [calendar] stands on, no taller than the room beside its
// field: where the month is taller it scrolls, inside the pencil line, which
// wobbles and so keeps a gap of its own.
Widget _calendarPanel(RawPopoverInfo info, Widget calendar) => Builder(
  builder: (context) => SketchPanelReveal(
    animation: info.animation,
    below: info.side != RawPopoverSide.above,
    child: SketchPanel(
      style: RawStyleOf([SketchTheme.of(context).popoverStyle], const {}),
      padding: const EdgeInsets.symmetric(
        horizontal: SketchSpacing.medium,
        vertical: SketchSpacing.tight,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: math.max(0, info.maxSize.height - 2 * SketchSpacing.tight),
        ),
        child: _DayScroll(
          padding: const EdgeInsets.symmetric(
            vertical: SketchSpacing.medium - SketchSpacing.tight,
          ),
          child: calendar,
        ),
      ),
    ),
  ),
);

// The scroll round a calendar beside its field: it opens with the
// [_OpeningDay]'s week in view.
class _DayScroll extends StatefulWidget {
  const _DayScroll({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  State<_DayScroll> createState() => _DayScrollState();
}

class _DayScrollState extends State<_DayScroll> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  void _open() {
    if (!mounted) return;
    RenderBox? day;
    void find(Element element) {
      if (day != null) return;
      if (element.widget is _OpeningDay) {
        day = element.renderObject as RenderBox?;
      } else {
        element.visitChildElements(find);
      }
    }

    context.visitChildElements(find);
    final week = day;
    if (week == null || !_controller.hasClients) return;
    final position = _controller.position;
    final viewport = RenderAbstractViewport.of(week);
    final least = viewport.getOffsetToReveal(week, 1).offset;
    if (least <= position.pixels) return;
    // Half of the week after it shows too, that there is more.
    _controller.jumpTo(
      math.min(
        math.min(
          least + week.size.height / 2,
          viewport.getOffsetToReveal(week, 0).offset,
        ),
        position.maxScrollExtent,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _controller,
    primary: false,
    padding: widget.padding,
    child: widget.child,
  );
}

// The day a calendar opens at: the chosen one, a range's start, else today.
class _OpeningDay extends StatelessWidget {
  const _OpeningDay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// A date field: a pencil box showing the chosen day as the app's locale
/// writes it ("Nov 23, 2026" in English), a calendar glyph at its end.
/// Pressed, it opens a [SketchCalendar] on a sheet of paper under it;
/// choosing a day closes it and calls [onChanged]. With [clearable] a day
/// can be taken back: while one is chosen a Clear key stands under the
/// calendar, at its end, and pressing it closes the calendar and calls
/// [onChanged] with null.
///
/// Write a day elsewhere in the app as the field does, with
/// `RawWidgetsLocalizations.of(context).formatMediumDate(day)`.
///
/// ```dart
/// SketchDatePicker(labelText: 'Started on', value: day, firstDate: DateTime(2020), lastDate: DateTime(2030), clearable: true, onChanged: setDay)
/// ```
///
/// {@category Forms}
class SketchDatePicker extends StatelessWidget {
  /// A date field at [value].
  const SketchDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.currentDate,
    this.selectableDayPredicate,
    this.clearable = false,
    this.style,
    this.calendarStyle,
  });

  /// The chosen day; null shows [hintText].
  final DateTime? value;

  /// Called with the day chosen, or null when it is cleared ([clearable]);
  /// null turns the field off.
  final ValueChanged<DateTime?>? onChanged;

  /// Whether a Clear key stands under the calendar while a day is chosen,
  /// calling [onChanged] with null. False for a day the field must hold.
  final bool clearable;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What it asks for, over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Text shown while no day is chosen.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: every day between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Overrides for the field, over [SketchThemeData.datePickerStyle] (then
  /// [SketchThemeData.textFieldStyle]), as [SketchSelect.style] reads them.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// Overrides for the calendar it opens, over
  /// [SketchThemeData.calendarStyle], as [SketchCalendar.style] reads them;
  /// the sheet it stands on takes [SketchThemeData.popoverStyle].
  final SketchStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = SketchTheme.of(context);
    final enabled = onChanged != null;
    return SketchField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      child: SketchOwnFocus(
        child: RawPopover(
          motion: RawMotion.spring(
            dampingRatio: SketchMotion.of(context).panelSpring.dampingRatio,
            stiffness: SketchMotion.of(context).panelSpring.stiffness,
          ),
          semanticLabel: labelText,
          placement: _calendarPlacement,
          anchorBuilder: (context, anchor) => SketchPickerBox(
            styles: [style, theme.datePickerStyle, theme.textFieldStyle],
            onPressed: enabled ? anchor.toggle : null,
            icon: sketchGlyph(context, RawGlyph.calendar),
            text: value == null ? null : words.formatMediumDate(value!),
            spoken: value == null ? null : words.formatFullDate(value!),
            hint: hintText,
            hintWidget: hint,
            isError: errorText != null || error != null,
            open: anchor.isOpen,
            // The field's own label names it; the hint only when it has none.
            semanticLabel: labelText == null && label == null
                ? hintText ?? sketchStringOf(hint)
                : null,
          ),
          overlayBuilder: (context, info) => _calendarPanel(
            info,
            _clearable(
              context,
              SketchCalendar(
                firstDate: firstDate,
                lastDate: lastDate,
                selectedDate: value,
                currentDate: currentDate,
                selectableDayPredicate: selectableDayPredicate,
                autofocus: true,
                style: calendarStyle,
                onDateChanged: (day) {
                  info.close();
                  onChanged?.call(day);
                },
              ),
              value == null || !clearable
                  ? null
                  : () {
                      info.close();
                      onChanged?.call(null);
                    },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

/// A date-range field: its two ends as the app's locale writes them; it
/// opens a range calendar (two months side by side where there is space),
/// and a first day and a last close it and give the span to [onChanged].
/// With [clearable] a span can be taken back: while one is chosen a Clear
/// key stands under the calendar, at its end, and pressing it closes the
/// calendar and calls [onChanged] with null.
///
/// ```dart
/// SketchDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: setAway)
/// ```
///
/// {@category Forms}
class SketchDateRangePicker extends StatelessWidget {
  /// A date-range field at [value].
  const SketchDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.currentDate,
    this.clearable = false,
    this.style,
    this.calendarStyle,
  });

  /// The chosen span; null shows [hintText].
  final SketchDateRange? value;

  /// Called with the span chosen, or null when it is cleared ([clearable]);
  /// null turns the field off.
  final ValueChanged<SketchDateRange?>? onChanged;

  /// Whether a Clear key stands under the calendar while a span is chosen,
  /// calling [onChanged] with null.
  final bool clearable;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What it asks for, over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Text shown while no span is chosen.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Overrides for the field, over [SketchThemeData.datePickerStyle] (then
  /// [SketchThemeData.textFieldStyle]), as [SketchSelect.style] reads them.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// Overrides for the calendar it opens, over
  /// [SketchThemeData.calendarStyle], as [SketchCalendar.style] reads them;
  /// the sheet it stands on takes [SketchThemeData.popoverStyle].
  final SketchStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = SketchTheme.of(context);
    final enabled = onChanged != null;
    final wide = MediaQuery.widthOf(context) >= 760;
    final span = value;
    return SketchField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      child: SketchOwnFocus(
        child: RawPopover(
          motion: RawMotion.spring(
            dampingRatio: SketchMotion.of(context).panelSpring.dampingRatio,
            stiffness: SketchMotion.of(context).panelSpring.stiffness,
          ),
          semanticLabel: labelText,
          placement: _calendarPlacement,
          anchorBuilder: (context, anchor) => SketchPickerBox(
            styles: [style, theme.datePickerStyle, theme.textFieldStyle],
            onPressed: enabled ? anchor.toggle : null,
            icon: sketchGlyph(context, SketchGlyph.dateRange),
            text: span == null
                ? null
                : '${words.formatMediumDate(span.start)} – '
                      '${words.formatMediumDate(span.end)}',
            spoken: span == null
                ? null
                : '${words.formatFullDate(span.start)} – '
                      '${words.formatFullDate(span.end)}',
            hint: hintText,
            hintWidget: hint,
            isError: errorText != null || error != null,
            open: anchor.isOpen,
            // The field's own label names it; the hint only when it has none.
            semanticLabel: labelText == null && label == null
                ? hintText ?? sketchStringOf(hint)
                : null,
          ),
          overlayBuilder: (context, info) => _calendarPanel(
            info,
            _clearable(
              context,
              SketchCalendar.range(
                firstDate: firstDate,
                lastDate: lastDate,
                selectedRange: value,
                currentDate: currentDate,
                months: wide ? 2 : 1,
                autofocus: true,
                style: calendarStyle,
                onRangeChanged: (range) {
                  info.close();
                  onChanged?.call(range);
                },
              ),
              value == null || !clearable
                  ? null
                  : () {
                      info.close();
                      onChanged?.call(null);
                    },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SketchDateRange>('value', value));
  }
}

/// A time typed in a pencil box: the hour, the minute (and the half of the
/// day where the locale's clock has one) as segments, written as the
/// reader's clock writes them. The segment the keys are on is shaded in
/// the accent; Up and Down step it; typing fills it and moves on.
///
/// ```dart
/// SketchTimeField(labelText: 'Remind me at', value: const SketchTime(hour: 20, minute: 30), onChanged: setTime)
/// ```
///
/// {@category Forms}
class SketchTimeField extends StatelessWidget {
  /// A time field at [value].
  const SketchTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.style,
  });

  /// The time; null is empty.
  final SketchTime? value;

  /// Called with the new time; null turns it off.
  final ValueChanged<SketchTime?>? onChanged;

  /// The text over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// What a screen reader calls it when there is no [labelText].
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.timeFieldStyle] (then
  /// [SketchThemeData.textFieldStyle]), for its state: the box's paper,
  /// overlay, line, outline, shadows, space and size, as
  /// [SketchTextField.style] reads them; the figures ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and the overlay on the segment the keys are on
  /// ([RawStyle.overlayColor], focused); the clock glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final box = _segmentBox(
      context,
      layers: [style, theme.timeFieldStyle, theme.textFieldStyle],
      enabled: enabled,
      error: errorText != null || error != null,
      seed: sketchSeed('time$labelText'),
      trailing: (size, color) => sketchGlyph(
        context,
        RawGlyph.clock,
        size: size,
        color: enabled ? color ?? c.textMuted : c.disabledText,
      ),
    );
    return SketchField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      mergeSemantics: false,
      child: SketchOwnFocus(
        child: RawTimeField(
          value: value,
          onChanged: onChanged,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          semanticLabel: labelText ?? semanticLabel,
          frameBuilder: box.frame,
          literalBuilder: box.literal,
          segmentBuilder: box.segment,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SketchTime>('value', value));
  }
}

/// A day and a time typed in one pencil box, a calendar key at its end: the
/// date's segments, then the time's. The key opens the calendar and the time
/// on a sheet of paper under it; OK sets both at once, Cancel or Escape
/// leaves the value as it was.
///
/// [onChanged] gets the moment once every segment holds a figure, and null
/// when one is cleared. [initialTime] is the time the sheet offers before one
/// is set (null makes it typed).
///
/// ```dart
/// SketchDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (next) => setState(() => callAt = next))
/// ```
///
/// {@category Forms}
class SketchDateTimePicker extends StatelessWidget {
  /// A date-time field at [value].
  const SketchDateTimePicker({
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
    this.selectableDayPredicate,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.style,
  });

  /// The moment; null while a part is empty.
  final DateTime? value;

  /// Called with the moment typed or chosen; null turns the field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The time the sheet offers while [value] is null; null leaves it to be
  /// typed.
  final RawTimeOfDay? initialTime;

  /// The text over it.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// What a screen reader calls it when there is no [labelText].
  final String? semanticLabel;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: all between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Overrides, over [SketchThemeData.timeFieldStyle] (then
  /// [SketchThemeData.textFieldStyle]), as [SketchTimeField.style] reads
  /// them.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final name = labelText ?? semanticLabel;
    final layers = [style, theme.timeFieldStyle, theme.textFieldStyle];
    return SketchField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      mergeSemantics: false,
      child: SketchOwnFocus(
        child: RawPopover(
          motion: RawMotion.spring(
            dampingRatio: SketchMotion.of(context).panelSpring.dampingRatio,
            stiffness: SketchMotion.of(context).panelSpring.stiffness,
          ),
          semanticLabel: name,
          placement: _calendarPlacement,
          anchorBuilder: (context, anchor) {
            final box = _segmentBox(
              context,
              layers: layers,
              enabled: enabled,
              error: errorText != null,
              seed: sketchSeed('when$labelText'),
              trailing: (size, color) => SketchIconButton(
                onPressed: enabled ? anchor.toggle : null,
                semanticLabel: words.datePickerHelpText,
                icon: sketchGlyph(context, RawGlyph.calendar, size: size),
              ),
            );
            return RawDateTimeField(
              value: value,
              onChanged: onChanged,
              firstDate: firstDate,
              lastDate: lastDate,
              alwaysUse24HourFormat: alwaysUse24HourFormat,
              semanticLabel: name,
              autofocus: autofocus,
              frameBuilder: box.frame,
              literalBuilder: box.literal,
              segmentBuilder: box.segment,
              // The time's line under the day's, where both do not fit.
              runSpacing: SketchSpacing.tight,
              separatorBuilder: (context) =>
                  const SizedBox(width: SketchSpacing.small),
            );
          },
          overlayBuilder: (context, info) => _calendarPanel(
            info,
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: RawDateTimePicker(
                initialValue: value,
                initialTime: initialTime,
                firstDate: firstDate,
                lastDate: lastDate,
                currentDate: currentDate,
                selectable: selectableDayPredicate,
                onCancel: info.close,
                onCommit: (when) {
                  info.close();
                  onChanged?.call(when);
                },
                builder: (context, picker) {
                  final time = _segmentBox(
                    context,
                    layers: layers,
                    enabled: true,
                    error: false,
                    seed: sketchSeed('when-time$labelText'),
                    trailing: (size, color) => sketchGlyph(
                      context,
                      RawGlyph.clock,
                      size: size,
                      color: color ?? c.textMuted,
                    ),
                  );
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SketchCalendar(
                        firstDate: firstDate,
                        lastDate: lastDate,
                        selectedDate: picker.calendar.selectedDate,
                        currentDate: currentDate,
                        selectableDayPredicate: selectableDayPredicate,
                        autofocus: true,
                        onDateChanged: picker.calendar.select,
                      ),
                      const SizedBox(height: SketchSpacing.small),
                      RawTimeField(
                        value: picker.time,
                        onChanged: picker.onTimeChanged,
                        onEditingComplete: picker.commit,
                        alwaysUse24HourFormat: alwaysUse24HourFormat,
                        semanticLabel: words.timePickerInputHelpText,
                        frameBuilder: time.frame,
                        literalBuilder: time.literal,
                        segmentBuilder: time.segment,
                      ),
                      const SizedBox(height: SketchSpacing.medium),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: SketchSpacing.small,
                        runSpacing: SketchSpacing.small,
                        children: [
                          SketchButton(
                            small: true,
                            onPressed: picker.cancel,
                            child: Text(words.cancelButtonLabel),
                          ),
                          SketchButton.primary(
                            small: true,
                            onPressed: picker.commit,
                            child: Text(words.okButtonLabel),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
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
          'selectableDayPredicate',
          selectableDayPredicate,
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

// The pencil box a time is typed in, or a day and a time: the segment the
// keys are on washed in the accent, [trailing] at its end (the clock's
// glyph; the calendar's key), given the style's glyph size and colour.
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_segmentBox(
  BuildContext context, {
  required List<SketchStyle?> layers,
  required bool enabled,
  required bool error,
  required int seed,
  required Widget Function(double size, Color? color) trailing,
}) {
  final theme = SketchTheme.of(context);
  final c = theme.colors;
  final rest = RawStyleOf(layers, const {});
  // Its own error, or the field's round it (a form field's).
  final wrong = error || RawInputDecorator.isErrorOf(context);
  final figures = theme.textTheme.figure.merge(rest.textStyle);
  return (
    frame: (context, states, segments) {
      final faulty = wrong || states.contains(WidgetState.error);
      return SketchFieldBox(
        style: RawStyleOf(layers, {...states, if (faulty) WidgetState.error}),
        enabled: enabled,
        focused: states.contains(WidgetState.focused),
        focusShown: states.contains(WidgetState.focused),
        hovered: states.contains(WidgetState.hovered),
        isError: faulty,
        seed: seed,
        padding: const EdgeInsetsDirectional.only(start: 10, end: 12),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: segments,
              ),
            ),
            trailing(rest.iconSize ?? 20, rest.iconColor),
          ],
        ),
      );
    },
    literal: (context, literal) =>
        Text(literal, style: figures.copyWith(color: c.textMuted)),
    segment: (context, segment) {
      final on = segment.states.contains(WidgetState.focused);
      final touch = RawTapTargets.of(context).touch;
      // Each segment answers a finger in a 40 dp box; its wash hugs the
      // figures.
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: touch.width,
          minHeight: touch.height,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color:
                  rest.overlayColor?.resolve(segment.states) ??
                  (on ? SketchColors.mix(c.accent, 0.18, c.sunk) : null),
              borderRadius: const BorderRadius.all(Radius.circular(3)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              child: Text(
                segment.text,
                style: figures.copyWith(
                  color: !enabled || segment.isPlaceholder
                      ? c.disabledText
                      : rest.foregroundColor ?? c.text,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A column of a [SketchWheelPicker].
///
/// {@category Forms}
typedef SketchWheelColumn = RawPickerColumn;

/// A wheel: columns of text that turn under a fixed band, the chosen row
/// between two pencil lines in the accent. A drag or a fling turns a column;
/// Up and Down step the one the keys are on.
///
/// ```dart
/// SketchWheelPicker(columns: [SketchWheelColumn(itemCount: 24, itemLabel: (i) => '$i', semanticLabel: 'Hour')], selection: const [9], onChanged: setSelection)
/// ```
///
/// {@category Forms}
class SketchWheelPicker extends StatelessWidget {
  /// A wheel at [selection].
  const SketchWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.style,
  });

  /// Its columns, for the current [selection].
  final List<SketchWheelColumn> columns;

  /// The chosen row of each column.
  final List<int> selection;

  /// Called with the new rows; null turns it off.
  final ValueChanged<List<int>>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How many rows show.
  final int visibleItemCount;

  /// Overrides, over [SketchThemeData.wheelPickerStyle]: the chosen row's
  /// text ([RawStyle.foregroundColor], [RawStyle.textStyle]; the others take
  /// the style in the pencil's grey), each row's least height
  /// ([RawStyle.minimumSize], 40 of its own), the band's lines
  /// ([RawStyle.side], else [RawStyle.sideColor], for a column's state:
  /// focused), the spring a column settles on ([RawStyle.motion]) and the
  /// wheel's size. `fill`, `shape`, `borderRadius`, `corners`, `depth`,
  /// `shadows` and `padding` don't apply: a wheel is text under a band.
  ///
  /// Reads only `foreground`, `edge`, `side`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `motion`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.wheelPickerStyle];
    final rest = RawStyleOf(layers, const {});
    final extent = math.max(
      rest.minimumSize?.height ?? 40.0,
      MediaQuery.textScalerOf(context).scale(16) * 1.5 + 12,
    );
    final spring = sketchSpring(rest) ?? SketchMotion.of(context).stateSpring;
    return sketchSized(
      rest,
      RawPicker(
        motion: RawMotion.spring(
          dampingRatio: spring.dampingRatio,
          stiffness: spring.stiffness,
        ),
        columns: (_) => columns,
        selection: selection,
        onChanged: onChanged,
        itemExtent: extent,
        visibleItemCount: visibleItemCount,
        semanticLabel: semanticLabel,
        itemBuilder: (context, item) => Center(
          child: Text(
            item.label,
            style: item.selected
                ? theme.textTheme.strong
                      .merge(rest.textStyle)
                      .copyWith(color: rest.foregroundColor ?? c.text)
                : theme.textTheme.body
                      .merge(rest.textStyle)
                      .copyWith(
                        color: item.enabled ? c.textMuted : c.disabledText,
                      ),
          ),
        ),
        columnBuilder: (context, details, wheel) => Stack(
          children: [
            wheel,
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: SizedBox(
                    height: extent,
                    child: SketchScribble(
                      shown: details.states.contains(WidgetState.focused),
                      seed: 0x77,
                      child: Builder(
                        builder: (context) {
                          final layered = RawStyleOf(layers, details.states);
                          final side = layered.side;
                          return CustomPaint(
                            painter: _BandPainter(
                              color: side?.style == BorderStyle.none
                                  ? const Color(0x00000000)
                                  : side?.color ??
                                        layered.sideColor ??
                                        (details.states.contains(
                                              WidgetState.focused,
                                            )
                                            ? c.accent
                                            : c.pencil),
                              width: side?.width ?? 1.3,
                              roughness: theme.effects.line,
                            ),
                            child: const SizedBox.expand(),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        layoutBuilder: (context, wheels) =>
            Row(children: [for (final w in wheels) Expanded(child: w)]),
      ),
    );
  }
}

// The chosen row's band: a pencil line over it and one under it.
class _BandPainter extends CustomPainter {
  const _BandPainter({
    required this.color,
    required this.roughness,
    this.width = 1.3,
  });

  final Color color;
  final double roughness;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final r = SketchRandom(0x626e);
    final wobble = 1.4 * roughness;
    final p = Path();
    SketchPencil.stroke(
      p,
      r,
      const Offset(4, 0.5),
      Offset(size.width - 4, 0.5),
      wobble,
      0,
    );
    SketchPencil.stroke(
      p,
      r,
      Offset(4, size.height - 0.5),
      Offset(size.width - 4, size.height - 0.5),
      wobble,
      0,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color || old.roughness != roughness || old.width != width;
}

/// A colour picker: a field of the hue's shades (across its saturation, up
/// its brightness) framed in pencil, a hue strip under it (and an alpha
/// strip with [showAlpha]), the colour's swatch and its hex code. Each part
/// is a slider to the keys and a screen reader.
///
/// ```dart
/// SketchColorPicker(value: ink, onChanged: setInk)
/// ```
///
/// {@category Forms}
class SketchColorPicker extends StatefulWidget {
  /// A picker at [value].
  const SketchColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the new colour.
  final ValueChanged<Color> onChanged;

  /// Whether it offers the colour's alpha.
  final bool showAlpha;

  /// Overrides, over [SketchThemeData.colorPickerStyle]: the pencil line
  /// round the field, the strips and the swatch ([RawStyle.side], else
  /// [RawStyle.sideColor]), the swatch's outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]) and
  /// [RawStyle.shadows], the overlay on a thumb for its state
  /// ([RawStyle.overlayColor]), the hex code ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the space round it all ([RawStyle.padding]) and
  /// its size (360 wide at most of its own). `fill` doesn't apply: the
  /// swatch is the colour.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `shadows`.
  final SketchStyle? style;

  @override
  State<SketchColorPicker> createState() => _SketchColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('value', value));
  }
}

class _SketchColorPickerState extends State<SketchColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_moved);
  bool _syncing = false;

  void _moved() {
    if (_syncing) return;
    final next = _controller.color;
    if (next != widget.value) widget.onChanged(next);
    setState(() {});
  }

  @override
  void didUpdateWidget(SketchColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.color) {
      _syncing = true;
      _controller.value = HSVColor.fromColor(widget.value);
      _syncing = false;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_moved)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.colorPickerStyle];
    final rest = RawStyleOf(layers, const {});
    final side = rest.side;
    Color line(Color own) => side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? rest.sideColor ?? own;
    final room = rest.padding(Directionality.of(context));
    Widget thumb(Set<WidgetState> states, Color fill) => Center(
      child: SketchStateLayer(
        color:
            RawStyleOf(layers, states).overlayColor?.resolve(states) ??
            (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)
                ? c.hoverOverlay
                : null),
        child: SizedBox.square(
          dimension: SketchMetrics.of(context).sliderThumb + 2,
          child: SketchFrame(
            seed: 0x7468,
            decoration: SketchDecoration(
              round: true,
              fill: fill,
              edge: c.text,
              stroke: 2,
              focus: states.contains(WidgetState.focused) ? c.text : null,
            ),
          ),
        ),
      ),
    );
    final picker = ConstrainedBox(
      constraints: sketchConstraints(rest, maxWidth: 360),
      child: RawColorPicker(
        controller: _controller,
        showAlpha: widget.showAlpha,
        areaBuilder: (context, area) => SketchFrame(
          seed: 0x6172,
          decoration: SketchDecoration(
            edge: line(c.pencil),
            stroke: side?.width ?? theme.stroke,
          ),
          child: Padding(
            padding: const EdgeInsets.all(1.5),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFFFFFFF),
                    HSVColor.fromAHSV(1, area.color.hue, 1, 1).toColor(),
                  ],
                ),
              ),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xFF000000)],
                  ),
                ),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
        areaThumbBuilder: (context, area) =>
            thumb(area.states, area.color.toColor()),
        trackBuilder: (context, channel, color) => SizedBox(
          height: 14,
          child: SketchFrame(
            seed: channel.index + 0x7472,
            decoration: SketchDecoration(
              edge: line(c.pencil),
              stroke: side?.width ?? 1.2,
            ),
            child: Padding(
              padding: const EdgeInsets.all(1.2),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: channel == RawColorChannel.hue
                        ? [
                            for (var h = 0; h <= 360; h += 60)
                              HSVColor.fromAHSV(
                                1,
                                h.toDouble(),
                                1,
                                1,
                              ).toColor(),
                          ]
                        : [
                            color.withAlpha(0).toColor(),
                            color.withAlpha(1).toColor(),
                          ],
                  ),
                ),
              ),
            ),
          ),
        ),
        thumbBuilder: (context, states) =>
            thumb(states, _controller.color.withValues(alpha: 1)),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...parts,
            const SizedBox(height: SketchSpacing.small),
            Row(
              children: [
                SizedBox.square(
                  dimension: 28,
                  child: SketchFrame(
                    seed: 0x7377,
                    decoration: sketchDecoration(
                      theme,
                      rest,
                      SketchDecoration(
                        fill: _controller.color,
                        edge: c.pencil,
                        stroke: theme.stroke,
                      ),
                      corners: const RawCorners.all(RawCorner.none),
                      size: const Size.square(28),
                    ).copyWith(fill: _controller.color),
                  ),
                ),
                const SizedBox(width: SketchSpacing.medium),
                Text(
                  _controller.hex,
                  style: theme.textTheme.figure
                      .merge(rest.textStyle)
                      .copyWith(color: rest.foregroundColor ?? c.text),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return room == null ? picker : Padding(padding: room, child: picker);
  }
}

/// A rating: [itemCount] stars drawn in pencil, filled in the accent up to
/// [value] (halves with [allowHalf]). A press or the arrows set it; under a
/// pointer it previews; after a key the star at the value carries a light
/// hatch inside its line. With [onChanged] null it only shows the value.
///
/// ```dart
/// SketchRating(value: stars, onChanged: setStars, semanticLabel: 'Your rating')
/// ```
///
/// {@category Forms}
class SketchRating extends StatelessWidget {
  /// A rating at [value].
  const SketchRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.itemCount = 5,
    this.allowHalf = false,
    this.size,
    this.semanticLabel,
    this.style,
  });

  /// The rating, 0 to [itemCount].
  final double value;

  /// Called with the new rating; null shows it read-only.
  final ValueChanged<double>? onChanged;

  /// How many stars.
  final int itemCount;

  /// Whether it takes halves.
  final bool allowHalf;

  /// A star's side; null: the style's [RawStyle.iconSize], else 24.
  final double? size;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.ratingStyle], for each star's state
  /// (selected while it is filled, hovered, focused, disabled): the colour it
  /// fills with ([RawStyle.iconColor]; a preview in a lighter one), its
  /// side ([RawStyle.iconSize], 24 of its own; [RawStyle.fixedSize], at
  /// least [RawStyle.minimumSize], at most [RawStyle.maximumSize]) and its
  /// pencil line ([RawStyle.side], else
  /// [RawStyle.sideColor]). `fill`, `overlay`, `shape`, `borderRadius`,
  /// `corners`, `shadows`, `padding`, `foreground` and `textStyle` don't
  /// apply: a star is a pencil line, filled.
  ///
  /// Reads only `iconColor`, `edge`, `side`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `iconSize`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final readOnly = onChanged == null;
    final layers = [style, theme.ratingStyle];
    final still = RawStyleOf(layers, const {});
    final side =
        size ??
        sketchControlSize(still, Size.square(still.iconSize ?? 24)).width;
    final at = value <= 0 ? 0 : (value.ceil() - 1).clamp(0, itemCount - 1);
    return RawRating(
      value: value,
      onChanged: onChanged,
      readOnly: readOnly,
      itemCount: itemCount,
      allowHalf: allowHalf,
      semanticLabel: semanticLabel,
      itemBuilder: (context, item) {
        final layered = RawStyleOf(layers, {
          ...item.states,
          if (item.fill > 0) WidgetState.selected,
        });
        final ink = layered.iconColor ?? c.accent;
        final pen = layered.side;
        final star =
            size ??
            sketchControlSize(
              layered,
              Size.square(layered.iconSize ?? side),
            ).width;
        return SizedBox.square(
          dimension: readOnly ? star : math.max(star, 40),
          child: Center(
            child: SizedBox.square(
              dimension: star,
              child: CustomPaint(
                painter: _StarPainter(
                  fill: item.fill,
                  ink: item.isPreview
                      ? SketchColors.mix(ink, 0.6, c.surface)
                      : ink,
                  line: pen?.style == BorderStyle.none
                      ? const Color(0x00000000)
                      : pen?.color ??
                            layered.sideColor ??
                            (readOnly || item.fill > 0 ? ink : c.pencil),
                  width: pen?.width ?? 1.5,
                  focus:
                      !readOnly &&
                          item.states.contains(WidgetState.focused) &&
                          item.index == at
                      ? ink
                      : null,
                  focusOnFill: c.surface,
                  seed: item.index + 0x5354,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// A five-pointed star in pencil: a steady line round regular points, the
// ink filling it from its start up to [fill], a hatch inside with [focus]:
// in [focusOnFill] over the ink, where a hatch of the ink's own colour would
// not show.
class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.fill,
    required this.ink,
    required this.line,
    required this.focus,
    required this.focusOnFill,
    required this.seed,
    this.width = 1.5,
  });

  final double fill;
  final Color ink;
  final Color line;
  final Color? focus;
  final Color focusOnFill;
  final int seed;
  final double width;

  Path _star(Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + size.height * 0.04;
    final outer = size.shortestSide * 0.48;
    final inner = outer * 0.45;
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outer : inner;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(cx + r * math.cos(a), cy + r * math.sin(a));
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final star = _star(size);
    if (fill > 0) {
      canvas
        ..save()
        ..clipRect(Rect.fromLTWH(0, 0, size.width * fill, size.height))
        ..drawPath(star, Paint()..color = ink)
        ..restore();
    }
    final focus = this.focus;
    if (focus != null) {
      final inked = size.width * fill;
      void hatch(Rect part, Color color) {
        if (part.isEmpty) return;
        canvas
          ..save()
          ..clipRect(part)
          ..clipPath(star);
        final pen = Paint()
          ..color = color
          ..strokeWidth = 1;
        for (var x = -size.height; x < size.width; x += 4) {
          canvas.drawLine(
            Offset(x, 0),
            Offset(x + size.height, size.height),
            pen,
          );
        }
        canvas.restore();
      }

      hatch(
        Rect.fromLTRB(inked, 0, size.width, size.height),
        focus.withValues(alpha: 0.55),
      );
      hatch(
        Rect.fromLTRB(0, 0, inked, size.height),
        focusOnFill.withValues(alpha: 0.8),
      );
    }
    canvas.drawPath(
      star,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.ink != ink ||
      old.line != line ||
      old.focus != focus ||
      old.focusOnFill != focusOnFill ||
      old.seed != seed ||
      old.width != width;
}
