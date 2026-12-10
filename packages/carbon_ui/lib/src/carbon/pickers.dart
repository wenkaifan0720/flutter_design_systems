/// Carbon's pickers: a month calendar, a date field and a range field that
/// open it, a time field, a wheel, a colour picker and a rating. Days and
/// times are written as the app's locale writes them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/choice_faces.dart' show carbonChoiceOverlay;
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'text_field.dart';
import 'theme.dart';

/// A span of days, both ends counted.
///
/// ```dart
/// CarbonDateRange(start: DateTime(2026, 12, 20), end: DateTime(2027, 1, 3))
/// ```
///
/// {@category Forms}
@immutable
class CarbonDateRange {
  /// The days from [start] to [end], each at midnight.
  CarbonDateRange({required DateTime start, required DateTime end})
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
      other is CarbonDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'CarbonDateRange($start – $end)';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// A time of day (hour 0 to 23, minute); the reader's clock writes it with
/// `RawWidgetsLocalizations.of(context).formatTimeOfDay(time)`.
///
/// {@category Forms}
typedef CarbonTime = RawTimeOfDay;

/// A month calendar on paper: the month and two keys that turn
/// it, the weekdays, the days as figures. The chosen day is coloured in a
/// drawn circle; today's figure is in the text colour, ringed; a range
/// runs as a pale tint between its two coloured ends. The arrows walk the
/// days (the focus rule under the one the keys are on); Enter chooses.
///
/// ```dart
/// CarbonCalendar(firstDate: DateTime(2026), lastDate: DateTime(2027), selectedDate: day, onDateChanged: setDay)
/// ```
///
/// {@category Forms}
class CarbonCalendar extends StatefulWidget {
  /// A calendar choosing one day.
  const CarbonCalendar({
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
  const CarbonCalendar.range({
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
  final CarbonDateRange? selectedRange;

  /// Called with the span once both ends are chosen; null turns it off.
  final ValueChanged<CarbonDateRange>? onRangeChanged;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: every day between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months show side by side.
  final int months;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [CarbonThemeData.calendarStyle], for each day's state
  /// (selected for a chosen day or a span's end, hovered, pressed, focused,
  /// disabled): its fill ([RawStyle.backgroundColor]; the text colour on a chosen day of its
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
  final CarbonStyle? style;

  final bool _range;

  @override
  State<CarbonCalendar> createState() => _CarbonCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(
        DiagnosticsProperty<CarbonDateRange>('selectedRange', selectedRange),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'));
  }
}

class _CarbonCalendarState extends State<CarbonCalendar> {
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
  void didUpdateWidget(CarbonCalendar old) {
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
      widget.onRangeChanged?.call(CarbonDateRange(start: r.start, end: r.end!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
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
    final wash = CarbonColors.mix(c.interactive, 0.16, c.layer01);
    final layers = [widget.style, theme.calendarStyle];
    final rest = RawStyleOf(layers, const {});
    final room = rest.padding(Directionality.of(context));
    final calendar = ConstrainedBox(
      constraints: carbonConstraints(
        rest,
        maxWidth:
            widget.months * 360.0 +
            (widget.months - 1) * CarbonSpacing.spacing06,
      ),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        autofocus: widget.autofocus,
        onChanged: _changed,
        minDayWidth: 40,
        headerBuilder: (context, header) => Padding(
          padding: const EdgeInsets.only(bottom: CarbonSpacing.spacing03),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: CarbonSpacing.spacing03,
                  ),
                  child: Text(
                    header.label,
                    style: theme.textTheme.bodyCompact01.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
              CarbonIconButton(
                onPressed: header.previous,
                semanticLabel: words.previousMonthTooltip,
                icon: carbonGlyph(
                  context,
                  RawGlyph.chevronStart,
                  size: rest.iconSize,
                  color: rest.iconColor,
                ),
              ),
              CarbonIconButton(
                onPressed: header.next,
                semanticLabel: words.nextMonthTooltip,
                icon: carbonGlyph(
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
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.helperText01.copyWith(
                color: c.textSecondary,
              ),
            ),
          ),
        ),
        monthsBuilder: (context, months) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in months.indexed) ...[
              if (i > 0) const SizedBox(width: CarbonSpacing.spacing06),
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
              ? c.textDisabled
              : chosen
              ? c.textOnColor
              : !day.inMonth
              ? c.textSecondary
              : day.isToday
              ? c.interactive
              : c.textPrimary;
          final hover =
              day.enabled &&
              !chosen &&
              (states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed));
          final dayStates = {...states, if (chosen) WidgetState.selected};
          final layered = RawStyleOf(layers, dayStates);
          final face = carbonIndicatorSize(
            layered,
            Size.square(math.min(dayHeight - 4, 40)),
          );
          return SizedBox(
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
                    child: CarbonStateLayer(
                      color:
                          layered.overlayColor?.resolve(dayStates) ??
                          (hover ? c.backgroundHover : null),
                      child: CarbonFrame(
                        decoration: carbonStyledDecoration(
                          theme,
                          layered,
                          CarbonDecoration(
                            round: true,
                            fill: chosen && day.enabled ? c.interactive : null,
                            edge: chosen
                                ? c.interactive
                                : day.isToday && day.inMonth
                                ? c.borderStrong01
                                : null,
                            stroke: theme.stroke,
                          ),
                          corners: const RawCorners.all(RawCorner.full),
                          size: face,
                        ),
                        child: Center(
                          child: CarbonFocusBorder(
                            shown: states.contains(WidgetState.focused),
                            filled: chosen,
                            child: Text(
                              day.label,
                              maxLines: 1,
                              softWrap: false,
                              textScaler: dayScaler,
                              style: theme.textTheme.bodyCompact01.tabular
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
        },
      ),
    );
    return room == null ? calendar : Padding(padding: room, child: calendar);
  }
}

const _calendarPlacement = RawPopoverPlacement(
  gap: CarbonSpacing.spacing02,
  margin: CarbonSpacing.spacing03,
  matchAnchorWidth: false,
  maxWidth: 760,
  preferredExtent: 380,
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
      const SizedBox(height: CarbonSpacing.spacing03),
      CarbonButton.text(
        small: true,
        onPressed: clear,
        child: Text(RawWidgetsLocalizations.of(context).clearButtonTooltip),
      ),
    ],
  );
}

Widget _calendarPanel(RawPopoverInfo info, Widget calendar) => Builder(
  builder: (context) => CarbonPanelReveal(
    animation: info.animation,
    below: info.side != RawPopoverSide.above,
    child: CarbonPanel(
      style: RawStyleOf([CarbonTheme.of(context).popoverStyle], const {}),
      padding: const EdgeInsets.all(CarbonSpacing.spacing04),
      // The sheet keeps to the room the popover gives it, and the calendar
      // scrolls past it: a day chosen brings the Clear key in while the sheet
      // closes, and a short window can have less room than the two need.
      child: SingleChildScrollView(child: calendar),
    ),
  ),
);

/// A date field: a field showing the chosen day as the app's locale
/// writes it ("Nov 23, 2026" in English), a calendar glyph at its end.
/// Pressed, it opens a [CarbonCalendar] on a floating plane under it;
/// choosing a day closes it and calls [onChanged]. With [clearable] a day
/// can be taken back: while one is chosen a Clear key stands under the
/// calendar, at its end, and pressing it closes the calendar and calls
/// [onChanged] with null.
///
/// Write a day elsewhere in the app as the field does, with
/// `RawWidgetsLocalizations.of(context).formatMediumDate(day)`.
///
/// ```dart
/// CarbonDatePicker(labelText: 'Started on', value: day, firstDate: DateTime(2020), lastDate: DateTime(2030), clearable: true, onChanged: setDay)
/// ```
///
/// {@category Forms}
class CarbonDatePicker extends StatelessWidget {
  /// A date field at [value].
  const CarbonDatePicker({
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

  /// Words shown while no day is chosen.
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

  /// Overrides for the field, over [CarbonThemeData.datePickerStyle] (then
  /// [CarbonThemeData.textFieldStyle]), as [CarbonSelect.style] reads them.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// Overrides for the calendar it opens, over
  /// [CarbonThemeData.calendarStyle], as [CarbonCalendar.style] reads them;
  /// the sheet it stands on takes [CarbonThemeData.popoverStyle].
  final CarbonStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = CarbonTheme.of(context);
    final enabled = onChanged != null;
    return CarbonField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      child: CarbonOwnFocus(
        child: RawPopover(
          motion: RawMotion.spring(
            dampingRatio: CarbonMotion.of(context).panelSpring.dampingRatio,
            stiffness: CarbonMotion.of(context).panelSpring.stiffness,
          ),
          semanticLabel: labelText,
          placement: _calendarPlacement,
          anchorBuilder: (context, anchor) => CarbonPickerBox(
            styles: [style, theme.datePickerStyle, theme.textFieldStyle],
            onPressed: enabled ? anchor.toggle : null,
            icon: carbonGlyph(context, RawGlyph.calendar),
            text: value == null ? null : words.formatMediumDate(value!),
            spoken: value == null ? null : words.formatFullDate(value!),
            hint: hintText,
            hintWidget: hint,
            isError:
                errorText != null ||
                error != null ||
                RawInputDecorator.isErrorOf(context),
            open: anchor.isOpen,
            // The field's own label names it; the hint only when it has none.
            semanticLabel: labelText == null && label == null
                ? hintText ?? carbonTextOf(hint)
                : null,
          ),
          overlayBuilder: (context, info) => _calendarPanel(
            info,
            _clearable(
              context,
              CarbonCalendar(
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
/// CarbonDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: setAway)
/// ```
///
/// {@category Forms}
class CarbonDateRangePicker extends StatelessWidget {
  /// A date-range field at [value].
  const CarbonDateRangePicker({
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
  final CarbonDateRange? value;

  /// Called with the span chosen, or null when it is cleared ([clearable]);
  /// null turns the field off.
  final ValueChanged<CarbonDateRange?>? onChanged;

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

  /// Words shown while no span is chosen.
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

  /// Overrides for the field, over [CarbonThemeData.datePickerStyle] (then
  /// [CarbonThemeData.textFieldStyle]), as [CarbonSelect.style] reads them.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// Overrides for the calendar it opens, over
  /// [CarbonThemeData.calendarStyle], as [CarbonCalendar.style] reads them;
  /// the sheet it stands on takes [CarbonThemeData.popoverStyle].
  final CarbonStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = CarbonTheme.of(context);
    final enabled = onChanged != null;
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final span = value;
    return CarbonField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      child: CarbonOwnFocus(
        child: RawPopover(
          motion: RawMotion.spring(
            dampingRatio: CarbonMotion.of(context).panelSpring.dampingRatio,
            stiffness: CarbonMotion.of(context).panelSpring.stiffness,
          ),
          semanticLabel: labelText,
          placement: _calendarPlacement,
          anchorBuilder: (context, anchor) => CarbonPickerBox(
            styles: [style, theme.datePickerStyle, theme.textFieldStyle],
            onPressed: enabled ? anchor.toggle : null,
            icon: carbonGlyph(context, CarbonGlyph.dateRange),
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
            isError:
                errorText != null ||
                error != null ||
                RawInputDecorator.isErrorOf(context),
            open: anchor.isOpen,
            // The field's own label names it; the hint only when it has none.
            semanticLabel: labelText == null && label == null
                ? hintText ?? carbonTextOf(hint)
                : null,
          ),
          overlayBuilder: (context, info) => _calendarPanel(
            info,
            _clearable(
              context,
              CarbonCalendar.range(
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
    properties.add(DiagnosticsProperty<CarbonDateRange>('value', value));
  }
}

/// A time typed in a field: the hour, the minute (and the half of the
/// day where the locale's clock has one) as segments, written as the
/// reader's clock writes them. The segment the keys are on is washed in
/// the text colour; Up and Down step it; typing fills it and moves on.
///
/// ```dart
/// CarbonTimeField(labelText: 'Remind me at', value: const CarbonTime(hour: 20, minute: 30), onChanged: setTime)
/// ```
///
/// {@category Forms}
class CarbonTimeField extends StatelessWidget {
  /// A time field at [value].
  const CarbonTimeField({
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
  final CarbonTime? value;

  /// Called with the new time; null turns it off.
  final ValueChanged<CarbonTime?>? onChanged;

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

  /// Overrides, over [CarbonThemeData.timeFieldStyle] (then
  /// [CarbonThemeData.textFieldStyle]), for its state: the box's fill,
  /// overlay, line, outline, shadows, space and size, as
  /// [CarbonTextField.style] reads them; the figures ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and the overlay on the segment the keys are on
  /// ([RawStyle.overlayColor], focused); the clock glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final layers = [style, theme.timeFieldStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    final figures = theme.textTheme.bodyCompact01.tabular.merge(rest.textStyle);
    return CarbonField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      mergeSemantics: false,
      child: CarbonOwnFocus(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: RawTimeField(
            value: value,
            onChanged: onChanged,
            alwaysUse24HourFormat: alwaysUse24HourFormat,
            semanticLabel: labelText ?? semanticLabel,
            frameBuilder: (context, states, segments) => CarbonFieldBox(
              style: RawStyleOf(layers, {
                ...states,
                if (wrong) WidgetState.error,
              }),
              enabled: enabled,
              focused: states.contains(WidgetState.focused),
              focusShown: states.contains(WidgetState.focused),
              hovered: states.contains(WidgetState.hovered),
              isError: wrong,
              // Carbon's time input: its figures 16 in (13 and a segment's
              // 3), as wide as they are, no glyph.
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 13),
              child: segments,
            ),
            literalBuilder: (context, literal) =>
                Text(literal, style: figures.copyWith(color: c.textSecondary)),
            segmentBuilder: (context, segment) {
              final on = segment.states.contains(WidgetState.focused);
              final touch = RawTapTargets.of(context).touch;
              // Each segment answers in at least the look's touch floor (none
              // of Carbon's own); its wash hugs the figures.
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
                          (on
                              ? CarbonColors.mix(c.interactive, 0.18, c.layer01)
                              : null),
                      borderRadius: const BorderRadius.all(Radius.circular(3)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 4,
                      ),
                      child: Text(
                        segment.text,
                        style: figures.copyWith(
                          color: !enabled || segment.isPlaceholder
                              ? c.textDisabled
                              : rest.foregroundColor ?? c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CarbonTime>('value', value));
  }
}

/// A column of a [CarbonWheelPicker].
///
/// {@category Forms}
typedef CarbonWheelColumn = RawPickerColumn;

/// A wheel: columns of words that turn under a fixed band, the chosen row
/// between two lines in the text colour. A drag or a fling turns a column;
/// Up and Down step the one the keys are on.
///
/// ```dart
/// CarbonWheelPicker(columns: [CarbonWheelColumn(itemCount: 24, itemLabel: (i) => '$i', semanticLabel: 'Hour')], selection: const [9], onChanged: setSelection)
/// ```
///
/// {@category Forms}
class CarbonWheelPicker extends StatelessWidget {
  /// A wheel at [selection].
  const CarbonWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.style,
  });

  /// Its columns, for the current [selection].
  final List<CarbonWheelColumn> columns;

  /// The chosen row of each column.
  final List<int> selection;

  /// Called with the new rows; null turns it off.
  final ValueChanged<List<int>>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How many rows show.
  final int visibleItemCount;

  /// Overrides, over [CarbonThemeData.wheelPickerStyle]: the chosen row's
  /// words ([RawStyle.foregroundColor], [RawStyle.textStyle]; the others take
  /// the style in the muted text colour), each row's least height
  /// ([RawStyle.minimumSize], 40 of its own), the band's lines
  /// ([RawStyle.side], else [RawStyle.sideColor], for a column's state:
  /// focused), the spring a column settles on ([RawStyle.motion]) and the
  /// wheel's size. `fill`, `shape`, `borderRadius`, `corners`, `depth`,
  /// `shadows` and `padding` don't apply: a wheel is words under a band.
  ///
  /// Reads only `foreground`, `edge`, `side`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.wheelPickerStyle];
    final rest = RawStyleOf(layers, const {});
    final extent = math.max(
      rest.minimumSize?.height ?? 40.0,
      MediaQuery.textScalerOf(context).scale(16) * 1.5 + 12,
    );
    final spring = carbonSpring(rest) ?? CarbonMotion.of(context).stateSpring;
    return carbonSized(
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
                ? theme.textTheme.headingCompact01
                      .merge(rest.textStyle)
                      .copyWith(color: rest.foregroundColor ?? c.textPrimary)
                : theme.textTheme.body01
                      .merge(rest.textStyle)
                      .copyWith(
                        color: item.enabled ? c.textSecondary : c.textDisabled,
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
                    child: CarbonFocusBorder(
                      shown: details.states.contains(WidgetState.focused),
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
                                            ? c.interactive
                                            : c.borderStrong01),
                              width: side?.width ?? 1,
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

// The chosen row's band: a hairline over it and one under it.
class _BandPainter extends CustomPainter {
  const _BandPainter({required this.color, this.width = 1});

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..color = color;
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, size.width, width), pen)
      ..drawRect(Rect.fromLTWH(0, size.height - width, size.width, width), pen);
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color || old.width != width;
}

/// A colour picker: a field of the hue's shades (across its saturation, up
/// its brightness) framed by a hairline, a hue strip under it (and an alpha
/// strip with [showAlpha]), the colour's swatch and its hex code. Each part
/// is a slider to the keys and a screen reader.
///
/// ```dart
/// CarbonColorPicker(value: color, onChanged: setColor)
/// ```
///
/// {@category Forms}
class CarbonColorPicker extends StatefulWidget {
  /// A picker at [value].
  const CarbonColorPicker({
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

  /// Overrides, over [CarbonThemeData.colorPickerStyle]: the rule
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
  final CarbonStyle? style;

  @override
  State<CarbonColorPicker> createState() => _CarbonColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('value', value));
  }
}

class _CarbonColorPickerState extends State<CarbonColorPicker> {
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
  void didUpdateWidget(CarbonColorPicker old) {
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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.colorPickerStyle];
    final rest = RawStyleOf(layers, const {});
    final side = rest.side;
    Color line(Color own) => side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? rest.sideColor ?? own;
    final room = rest.padding(Directionality.of(context));
    Widget thumb(Set<WidgetState> states, Color fill) => Center(
      child: CarbonStateLayer(
        color:
            RawStyleOf(layers, states).overlayColor?.resolve(states) ??
            carbonChoiceOverlay(c, states),
        child: SizedBox.square(
          dimension: CarbonMetrics.of(context).sliderThumb + 2,
          child: CarbonFrame(
            decoration: CarbonDecoration(
              round: true,
              fill: fill,
              edge: c.background,
              stroke: 2,
              // Held by the keyboard its hairline becomes Carbon's focus
              // outline: 2 px of `focus`, the background's ring inside it.
              shadows: [
                states.contains(WidgetState.focused)
                    ? BoxShadow(color: c.focus, spreadRadius: 2)
                    : BoxShadow(color: c.textPrimary, spreadRadius: 1),
              ],
            ),
          ),
        ),
      ),
    );
    final picker = ConstrainedBox(
      constraints: carbonConstraints(rest, maxWidth: 360),
      child: RawColorPicker(
        controller: _controller,
        showAlpha: widget.showAlpha,
        areaBuilder: (context, area) => CarbonFrame(
          decoration: CarbonDecoration(
            edge: line(c.borderStrong01),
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
          child: CarbonFrame(
            decoration: CarbonDecoration(
              edge: line(c.borderStrong01),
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
            const SizedBox(height: CarbonSpacing.spacing03),
            Row(
              children: [
                SizedBox.square(
                  dimension: 28,
                  child: CarbonFrame(
                    decoration: carbonStyledDecoration(
                      theme,
                      rest,
                      CarbonDecoration(
                        fill: _controller.color,
                        edge: c.borderStrong01,
                        stroke: theme.stroke,
                      ),
                      corners: const RawCorners.all(RawCorner.none),
                      size: const Size.square(28),
                    ).copyWith(fill: _controller.color),
                  ),
                ),
                const SizedBox(width: CarbonSpacing.spacing04),
                Text(
                  _controller.hex,
                  style: theme.textTheme.bodyCompact01.tabular
                      .merge(rest.textStyle)
                      .copyWith(color: rest.foregroundColor ?? c.textPrimary),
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

/// A rating: [itemCount] stars drawn as outlines, filled in the text colour up to
/// [value] (halves with [allowHalf]). A press or the arrows set it; under a
/// pointer it previews; after a key the star at the value carries a 2 px
/// line in `focus` under it. With [onChanged] null it only shows the value.
///
/// ```dart
/// CarbonRating(value: stars, onChanged: setStars, semanticLabel: 'Your rating')
/// ```
///
/// {@category Forms}
class CarbonRating extends StatelessWidget {
  /// A rating at [value].
  const CarbonRating({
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

  /// Overrides, over [CarbonThemeData.ratingStyle], for each star's state
  /// (selected while it is filled, hovered, focused, disabled): the text colour it
  /// fills with ([RawStyle.iconColor]; a preview in a lighter one), its
  /// side ([RawStyle.iconSize], 24 of its own; [RawStyle.fixedSize], at
  /// least [RawStyle.minimumSize], at most [RawStyle.maximumSize]) and its
  /// rule ([RawStyle.side], else
  /// [RawStyle.sideColor]). `fill`, `overlay`, `shape`, `borderRadius`,
  /// `corners`, `shadows`, `padding`, `foreground` and `textStyle` don't
  /// apply: a star is a rule, filled.
  ///
  /// Reads only `iconColor`, `edge`, `side`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `iconSize`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final readOnly = onChanged == null;
    final layers = [style, theme.ratingStyle];
    final still = RawStyleOf(layers, const {});
    final side =
        size ??
        carbonIndicatorSize(still, Size.square(still.iconSize ?? 24)).width;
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
        final ink = layered.iconColor ?? c.interactive;
        final pen = layered.side;
        final star =
            size ??
            carbonIndicatorSize(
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
                      ? CarbonColors.mix(ink, 0.6, c.layer01)
                      : ink,
                  line: pen?.style == BorderStyle.none
                      ? const Color(0x00000000)
                      : pen?.color ??
                            layered.sideColor ??
                            (readOnly || item.fill > 0
                                ? ink
                                : c.borderStrong01),
                  width: pen?.width ?? 1.5,
                  focus:
                      !readOnly &&
                          item.states.contains(WidgetState.focused) &&
                          item.index == at
                      ? ink
                      : null,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// A five-pointed star: a line round regular points, the ink filling it from
// its start up to [fill], the focus rule under it with [focus].
class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.fill,
    required this.ink,
    required this.line,
    required this.focus,
    this.width = 1.5,
  });

  final double fill;
  final Color ink;
  final Color line;
  final Color? focus;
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
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - 2, size.width, 2),
        Paint()..color = focus,
      );
    }
    canvas.drawPath(
      star,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.ink != ink ||
      old.line != line ||
      old.focus != focus ||
      old.width != width;
}
