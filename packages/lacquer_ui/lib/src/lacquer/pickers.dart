/// Lacquer's pickers: the calendar (the chosen day a lacquer plaque strung
/// with brass, a range strung between two brass lines), the date and
/// date-range fields that open it, the time field typed in a well, the
/// wheel and the time picker made of wheels, the rating and the colour
/// picker.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'fonts.dart';
import 'corners.dart';
import 'paint.dart';
import 'plate.dart';
import 'spring_value.dart';
import 'states.dart';
import 'text_field.dart';
import 'theme.dart';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// A span of days, both ends counted.
///
/// ```dart
/// LacquerDateRange(start: DateTime(2026, 12, 20), end: DateTime(2027, 1, 3))
/// ```
@immutable
class LacquerDateRange {
  /// The days from [start] to [end], each at midnight.
  LacquerDateRange({required DateTime start, required DateTime end})
    : assert(!end.isBefore(start)),
      start = _day(start),
      end = _day(end);

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  /// How many days it spans, both ends counted.
  int get days => end.difference(start).inDays + 1;

  @override
  bool operator ==(Object other) =>
      other is LacquerDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'LacquerDateRange($start – $end)';
}

/// A time of day (hour 0 to 23, minute); the reader's clock writes it with
/// `RawWidgetsLocalizations.of(context).formatTimeOfDay(time)`.
typedef LacquerTime = RawTimeOfDay;

// [n] (0 to 99) as two figures in the reader's digits.
String _twoDigits(RawWidgetsLocalizations words, int n) => n < 10
    ? '${words.formatDecimal(0)}${words.formatDecimal(n)}'
    : words.formatDecimal(n);

/// A month calendar in lacquer: the month and its turning keys along the
/// top, the weekdays in tracked capitals, the days as figures. The chosen
/// day stands on a lacquer plaque strung with brass; today's figure is
/// brass with a lozenge under it; a range runs between two brass lines from
/// one plaque to the other.
///
/// ```dart
/// LacquerCalendar(firstDate: DateTime(2026), lastDate: DateTime(2027), selectedDate: day, onDateChanged: setDay)
/// ```
class LacquerCalendar extends StatefulWidget {
  /// A calendar choosing one day.
  const LacquerCalendar({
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

  /// A calendar choosing a span of days: a first press its start, a second
  /// its end.
  const LacquerCalendar.range({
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
  final LacquerDateRange? selectedRange;

  /// Called with the span once both its ends are chosen; null turns it off.
  final ValueChanged<LacquerDateRange>? onRangeChanged;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: all between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months show side by side.
  final int months;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Overrides, over [LacquerThemeData.calendarStyle], for each day at its
  /// states (selected for a chosen day or a span's ends): `foreground` the
  /// digits, `textStyle` over their typeface, `shape`, `borderRadius` or `corners`
  /// the plaque's outline, `edge` the span's brass lines and `iconColor`
  /// today's lozenge.
  ///
  /// Also `padding` the space inside it; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final LacquerStyle? style;

  final bool _range;

  @override
  State<LacquerCalendar> createState() => _LacquerCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(
        DiagnosticsProperty<LacquerDateRange>('selectedRange', selectedRange),
      )
      ..add(FlagProperty('range', value: _range, ifTrue: 'range'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _LacquerCalendarState extends State<LacquerCalendar> {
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
  void didUpdateWidget(LacquerCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old._range != widget._range;
    final selection = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              _day(widget.selectedDate!) != _controller.selectedDate;
    if (rebuilt || selection) {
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
        LacquerDateRange(start: r.start, end: r.end!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    // The days' figures grow to twice their size and no further, as
    // Material's day grid caps them on a phone.
    final dayScaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2);
    // A day is a finger's height at least.
    final dayHeight = math.max(
      RawTapTargets.of(context).touch.height,
      dayScaler.scale(15) * 1.4 + 12,
    );
    // A neighbouring month's day: a quiet ink of its own.
    final outside = c.textOutsideMonth;
    const turnStyle = LacquerStyle(iconSize: WidgetStatePropertyAll(18));
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth:
            widget.months * 400.0 + (widget.months - 1) * LacquerSpacing.large,
      ),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        autofocus: widget.autofocus,
        onChanged: _changed,
        minDayWidth: 40,
        headerBuilder: (context, header) => Padding(
          padding: const EdgeInsets.only(bottom: LacquerSpacing.small),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: LacquerSpacing.small,
                  ),
                  child: lacquerCaps(
                    Text(
                      header.label,
                      style: theme.textTheme.label.copyWith(color: c.text),
                    ),
                  ),
                ),
              ),
              LacquerIconButton(
                onPressed: header.previous,
                semanticLabel: words.previousMonthTooltip,
                style: turnStyle,
                icon: lacquerGlyph(context, RawGlyph.chevronStart),
              ),
              const SizedBox(width: LacquerSpacing.tight),
              LacquerIconButton(
                onPressed: header.next,
                semanticLabel: words.nextMonthTooltip,
                style: turnStyle,
                icon: lacquerGlyph(context, RawGlyph.chevronEnd),
              ),
            ],
          ),
        ),
        weekdayBuilder: (context, weekday, label) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 28),
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.secondary.copyWith(color: c.textMuted),
            ),
          ),
        ),
        monthsBuilder: (context, months) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in months.indexed) ...[
              if (i > 0) const SizedBox(width: LacquerSpacing.large),
              Expanded(child: m),
            ],
          ],
        ),
        dayBuilder: (context, day, states) {
          final end =
              day.isRangeStart ||
              day.isRangeEnd ||
              day.isPreviewEnd ||
              (states.contains(WidgetState.selected) && !widget._range);
          final within = (day.inRange || day.inPreview) && !end;
          final range = _controller.selectedRange;
          final finished =
              widget._range && range?.end != null && range!.start != range.end;
          final bandFrom =
              day.isRangeStart &&
              (finished || (day.inPreview && !day.isPreviewEnd));
          final bandTo =
              (day.isRangeEnd && finished) ||
              (day.isPreviewEnd && !day.isRangeStart);
          final rest = !day.enabled
              ? c.textDisabled
              : !day.inMonth
              ? outside
              : day.isToday
              ? c.accent
              : c.text;
          final weight = end || day.isToday ? FontWeight.w600 : FontWeight.w400;
          final look = RawStyleOf(
            [widget.style, theme.calendarStyle],
            {...states, if (end) WidgetState.selected},
          );
          final cell = lacquerSizeOf(look, Size(double.infinity, dayHeight));
          return lacquerTarget(
            look,
            SizedBox(
              width: cell.width.isFinite ? cell.width : null,
              height: cell.height,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  // A range runs behind its days between two brass lines,
                  // each day's piece a pixel into its neighbours so the days'
                  // fractional edges leave no seam.
                  if (within || bandFrom || bandTo)
                    PositionedDirectional(
                      top: 4,
                      bottom: 4,
                      start: bandFrom ? 20 : -1,
                      end: bandTo ? 20 : -1,
                      child: CustomPaint(
                        painter: _BandPainter(
                          fill: c.text.withValues(alpha: 0.06),
                          line:
                              look.sideColor ?? c.metal.withValues(alpha: 0.6),
                          stroke: theme.stroke,
                        ),
                      ),
                    ),
                  LacquerStateSprings(
                    states: {...states, if (end) WidgetState.selected},
                    builder: (context, v, _) {
                      final ink =
                          look.foregroundColor ??
                          Color.lerp(rest, c.onLacquer, v.select)!;
                      return Padding(
                        padding:
                            look.padding(Directionality.of(context)) ??
                            const EdgeInsets.all(2),
                        child: CustomPaint(
                          painter: LacquerPlatePainter(
                            lacquerPlaque(
                              theme,
                              v,
                              shape: lacquerShape(
                                theme,
                                RawCorner.extraSmall,
                                corners: look.corners,
                                shape: look.shape,
                                borderRadius: look.borderRadius,
                              ),
                              foregroundColor: ink,
                              side: !day.enabled
                                  ? lacquerStateSide(
                                      look.at({
                                        ...look.states,
                                        WidgetState.disabled,
                                      }),
                                      theme,
                                    )
                                  : null,
                              chosen: v.select,
                            ),
                            Directionality.of(context),
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: LacquerSpacing.tight,
                                ),
                                child: Text(
                                  // The reader's digits, as the month is named.
                                  day.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  textScaler: dayScaler,
                                  style: theme.textTheme.body
                                      .copyWith(
                                        color: ink,
                                        fontWeight: weight,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      )
                                      .merge(look.textStyle),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (day.isToday && !end)
                    Align(
                      alignment: const Alignment(0, 0.82),
                      child: CustomPaint(
                        size: const Size(5, 5),
                        painter: _LozengePainter(look.iconColor ?? c.accent),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BandPainter extends CustomPainter {
  const _BandPainter({
    required this.fill,
    required this.line,
    required this.stroke,
  });

  final Color fill;
  final Color line;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
    final paint = Paint()..color = line;
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, size.width, stroke), paint)
      ..drawRect(
        Rect.fromLTWH(0, size.height - stroke, size.width, stroke),
        paint,
      );
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.fill != fill || old.line != line || old.stroke != stroke;
}

class _LozengePainter extends CustomPainter {
  const _LozengePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lacquerLozengePath(size.center(Offset.zero), size),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_LozengePainter old) => old.color != color;
}

// The well a picker field shows its value in, a glyph at its end; pressed
// (or Space or Enter on it) it opens the picker.
class _PickerWell extends StatelessWidget {
  const _PickerWell({
    required this.anchor,
    required this.text,
    required this.hint,
    required this.icon,
    required this.enabled,
    required this.error,
    required this.semanticLabel,
    required this.style,
    this.spoken,
  });

  final RawOverlayAnchor anchor;
  final String? text;
  final String? spoken;
  final String? hint;
  final RawGlyph icon;
  final bool enabled;
  final bool error;
  final String? semanticLabel;
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.selectStyle], const {});
    // A well's height: 48, or the style's size.
    final box = lacquerConstraints(look, minHeight: 48);
    final height = box.minHeight;
    return RawButton(
      onPressed: enabled ? anchor.toggle : null,
      semanticLabel: semanticLabel,
      semanticValue: spoken ?? text,
      expanded: anchor.isOpen,
      excludeSemantics: true,
      builder: (context, states, _) {
        final open = anchor.isOpen;
        final focus = states.contains(WidgetState.focused) || open;
        // Held, it shows the brass wash a pointer brings, as a button does
        // on a touch screen.
        final hover =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        return RawTapTargetPadding(
          child: LacquerSpringValue(
            value: focus ? 1 : 0,
            spring: LacquerMotion.of(context).focusSpring,
            spatial: false,
            builder: (context, f, _) => LacquerSpringValue(
              value: hover && !focus ? 1 : 0,
              spring: LacquerMotion.of(context).hoverSpring,
              spatial: false,
              builder: (context, h, _) => lacquerSized(
                look,
                LacquerWell(
                  focus: f,
                  hover: h,
                  error: error,
                  enabled: enabled,
                  fill: look.backgroundColor,
                  corners: look.corners,
                  shape: look.shape,
                  borderRadius: look.borderRadius,
                  side: lacquerStateSide(
                    look.at({
                      ...states,
                      if (!enabled) WidgetState.disabled,
                      if (error) WidgetState.error,
                    }),
                    theme,
                  ),
                  minHeight: height,
                  child: Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        const EdgeInsetsDirectional.only(
                          start: 14,
                          end: 12,
                          top: 6,
                          bottom: 6,
                        ),
                    child: Row(
                      children: [
                        Expanded(
                          child: RawCapCenter(
                            capHeightFactor: lacquerCapHeightFactor,
                            child: Text(
                              text ?? hint ?? '',
                              // A long date at a large text size takes a
                              // second line rather than losing its month.
                              maxLines:
                                  MediaQuery.textScalerOf(context).scale(10) >=
                                      15
                                  ? 2
                                  : 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.body
                                  .copyWith(
                                    color: !enabled
                                        ? c.textDisabled
                                        : text == null
                                        ? c.textMuted
                                        : look.foregroundColor ?? c.text,
                                  )
                                  .merge(look.textStyle),
                            ),
                          ),
                        ),
                        const SizedBox(width: LacquerSpacing.small),
                        lacquerGlyph(
                          context,
                          icon,
                          size: look.iconSize ?? 18,
                          color: !enabled
                              ? c.textDisabled
                              : open
                              ? c.accent
                              : c.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// The panel a calendar opens in: the menu's lacquer.
Widget _calendarPanel(RawPopoverInfo info, Widget calendar) =>
    LacquerMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: LacquerMenuPanel(
        maxHeight: info.maxSize.height,
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.all(LacquerSpacing.small),
          child: calendar,
        ),
      ),
    );

// The calendar wants its whole month before it picks a side: low on a
// phone it opens above the field rather than below in a sliver.
const RawPopoverPlacement _calendarPlacement = RawPopoverPlacement(
  gap: LacquerSpacing.tight + 2,
  margin: LacquerSpacing.small,
  fit: RawPopoverFit.whole,
  matchAnchorWidth: false,
);

/// A date field: a lacquer well showing the chosen day as the app's locale
/// writes it ("Nov 23, 2026" in English), a calendar glyph at its end.
/// Pressed, it opens the calendar in a lacquer panel; choosing a day closes
/// it and calls [onChanged].
///
/// It shows a day with `RawWidgetsLocalizations.formatMediumDate`; use
/// the same elsewhere (a list row's date, a detail's), so a day reads alike
/// across the app: `RawWidgetsLocalizations.of(context).formatMediumDate(day)`.
///
/// ```dart
/// LacquerDatePicker(labelText: 'Started on', value: day, firstDate: DateTime(2020), lastDate: DateTime(2030), onChanged: setDay)
/// ```
class LacquerDatePicker extends StatelessWidget {
  /// A date field at [value].
  const LacquerDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.selectableDayPredicate,
    this.style,
  });

  /// The chosen day; null shows [hintText].
  final DateTime? value;

  /// Called with the day chosen; null turns the field off.
  final ValueChanged<DateTime>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What it asks for, over it.
  final String? labelText;

  /// Text shown while no day is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: all between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Overrides, over [LacquerThemeData.selectStyle]: `fill` the well,
  /// `foreground` the date, `corners` its outline.
  ///
  /// Also `padding` the space inside it; `textStyle` over its text; `iconSize`
  /// its glyphs; and `fixedSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        semanticLabel: labelText,
        placement: _calendarPlacement,
        anchorBuilder: (context, anchor) => _PickerWell(
          anchor: anchor,
          // The day as the app's locale writes it, said in full.
          text: value == null ? null : words.formatMediumDate(value!),
          spoken: value == null ? null : words.formatFullDate(value!),
          hint: hintText,
          icon: RawGlyph.calendar,
          enabled: enabled,
          error: errorText != null || RawInputDecorator.isErrorOf(context),
          // The field names it by its label; with none, its hint names it.
          semanticLabel: labelText == null ? hintText : null,
          style: style,
        ),
        overlayBuilder: (context, info) => _calendarPanel(
          info,
          LacquerCalendar(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedDate: value,
            currentDate: currentDate,
            selectableDayPredicate: selectableDayPredicate,
            autofocus: true,
            onDateChanged: (day) {
              info.close();
              onChanged?.call(day);
            },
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

// A range in a field: each end as a day and a month, so a week fits a
// phone's well; the year beside each end only when the range leaves this
// year.
String _rangeWords(
  RawWidgetsLocalizations words,
  LacquerDateRange range,
  DateTime today,
) {
  final start = range.start;
  final end = range.end;
  if (start.year == today.year && end.year == today.year) {
    return '${words.formatShortMonthDay(start)} – '
        '${words.formatShortMonthDay(end)}';
  }
  return '${words.formatShortMonthDay(start)} ${words.formatYear(start)} – '
      '${words.formatShortMonthDay(end)} ${words.formatYear(end)}';
}

/// A date-range field that opens a calendar: a first day and a last close
/// it and give the span to [onChanged]. Two months side by side where
/// there is space.
///
/// ```dart
/// LacquerDateRangePicker(labelText: 'Away', value: away, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: setAway)
/// ```
class LacquerDateRangePicker extends StatelessWidget {
  /// A date-range field at [value].
  const LacquerDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.style,
  });

  /// The chosen span; null shows [hintText].
  final LacquerDateRange? value;

  /// Called with the span chosen; null turns the field off.
  final ValueChanged<LacquerDateRange>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What it asks for, over it.
  final String? labelText;

  /// Text shown while no span is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Overrides, over [LacquerThemeData.selectStyle].
  ///
  /// Also `padding` the space inside it; `textStyle` over its text; `iconSize`
  /// its glyphs; and `fixedSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final wide = MediaQuery.widthOf(context) >= 760;
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        semanticLabel: labelText,
        placement: _calendarPlacement,
        anchorBuilder: (context, anchor) => _PickerWell(
          anchor: anchor,
          text: value == null
              ? null
              : _rangeWords(words, value!, currentDate ?? DateTime.now()),
          spoken: value == null
              ? null
              : '${words.formatFullDate(value!.start)} – '
                    '${words.formatFullDate(value!.end)}',
          hint: hintText,
          icon: LacquerGlyph.dateRange,
          enabled: enabled,
          error: errorText != null || RawInputDecorator.isErrorOf(context),
          semanticLabel: labelText == null ? hintText : null,
          style: style,
        ),
        overlayBuilder: (context, info) => _calendarPanel(
          info,
          LacquerCalendar.range(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedRange: value,
            currentDate: currentDate,
            months: wide ? 2 : 1,
            autofocus: true,
            onRangeChanged: (range) {
              info.close();
              onChanged?.call(range);
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<LacquerDateRange>('value', value));
  }
}

/// A time typed in a well: the hour, the minute (and the half of the day)
/// as segments, the one the keys are on standing on a lacquer plaque. Up
/// and Down step a segment; typing fills it and moves on.
///
/// ```dart
/// LacquerTimeField(labelText: 'Remind me at', value: const LacquerTime(hour: 21, minute: 30), onChanged: setTime)
/// ```
class LacquerTimeField extends StatelessWidget {
  /// A time field at [value].
  const LacquerTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.showSeconds = false,
    this.autofocus = false,
    this.style,
  });

  /// The time; null for none yet.
  final LacquerTime? value;

  /// Called with the time typed; null turns the field off.
  final ValueChanged<LacquerTime?>? onChanged;

  /// What it asks for, over it.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Whether it takes seconds too.
  final bool showSeconds;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Overrides, over [LacquerThemeData.textFieldStyle]: `fill` the well.
  ///
  /// Also `padding` the space inside it; `textStyle` over its text; `iconSize`
  /// its glyphs; and `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    final enabled = onChanged != null;
    final well = _segmentWell(
      context,
      style: style,
      enabled: enabled,
      error: errorText != null,
      trailing: (size) => Padding(
        padding: const EdgeInsetsDirectional.only(end: LacquerSpacing.small),
        child: lacquerGlyph(
          context,
          RawGlyph.clock,
          size: size,
          color: enabled ? c.textMuted : c.textDisabled,
        ),
      ),
    );
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawTimeField(
        value: value,
        onChanged: onChanged,
        showSeconds: showSeconds,
        autofocus: autofocus,
        semanticLabel: labelText,
        frameBuilder: well.frame,
        literalBuilder: well.literal,
        segmentBuilder: well.segment,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<LacquerTime>('value', value));
  }
}

/// A day and a time typed in one lacquer well, a calendar button at its
/// end: the date's segments, then the time's, each on a plaque as the
/// keys reach it. The button opens the calendar and the time in a lacquer
/// panel; OK sets both at once, Cancel or Escape leaves the value as it was.
///
/// [onChanged] gets the moment once every segment holds a figure, and null
/// when one is cleared. [initialTime] is the time the panel offers before
/// one is set (null makes it typed).
///
/// ```dart
/// LacquerDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (next) => setState(() => callAt = next))
/// ```
class LacquerDateTimePicker extends StatelessWidget {
  /// A date-time field at [value].
  const LacquerDateTimePicker({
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

  /// The time the panel offers while [value] is null; null leaves it to be
  /// typed.
  final RawTimeOfDay? initialTime;

  /// What it asks for, over it.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Its name for a screen reader when there is no [labelText].
  final String? semanticLabel;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Whether a day may be chosen; null: all between the bounds.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Overrides, over [LacquerThemeData.textFieldStyle]: `fill` the well.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final name = labelText ?? semanticLabel;
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        semanticLabel: name,
        placement: _calendarPlacement,
        anchorBuilder: (context, anchor) {
          final well = _segmentWell(
            context,
            style: style,
            enabled: enabled,
            error: errorText != null,
            trailing: (size) => LacquerIconButton(
              onPressed: enabled ? anchor.toggle : null,
              semanticLabel: words.datePickerHelpText,
              selected: anchor.isOpen,
              style: LacquerStyle(iconSize: WidgetStatePropertyAll(size)),
              icon: lacquerGlyph(context, RawGlyph.calendar),
            ),
          );
          return RawDateTimeField(
            value: value,
            onChanged: onChanged,
            firstDate: firstDate,
            lastDate: lastDate,
            semanticLabel: name,
            autofocus: autofocus,
            frameBuilder: well.frame,
            literalBuilder: well.literal,
            segmentBuilder: well.segment,
            // The time's line under the day's, where both do not fit.
            runSpacing: LacquerSpacing.tight,
            separatorBuilder: (context) =>
                const SizedBox(width: LacquerSpacing.small),
          );
        },
        overlayBuilder: (context, info) => _calendarPanel(
          info,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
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
                final time = _segmentWell(
                  context,
                  style: style,
                  enabled: true,
                  error: false,
                  trailing: (size) => Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: LacquerSpacing.small,
                    ),
                    child: lacquerGlyph(
                      context,
                      RawGlyph.clock,
                      size: size,
                      color: LacquerTheme.of(context).colors.textMuted,
                    ),
                  ),
                );
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LacquerCalendar(
                      firstDate: firstDate,
                      lastDate: lastDate,
                      selectedDate: picker.calendar.selectedDate,
                      currentDate: currentDate,
                      selectableDayPredicate: selectableDayPredicate,
                      autofocus: true,
                      onDateChanged: picker.calendar.select,
                    ),
                    const SizedBox(height: LacquerSpacing.small),
                    RawTimeField(
                      value: picker.time,
                      onChanged: picker.onTimeChanged,
                      onEditingComplete: picker.commit,
                      semanticLabel: words.timePickerInputHelpText,
                      frameBuilder: time.frame,
                      literalBuilder: time.literal,
                      segmentBuilder: time.segment,
                    ),
                    const SizedBox(height: LacquerSpacing.medium),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: LacquerSpacing.small,
                      runSpacing: LacquerSpacing.small,
                      children: [
                        LacquerButton(
                          onPressed: picker.cancel,
                          child: Text(words.cancelButtonLabel),
                        ),
                        LacquerButton.primary(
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
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// The well a time is typed in, or a day and a time: each segment on a
// lacquer plaque, [trailing] at its end (the clock's glyph; the calendar's
// button). It grows as the figures' line grows at a large text size.
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_segmentWell(
  BuildContext context, {
  required LacquerStyle? style,
  required bool enabled,
  required bool error,
  required Widget Function(double iconSize) trailing,
}) {
  final theme = LacquerTheme.of(context);
  final c = theme.colors;
  // The well grows as the figures' line grows at a large text size.
  double lineAt(TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: '0', style: theme.textTheme.body),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    );
    final line = painter.preferredLineHeight;
    painter.dispose();
    return line;
  }

  final grown = math.max(
    0.0,
    lineAt(MediaQuery.textScalerOf(context)) - lineAt(TextScaler.noScaling),
  );
  // The field's height: 48 (and the line's growth), or the style's size.
  final height = lacquerConstraints(
    RawStyleOf([style, theme.textFieldStyle], const {}),
    minHeight: 48 + grown,
  ).minHeight;
  final plaque = height - 12;
  return (
    frame: (context, states, segments) {
      final layered = RawStyleOf([style, theme.textFieldStyle], states);
      final focused = states.contains(WidgetState.focused);
      final hovered = states.contains(WidgetState.hovered);
      // Its own error, a day out of range, or the error of a field
      // round it.
      final wrong =
          error ||
          states.contains(WidgetState.error) ||
          RawInputDecorator.isErrorOf(context);
      return LacquerSpringValue(
        value: focused && enabled ? 1 : 0,
        spring: LacquerMotion.of(context).focusSpring,
        spatial: false,
        builder: (context, f, _) => LacquerSpringValue(
          value: hovered && enabled && !focused ? 1 : 0,
          spring: LacquerMotion.of(context).hoverSpring,
          spatial: false,
          builder: (context, h, _) => lacquerTarget(
            layered,
            lacquerSized(
              layered,
              LacquerWell(
                focus: f,
                hover: h,
                error: wrong,
                enabled: enabled,
                fill: layered.backgroundColor,
                corners: layered.corners,
                shape: layered.shape,
                borderRadius: layered.borderRadius,
                side: lacquerStateSide(
                  layered.at({...states, if (wrong) WidgetState.error}),
                  theme,
                ),
                minHeight: height,
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: LacquerSpacing.tight,
                      ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: segments,
                        ),
                      ),
                      const SizedBox(width: LacquerSpacing.small),
                      trailing(layered.iconSize ?? 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    literal: (context, literal) =>
        Text(literal, style: theme.textTheme.body.copyWith(color: c.textMuted)),
    segment: (context, segment) {
      final focused = segment.states.contains(WidgetState.focused);
      return MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: RawTapTargets.of(context).touch.width,
          ),
          child: SizedBox(
            height: height,
            child: Center(
              widthFactor: 1,
              child: SizedBox(
                height: plaque,
                child: LacquerSpringValue(
                  value: focused ? 1 : 0,
                  spring: LacquerMotion.of(context).toggleSpring,
                  spatial: false,
                  builder: (context, t, child) {
                    final ink = !enabled
                        ? c.textDisabled
                        : Color.lerp(
                            segment.isPlaceholder ? c.textMuted : c.text,
                            c.onLacquer,
                            t,
                          )!;
                    return CustomPaint(
                      painter: LacquerPlatePainter(
                        lacquerPlaque(
                          theme,
                          const LacquerStateValues(
                            hover: 0,
                            press: 0,
                            focus: 0,
                            select: 0,
                          ),
                          shape: lacquerShape(theme, RawCorner.extraSmall),
                          foregroundColor: ink,
                          chosen: t,
                        ),
                        Directionality.of(context),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: LacquerSpacing.small,
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            segment.text,
                            style: theme.textTheme.body
                                .copyWith(
                                  color: ink,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                )
                                .merge(
                                  RawStyleOf([
                                    style,
                                    theme.textFieldStyle,
                                  ], segment.states).textStyle,
                                ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

// A wheel's row height: 40, taller at a large text size, so a row's
// figures keep clear of the next row's.
double _rowHeight(BuildContext context) =>
    math.max(40, MediaQuery.textScalerOf(context).scale(18) * 1.25 + 12);

// Lacquer's drums on ui_core's wheel picker: each column turns in a sunk
// well, its chosen row standing on a lacquer plaque across the middle (one
// plaque under every column of a [shared] wheel, read as one row).
Widget _drums(
  BuildContext context, {
  required List<RawPickerColumn> columns,
  required List<int> selection,
  required ValueChanged<List<int>>? onChanged,
  required int rows,
  required double width,
  required bool shared,
  String? semanticLabel,
  Widget Function(BuildContext context, List<Widget> columns)? layout,
  LacquerStyle? style,
}) {
  final theme = LacquerTheme.of(context);
  final c = theme.colors;
  final row = _rowHeight(context);
  final enabled = onChanged != null;
  return RawPicker(
    columns: (_) => columns,
    selection: selection,
    onChanged: onChanged,
    itemExtent: row,
    visibleItemCount: rows,
    diameterRatio: 2.2,
    perspective: 0.004,
    squeeze: 1,
    semanticLabel: semanticLabel,
    layoutBuilder: layout,
    itemBuilder: (context, item) {
      final look = RawStyleOf(
        [style],
        {
          if (!enabled || !item.enabled) WidgetState.disabled,
          if (item.selected) WidgetState.selected,
        },
      );
      return Center(
        child: Text(
          item.label,
          maxLines: 1,
          style: theme.textTheme.title
              .copyWith(
                color:
                    look.foregroundColor ??
                    (!enabled || !item.enabled
                        ? c.textDisabled
                        : item.selected
                        ? c.onLacquer
                        : c.textMuted),
                fontFeatures: const [FontFeature.tabularFigures()],
              )
              .merge(look.textStyle),
        ),
      );
    },
    columnBuilder: (context, column, wheel) => SizedBox(
      width: width,
      height: row * rows,
      child: Stack(
        children: [
          // The plaque the chosen row stands on: under a shared wheel's
          // columns it is drawn once, round them all; here only the keys'
          // two brass lines.
          Center(
            child: SizedBox(
              width: double.infinity,
              height: row,
              child: LacquerStateSprings(
                states: column.states,
                builder: (context, v, _) => CustomPaint(
                  painter: LacquerPlatePainter(
                    lacquerPlaque(
                      theme,
                      v,
                      shape: lacquerShape(theme, RawCorner.extraSmall),
                      foregroundColor: c.onLacquer,
                      chosen: shared || !enabled ? 0 : 1,
                    ),
                    Directionality.of(context),
                  ),
                ),
              ),
            ),
          ),
          wheel,
        ],
      ),
    ),
  );
}

// The sunk well the drums turn in, its brass hairline rim.
Widget _drumWell(
  BuildContext context,
  LacquerThemeData theme,
  Widget child,
  LacquerStyle? style, {
  bool enabled = true,
}) {
  final c = theme.colors;
  // In a field in error (its own errorText puts it in one) the well's border
  // takes the danger lacquer, as a field's border does.
  final wrong = enabled && RawInputDecorator.isErrorOf(context);
  final look = RawStyleOf([style], {if (wrong) WidgetState.error});
  final shape = lacquerShape(
    theme,
    RawCorner.small,
    side: BorderSide(
      color: wrong ? c.danger : c.lineStrong,
      width: theme.stroke,
    ),
    styleSide: look.side,
    corners: look.corners,
    shape: look.shape,
    borderRadius: look.borderRadius,
  );
  return lacquerSized(
    look,
    DecoratedBox(
      decoration: ShapeDecoration(
        color: look.backgroundColor ?? c.sunk,
        shape: shape,
      ),
      child: Builder(
        builder: (context) => Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.all(LacquerSpacing.tight),
          child: ClipRect(
            // The drums keep their width; in a box narrower than that they draw
            // smaller, whole, rather than run past the well's edge.
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: FittedBox(fit: BoxFit.scaleDown, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A wheel: a drum of [items] turning in a sunk well, the chosen one
/// standing on a lacquer plaque across the middle. A drag or a fling turns
/// it; Up and Down turn it a row.
///
/// ```dart
/// LacquerWheelPicker<int>(items: const [10, 20, 30, 45, 60], value: 30, labelOf: (n) => '$n min', onChanged: setMinutes, semanticLabel: 'Reading time')
/// ```
class LacquerWheelPicker<T> extends StatelessWidget {
  /// A wheel of [items] at [value].
  const LacquerWheelPicker({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.labelOf,
    this.semanticLabel,
    this.visibleRows = 5,
    this.width = 160,
    this.style,
  }) : assert(visibleRows > 0);

  /// What it offers.
  final List<T> items;

  /// The chosen one.
  final T value;

  /// Called with the one chosen; null turns it off.
  final ValueChanged<T>? onChanged;

  /// An item's text.
  final String Function(T item) labelOf;

  /// Its name to a screen reader.
  final String? semanticLabel;

  /// How many rows show.
  final int visibleRows;

  /// Its width.
  final double width;

  /// Overrides: `fill` the sunk well, `side` its border, `shape`, `borderRadius`
  /// or `corners` its outline; `foreground` the rows' text at their states
  /// (selected for the chosen one, disabled) and `textStyle` over their typeface.
  ///
  /// Also `padding` the space inside it; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final at = math.max(0, items.indexOf(value));
    return _drumWell(
      context,
      theme,
      _drums(
        context,
        style: style,
        columns: [
          RawPickerColumn(
            itemCount: items.length,
            itemLabel: (i) => labelOf(items[i]),
            semanticLabel: semanticLabel,
          ),
        ],
        selection: [at],
        rows: visibleRows,
        width: width,
        shared: false,
        layout: (context, columns) => columns.single,
        onChanged: onChanged == null
            ? null
            : (picked) => onChanged!(items[picked.single]),
      ),
      style,
      enabled: onChanged != null,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A time picker: drums for the hour and the minute (and the half of the
/// day, on a 12-hour clock) in one well, the time standing on one lacquer
/// plaque.
///
/// ```dart
/// LacquerTimePicker(value: const LacquerTime(hour: 21, minute: 30), onChanged: setTime)
/// ```
class LacquerTimePicker extends StatelessWidget {
  /// A time picker at [value].
  const LacquerTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.minuteInterval = 5,
    this.semanticLabel,
    this.style,
    this.errorText,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

  /// The chosen time.
  final LacquerTime value;

  /// Called with the time chosen; null turns it off.
  final ValueChanged<LacquerTime>? onChanged;

  /// The minutes it steps by.
  final int minuteInterval;

  /// Its name to a screen reader.
  final String? semanticLabel;

  /// Overrides: `fill` the sunk well, `side` its border, `shape`, `borderRadius`
  /// or `corners` its outline; `foreground` the rows' text at their states
  /// (selected for the chosen one, disabled), the colon too and `textStyle`
  /// over their typeface.
  ///
  /// Also `padding` the space inside it; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final LacquerStyle? style;

  /// What is wrong, under the drums after the seal glyph, as a [LacquerField]
  /// writes it: the well's border turns to the danger lacquer and the drums
  /// are heard as invalid. Inside a [LacquerField], leave it null and give
  /// the field the error.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null) return _picker(context);
    // The field writes the message; the drums inside it take the error.
    return LacquerField(
      errorText: errorText,
      enabled: onChanged != null,
      mergeSemantics: false,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Builder(builder: _picker),
      ),
    );
  }

  Widget _picker(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final h24 = MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false;
    final minutes = [for (var m = 0; m < 60; m += minuteInterval) m];
    final minuteAt = math.max(0, minutes.indexWhere((m) => m >= value.minute));
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final colonLook = RawStyleOf(
      [style],
      {if (enabled) WidgetState.selected else WidgetState.disabled},
    );
    final colon = Text(
      ':',
      style: theme.textTheme.title
          .copyWith(
            color:
                colonLook.foregroundColor ??
                (enabled ? c.onLacquer : c.textDisabled),
          )
          .merge(colonLook.textStyle),
    );
    final columns = [
      if (h24)
        RawPickerColumn(
          itemCount: 24,
          itemLabel: (h) => _twoDigits(words, h),
          semanticLabel: words.timePickerHourLabel,
        )
      else
        RawPickerColumn(
          itemCount: 12,
          itemLabel: (i) => words.formatDecimal(i + 1),
          semanticLabel: words.timePickerHourLabel,
        ),
      RawPickerColumn(
        itemCount: minutes.length,
        itemLabel: (i) => _twoDigits(words, minutes[i]),
        semanticLabel: words.timePickerMinuteLabel,
      ),
      if (!h24)
        RawPickerColumn(
          itemCount: 2,
          itemLabel: (i) => i == 0
              ? words.anteMeridiemAbbreviation
              : words.postMeridiemAbbreviation,
          semanticLabel: words.timeFieldDayPeriodLabel,
        ),
    ];
    final selection = [
      if (h24) value.hour else value.hourOfPeriod - 1,
      minuteAt,
      if (!h24) value.isPm ? 1 : 0,
    ];
    LacquerTime timeOf(List<int> picked) {
      final minute = minutes[picked[1]];
      if (h24) return LacquerTime(hour: picked[0], minute: minute);
      final hour = (picked[0] + 1) % 12 + (picked[2] == 1 ? 12 : 0);
      return LacquerTime(hour: hour, minute: minute);
    }

    final change = onChanged;
    final row = _rowHeight(context);
    return _drumWell(
      context,
      theme,
      Directionality(
        // A clock reads hour then minute in every language.
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            // One plaque under the hour, the minute and the half of the
            // day: the time is read as one row.
            if (enabled)
              Positioned.fill(
                child: Center(
                  child: SizedBox(
                    width: double.infinity,
                    height: row,
                    child: CustomPaint(
                      painter: LacquerPlatePainter(
                        lacquerPlaque(
                          theme,
                          const LacquerStateValues(
                            hover: 0,
                            press: 0,
                            focus: 0,
                            select: 1,
                          ),
                          shape: lacquerShape(theme, RawCorner.extraSmall),
                          foregroundColor: c.onLacquer,
                          chosen: 1,
                        ),
                        TextDirection.ltr,
                      ),
                    ),
                  ),
                ),
              ),
            _drums(
              context,
              columns: columns,
              selection: selection,
              rows: 5,
              width: 72,
              shared: true,
              semanticLabel: semanticLabel,
              style: style,
              layout: (context, drums) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [drums[0], colon, ...drums.skip(1)],
              ),
              onChanged: change == null
                  ? null
                  : (picked) => change(timeOf(picked)),
            ),
          ],
        ),
      ),
      style,
      enabled: enabled,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LacquerTime>('value', value))
      ..add(IntProperty('minuteInterval', minuteInterval))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A rating: five stars, those given polished brass, the rest a brass
/// hairline. Half stars with [allowHalf]; a pointer over them shows what a
/// tap would give. The keys' two brass lines stand either side of the star
/// they are on.
///
/// ```dart
/// LacquerRating(value: 4, onChanged: setRating, semanticLabel: 'Your rating')
/// ```
class LacquerRating extends StatefulWidget {
  /// A rating at [value] of [itemCount].
  const LacquerRating({
    super.key,
    required this.value,
    this.onChanged,
    this.itemCount = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 24,
    this.semanticLabel,
    this.focusNode,
    this.style,
  }) : assert(itemCount > 0);

  /// How many stars are given.
  final double value;

  /// Called with a new rating; null turns it off.
  final ValueChanged<double>? onChanged;

  /// How many stars there are.
  final int itemCount;

  /// Whether half a star can be given.
  final bool allowHalf;

  /// Whether it only shows a rating.
  final bool readOnly;

  /// A star's size; each stands in a finger's square.
  final double size;

  /// Its name to a screen reader; null: "Rating".
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Overrides for each star at its states (hovered, focused, disabled): `edge`
  /// its outline and `fill` what is given of it, a flat colour in place of the
  /// polished brass.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `edge`, `minimumSize`, `maximumSize` and `fixedSize`.
  final LacquerStyle? style;

  @override
  State<LacquerRating> createState() => _LacquerRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('itemCount', itemCount))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _LacquerRatingState extends State<LacquerRating> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null || widget.readOnly;
    final floor = RawTapTargets.of(context).touch.height;
    final slot = widget.readOnly
        ? widget.size + 4
        : math.max(widget.size, floor);
    // The star the keys are on: the last given, or the first.
    final current = math.max(0, widget.value.ceil() - 1);
    return RawRating(
      value: widget.value,
      onChanged: widget.onChanged,
      itemCount: widget.itemCount,
      allowHalf: widget.allowHalf,
      readOnly: widget.readOnly,
      focusNode: _focus,
      semanticLabel:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).ratingLabel,
      layoutBuilder: (context, items) =>
          Row(mainAxisSize: MainAxisSize.min, children: items),
      itemBuilder: (context, item) {
        final keys =
            item.states.contains(WidgetState.focused) &&
            !widget.readOnly &&
            item.index == current;
        final look = RawStyleOf(
          [widget.style],
          {...item.states, if (!enabled) WidgetState.disabled},
        );
        // The star's slot as the style sizes it; a star a finger rates keeps
        // the touch floor round it however small it draws.
        final box = lacquerSizeOf(look, Size.square(slot));
        return SizedBox.fromSize(
          size: widget.readOnly
              ? box
              : Size(math.max(box.width, floor), math.max(box.height, floor)),
          child: LacquerSpringValue(
            value: keys ? 1 : 0,
            spring: LacquerMotion.of(context).focusSpring,
            spatial: false,
            builder: (context, focus, _) => CustomPaint(
              painter: _StarPainter(
                fill: item.fill,
                colors: c,
                edge: look.sideColor,
                given: look.backgroundColor,
                preview: item.isPreview,
                enabled: enabled,
                stroke: theme.stroke,
                // The star keeps its share of the slot the style sizes.
                size: widget.size * box.shortestSide / slot,
                focus: focus,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.fill,
    required this.colors,
    required this.preview,
    required this.enabled,
    required this.stroke,
    required this.size,
    required this.focus,
    required this.rtl,
    this.edge,
    this.given,
  });

  final double fill;
  final LacquerColors colors;
  final Color? edge;
  final Color? given;
  final bool preview;
  final bool enabled;
  final double stroke;
  final double size;
  final double focus;
  final bool rtl;

  Path _star(Offset centre, double r) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final d = i.isEven ? r : r * 0.45;
      final p = centre + Offset(d * math.cos(a), d * math.sin(a));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size box) {
    final c = colors;
    final centre = box.center(Offset(0, size * 0.04));
    final star = _star(centre, size / 2);
    final line = edge ?? (enabled ? c.metal : c.textDisabled);
    canvas.drawPath(
      star,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.miter,
    );
    final f = fill.clamp(0.0, 1.0);
    if (f > 0) {
      final bounds = star.getBounds();
      final w = bounds.width * f;
      canvas
        ..save()
        ..clipRect(
          rtl
              ? Rect.fromLTRB(bounds.right - w, 0, bounds.right, box.height)
              : Rect.fromLTRB(bounds.left, 0, bounds.left + w, box.height),
        );
      if (given case final flat?) {
        canvas.drawPath(
          star,
          Paint()
            ..color = preview ? flat.withValues(alpha: flat.a * 0.6) : flat,
        );
      } else if (!enabled) {
        canvas.drawPath(star, Paint()..color = c.textDisabled);
      } else {
        lacquerPaintBrass(canvas, star, c, t: preview ? 0.6 : 1);
      }
      canvas.restore();
    }
    if (focus > 0) {
      lacquerPaintEndLines(
        canvas,
        Rect.fromCenter(center: centre, width: size + 10, height: size * 0.7),
        c.accent,
        focus,
        inset: 0,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.colors != colors ||
      old.edge != edge ||
      old.given != given ||
      old.preview != preview ||
      old.enabled != enabled ||
      old.focus != focus ||
      old.rtl != rtl;
}

/// A colour picker: the hue's shades in a sunk well strung with brass,
/// channels for the hue (and the opacity), each thumb a disc of the colour
/// in a brass ring, and the colour itself on a plate with its hex code.
///
/// ```dart
/// LacquerColorPicker(value: const Color(0xFF7A1F2B), onChanged: setColor)
/// ```
class LacquerColorPicker extends StatefulWidget {
  /// A colour picker at [value].
  const LacquerColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the colour chosen.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can change.
  final bool showAlpha;

  /// Overrides: `side` the borders of the shade well and the tracks, `edge` the
  /// thumbs' brass ring at their states (hovered, focused, pressed),
  /// `foreground` and `textStyle` the hex text.
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; and `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final LacquerStyle? style;

  @override
  State<LacquerColorPicker> createState() => _LacquerColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'alpha'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _LacquerColorPickerState extends State<LacquerColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_changed);

  void _changed() {
    if (_controller.color != widget.value) widget.onChanged(_controller.color);
  }

  @override
  void didUpdateWidget(LacquerColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.color) {
      _controller.value = HSVColor.fromColor(widget.value);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  Widget _thumb(LacquerColors c, Set<WidgetState> states, Color fill) =>
      LacquerStateSprings(
        states: states,
        builder: (context, v, _) => Center(
          child: CustomPaint(
            size: const Size.square(26),
            painter: _SwatchThumbPainter(
              fill: fill,
              ring: RawStyleOf([widget.style], states).sideColor ?? c.metal,
              rim: c.ebony,
              v: v,
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([widget.style], const {});
    final rim =
        look.side ?? BorderSide(color: c.lineStrong, width: theme.stroke);
    return lacquerSized(
      look,
      RawColorPicker(
        controller: _controller,
        showAlpha: widget.showAlpha,
        areaHeight: 180,
        areaBuilder: (context, area) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: lacquerShape(
              theme,
              RawCorner.small,
              side: rim,
              corners: look.corners,
              shape: look.shape,
              borderRadius: look.borderRadius,
            ),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: lacquerShape(
                theme,
                RawCorner.small,
                corners: look.corners,
                shape: look.shape,
                borderRadius: look.borderRadius,
              ),
              textDirection: Directionality.of(context),
            ),
            child: CustomPaint(
              painter: _AreaPainter(area.color.hue),
              size: Size.infinite,
            ),
          ),
        ),
        areaThumbBuilder: (context, area) =>
            _thumb(c, area.states, area.color.toColor().withValues(alpha: 1)),
        trackBuilder: (context, channel, color) => Center(
          child: SizedBox(
            height: 12,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                shape: lacquerShape(
                  theme,
                  RawCorner.extraSmall,
                  side: rim,
                  corners: look.corners,
                  shape: look.shape,
                  borderRadius: look.borderRadius,
                ),
              ),
              child: CustomPaint(
                painter: _TrackPainter(channel, color),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        thumbBuilder: (context, states) =>
            _thumb(c, states, _controller.color.withValues(alpha: 1)),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, part) in parts.indexed) ...[
              if (i > 0) const SizedBox(height: LacquerSpacing.medium),
              part,
            ],
            const SizedBox(height: LacquerSpacing.medium),
            ValueListenableBuilder<HSVColor>(
              valueListenable: _controller,
              builder: (context, hsv, _) => Row(
                children: [
                  SizedBox.square(
                    dimension: 36,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: hsv.toColor(),
                        shape: lacquerShape(
                          theme,
                          RawCorner.extraSmall,
                          side: BorderSide(color: c.metal, width: theme.stroke),
                          corners: look.corners,
                          shape: look.shape,
                          borderRadius: look.borderRadius,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: LacquerSpacing.medium),
                  Text(
                    _controller.hex,
                    style: theme.textTheme.body
                        .copyWith(
                          color: look.foregroundColor ?? c.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        )
                        .merge(look.textStyle),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwatchThumbPainter extends CustomPainter {
  const _SwatchThumbPainter({
    required this.fill,
    required this.ring,
    required this.rim,
    required this.v,
  });

  final Color fill;
  final Color ring;
  final Color rim;
  final LacquerStateValues v;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset(0, v.press));
    final r = size.shortestSide / 2 * (1 + 0.06 * v.hover);
    canvas
      ..drawCircle(centre, r, Paint()..color = rim)
      ..drawCircle(centre, r - 1, Paint()..color = ring)
      ..drawCircle(centre, r - 4, Paint()..color = fill);
    // The keys' two lines, inlaid on the disc in whichever of ebony or
    // ivory reads on it.
    final ink = fill.computeLuminance() > 0.4
        ? const Color(0xFF14110E)
        : const Color(0xFFF6F1E7);
    lacquerPaintEndLines(
      canvas,
      Rect.fromCenter(center: centre, width: 10, height: 8),
      ink,
      v.focus,
      inset: 0,
      reach: 1,
    );
  }

  @override
  bool shouldRepaint(_SwatchThumbPainter old) =>
      old.fill != fill ||
      old.ring != ring ||
      old.rim != rim ||
      old.v.hover != v.hover ||
      old.v.press != v.press ||
      old.v.focus != v.focus;
}

class _AreaPainter extends CustomPainter {
  _AreaPainter(this.hue);

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFFFFFFF),
              HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
            ],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0xFF000000)],
          ).createShader(rect),
      );
  }

  @override
  bool shouldRepaint(_AreaPainter old) => old.hue != hue;
}

class _TrackPainter extends CustomPainter {
  _TrackPainter(this.channel, this.color);

  final RawColorChannel channel;
  final HSVColor color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colors = switch (channel) {
      RawColorChannel.hue => [
        for (var h = 0; h <= 360; h += 60)
          HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
      ],
      RawColorChannel.saturation => [
        color.withSaturation(0).withAlpha(1).toColor(),
        color.withSaturation(1).withAlpha(1).toColor(),
      ],
      RawColorChannel.brightness => [
        const Color(0xFF000000),
        color.withValue(1).withAlpha(1).toColor(),
      ],
      RawColorChannel.alpha => [
        color.withAlpha(0).toColor(),
        color.withAlpha(1).toColor(),
      ],
    };
    if (channel == RawColorChannel.alpha) {
      // A chequer under the opacity, so clear reads as clear.
      const s = 6.0;
      final paint = Paint()..color = const Color(0xFFCCCCCC);
      for (var x = 0.0; x < size.width; x += s) {
        for (var y = 0.0; y < size.height; y += s) {
          if (((x / s).floor() + (y / s).floor()).isEven) {
            canvas.drawRect(Rect.fromLTWH(x, y, s, s), paint);
          }
        }
      }
    }
    canvas.drawRect(
      rect,
      Paint()..shader = LinearGradient(colors: colors).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.channel != channel || old.color != color;
}
