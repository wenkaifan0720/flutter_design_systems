/// Pickers for a day, a range of days, a time, a colour and a rating. Days and
/// times show in the format of the app's language.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/named_ranges.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'text_field.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawNamedDateRange, RawTimeRange;

/// A range of days that includes both ends.
///
/// ```dart
/// CarbonDateRange(start: DateTime(2026, 12, 20), end: DateTime(2027, 1, 3))
/// ```
///
/// {@category Forms}
@immutable
class CarbonDateRange {
  /// The days from [start] to [end]; the time of day is dropped.
  CarbonDateRange({required DateTime start, required DateTime end})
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
      other is CarbonDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'CarbonDateRange($start – $end)';
}

/// A time of day. `RawWidgetsLocalizations.of(context).formatTimeOfDay(time)`
/// writes it in the format of the app's language.
///
/// {@category Forms}
typedef CarbonTime = RawTimeOfDay;

/// A calendar to choose a day, or with [CarbonCalendar.range] a range of days.
/// With [unit] it is for whole weeks, months, quarters or years. For a field that opens one use a [CarbonDatePicker] or a
/// [CarbonDateRangePicker].
///
/// ```dart
/// CarbonCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), selectedDate: day, onDateChanged: setDay)
/// ```
///
/// {@category Forms}
class CarbonCalendar extends StatefulWidget {
  /// A calendar to choose a day.
  const CarbonCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.selectedDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       onRangeChanged = null,
       months = 1,
       namedRanges = const [],
       _range = false;

  /// A calendar to choose a range: first its start, then its end.
  const CarbonCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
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

  /// The chosen day; null when there is none.
  final DateTime? selectedDate;

  /// Called with the day that is chosen; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range; null when there is none.
  final CarbonDateRange? selectedRange;

  /// Called with the range once both ends are chosen; null disables it.
  final ValueChanged<CarbonDateRange>? onRangeChanged;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen, such as only weekdays; null allows them all. Of
  /// a month, a quarter or a year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the app's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// How many months show side by side; where months, quarters or years are
  /// chosen, how many pages of them.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days".
  final List<RawNamedDateRange> namedRanges;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [CarbonThemeData.calendarStyle]. `iconColor` and
  /// `iconSize` are for the arrows that change the month, `padding` is around
  /// everything, the rest is for a day: a chosen one has
  /// [WidgetState.selected].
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
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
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
    unit: widget.unit,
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
        old.unit != widget.unit ||
        old._range != widget._range;
    final moved = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              !_controller.isSelected(widget.selectedDate!);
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
    // A day's figures grow with the text up to 1.3 times, as material_ui's
    // calendar caps them: two figures always fit their circle.
    final dayScaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final dayHeight = math.max(
      RawTapTargets.of(context).touch.height,
      dayScaler.scale(15) * 1.4 + 12,
    );
    final layers = [widget.style, theme.calendarStyle];
    final rest = RawStyleOf(layers, const {});
    final room = rest.padding(Directionality.of(context));
    // On a phone it is as wide as the page.
    final window = MediaQuery.sizeOf(context).width;
    final numbers =
        (widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week) &&
        widget.unit.index <= RawCalendarUnit.week.index;
    final month = numbers ? 360.0 * 8 / 7 : 360.0;
    final width = window < 480
        ? window
        : widget.months * month + (widget.months - 1) * CarbonSpacing.spacing06;
    final calendar = ConstrainedBox(
      constraints: carbonConstraints(rest, maxWidth: width),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: numbers,
        autofocus: widget.autofocus,
        onChanged: _changed,
        minDayWidth: 40,
        headerBuilder: (context, header) {
          final place = header.index;
          return Padding(
            padding: const EdgeInsets.only(bottom: CarbonSpacing.spacing03),
            child: Row(
              children: [
                Expanded(child: _Name(header)),
                // Months side by side share a pair of arrows: back over the first,
                // on over the last.
                if (place == 0)
                  CarbonIconButton(
                    onPressed: header.previous,
                    semanticLabel: header.previousLabel,
                    icon: carbonGlyph(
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
                    child: CarbonIconButton(
                      onPressed: header.next,
                      semanticLabel: header.nextLabel,
                      icon: carbonGlyph(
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
        weekNumberBuilder: (context, week, label) => SizedBox(
          height: dayHeight,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              textScaler: dayScaler,
              style: theme.textTheme.helperText01.tabular.copyWith(
                color: c.textSecondary,
              ),
            ),
          ),
        ),
        weekBuilder: (context, week, states, days) =>
            _week(theme, layers, week, states, days, height: dayHeight),
        dayBuilder: (context, day, states) => switch (day.unit) {
          RawCalendarUnit.week => _weekDay(
            theme,
            layers,
            day,
            height: dayHeight,
            scaler: dayScaler,
          ),
          _ => _day(
            theme,
            layers,
            day,
            states,
            height: dayHeight,
            scaler: dayScaler,
          ),
        },
      ),
    );
    final shown = widget.namedRanges.isEmpty
        ? calendar
        : CarbonNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            // The months give way to the list, a little.
            width:
                widget.months * (numbers ? 312.0 * 8 / 7 : 312.0) +
                (widget.months - 1) * CarbonSpacing.spacing06,
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
    return room == null ? shown : Padding(padding: room, child: shown);
  }

  // The band behind the days of a range.
  static Color _wash(CarbonColors c) =>
      CarbonColors.mix(c.interactive, 0.16, c.layer01);

  static Color _ink(CarbonColors c, RawCalendarDayDetails day) => !day.enabled
      ? c.textDisabled
      : day.isChosen
      ? c.textOnColor
      : !day.inMonth
      ? c.textSecondary
      : day.isToday
      ? c.interactive
      : c.textPrimary;

  static Widget _words(
    CarbonThemeData theme,
    RawStyleOf layered,
    RawCalendarDayDetails day,
    TextScaler scaler,
  ) => Text(
    day.label,
    maxLines: 1,
    softWrap: false,
    textScaler: scaler,
    style: theme.textTheme.bodyCompact01.tabular
        .copyWith(fontSize: 15)
        .merge(layered.textStyle)
        .copyWith(
          color: day.enabled
              ? layered.foregroundColor ?? _ink(theme.colors, day)
              : _ink(theme.colors, day),
        ),
  );

  // A day in its circle, or a month, a quarter or a year in a longer one.
  Widget _day(
    CarbonThemeData theme,
    List<CarbonStyle?> layers,
    RawCalendarDayDetails day,
    Set<WidgetState> states, {
    required double height,
    required TextScaler scaler,
  }) {
    final c = theme.colors;
    final chosen = day.isChosen;
    final bandFrom = day.isRangeStart && day.inBand;
    final bandTo = (day.isRangeEnd || day.isPreviewEnd) && day.inBand;
    final hover =
        day.enabled &&
        !chosen &&
        (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed));
    final dayStates = {...states, if (chosen) WidgetState.selected};
    final layered = RawStyleOf(layers, dayStates);
    final face = carbonIndicatorSize(
      layered,
      Size(switch (day.unit) {
        RawCalendarUnit.day => math.min(height - 4, 40),
        RawCalendarUnit.quarter => scaler.scale(64),
        _ => scaler.scale(88),
      }, math.min(height - 4, 40)),
    );
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(
        vertical: day.unit == RawCalendarUnit.day ? 0 : CarbonSpacing.spacing03,
      ),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (day.inBand && (!chosen || bandFrom != bandTo))
              FractionallySizedBox(
                // From the middle of the first to that of the last.
                widthFactor: bandFrom || bandTo ? 0.5 : 1,
                alignment: bandFrom
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  // Its edges on whole pixels, so that a week's band is one piece.
                  child: ColoredBox(color: _wash(c), isAntiAlias: false),
                ),
              ),
            Center(
              child: SizedBox.fromSize(
                size: face,
                child: CarbonStateLayer(
                  color:
                      layered.overlayColor?.resolve(dayStates) ??
                      (hover ? c.backgroundHover : null),
                  child: CarbonFocusBorder(
                    shown: states.contains(WidgetState.focused),
                    filled: chosen,
                    child: CarbonFrame(
                      decoration: _round(theme, layered, day, face),
                      child: Center(child: _words(theme, layered, day, scaler)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static CarbonDecoration _round(
    CarbonThemeData theme,
    RawStyleOf layered,
    RawCalendarDayDetails day,
    Size size,
  ) => carbonStyledDecoration(
    theme,
    layered,
    CarbonDecoration(
      round: true,
      fill: day.isChosen && day.enabled ? theme.colors.interactive : null,
      edge: day.isChosen
          ? theme.colors.interactive
          : day.isToday && day.inMonth && day.unit != RawCalendarUnit.week
          ? theme.colors.borderStrong01
          : null,
      stroke: theme.stroke,
    ),
    corners: const RawCorners.all(RawCorner.full),
    size: size,
  );

  // A day of a week that is chosen whole: today has its circle there too.
  static Widget _weekDay(
    CarbonThemeData theme,
    List<CarbonStyle?> layers,
    RawCalendarDayDetails day, {
    required double height,
    required TextScaler scaler,
  }) {
    final states = {
      if (day.isChosen) WidgetState.selected,
      if (!day.enabled) WidgetState.disabled,
    };
    return SizedBox(
      height: height,
      child: Center(
        child: _words(theme, RawStyleOf(layers, states), day, scaler),
      ),
    );
  }

  // What is round the days of a whole week.
  static Widget _week(
    CarbonThemeData theme,
    List<CarbonStyle?> layers,
    RawCalendarDayDetails week,
    Set<WidgetState> states,
    Widget days, {
    required double height,
  }) {
    final c = theme.colors;
    final chosen = week.isChosen;
    final hover =
        week.enabled &&
        !chosen &&
        (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed));
    final shown = {...states}..remove(WidgetState.selected);
    final layered = RawStyleOf(layers, {
      ...shown,
      if (chosen) WidgetState.selected,
    });
    return Stack(
      alignment: Alignment.center,
      children: [
        if (week.inBand && !chosen)
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: ColoredBox(color: _wash(c)),
            ),
          ),
        Positioned.fill(
          child: Center(
            child: SizedBox(
              width: double.infinity,
              height: math.min(height - 4, 40),
              child: CarbonStateLayer(
                color:
                    layered.overlayColor?.resolve(shown) ??
                    (hover ? c.backgroundHover : null),
                child: CarbonFocusBorder(
                  shown: states.contains(WidgetState.focused),
                  filled: chosen,
                  child: CarbonFrame(
                    decoration: _round(
                      theme,
                      layered,
                      week,
                      Size(7 * height, height),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
        days,
      ],
    );
  }
}

// The name of the month, which leads to the months, and there to the years.
class _Name extends StatelessWidget {
  const _Name(this.header);

  final RawCalendarHeaderDetails header;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final name = Text(
      header.label,
      style: theme.textTheme.bodyCompact01.copyWith(
        color: theme.colors.textPrimary,
      ),
    );
    final go = header.zoomOut;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: go == null
          ? Padding(
              padding: const EdgeInsetsDirectional.only(
                start: CarbonSpacing.spacing03,
              ),
              child: name,
            )
          : CarbonButton.text(
              small: true,
              onPressed: go,
              style: const CarbonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: CarbonSpacing.spacing03),
                ),
              ),
              child: name,
            ),
    );
  }
}

const _calendarPlacement = RawPopoverPlacement(
  gap: CarbonSpacing.spacing02,
  margin: CarbonSpacing.spacing03,
  matchAnchorWidth: false,
  // Two months, and ranges with a name beside them.
  maxWidth: 1000,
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
      const SizedBox(height: CarbonSpacing.spacing03),
      CarbonButton.text(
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

Widget _calendarPanel(RawPopoverInfo info, Widget calendar) => Builder(
  builder: (context) => CarbonPanelReveal(
    animation: info.animation,
    below: info.side != RawPopoverSide.above,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: _widest(info)),
      child: CarbonPanel(
        style: RawStyleOf([CarbonTheme.of(context).popoverStyle], const {}),
        padding: const EdgeInsets.all(CarbonSpacing.spacing04),
        // The sheet keeps to the room the popover gives it, and the calendar
        // scrolls past it: a day chosen brings the Clear key in while the sheet
        // closes, and a short window can have less room than the two need.
        child: SingleChildScrollView(child: calendar),
      ),
    ),
  ),
);

/// A field that opens a [CarbonCalendar] to choose a day. With [unit] it is for a
/// whole week, month, quarter or year, and [value] its first day.
///
/// To write a day elsewhere as the field does, use
/// `RawWidgetsLocalizations.of(context).formatMediumDate(day)`.
///
/// ```dart
/// CarbonDatePicker(labelText: 'Started on', value: day, firstDate: DateTime(2020), lastDate: DateTime(2030), clearable: true, onChanged: setDay)
/// ```
///
/// {@category Forms}
class CarbonDatePicker extends StatelessWidget {
  /// A field at [value].
  const CarbonDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.clearable = false,
    this.style,
    this.calendarStyle,
  });

  /// The chosen day; null shows [hintText].
  final DateTime? value;

  /// Called with the day that is chosen, or with null when it is cleared; null
  /// disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// Whether there is a "Clear" button below the calendar.
  final bool clearable;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// Shown while nothing is chosen, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen, such as only weekdays; null allows them all. Of
  /// a month, a quarter or a year it gets the first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the app's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it, and the field shows a week by
  /// its number. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// The style of the field, over [CarbonThemeData.datePickerStyle] and
  /// [CarbonThemeData.textFieldStyle], as [CarbonSelect.style].
  ///
  /// Also uses `mouseCursor`, `motion`, `backgroundBuilder`,
  /// `foregroundBuilder` and `tapTargetSize`.
  final CarbonStyle? style;

  /// The style of the calendar, over [CarbonThemeData.calendarStyle], as
  /// [CarbonCalendar.style]. The panel around it has
  /// [CarbonThemeData.popoverStyle].
  final CarbonStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = CarbonTheme.of(context);
    final enabled = onChanged != null;
    final text = switch (value) {
      null => null,
      final day => RawPeriodWords.of(context).dateLabel(
        day,
        unit: unit,
        firstWeekday: firstWeekday,
        numbersWeeks: showWeekNumbers ?? true,
      ),
    };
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
            text: text,
            spoken: value == null || unit != RawCalendarUnit.day
                ? text
                : words.formatFullDate(value!),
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
                unit: unit,
                currentDate: currentDate,
                selectableDayPredicate: selectableDayPredicate,
                firstWeekday: firstWeekday,
                showWeekNumbers: showWeekNumbers,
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

/// A field that opens a [CarbonCalendar] to choose a range of days. With [unit]
/// it is for whole weeks, months, quarters or years.
///
/// ```dart
/// CarbonDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: setAway)
/// ```
///
/// {@category Forms}
class CarbonDateRangePicker extends StatelessWidget {
  /// A field at [value].
  const CarbonDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.clearable = false,
    this.style,
    this.calendarStyle,
  });

  /// The chosen range; null shows [hintText].
  final CarbonDateRange? value;

  /// Called with the range that is chosen, or with null when it is cleared;
  /// null disables the field.
  final ValueChanged<CarbonDateRange?>? onChanged;

  /// Whether there is a "Clear" button below the calendar.
  final bool clearable;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// Shown while nothing is chosen, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// Ranges to choose by name, such as "Last 7 days".
  final List<RawNamedDateRange> namedRanges;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the app's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it, and the field shows weeks by
  /// their numbers. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// The style of the field, over [CarbonThemeData.datePickerStyle] and
  /// [CarbonThemeData.textFieldStyle], as [CarbonSelect.style].
  ///
  /// Also uses `mouseCursor`, `motion`, `backgroundBuilder`,
  /// `foregroundBuilder` and `tapTargetSize`.
  final CarbonStyle? style;

  /// The style of the calendar, over [CarbonThemeData.calendarStyle], as
  /// [CarbonCalendar.style]. The panel around it has
  /// [CarbonThemeData.popoverStyle].
  final CarbonStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = CarbonTheme.of(context);
    final enabled = onChanged != null;
    final wide =
        MediaQuery.sizeOf(context).width >=
        760 + (namedRanges.isEmpty ? 0 : CarbonNamedRanges.room);
    final span = value;
    final text = span == null ? null : _textOf(context, span);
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
            text: text,
            lines: 4,
            spoken: span == null || unit != RawCalendarUnit.day
                ? text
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
                unit: unit,
                currentDate: currentDate,
                firstWeekday: firstWeekday,
                showWeekNumbers: showWeekNumbers,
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

  String _textOf(BuildContext context, CarbonDateRange span) {
    final words = RawWidgetsLocalizations.of(context);
    return unit == RawCalendarUnit.day
        ? rangeWords(
            context,
            words.formatMediumDate(span.start),
            words.formatMediumDate(span.end),
          )
        : RawPeriodWords.of(context).rangeLabel(
            RawDateRange(span.start, span.end),
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<CarbonDateRange>('value', value))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

/// A field to type a time, in the format of the app's language. The Up and Down
/// keys change the hour or the minute.
///
/// ```dart
/// CarbonTimeField(labelText: 'Remind me at', value: const CarbonTime(hour: 20, minute: 30), onChanged: setTime)
/// ```
///
/// {@category Forms}
class CarbonTimeField extends StatelessWidget {
  /// A field at [value].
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

  /// The time; null while the field is empty.
  final CarbonTime? value;

  /// Called with the new time; null disables it.
  final ValueChanged<CarbonTime?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// Whether it shows 24 hours instead of AM and PM; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.timeFieldStyle] and
  /// [CarbonThemeData.textFieldStyle], as [CarbonTextField.style].
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `motion`,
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

/// Columns of values that turn, such as hours and minutes. The value in the
/// middle of each is the chosen one.
///
/// ```dart
/// CarbonWheelPicker(columns: [CarbonWheelColumn(itemCount: 24, itemLabel: (i) => '$i', semanticLabel: 'Hour')], selection: const [9], onChanged: setSelection)
/// ```
///
/// {@category Forms}
class CarbonWheelPicker extends StatelessWidget {
  /// A picker with [columns] at [selection].
  const CarbonWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.style,
  });

  /// The columns.
  final List<CarbonWheelColumn> columns;

  /// The index of the chosen value in each column.
  final List<int> selection;

  /// Called with the new indexes; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many values of a column show at once.
  final int visibleItemCount;

  /// Its style, over [CarbonThemeData.wheelPickerStyle]. `foregroundColor` is
  /// the chosen value's, `side` and `sideColor` are the lines above and below
  /// it, and the height of `minimumSize` is a value's.
  ///
  /// Uses only `foregroundColor`, `sideColor`, `side`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `motion`.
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

/// A picker for any colour, with its hex code.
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

  /// Called with the new colour, also while dragging.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can be chosen too.
  final bool showAlpha;

  /// Its style, over [CarbonThemeData.colorPickerStyle]. `side` and `sideColor`
  /// are the lines around the colours, `shape` and `shadows` are for the
  /// sample, and `foregroundColor` and `textStyle` are the hex code's.
  ///
  /// Doesn't use `backgroundColor`, `iconColor` and `iconSize`.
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
        color: RawStyleOf(layers, states).overlayColor?.resolve(states),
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

/// Stars to give a rating, or to show one.
///
/// ```dart
/// CarbonRating(value: stars, onChanged: setStars, semanticLabel: 'Your rating')
/// ```
///
/// {@category Forms}
class CarbonRating extends StatelessWidget {
  /// A rating of [value].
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

  /// The rating, from 0 to [itemCount].
  final double value;

  /// Called with the new rating; null only shows it.
  final ValueChanged<double>? onChanged;

  /// How many stars there are.
  final int itemCount;

  /// Whether half stars can be given.
  final bool allowHalf;

  /// The width and height of a star; null uses the style's `iconSize`, or 24.
  final double? size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of a star, over [CarbonThemeData.ratingStyle]. `iconColor` fills
  /// it, `side` and `sideColor` are its outline. A filled one has
  /// [WidgetState.selected].
  ///
  /// Uses only `iconColor`, `sideColor`, `side`, `minimumSize`, `maximumSize`,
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
