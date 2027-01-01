/// Sketch's calendars, date and time fields, wheel, colour picker and rating.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/named_ranges.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'text_field.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawNamedDateRange;

/// The days from [start] to [end], including both.
///
/// ```dart
/// SketchDateRange(start: DateTime(2026, 12, 20), end: DateTime(2027, 1, 3))
/// ```
///
/// {@category Forms}
@immutable
class SketchDateRange {
  /// The days from [start] to [end].
  SketchDateRange({required DateTime start, required DateTime end})
    : assert(!end.isBefore(start), 'end is not before start'),
      start = DateTime(start.year, start.month, start.day),
      end = DateTime(end.year, end.month, end.day);

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  /// How many days it has, both ends included.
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

/// A time of day. To write it in the user's language, use
/// `RawWidgetsLocalizations.of(context).formatTimeOfDay(time)`.
///
/// {@category Forms}
typedef SketchTime = RawTimeOfDay;

/// A calendar to choose a day in, or with [SketchCalendar.range] several days
/// in a row. The arrow keys move between the days, and Enter chooses one.
///
/// ```dart
/// SketchCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), selectedDate: day, onDateChanged: setDay)
/// ```
///
/// {@category Forms}
class SketchCalendar extends StatefulWidget {
  /// A calendar to choose one day in.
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
       namedRanges = const [],
       onRangeChanged = null,
       months = 1,
       _range = false;

  /// A calendar to choose the first and the last day of a range in.
  const SketchCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.currentDate,
    this.selectableDayPredicate,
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

  /// The chosen day.
  final DateTime? selectedDate;

  /// Called with the day the user chose; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range.
  final SketchDateRange? selectedRange;

  /// Called with the range when its last day is chosen; null disables it.
  final ValueChanged<SketchDateRange>? onRangeChanged;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months show side by side.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days", beside the months or in a
  /// row above them.
  final List<RawNamedDateRange> namedRanges;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [SketchThemeData.calendarStyle]. It is for the
  /// days, in each state; without a shape they are round. `iconColor` and
  /// `iconSize` are for the arrows, and `padding` is the space round the
  /// calendar.
  ///
  /// Doesn't use `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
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

  // The place of [month] among those that show.
  int _placeOf(DateTime month) {
    final first = _controller.month;
    return (month.year - first.year) * 12 + month.month - first.month;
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
    // On a phone it is as wide as the page.
    final window = MediaQuery.sizeOf(context).width;
    final width = window < 480
        ? window
        : widget.months * 360.0 + (widget.months - 1) * SketchSpacing.large;
    final calendar = ConstrainedBox(
      constraints: sketchConstraints(rest, maxWidth: width),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        autofocus: widget.autofocus,
        onChanged: _changed,
        minDayWidth: 40,
        headerBuilder: (context, header) {
          final place = _placeOf(header.month);
          return Padding(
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
                // Months side by side share a pair of arrows: back over the first,
                // on over the last.
                if (place == 0)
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
                // A middle one keeps the room of one, so that the weeks stand level.
                if (place > 0 || widget.months == 1)
                  Visibility(
                    visible: place == widget.months - 1,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: SketchIconButton(
                      onPressed: header.next,
                      semanticLabel: words.nextMonthTooltip,
                      icon: sketchGlyph(
                        context,
                        RawGlyph.chevronEnd,
                        size: rest.iconSize,
                        color: rest.iconColor,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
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
                    // Its edges on whole pixels, so that a week's band is one piece.
                    child: ColoredBox(color: wash, isAntiAlias: false),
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
    final shown = widget.namedRanges.isEmpty
        ? calendar
        : SketchNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            // The months give way to the list, a little.
            width:
                widget.months * 312.0 +
                (widget.months - 1) * SketchSpacing.large,
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
    return room == null ? shown : Padding(padding: room, child: shown);
  }
}

const _calendarPlacement = RawPopoverPlacement(
  gap: SketchSpacing.tight,
  margin: SketchSpacing.small,
  matchAnchorWidth: false,
  // Two months, and ranges with a name beside them.
  maxWidth: 1000,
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

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(RawPopoverInfo info) {
  final field = info.anchorRect.width;
  return info.maxSize.width < 464 && field >= 304 && field < info.maxSize.width
      ? field
      : info.maxSize.width;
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
      // The outline's room on its own: names in a row run on up to it.
      padding: const EdgeInsets.all(SketchSpacing.tight),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _widest(info) - 2 * SketchSpacing.tight,
          maxHeight: math.max(0, info.maxSize.height - 2 * SketchSpacing.tight),
        ),
        child: _DayScroll(
          padding: const EdgeInsets.all(
            SketchSpacing.medium - SketchSpacing.tight,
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

/// A field that opens a [SketchCalendar] to choose a day in. With [clearable],
/// a button below the calendar clears the field.
///
/// To write a day as the field does, use
/// `RawWidgetsLocalizations.of(context).formatMediumDate(day)`.
///
/// ```dart
/// SketchDatePicker(labelText: 'Started on', value: day, firstDate: DateTime(2020), lastDate: DateTime(2030), clearable: true, onChanged: setDay)
/// ```
///
/// {@category Forms}
class SketchDatePicker extends StatelessWidget {
  /// A field with [value].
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

  /// Called with the day the user chose, or with null when the field is
  /// cleared; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// Whether the field can be cleared.
  final bool clearable;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// Shown while nothing is chosen, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The style; it overrides [SketchThemeData.datePickerStyle] and
  /// [SketchThemeData.textFieldStyle]. It is for the field; the calendar has
  /// [calendarStyle]. See [SketchSelect.style].
  ///
  /// Also uses `tapTargetSize`.
  final SketchStyle? style;

  /// The style of the calendar; it overrides [SketchThemeData.calendarStyle].
  /// The panel round it has [SketchThemeData.popoverStyle].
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

/// A field that opens a [SketchCalendar] to choose the first and the last day
/// of a range in. With [clearable], a button below the calendar clears the
/// field.
///
/// ```dart
/// SketchDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: setAway)
/// ```
///
/// {@category Forms}
class SketchDateRangePicker extends StatelessWidget {
  /// A field with [value].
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
    this.namedRanges = const [],
    this.clearable = false,
    this.style,
    this.calendarStyle,
  });

  /// The chosen range; null shows [hintText].
  final SketchDateRange? value;

  /// Called with the range the user chose, or with null when the field is
  /// cleared; null disables it.
  final ValueChanged<SketchDateRange?>? onChanged;

  /// Whether the field can be cleared.
  final bool clearable;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// Shown while nothing is chosen, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Ranges to choose by name, such as "Last 7 days", beside the calendar or in
  /// a row above it.
  final List<RawNamedDateRange> namedRanges;

  /// The style; it overrides [SketchThemeData.datePickerStyle] and
  /// [SketchThemeData.textFieldStyle]. It is for the field; the calendar has
  /// [calendarStyle]. See [SketchSelect.style].
  ///
  /// Also uses `tapTargetSize`.
  final SketchStyle? style;

  /// The style of the calendar; it overrides [SketchThemeData.calendarStyle].
  /// The panel round it has [SketchThemeData.popoverStyle].
  final SketchStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = SketchTheme.of(context);
    final enabled = onChanged != null;
    final wide =
        MediaQuery.widthOf(context) >=
        760 + (namedRanges.isEmpty ? 0 : SketchNamedRanges.room);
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
                : rangeWords(
                    context,
                    words.formatMediumDate(span.start),
                    words.formatMediumDate(span.end),
                  ),
            lines: 4,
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
                namedRanges: namedRanges,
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
    properties
      ..add(DiagnosticsProperty<SketchDateRange>('value', value))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

/// A field to type a time into. The digits fill the hour and then the minutes,
/// and the up and down arrow keys change them.
///
/// ```dart
/// SketchTimeField(labelText: 'Remind me at', value: const SketchTime(hour: 20, minute: 30), onChanged: setTime)
/// ```
///
/// {@category Forms}
class SketchTimeField extends StatelessWidget {
  /// A field with [value].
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

  /// The time; null if it is empty.
  final SketchTime? value;

  /// Called with each new time, or with null when it is cleared; null disables
  /// the field.
  final ValueChanged<SketchTime?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.timeFieldStyle] and
  /// [SketchThemeData.textFieldStyle]. `overlayColor` is for the hour or the
  /// minutes that have the focus, and `iconColor` and `iconSize` are for the
  /// clock. See [SketchTextField.style].
  ///
  /// Doesn't use `mouseCursor`.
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

/// A field to type a date and a time in, with a button that opens a calendar.
/// There OK sets both, and Cancel or Escape keeps the old value.
///
/// ```dart
/// SketchDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (next) => setState(() => callAt = next))
/// ```
///
/// {@category Forms}
class SketchDateTimePicker extends StatelessWidget {
  /// A field with [value].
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

  /// The date and time; null while a part of it is missing.
  final DateTime? value;

  /// Called with the new date and time, or with null when a part of it is
  /// cleared; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The time the calendar begins with while [value] is null; null leaves it to
  /// be typed.
  final RawTimeOfDay? initialTime;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The style; it overrides [SketchThemeData.timeFieldStyle] and
  /// [SketchThemeData.textFieldStyle]. See [SketchTimeField.style].
  ///
  /// Doesn't use `mouseCursor`.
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
              trailing: (size, color) => RawOpener(
                isOpen: anchor.isOpen,
                child: SketchIconButton(
                  onPressed: enabled ? anchor.toggle : null,
                  semanticLabel: words.datePickerHelpText,
                  icon: sketchGlyph(context, RawGlyph.calendar, size: size),
                ),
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
        padding: const EdgeInsetsDirectional.only(start: 11, end: 12),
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
      // Each segment answers a finger over 40 dp of height; its wash hugs the
      // figures.
      return ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: RawTapTargets.of(context).touch.height,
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

/// A wheel with one or more [columns] to choose from, such as hours and
/// minutes. Drag a column or use the up and down arrow keys.
///
/// ```dart
/// SketchWheelPicker(columns: [SketchWheelColumn(itemCount: 24, itemLabel: (i) => '$i', semanticLabel: 'Hour')], selection: const [9], onChanged: setSelection)
/// ```
///
/// {@category Forms}
class SketchWheelPicker extends StatelessWidget {
  /// A wheel with [columns], at [selection].
  const SketchWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.style,
  });

  /// The columns.
  final List<SketchWheelColumn> columns;

  /// The index of the chosen row in each column.
  final List<int> selection;

  /// Called with the new [selection]; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many rows are shown.
  final int visibleItemCount;

  /// The style; it overrides [SketchThemeData.wheelPickerStyle].
  /// `foregroundColor` and `textStyle` are for the chosen row, and `side` for
  /// the two lines round it. `minimumSize` sets the height of a row, 40 by
  /// default. `backgroundColor`, `shape`, `borderRadius`, `corners`, `shadows`
  /// and `padding` do nothing.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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

/// A colour picker: an area for brightness and saturation, a slider for the hue
/// and, with [showAlpha], one for the opacity. The chosen colour shows below
/// with its hex code. The arrow keys change it too.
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

  /// Whether it has a slider for the opacity.
  final bool showAlpha;

  /// The style; it overrides [SketchThemeData.colorPickerStyle]. `side` is for
  /// the outlines, `overlayColor` for the knobs, and `foregroundColor` and
  /// `textStyle` for the hex code. `backgroundColor` does nothing.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `mouseCursor`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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

/// A rating with stars. A press on a star or the arrow keys set it. Without
/// [onChanged] it only shows the rating.
///
/// ```dart
/// SketchRating(value: stars, onChanged: setStars, semanticLabel: 'Your rating')
/// ```
///
/// {@category Forms}
class SketchRating extends StatelessWidget {
  /// A rating of [value].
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

  /// The number of filled stars, from 0 to [itemCount].
  final double value;

  /// Called with the new rating; null only shows it.
  final ValueChanged<double>? onChanged;

  /// How many stars there are.
  final int itemCount;

  /// Whether halves can be set.
  final bool allowHalf;

  /// The width and height of a star; null uses the style's, or else 24.
  final double? size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.ratingStyle]. `iconColor` is for
  /// the filled stars, and `side` for the outlines. `backgroundColor`,
  /// `foregroundColor`, `overlayColor`, `textStyle`, `shape`, `borderRadius`,
  /// `corners`, `shadows` and `padding` do nothing.
  ///
  /// Doesn't use `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
