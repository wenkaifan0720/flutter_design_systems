/// Keycap's calendar, its pickers for a date, a range of days and a time, and
/// its date and time fields.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'parts/backlight.dart';
import 'parts/named_ranges.dart';
import 'choices.dart';
import 'parts/small_key.dart';
import 'overlays.dart' show KeycapSheet, showKeycapSheet;
import 'select.dart';
import 'sliders.dart';
import 'fields.dart' show KeycapField;
import 'theme.dart';

// The ui_core types these parts' APIs take, through the look's barrel.
export 'package:ui_core/ui_core.dart'
    show
        RawCalendarController,
        RawCalendarMode,
        RawCalendarUnit,
        RawDateRange,
        RawNamedDateRange,
        RawTimeOfDay,
        RawTimeRange;

/// [date] as a picker shows it: short, with the year, and in the order of the
/// user's language.
String _dateLabel(RawWidgetsLocalizations words, DateTime date) {
  final monthDay = words.formatShortMonthDay(date);
  final full = words.formatFullDate(date);
  final separatedYear = '${words.listSeparator}${words.formatYear(date)}';
  if (words.dateFieldPattern.startsWith('M') || full.endsWith(separatedYear)) {
    return '$monthDay$separatedYear';
  }
  final monthYear = words.formatMonthYear(date);
  for (final month in [words.formatMonth(date), words.formatShortMonth(date)]) {
    if (month.isNotEmpty && monthYear.contains(month)) {
      return monthYear.replaceFirst(month, monthDay);
    }
  }
  return full;
}

// Whether the reader's language is English, where Keycap keeps its own
// words; another language takes ui_core's or Material's.
bool _english(BuildContext context) =>
    (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

/// Writes a date as Keycap's date pickers show it.
abstract final class KeycapFormat {
  /// [date] with its year, such as "Jan 4, 2026", or "4 Jan 2026" where the day
  /// comes first.
  ///
  /// ```dart
  /// Text('Started ${KeycapFormat.date(context, book.started)}')
  /// ```
  static String date(BuildContext context, DateTime date) =>
      _dateLabel(RawWidgetsLocalizations.of(context), date);
}

/// The smallest width and height of a day, which is large enough for a finger.
double _dayExtent(BuildContext context) =>
    RawTapTargets.of(context).touch.height;

/// The height of a day, which grows with the text size.
double _dayHeightOf(BuildContext context) {
  final theme = KeycapTheme.of(context);
  final painter = TextPainter(
    text: TextSpan(
      text: RawWidgetsLocalizations.of(context).formatDecimal(28),
      style: theme.textTheme.body,
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final floor = math.max(
    _dayExtent(context),
    RawTapTargets.of(context).sizeOn().height,
  );
  final height = math.max(floor, painter.height + 2 * KeycapSpacing.tight);
  painter.dispose();
  return height;
}

/// The name of a month, with the buttons for the month before and the one
/// after. Of several months, the first and the last have one button each.
Widget _header(
  BuildContext context,
  RawCalendarHeaderDetails header, {
  required int months,
}) {
  final place = header.index;
  return Padding(
    padding: const EdgeInsets.only(bottom: KeycapSpacing.small),
    child: Row(
      children: [
        // Months side by side share a pair of keys: back over the first, on
        // over the last. The others keep the room, so that each name is in
        // the middle, and it alone is the line that a list beside it stands on.
        IgnoreBaseline(
          child: Visibility(
            visible: place == 0,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: KeycapSmallKey(
              icon: keycapGlyph(context, RawGlyph.chevronStart),
              semanticLabel: header.previousLabel,
              onPressed: header.previous,
              side: 36,
            ),
          ),
        ),
        Expanded(child: Center(heightFactor: 1, child: _monthName(header))),
        IgnoreBaseline(
          child: Visibility(
            visible: place == months - 1,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: KeycapSmallKey(
              icon: keycapGlyph(context, RawGlyph.chevronEnd),
              semanticLabel: header.nextLabel,
              onPressed: header.next,
              side: 36,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The name over the days. A press shows the months of the year, and another the
/// years.
Widget _monthName(RawCalendarHeaderDetails header) => Builder(
  builder: (context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final name = Text(
      header.label,
      textAlign: TextAlign.center,
      style: theme.textTheme.label.copyWith(color: c.text),
    );
    final zoomOut = header.zoomOut;
    if (zoomOut == null) return name;
    return RawButton(
      onPressed: zoomOut,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => DecoratedBox(
        decoration: KeycapLitFloor(
          color: _floorOf(c, states),
          light: keycapFocusLight(c)
              .withValues(alpha: states.contains(WidgetState.focused) ? 1 : 0),
          borderRadius: BorderRadius.circular(
            theme.radius(RawCorner.extraSmall),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KeycapSpacing.small,
            ),
            child: Center(widthFactor: 1, heightFactor: 1, child: name),
          ),
        ),
      ),
    );
  },
);

// The small well that opens under a press. In dark mode a well is lighter than
// the case (the plastic's wall shade): a darker one vanished into it.
Color _floorOf(KeycapColors c, Set<WidgetState> states) {
  final down = c.brightness == Brightness.dark ? c.alpha.wall : c.wellPressed;
  return states.contains(WidgetState.pressed) &&
          !states.contains(WidgetState.disabled)
      ? down
      : down.withValues(alpha: 0);
}

/// The name of a weekday above its column.
Widget _weekday(BuildContext context, int weekday, String label) {
  final theme = KeycapTheme.of(context);
  final style = theme.textTheme.legend.copyWith(color: theme.colors.textMuted);
  return SizedBox(
    height: 28,
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1, softWrap: false, style: style),
      ),
    ),
  );
}

/// The number of a week beside it.
Widget _weekNumber(BuildContext context, int number, String label) {
  final theme = KeycapTheme.of(context);
  return Center(
    heightFactor: 1,
    child: Text(
      label,
      maxLines: 1,
      softWrap: false,
      style: theme.textTheme.legend.copyWith(
        color: theme.colors.textMuted,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}

// The number of [day], or the name of a month, a quarter or a year.
//
// At a large text size the figures shrink to keep 6 px inside their cell:
// where a month is narrow a day's touch target overhangs its seventh, and
// the figures still keep apart, so a row's days never run together.
Widget _figure(
  BuildContext context,
  RawCalendarDayDetails day,
  RawStyleOf layered,
  Color color,
) => Padding(
  padding:
      layered.padding(Directionality.of(context)) ??
      const EdgeInsets.symmetric(horizontal: 6),
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: RawCapCenter(
      child: Text(
        // The reader's digits: Arabic-Indic in Arabic, as the month is named.
        day.label,
        maxLines: 1,
        softWrap: false,
        style: KeycapTheme.of(context).textTheme.body
            .merge(layered.textStyle)
            .copyWith(
              color: color,
              fontWeight: day.isToday || day.isChosen
                  ? FontWeight.w600
                  : layered.textStyle?.fontWeight ?? FontWeight.w400,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
      ),
    ),
  ),
);

// The colour of the figures of [day] in the case.
Color _inkOf(
  KeycapColors c,
  RawCalendarDayDetails day,
  RawStyleOf layered, {
  bool isPressed = false,
}) => !day.enabled
    ? c.textDisabled
    // A neighbouring month's day takes a tap: its figure stands in a quiet
    // tone of its own ([KeycapColors.textOutsideMonth]).
    : !day.inMonth
    ? c.textOutsideMonth
    : isPressed
    ? c.textMuted
    : layered.foregroundColor ?? c.text;

// [child] with a line under it where [day] is today.
Widget _marked(BuildContext context, RawCalendarDayDetails day, Widget child) =>
    Stack(
      alignment: Alignment.center,
      children: [
        child,
        if (day.isToday && day.inMonth)
          Positioned(
            bottom: 5,
            child: SizedBox(
              width: 14,
              height: 2,
              child: ColoredBox(
                color: KeycapTheme.of(context).colors.accentText,
              ),
            ),
          ),
      ],
    );

// The legend of the key that a chosen week is, for its days.
class _WeekLegend extends InheritedWidget {
  const _WeekLegend({required this.color, required super.child});

  final Color color;

  @override
  bool updateShouldNotify(_WeekLegend old) => color != old.color;
}

/// A day of a week that is one button.
class _DayOfWeek extends StatelessWidget {
  const _DayOfWeek(this.day, this.states, this.style);

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.calendarStyle], states);
    final legend = context
        .dependOnInheritedWidgetOfExactType<_WeekLegend>()
        ?.color;
    return SizedBox(
      height: _dayHeightOf(context) - 2,
      child: legend != null
          ? Center(child: _figure(context, day, layered, legend))
          : _marked(
              context,
              day,
              _figure(
                context,
                day,
                layered,
                _inkOf(theme.colors, day, layered),
              ),
            ),
    );
  }
}

/// A day of a calendar, or a week with its [days], or a month, a quarter or a
/// year, which is as wide as its place. A chosen one is a key.
Widget _day(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states, [
  KeycapStyle? style,
  Widget? days,
]) {
  final theme = KeycapTheme.of(context);
  final c = theme.colors;
  final isDay = day.unit == RawCalendarUnit.day;
  final end = day.isChosen;
  final shown = {
    ...states.difference(const {WidgetState.selected}),
    if (end || isDay && states.contains(WidgetState.selected))
      WidgetState.selected,
  };
  final layered = RawStyleOf([style, theme.calendarStyle], shown);
  final pressed = states.contains(WidgetState.pressed);
  final focused = states.contains(WidgetState.focused);
  final previewEnd = day.inPreview && day.isPreviewEnd;
  final band = day.inMonth && (day.inRange || day.inPreview);
  final own = _dayHeightOf(context);
  // A day's mark at the style's size; the row grows to hold a larger one.
  final cap = isDay
      ? keycapControlSize(layered, Size.square(own - 2))
      : Size(double.infinity, days == null ? own + 2 : own - 2);
  final height = math.max(own, cap.height + 2);
  final side = cap.height;
  // The style's outline (its edge, depth and shadows on a chosen day's
  // key), the range band's ends rounded to match it.
  final outline = keycapStyledOutline(theme, layered, RawCorner.extraSmall);
  final direction = Directionality.of(context);
  final rtl = direction == TextDirection.rtl;
  // The well of a range of months ends with each row, as they are wide.
  final startCap =
      day.isRangeStart || !isDay && (days != null || day.isRowStart);
  final endCap =
      day.isRangeEnd || previewEnd || !isDay && (days != null || day.isRowEnd);
  final radius = outline == null
      ? theme.radius(RawCorner.extraSmall)
      : keycapRadii(outline, direction).topLeft.x;
  Widget mark;
  if (end && day.enabled) {
    var face = keycapKeyDecoration(
      theme,
      previewEnd && !day.isRangeStart ? KeycapKind.alpha : KeycapKind.accent,
      states,
      radius: radius,
    );
    final keyOutline = keycapWellStyle(layered);
    if (keyOutline != null) {
      face = RawStyleOf([
        keyOutline,
      ], states).on(face, theme.shapeScheme.corners, RawCorner.extraSmall);
    }
    if (layered.depth case final deep?) face = face.copyWith(depth: deep);
    if (layered.shadows case final cast?) face = face.copyWith(shadows: cast);
    final walls = keycapWalls(theme, side);
    mark = AnimatedKeycapCap(
      motion: layered.motion,
      decoration: face,
      walls: walls,
      seated: false,
      child: days == null
          ? Center(child: _figure(context, day, layered, face.legend))
          // The figures printed on the key stay under the names of their days.
          : LayoutBuilder(
              builder: (context, top) => OverflowBox(
                maxWidth: top.maxWidth + 2 * walls.side,
                child: _WeekLegend(color: face.legend, child: days),
              ),
            ),
    );
  } else {
    // Held, the day is a small well pressed into the case, as a row's
    // background darkens under the finger.
    mark = DecoratedBox(
      // The keyboard's focus: the floor lit under the day.
      decoration: KeycapLitFloor(
        color: _floorOf(c, states),
        light: keycapFocusLight(c).withValues(alpha: focused ? 1 : 0),
        borderRadius: BorderRadius.circular(radius),
        shape: outline,
      ),
      child:
          days ??
          _marked(
            context,
            day,
            _figure(
              context,
              day,
              layered,
              _inkOf(c, day, layered, isPressed: pressed),
            ),
          ),
    );
  }
  mark = SizedBox(width: cap.width, height: side, child: mark);
  return MouseRegion(
    cursor: day.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
    child: SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (band)
            Positioned.fill(
              top: 1,
              bottom: 1,
              child: CustomPaint(
                painter: _WellPainter(
                  color: day.inRange ? c.well : c.well.withValues(alpha: 0.6),
                  radius: radius,
                  left: rtl ? endCap : startCap,
                  right: rtl ? startCap : endCap,
                ),
              ),
            ),
          if (isDay)
            mark
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: days == null ? 1 : 0),
              child: mark,
            ),
        ],
      ),
    ),
  );
}

// A day's length of a range's well, round where the range ends. Its open sides
// are cut on whole pixels, so that a week's well is one piece.
class _WellPainter extends CustomPainter {
  const _WellPainter({
    required this.color,
    required this.radius,
    required this.left,
    required this.right,
  });

  final Color color;
  final double radius;

  // Whether the range ends on that side.
  final bool left, right;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size, doAntiAlias: false)
      ..drawRRect(
        RRect.fromLTRBR(
          left ? 0 : -radius,
          0,
          size.width + (right ? 0 : radius),
          size.height,
          Radius.circular(radius),
        ),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_WellPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.left != left ||
      old.right != right;
}

/// A calendar to choose days in, or with a [RawCalendarUnit] whole weeks, months,
/// quarters or years, as the [controller] says. The arrow keys move
/// between the days, and Page Up and Page Down between the months.
///
/// ```dart
/// KeycapCalendar(controller: RawCalendarController(firstDate: DateTime(2026), lastDate: DateTime(2030)))
/// ```
class KeycapCalendar extends StatelessWidget {
  /// A calendar with [controller].
  const KeycapCalendar({
    super.key,
    required this.controller,
    this.onChanged,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.maxTextScale = 2,
  });

  /// The most it grows with the user's text size, as a multiple; null has no
  /// limit.
  final double? maxTextScale;

  /// Holds the chosen days, the month and the limits. You create it and dispose
  /// it.
  final RawCalendarController controller;

  /// Called with the day that the user chose.
  final ValueChanged<DateTime>? onChanged;

  /// How many months show side by side. Where the [controller] chooses months,
  /// quarters or years they are pages of them.
  final int months;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside the months or in a
  /// row above them. They need a [controller] that chooses a range.
  final List<RawNamedDateRange> namedRanges;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [KeycapThemeData.calendarStyle].
  ///
  /// Also uses `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => namedRanges.isEmpty
      ? _months(context)
      : KeycapNamedRanges(
          controller: controller,
          ranges: namedRanges,
          months: months,
          width:
              months *
                  _columnsOf(controller.unit, showWeekNumbers) *
                  _dayExtent(context) +
              (months - 1) * KeycapSpacing.large,
          onChanged: (range) => onChanged?.call(range.end!),
          calendar: _months(context),
        );

  Widget _months(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: maxTextScale ?? double.infinity,
    child: Builder(
      builder: (context) => RawCalendarDatePicker(
        controller: controller,
        onChanged: onChanged,
        months: months,
        focusNode: focusNode,
        autofocus: autofocus,
        minDayWidth: _dayExtent(context),
        headerBuilder: (context, header) =>
            _header(context, header, months: months),
        weekdayBuilder: _weekday,
        firstWeekday: firstWeekday,
        showWeekNumbers: _columnsOf(controller.unit, showWeekNumbers) == 8,
        weekNumberBuilder: _weekNumber,
        weekBuilder: (context, week, states, days) =>
            _day(context, week, states, style, days),
        dayBuilder: (context, day, states) => switch (day.unit) {
          RawCalendarUnit.day => _day(context, day, states, style),
          RawCalendarUnit.week => _DayOfWeek(day, states, style),
          // Where the page is as high as that of the days, it keeps its own
          // height.
          _ => Center(
            heightFactor: 1,
            child: _day(context, day, states, style),
          ),
        },
        monthsBuilder: (context, grids) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, grid) in grids.indexed) ...[
              if (i > 0) const SizedBox(width: KeycapSpacing.large),
              Expanded(child: grid),
            ],
          ],
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

// How many columns a month has: one more with the numbers of the weeks.
int _columnsOf(RawCalendarUnit unit, bool? showWeekNumbers) => switch (unit) {
  RawCalendarUnit.day => showWeekNumbers ?? false ? 8 : 7,
  RawCalendarUnit.week => showWeekNumbers ?? true ? 8 : 7,
  _ => 7,
};

/// The button of a date or a time picker, which opens its panel.
class _PickerKey extends StatefulWidget {
  const _PickerKey({
    required this.text,
    this.lines = 1,
    required this.empty,
    required this.enabled,
    required this.error,
    required this.hasErrorWidget,
    required this.icon,
    required this.semanticLabel,
    required this.title,
    required this.semanticValue,
    required this.panel,
    required this.style,
    required this.well,
  });

  final String text;
  // How many lines [text] may take in a well; a key grows with its words.
  final int lines;
  final bool empty;
  final bool enabled;
  final bool error;
  final bool hasErrorWidget;
  final RawGlyph icon;
  // The key's own name, only when it has no field label: the KeycapField
  // round it names it with its label, read once.
  final String? semanticLabel;
  // The panel's name: the field's label, or [semanticLabel].
  final String? title;
  final String? semanticValue;
  final Widget Function(BuildContext context, VoidCallback close) panel;
  final KeycapStyle? style;
  // Whether it is drawn as a text field's well, not a key.
  final bool well;

  @override
  State<_PickerKey> createState() => _PickerKeyState();
}

/// The largest width of a month in a sheet on a phone.
const double _sheetMonthWidth = 400;

class _PickerKeyState extends State<_PickerKey> {
  bool _sheetOpen = false;

  // Below 600 wide the panel rises in a sheet, as Keycap's choices do on a
  // phone and as Material's pickers open full width there: an anchored
  // panel narrower than the field would stand over the labels round it.
  Future<void> _openSheet() async {
    setState(() => _sheetOpen = true);
    await showKeycapSheet<void>(
      context: context,
      semanticLabel: widget.title,
      builder: (context) {
        void close() => Navigator.of(context).pop();
        return KeycapSheet(
          title: widget.title == null ? null : Text(widget.title!),
          onClose: close,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _sheetMonthWidth),
              child: widget.panel(context, close),
            ),
          ),
        );
      },
    );
    if (mounted) setState(() => _sheetOpen = false);
  }

  // The day in a form's well, as a list's value is.
  Widget _well(Set<WidgetState> states, {required bool open}) =>
      KeycapChoiceWell(
        states: states,
        open: open,
        enabled: widget.enabled,
        wrong: widget.error || widget.hasErrorWidget,
        empty: widget.empty,
        style: widget.style,
        icon: widget.icon,
        iconSize: 20,
        lines: widget.empty ? 1 : widget.lines,
        child: Text(widget.text),
      );

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final empty = widget.empty;
    final enabled = widget.enabled;
    final error = widget.error;
    final icon = widget.icon;
    final semanticLabel = widget.semanticLabel;
    final style = widget.style;
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final h = KeycapMetrics.grown(
      context,
      theme.controlHeight,
      theme.textTheme.body,
    );
    Widget key({VoidCallback? onPressed, bool open = false}) {
      return RawButton(
        mouseCursor: keycapCursor([style, theme.selectStyle]),
        onPressed: onPressed,
        expanded: onPressed == null ? null : open,
        semanticLabel: semanticLabel,
        semanticValue: widget.semanticValue,
        excludeSemantics: true,
        isError: error || widget.hasErrorWidget,
        builder: (context, states, _) {
          if (widget.well) return _well(states, open: open);
          final layered = RawStyleOf(
            [style, theme.selectStyle],
            {...states, if (error || widget.hasErrorWidget) WidgetState.error},
          );
          final strength = keycapStrengthOf(theme, layered);
          var face = keycapKeyDecoration(
            theme,
            KeycapKind.alpha,
            states,
            strength: strength,
            ground: KeycapGroundScope.of(context),
          );
          if (open && !states.contains(WidgetState.pressed)) {
            face = face.copyWith(travel: keycapLatchTravel);
          }
          if (open) {
            face = face.copyWith(
              focus: keycapFocusLight(c).withValues(alpha: 0),
            );
          }
          // Wrong: the key's own plastic takes the danger tint.
          if (error && enabled) face = keycapWrongFace(face, c);
          face = layered.on(face, theme.shapeScheme.corners);
          final words = !enabled
              ? c.textDisabled
              : empty
              // The hint in its own quiet tone ([KeycapColors.hintOnKey]).
              ? c.hintOnKey
              : face.legend;
          // Less in a close density, or the words would make the key higher than
          // a field beside it.
          final room = math.max<double>(
            0,
            KeycapSpacing.tight + theme.density.heightDelta / 4,
          );
          final legend = strength == KeycapStrength.full
              ? theme.legend
              : KeycapLegendPlacement.centred;
          return RawTapTargetPadding(
            minSize: layered.tapTargetSize,
            child: ConstrainedBox(
              constraints: keycapConstraints(layered, minHeight: h),
              child: AnimatedKeycapCap(
                motion: layered.motion,
                decoration: face,
                walls: keycapWalls(theme, theme.controlHeight, strength),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      EdgeInsetsDirectional.only(
                        start:
                            KeycapSpacing.medium +
                            theme.density.paddingDelta / 2,
                        end: KeycapSpacing.medium,
                        top: legend == KeycapLegendPlacement.topStart
                            ? 0
                            : room,
                        bottom: legend == KeycapLegendPlacement.bottomStart
                            ? 0
                            : room,
                      ).add(keycapLegendPadding(theme, 0, strength)),
                  child: keycapLegendPlaced(
                    theme,
                    Row(
                      children: [
                        Expanded(
                          child: RawCapCenter(
                            child: Text(
                              text,
                              style: theme.textTheme.body
                                  .merge(layered.textStyle)
                                  .copyWith(color: words),
                            ),
                          ),
                        ),
                        const SizedBox(width: KeycapSpacing.small),
                        keycapGlyph(
                          context,
                          icon,
                          size: 18,
                          color: enabled ? c.textMuted : c.textDisabled,
                        ),
                      ],
                    ),
                    strength,
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    final Widget box = !enabled
        ? key()
        : MediaQuery.widthOf(context) < 600
        ? key(onPressed: _openSheet, open: _sheetOpen)
        : RawPopover(
            motion: RawMotion.spring(
              dampingRatio: KeycapTheme.of(context)
                  .motion
                  .panelSpring
                  .dampingRatio,
              stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
            ),
            closeMotion: keycapListCloses(context),
            semanticLabel: widget.title,
            // The calendar wants its whole month (two, side by side, for a
            // range on a desk) before it picks a side: low on a phone it
            // opens above the field rather than below in a sliver.
            placement: const RawPopoverPlacement(
              gap: KeycapSpacing.tight + 2,
              margin: KeycapSpacing.small,
              fit: RawPopoverFit.whole,
              matchAnchorWidth: false,
              maxWidth: 340,
            ),
            anchorBuilder: (context, anchor) =>
                key(onPressed: anchor.toggle, open: anchor.isOpen),
            overlayBuilder: (context, info) => KeycapMenuReveal(
              animation: info.animation,
              below: info.side != RawPopoverSide.above,
              child: KeycapMenuPanel(
                maxHeight: info.maxSize.height,
                child: Padding(
                  padding: const EdgeInsets.all(KeycapSpacing.small),
                  child: widget.panel(context, info.close),
                ),
              ),
            ),
          );
    return box;
  }
}

class _CalendarPanel extends StatefulWidget {
  const _CalendarPanel({
    required this.make,
    this.namedRanges = const [],
    required this.firstWeekday,
    required this.showWeekNumbers,
    required this.onChanged,
  });

  final List<RawNamedDateRange> namedRanges;
  final int? firstWeekday;
  final bool? showWeekNumbers;

  final RawCalendarController Function() make;
  final void Function(RawCalendarController controller) onChanged;

  @override
  State<_CalendarPanel> createState() => _CalendarPanelState();
}

class _CalendarPanelState extends State<_CalendarPanel> {
  late final RawCalendarController _controller = widget.make();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calendar = KeycapCalendar(
      controller: _controller,
      namedRanges: widget.namedRanges,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      autofocus: true,
      onChanged: (_) => widget.onChanged(_controller),
    );
    // A popover's month is seven days at the floor; a phone's sheet gives it
    // the sheet's width.
    return MediaQuery.widthOf(context) < 600
        ? calendar
        : SizedBox(
            width:
                _columnsOf(_controller.unit, widget.showWeekNumbers) *
                    _dayExtent(context) +
                (widget.namedRanges.isEmpty ? 0 : KeycapNamedRanges.room),
            child: calendar,
          );
  }
}

/// A button that shows a date and opens a calendar to choose it. In a form with
/// text fields, set [well], or use a [KeycapDateField].
///
/// ```dart
/// KeycapDatePicker(labelText: 'Remind me on', value: day, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (d) => setState(() => day = d))
/// ```
class KeycapDatePicker extends StatelessWidget {
  /// A date picker with [value].
  const KeycapDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.selectable,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.well = false,
    this.style,
  });

  /// The chosen day; null for none.
  final DateTime? value;

  /// Called with the chosen day; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Shown while no day is chosen; null uses a text in the user's language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// Whether a day can be chosen; null allows all. It gets the first day of a
  /// week, a month, a quarter or a year.
  final bool Function(DateTime day)? selectable;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether it looks like a text field and not like a button, for a form with
  /// text fields.
  final bool well;

  /// The style; it overrides [KeycapThemeData.selectStyle]. It is for the
  /// button.
  ///
  /// Also uses `mouseCursor`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => _dayField(
    context,
    value: value,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
    labelText: labelText,
    label: label,
    helper: helper,
    error: error,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    semanticLabel: semanticLabel,
    selectable: selectable,
    unit: unit,
    currentDate: currentDate,
    firstWeekday: firstWeekday,
    showWeekNumbers: showWeekNumbers,
    style: style,
    well: well,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null));
  }
}

/// A field that shows a date and opens a calendar to choose it.
///
/// ```dart
/// KeycapDateField(labelText: 'Due date', value: due, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (d) => setState(() => due = d))
/// ```
class KeycapDateField extends StatelessWidget {
  /// A field with [value].
  const KeycapDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.selectable,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.style,
  });

  /// The chosen day; null shows [hintText].
  final DateTime? value;

  /// Called with the chosen day; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Shown while no day is chosen; null uses a text in the user's language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// Whether a day can be chosen; null allows all. It gets the first day of a
  /// week, a month, a quarter or a year.
  final bool Function(DateTime day)? selectable;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. It is for the
  /// field.
  ///
  /// Doesn't use `overlayColor`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`. Also uses `mouseCursor` and `tapTargetSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => _dayField(
    context,
    value: value,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
    labelText: labelText,
    label: label,
    helper: helper,
    error: error,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    semanticLabel: semanticLabel,
    selectable: selectable,
    unit: unit,
    currentDate: currentDate,
    firstWeekday: firstWeekday,
    showWeekNumbers: showWeekNumbers,
    style: style,
    well: true,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>(
          'onChanged',
          onChanged,
          ifNull: 'disabled',
        ),
      );
  }
}

// A day picked from a month, as a key ([KeycapDatePicker]) or in a form's
// well ([KeycapDateField]).
Widget _dayField(
  BuildContext context, {
  required DateTime? value,
  required ValueChanged<DateTime>? onChanged,
  required DateTime firstDate,
  required DateTime lastDate,
  required String? labelText,
  required Widget? label,
  required Widget? helper,
  required Widget? error,
  required String? hintText,
  required String? helperText,
  required String? errorText,
  required String? semanticLabel,
  required bool Function(DateTime day)? selectable,
  required RawCalendarUnit unit,
  required DateTime? currentDate,
  required int? firstWeekday,
  required bool? showWeekNumbers,
  required KeycapStyle? style,
  required bool well,
}) {
  final enabled = onChanged != null;
  final chosen = value;
  final words = RawWidgetsLocalizations.of(context);
  // The name of a week, a month, a quarter or a year.
  final period = chosen == null || unit == RawCalendarUnit.day
      ? null
      : RawPeriodWords.of(context).dateLabel(
          chosen,
          unit: unit,
          firstWeekday: firstWeekday,
          numbersWeeks: showWeekNumbers ?? true,
        );
  return KeycapField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    label: label,
    helper: helper,
    error: error,
    enabled: enabled,
    child: _PickerKey(
      text: chosen == null
          ? hintText ??
                (_english(context) && unit == RawCalendarUnit.day
                    ? 'Choose a day'
                    : words.datePickerHelpText)
          : period ?? _dateLabel(words, chosen),
      empty: chosen == null,
      enabled: enabled,
      error: errorText != null || RawInputDecorator.isErrorOf(context),
      hasErrorWidget: error != null,
      icon: RawGlyph.calendar,
      semanticLabel: semanticLabel,
      title: semanticLabel ?? labelText ?? keycapTextOf(label),
      semanticValue: chosen == null
          ? null
          : period ?? words.formatFullDate(chosen),
      style: style,
      well: well,
      panel: (context, close) => _CalendarPanel(
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        make: () => RawCalendarController(
          unit: unit,
          firstDate: firstDate,
          lastDate: lastDate,
          selectedDate: chosen,
          selectable: selectable,
          currentDate: currentDate,
        ),
        onChanged: (controller) {
          final day = controller.selectedDate;
          if (day == null) return;
          close();
          onChanged?.call(day);
        },
      ),
    ),
  );
}

/// A field to type a date and a time in, with a button that opens a calendar.
/// There OK sets both, and Cancel or Escape keeps the old value.
///
/// ```dart
/// KeycapDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (next) => setState(() => callAt = next))
/// ```
class KeycapDateTimePicker extends StatelessWidget {
  /// A field with [value].
  const KeycapDateTimePicker({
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

  /// The date and time; null while something in it is missing.
  final DateTime? value;

  /// Called with the new date and time, or with null when something in it is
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
  final bool Function(DateTime day)? selectable;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. It is for the
  /// field. Uses only `backgroundColor`, `side`, `shape`, `borderRadius`,
  /// `corners` and `textStyle`.
  final KeycapStyle? style;

  String? get _title => labelText ?? semanticLabel;

  // The month, the time and Cancel and OK: one draft, set at once.
  Widget _panel(
    BuildContext context,
    VoidCallback close, {
    required bool isInSheet,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final c = KeycapTheme.of(context).colors;
    return RawDateTimePicker(
      initialValue: value,
      initialTime: initialTime,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      selectable: selectable,
      onCancel: close,
      onCommit: (when) {
        close();
        onChanged?.call(when);
      },
      builder: (context, picker) {
        final time = _segmentWell(
          context,
          style: style,
          enabled: true,
          error: false,
          trailing: keycapGlyph(
            context,
            RawGlyph.clock,
            size: 18,
            color: c.textMuted,
          ),
        );
        final column = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KeycapCalendar(controller: picker.calendar, autofocus: true),
            const SizedBox(height: KeycapSpacing.small),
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
            const SizedBox(height: KeycapSpacing.medium),
            _actions(
              KeycapButton(
                onPressed: picker.cancel,
                child: Text(words.cancelButtonLabel),
              ),
              KeycapButton.accent(
                onPressed: picker.commit,
                child: Text(words.okButtonLabel),
              ),
            ),
          ],
        );
        // A popover's month is seven days at the floor; a phone's sheet gives
        // it the sheet's width.
        return isInSheet
            ? column
            : SizedBox(width: 7 * _dayExtent(context) + 40, child: column);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final height = KeycapTheme.of(context).controlHeight;
    Widget field(VoidCallback? toggle, bool open) {
      final well = _segmentWell(
        context,
        style: style,
        enabled: enabled,
        error: errorText != null,
        trailingSide: (height - 32) / 2,
        trailing: RawOpener(
          isOpen: open,
          child: KeycapSmallKey(
            icon: keycapGlyph(context, RawGlyph.calendar, size: 18),
            semanticLabel: words.datePickerHelpText,
            toggled: toggle == null ? null : open,
            onPressed: toggle,
          ),
        ),
      );
      return RawDateTimeField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: _title,
        autofocus: autofocus,
        frameBuilder: well.frame,
        literalBuilder: well.literal,
        segmentBuilder: well.segment,
        // The time's line under the day's, where both do not fit.
        runSpacing: KeycapSpacing.tight,
        separatorBuilder: (context) =>
            const SizedBox(width: KeycapSpacing.small),
      );
    }

    return KeycapField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: _Opener(
        title: _title,
        isEnabled: enabled,
        field: field,
        panel: _panel,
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

// What opens a panel from a field: beside it, or in a sheet in a window under
// 600 wide, as Keycap's date picker does.
class _Opener extends StatefulWidget {
  const _Opener({
    required this.title,
    required this.isEnabled,
    required this.field,
    required this.panel,
  });

  final String? title;
  final bool isEnabled;
  final Widget Function(VoidCallback? toggle, bool isOpen) field;
  final Widget Function(
    BuildContext context,
    VoidCallback close, {
    required bool isInSheet,
  })
  panel;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  bool _isSheetOpen = false;

  Future<void> _openSheet() async {
    setState(() => _isSheetOpen = true);
    await showKeycapSheet<void>(
      context: context,
      semanticLabel: widget.title,
      builder: (context) {
        void close() => Navigator.of(context).pop();
        return KeycapSheet(
          title: widget.title == null ? null : Text(widget.title!),
          onClose: close,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _sheetMonthWidth),
              child: widget.panel(context, close, isInSheet: true),
            ),
          ),
        );
      },
    );
    if (mounted) setState(() => _isSheetOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isEnabled) return widget.field(null, false);
    if (MediaQuery.widthOf(context) < 600) {
      return widget.field(_openSheet, _isSheetOpen);
    }
    final spring = KeycapTheme.of(context).motion.panelSpring;
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      closeMotion: keycapListCloses(context),
      semanticLabel: widget.title,
      placement: const RawPopoverPlacement(
        gap: KeycapSpacing.tight + 2,
        margin: KeycapSpacing.small,
        fit: RawPopoverFit.whole,
        matchAnchorWidth: false,
        maxWidth: 360,
      ),
      anchorBuilder: (context, anchor) =>
          widget.field(anchor.toggle, anchor.isOpen),
      overlayBuilder: (context, info) => KeycapMenuReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: KeycapMenuPanel(
          maxHeight: info.maxSize.height,
          child: Padding(
            padding: const EdgeInsets.all(KeycapSpacing.small),
            child: widget.panel(context, info.close, isInSheet: false),
          ),
        ),
      ),
    );
  }
}

// The well a day and a time are typed in, as a text field's: cut into the
// case, as tall as a key, a band lit inside its edge while the keys are in
// it; the figure the keys are on is marked as selected text is. [trailing]
// sits at its end with equal room round it (a small key; the clock's glyph).
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_segmentWell(
  BuildContext context, {
  required KeycapStyle? style,
  required bool enabled,
  required bool error,
  required Widget trailing,
  double trailingSide = KeycapSpacing.medium,
}) {
  final theme = KeycapTheme.of(context);
  final c = theme.colors;
  final height = KeycapMetrics.grown(
    context,
    theme.controlHeight,
    theme.textTheme.body,
  );
  final pad = KeycapSpacing.medium + theme.density.paddingDelta / 2;
  final figures = theme.textTheme.body.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  return (
    frame: (context, states, segments) {
      final focused = enabled && states.contains(WidgetState.focused);
      // Its own error, a day out of range, or the error of a field round it.
      final wrong =
          error ||
          states.contains(WidgetState.error) ||
          RawInputDecorator.isErrorOf(context);
      final layered = RawStyleOf(
        [style, theme.textFieldStyle],
        {...states, if (wrong) WidgetState.error},
      );
      return MouseRegion(
        cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: KeycapWell(
            outlineStyle: layered,
            radius: BorderRadius.circular(theme.radius(RawCorner.small)),
            backgroundColor:
                layered.backgroundColor ??
                (enabled ? null : Color.lerp(c.well, c.background, 0.6)),
            borderColor: focused ? keycapFocusLight(c) : null,
            clip: false,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: pad - KeycapSpacing.tight,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: segments,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(end: trailingSide),
                  child: trailing,
                ),
              ],
            ),
          ),
        ),
      );
    },
    literal: (context, literal) =>
        Text(literal, style: figures.copyWith(color: c.textMuted)),
    segment: (context, segment) {
      final on = enabled && segment.states.contains(WidgetState.focused);
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Center(
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: on ? c.accent.top.withValues(alpha: 0.28) : null,
              borderRadius: BorderRadius.circular(
                theme.radius(RawCorner.extraSmall),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KeycapSpacing.tight,
                vertical: 2,
              ),
              child: Text(
                segment.text,
                style: figures.copyWith(
                  color: !enabled
                      ? c.textDisabled
                      : segment.isPlaceholder
                      ? c.textMuted
                      : c.text,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A button that shows a range of days and opens a calendar to choose it: first
/// the first day, then the last one. In a form with text fields, set [well].
///
/// ```dart
/// KeycapDateRangePicker(labelText: 'Show notes from', value: range, firstDate: DateTime(2025), lastDate: DateTime(2030), onChanged: (r) => setState(() => range = r))
/// ```
class KeycapDateRangePicker extends StatelessWidget {
  /// A date range picker with [value].
  const KeycapDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.well = false,
    this.style,
  });

  /// The chosen range; null for none.
  final RawDateRange? value;

  /// Called with the range when its last day is chosen; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Shown while no range is chosen; null uses a text in the user's language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days", beside the calendar or in
  /// a row above it.
  final List<RawNamedDateRange> namedRanges;

  /// Whether it looks like a text field and not like a button, for a form with
  /// text fields.
  final bool well;

  /// The style; it overrides [KeycapThemeData.selectStyle]. It is for the
  /// button.
  ///
  /// Also uses `mouseCursor`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final range = value;
    final end = range?.end;
    final words = RawWidgetsLocalizations.of(context);
    String rangeText(RawDateRange dates) {
      final last = dates.end;
      final start = last == null || dates.start.year == last.year
          ? words.formatShortMonthDay(dates.start)
          : _dateLabel(words, dates.start);
      return last == null
          ? start
          : rangeWords(context, start, _dateLabel(words, last));
    }

    // The names of the weeks, months, quarters or years.
    final periods = range == null || unit == RawCalendarUnit.day
        ? null
        : RawPeriodWords.of(context).rangeLabel(
            range,
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          );
    return KeycapField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      enabled: enabled,
      child: _PickerKey(
        text: range == null
            ? hintText ??
                  (_english(context)
                      ? 'Choose the days'
                      : Localizations.of<RawWidgetsLocalizations>(
                              context,
                              RawWidgetsLocalizations,
                            )?.dateRangePickerHelpText ??
                            'Choose the days')
            : periods ?? rangeText(range),
        lines: 4,
        empty: range == null,
        enabled: enabled,
        error: errorText != null || RawInputDecorator.isErrorOf(context),
        hasErrorWidget: error != null,
        icon: KeycapGlyph.dateRange,
        semanticLabel: semanticLabel,
        title: semanticLabel ?? labelText ?? keycapTextOf(label),
        semanticValue: range == null
            ? null
            : periods ??
                  (end == null
                      ? words.formatFullDate(range.start)
                      : words.chartRangeLabel(
                          words.formatFullDate(range.start),
                          words.formatFullDate(end),
                        )),
        style: style,
        well: well,
        panel: (context, close) => _CalendarPanel(
          namedRanges: namedRanges,
          firstWeekday: firstWeekday,
          showWeekNumbers: showWeekNumbers,
          make: () => RawCalendarController(
            unit: unit,
            firstDate: firstDate,
            lastDate: lastDate,
            mode: RawCalendarMode.range,
            selectedRange: range,
            currentDate: currentDate,
          ),
          onChanged: (controller) {
            final chosen = controller.selectedRange;
            if (chosen == null || !chosen.isComplete) return;
            close();
            onChanged?.call(chosen);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      );
  }
}

/// A button that shows a time and opens wheels to choose it: the hour, the
/// minute and, with a 12-hour clock, AM or PM. In a form with text fields, set
/// [well].
///
/// ```dart
/// KeycapTimePicker(labelText: 'Remind me at', value: const RawTimeOfDay(hour: 9, minute: 0), onChanged: (t) => setState(() => at = t))
/// ```
class KeycapTimePicker extends StatelessWidget {
  /// A time picker with [value].
  const KeycapTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.minuteStep = 5,
    this.well = false,
    this.style,
  }) : assert(60 % minuteStep == 0);

  /// The chosen time; null for none.
  final RawTimeOfDay? value;

  /// Called with the new time; null disables it.
  final ValueChanged<RawTimeOfDay>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Shown while no time is chosen; null uses a text in the user's language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// The minutes between two choices, such as 5.
  final int minuteStep;

  /// Whether it looks like a text field and not like a button, for a form with
  /// text fields.
  final bool well;

  /// The style; it overrides [KeycapThemeData.selectStyle]. It is for the
  /// button.
  ///
  /// Also uses `mouseCursor`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final t = value;
    final h24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final local = RawWidgetsLocalizations.of(context);
    String words(RawTimeOfDay v) => _clock(local, v, h24: h24);
    return KeycapField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      enabled: enabled,
      child: _PickerKey(
        text: t == null
            ? hintText ??
                  (_english(context)
                      ? 'Choose a time'
                      : local.timePickerDialHelpText)
            : words(t),
        empty: t == null,
        enabled: enabled,
        error: errorText != null || RawInputDecorator.isErrorOf(context),
        hasErrorWidget: error != null,
        icon: RawGlyph.clock,
        semanticLabel: semanticLabel,
        title: semanticLabel ?? labelText ?? keycapTextOf(label),
        semanticValue: t == null ? null : words(t),
        style: style,
        well: well,
        panel: (context, close) => _TimePanel(
          initial: t ?? const RawTimeOfDay(hour: 9, minute: 0),
          minuteStep: minuteStep,
          h24: h24,
          onSet: (v) {
            close();
            onChanged?.call(v);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

// [t]'s hour in the app's digits on the face the picker shows: the
// locale's 24-hour figure ("09", Arabic's "٠٩", Persian's "۹"), or the hour
// of the half day ("9", "٩"). The face is the platform's choice
// (MediaQuery's alwaysUse24HourFormat); formatHour alone follows the
// locale's clock, which is a 24-hour one in Persian.
String _hourFigure(
  RawWidgetsLocalizations words,
  RawTimeOfDay t, {
  required bool h24,
}) => h24
    ? words.formatHour(t, alwaysUse24HourFormat: true)
    : words.formatDecimal(t.hourOfPeriod);

// [t] as the key writes it: "09:05" on the 24-hour face, "9:05 AM" on the
// 12-hour one, in the app's digits and day-period words.
String _clock(
  RawWidgetsLocalizations words,
  RawTimeOfDay t, {
  required bool h24,
}) {
  final clock = '${_hourFigure(words, t, h24: h24)}:${words.formatMinute(t)}';
  if (h24) return clock;
  final half = t.isPm
      ? words.postMeridiemAbbreviation
      : words.anteMeridiemAbbreviation;
  return '$clock $half';
}

class _TimePanel extends StatefulWidget {
  const _TimePanel({
    required this.initial,
    required this.minuteStep,
    required this.h24,
    required this.onSet,
  });

  final RawTimeOfDay initial;
  final int minuteStep;
  final bool h24;
  final ValueChanged<RawTimeOfDay> onSet;

  @override
  State<_TimePanel> createState() => _TimePanelState();
}

class _TimePanelState extends State<_TimePanel> {
  late RawTimeOfDay _time = RawTimeOfDay(
    hour: widget.initial.hour,
    minute: widget.initial.minute ~/ widget.minuteStep * widget.minuteStep,
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    // A popover's wheels stand at their own width; a phone's sheet gives
    // them the sheet's width, as it gives the month.
    width: MediaQuery.widthOf(context) < 600 ? null : (widget.h24 ? 200 : 240),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KeycapSpacing.small,
      children: [
        _TimeWheels(
          value: _time,
          minuteStep: widget.minuteStep,
          h24: widget.h24,
          onChanged: (time) => setState(() => _time = time),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: keycapSocketReach(context)),
          child: KeycapButton.accent(
            onPressed: () => widget.onSet(_time),
            child: Text(RawWidgetsLocalizations.of(context).doneButtonLabel),
          ),
        ),
      ],
    ),
  );
}

// Hours and minutes turn on wheels; the half of the day is a pair of keys, one
// held down, as a keyboard's lock keys are.
class _TimeWheels extends StatelessWidget {
  const _TimeWheels({
    super.key,
    required this.value,
    required this.minuteStep,
    required this.h24,
    required this.onChanged,
  });

  final RawTimeOfDay value;
  final int minuteStep;
  final bool h24;
  final ValueChanged<RawTimeOfDay> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final step = minuteStep;
    final columns = <RawPickerColumn>[
      RawPickerColumn(
        itemCount: h24 ? 24 : 12,
        // Row i is hour i of the day, or of the half day (row 0 is 12).
        itemLabel: (i) =>
            _hourFigure(words, RawTimeOfDay(hour: i, minute: 0), h24: h24),
        semanticLabel: words.timePickerHourLabel,
        looping: true,
      ),
      RawPickerColumn(
        itemCount: 60 ~/ step,
        itemLabel: (i) =>
            words.formatMinute(RawTimeOfDay(hour: 0, minute: i * step)),
        semanticLabel: words.timePickerMinuteLabel,
        looping: true,
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KeycapSpacing.small,
      children: [
        // Hours stand before minutes, left to right, in either direction,
        // as Material's time picker keeps them and as the key above reads
        // them ("٩:٠٥"); the half day's keys keep the reading side.
        Directionality(
          textDirection: TextDirection.ltr,
          child: KeycapWheelPicker(
            columns: (_) => columns,
            selection: [
              if (h24) value.hour else value.hour % 12,
              value.minute ~/ step,
            ],
            separator: const Text(':'),
            onChanged: (s) => onChanged(
              RawTimeOfDay(
                hour: h24 ? s[0] : s[0] + (value.isPm ? 12 : 0),
                minute: s[1] * step,
              ),
            ),
          ),
        ),
        // The half day's two keys share the row equally, as the done key
        // takes the row under them. Their sockets end where the wheels' well
        // does.
        if (!h24)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: keycapSocketReach(context),
            ),
            child: KeycapSegmentedButton<bool>(
              semanticLabel: words.timeFieldDayPeriodLabel,
              expand: true,
              segments: [
                KeycapSegment(
                  value: false,
                  label: Text(words.anteMeridiemAbbreviation),
                ),
                KeycapSegment(
                  value: true,
                  label: Text(words.postMeridiemAbbreviation),
                ),
              ],
              selected: {value.isPm},
              onSelectionChanged: (s) => onChanged(
                RawTimeOfDay(
                  hour: value.hour % 12 + (s.first ? 12 : 0),
                  minute: value.minute,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A field to type a start and an end into, such as opening hours, with a button
/// that opens wheels for both. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// KeycapTimeRangePicker(labelText: 'Doors', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
class KeycapTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const KeycapTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.minuteStep = 5,
    this.alwaysUse24HourFormat,
    this.style,
  }) : assert(minuteStep > 0 && 60 % minuteStep == 0);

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

  /// A label of your own, instead of [labelText].
  final Widget? label;

  /// A help text of your own, instead of [helperText].
  final Widget? helper;

  /// An error of your own, instead of [errorText].
  final Widget? error;

  /// The step between minutes on the wheels.
  final int minuteStep;

  /// Whether times have 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// The style; it overrides [KeycapThemeData.textFieldStyle]. It is for the field. See [KeycapDateTimePicker.style].
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    final errorText =
        this.errorText ?? (isWrong ? periods.sameTimesLabel : null);
    Widget field(VoidCallback? toggle, bool isOpen) {
      final well = _segmentWell(
        context,
        style: style,
        enabled: enabled,
        error: errorText != null || error != null,
        trailingSide: (theme.controlHeight - 32) / 2,
        trailing: RawOpener(
          isOpen: isOpen,
          child: KeycapSmallKey(
            icon: keycapGlyph(context, RawGlyph.clock, size: 18),
            semanticLabel: words.timePickerDialHelpText,
            toggled: toggle == null ? null : isOpen,
            onPressed: toggle,
          ),
        ),
      );
      return RawTimeRangeField(
        value: range,
        onChanged: change,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: labelText ?? keycapTextOf(label),
        frameBuilder: (context, states, times) => well.frame(
          context,
          states,
          // On one line, or under one another where that is too long.
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: KeycapSpacing.small,
            children: [
              times,
              if (range != null && !isWrong)
                // A screen reader hears it with the range.
                ExcludeSemantics(
                  child: Padding(
                    // Where the figures begin, on a line of its own.
                    padding: const EdgeInsets.symmetric(
                      horizontal: KeycapSpacing.tight,
                      vertical: KeycapSpacing.small,
                    ),
                    child: Text(
                      [
                        periods.durationLabel(range.duration),
                        if (range.endsNextDay) periods.nextDayLabel,
                      ].join(' · '),
                      style: theme.textTheme.secondary.copyWith(
                        color: enabled ? c.textMuted : c.textDisabled,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        separatorBuilder: (context) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.tight),
          child: well.literal(context, '–'),
        ),
        literalBuilder: well.literal,
        segmentBuilder: well.segment,
      );
    }

    return KeycapField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      child: _Opener(
        title: labelText ?? keycapTextOf(label),
        isEnabled: enabled,
        field: field,
        panel: (context, close, {required isInSheet}) {
          final wheels = _TimeRangeWheels(
            value: range,
            h24:
                alwaysUse24HourFormat ??
                MediaQuery.alwaysUse24HourFormatOf(context),
            minuteStep: minuteStep,
            onCancel: close,
            onCommit: (next) {
              close();
              change?.call(next);
            },
          );
          return isInSheet ? wheels : SizedBox(width: 300, child: wheels);
        },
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 5))
      ..add(
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

// What a time range picker opens: one set of wheels for the start and the end.
// They change a draft until OK.
class _TimeRangeWheels extends StatefulWidget {
  const _TimeRangeWheels({
    required this.value,
    required this.h24,
    required this.minuteStep,
    required this.onCancel,
    required this.onCommit,
  });

  final RawTimeRange? value;
  final bool h24;
  final int minuteStep;
  final VoidCallback onCancel;
  final ValueChanged<RawTimeRange> onCommit;

  @override
  State<_TimeRangeWheels> createState() => _TimeRangeWheelsState();
}

class _TimeRangeWheelsState extends State<_TimeRangeWheels> {
  late RawTimeRange _draft;
  bool _isEnd = false;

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

  void _setTime(RawTimeOfDay time) => setState(
    () => _draft = _isEnd
        ? RawTimeRange(_draft.start, time)
        : RawTimeRange(time, _draft.end),
  );

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    String named(String name, RawTimeOfDay time) =>
        '$name ${words.formatTimeOfDay(time, alwaysUse24HourFormat: widget.h24)}';
    final commit = _draft.isEmpty ? null : () => widget.onCommit(_draft);
    return CallbackShortcuts(
      bindings: {
        if (commit != null) ...{
          // Not as it repeats: Enter may still be down from opening the wheels.
          const SingleActivator(
            LogicalKeyboardKey.enter,
            includeRepeats: false,
          ): commit,
          const SingleActivator(
            LogicalKeyboardKey.numpadEnter,
            includeRepeats: false,
          ): commit,
        },
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KeycapSpacing.small,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: keycapSocketReach(context),
            ),
            child: KeycapSegmentedButton<bool>(
              expand: true,
              segments: [
                KeycapSegment(
                  value: false,
                  label: Text(named(periods.startTimeLabel, _draft.start)),
                ),
                KeycapSegment(
                  value: true,
                  label: Text(named(periods.endTimeLabel, _draft.end)),
                ),
              ],
              selected: {_isEnd},
              onSelectionChanged: (isEnd) =>
                  setState(() => _isEnd = isEnd.single),
            ),
          ),
          _TimeWheels(
            key: ValueKey(_isEnd),
            value: _isEnd ? _draft.end : _draft.start,
            minuteStep: widget.minuteStep,
            h24: widget.h24,
            onChanged: _setTime,
          ),
          _actions(
            KeycapButton(
              onPressed: widget.onCancel,
              child: Text(words.cancelButtonLabel),
            ),
            KeycapButton.accent(
              onPressed: commit,
              child: Text(words.okButtonLabel),
            ),
          ),
        ],
      ),
    );
  }
}

// The two keys at a panel's foot.
Widget _actions(Widget cancel, Widget commit) => KeycapKeyLine(
  keys: [cancel, commit],
  child: Wrap(
    alignment: WrapAlignment.end,
    spacing: KeycapSpacing.small,
    runSpacing: KeycapSpacing.small,
    children: [cancel, commit],
  ),
);
