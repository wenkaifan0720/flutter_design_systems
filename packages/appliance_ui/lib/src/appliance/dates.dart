/// [ApplianceCalendar], [ApplianceDatePicker], [ApplianceDateField],
/// [ApplianceDateRangePicker] and [ApplianceTimePicker].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart';
import 'finish.dart';
import 'localizations.dart';
import 'material.dart';
import 'overlays.dart' show ApplianceSheet, showApplianceSheet;
import 'select.dart';
import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'shared/field_frame.dart';
import 'shared/glyphs.dart';
import 'shared/named_ranges.dart';
import 'shared/slot.dart';
import 'shared/window.dart';
import 'text_field.dart' show ApplianceFieldLabel;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawNamedDateRange;

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart'
    show
        RawCalendarController,
        RawCalendarMode,
        RawCalendarUnit,
        RawDateRange,
        RawTimeRange;

// Keep ui_core’s compact month and day, and the year in the same position
// and with the same punctuation as the reader’s named date.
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
  // A host can supply its own date wording with a different month form.
  return full;
}

/// Writes a day as [ApplianceDatePicker] does, so that a page has one format
/// for dates.
abstract final class ApplianceFormat {
  /// The day, month and year in the user's language: "Nov 23, 2026" in American
  /// English and "23 Nov 2026" in British English.
  ///
  /// ```dart
  /// Text(ApplianceFormat.date(context, DateTime(2026, 11, 23)))
  /// ```
  static String date(BuildContext context, DateTime day) =>
      _dateLabel(RawWidgetsLocalizations.of(context), day);
}

/// The height of a day at the normal text size.
const double _dayHeight = 44;

/// The height of a day, which grows with the text size.
double _dayHeightOf(BuildContext context) {
  final theme = ApplianceTheme.of(context);
  final painter = TextPainter(
    text: TextSpan(
      text: RawWidgetsLocalizations.of(context).formatDecimal(28),
      style: theme.textTheme.body,
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final height = math.max(
    math.max(_dayHeight, RawTapTargets.of(context).sizeOn().height),
    painter.height + 2 * ApplianceSpacing.tight + 2 * ApplianceSpacing.hair,
  );
  painter.dispose();
  return height;
}

/// An arrow to the start with [back], or else to the end.
class _Chevron extends StatelessWidget {
  const _Chevron({required this.color, this.back = false});

  final Color color;
  final bool back;

  @override
  Widget build(BuildContext context) {
    return applianceGlyph(
      context,
      back ? RawGlyph.chevronStart : RawGlyph.chevronEnd,
      size: 16,
      color: color,
    );
  }
}

/// A small button with an icon, as for the next month.
class _SmallKey extends StatelessWidget {
  const _SmallKey({
    required this.semanticLabel,
    required this.onPressed,
    required this.glyph,
    this.size = 32,
    this.style,
  });

  final String semanticLabel;
  final VoidCallback? onPressed;
  final Widget Function(Color ink) glyph;
  final double size;

  // The part's style: its `tapTargetSize` raises the key's target.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      builder: (context, states, _) {
        final face = RawStyleOf([theme.iconButtonStyle], states).on(
          applianceKeyDecoration(
            theme.colors,
            down: states.contains(WidgetState.pressed),
            disabled: onPressed == null,
            focused: states.contains(WidgetState.focused),
            radius: theme.radiusSmallKey,
          ),
        );
        return applianceTapTarget(
          context,
          RawStyleOf([style, theme.calendarStyle], states),
          child: SizedBox.square(
            dimension: size,
            child: AnimatedApplianceSurface(
              decoration: face,
              child: Center(child: glyph(face.foreground)),
            ),
          ),
        );
      },
    );
  }
}

/// The name over the days. A press shows the months of the year, and another the
/// years.
class _NameKey extends StatelessWidget {
  const _NameKey(this.header);

  final RawCalendarHeaderDetails header;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final name = Text(
      header.label,
      textAlign: TextAlign.center,
      style: theme.textTheme.label.copyWith(color: c.text),
    );
    final zoomOut = header.zoomOut;
    if (zoomOut == null) return name;
    return Center(
      heightFactor: 1,
      child: RawButton(
        onPressed: zoomOut,
        builder: (context, states, _) => AnimatedApplianceSurface(
          decoration: _keyFace(context, states, ink: c.text),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ApplianceSpacing.small,
              vertical: ApplianceSpacing.tight,
            ),
            child: name,
          ),
        ),
      ),
    );
  }
}

/// The surface of a key that is flat on the panel until it is pressed, with [ink] on
/// it.
ApplianceSurfaceDecoration _keyFace(
  BuildContext context,
  Set<WidgetState> states, {
  required Color ink,
}) {
  final theme = ApplianceTheme.of(context);
  final c = theme.colors;
  final focused = states.contains(WidgetState.focused);
  return states.contains(WidgetState.pressed)
      ? applianceKeyDecoration(
          c,
          down: true,
          focused: focused,
          radius: theme.radiusSmallKey,
        )
      : ApplianceSurfaceDecoration(
          top: c.keyTop.withValues(alpha: 0),
          bottom: c.keyBottom.withValues(alpha: 0),
          lift: 0,
          radius: BorderRadius.circular(theme.radiusSmallKey),
          foreground: ink,
          focus: focused ? c.focus : c.focus.withValues(alpha: 0),
        );
}

/// The name of a month, with buttons for the one before and the one after.
Widget _header(
  BuildContext context,
  RawCalendarHeaderDetails header, {
  required int months,
  ApplianceStyle? style,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: ApplianceSpacing.small),
    child: Row(
      children: [
        // Months side by side share a pair of keys: back over the first, on
        // over the last. The others keep the room, so that each name is in
        // the middle.
        Visibility(
          visible: header.index == 0,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: _SmallKey(
            style: style,
            semanticLabel: header.previousLabel,
            onPressed: header.previous,
            glyph: (ink) => _Chevron(color: ink, back: true),
          ),
        ),
        Expanded(child: _NameKey(header)),
        Visibility(
          visible: header.index == months - 1,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: _SmallKey(
            style: style,
            semanticLabel: header.nextLabel,
            onPressed: header.next,
            glyph: (ink) => _Chevron(color: ink),
          ),
        ),
      ],
    ),
  );
}

/// The name of a weekday above its column.
Widget _weekday(BuildContext context, int weekday, String label) {
  final theme = ApplianceTheme.of(context);
  final style = theme.textTheme.legend.copyWith(color: theme.colors.textMuted);
  final painter = TextPainter(
    text: TextSpan(text: label, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final height = math.max(28.0, painter.height + 2 * ApplianceSpacing.hair);
  painter.dispose();
  // Grown with the text, an initial wider than its column is scaled down to
  // fit it rather than run into its neighbour.
  return SizedBox(
    height: height,
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        // Visible: the legend's tracking runs past its last letter, where
        // nothing is drawn to cut.
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          style: style,
        ),
      ),
    ),
  );
}

/// The key of a day, a week, a month, a quarter or a year in its [states]. A
/// chosen one is in the accent colour, and those between the ends of a range are
/// on a band. [days] are those of a week.
Widget _key(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states, {
  ApplianceStyle? style,
  Widget? days,
}) {
  final theme = ApplianceTheme.of(context);
  final c = theme.colors;
  final radius = theme.radiusSmallKey;
  final previewEnd = day.inPreview && day.isPreviewEnd;
  final face = !day.enabled
      ? ApplianceSurfaceDecoration(
          top: c.keyTop.withValues(alpha: 0),
          bottom: c.keyBottom.withValues(alpha: 0),
          lift: 0,
          radius: BorderRadius.circular(radius),
          foreground: c.textDisabled,
          focus: c.focus.withValues(alpha: 0),
        )
      : day.isChosen
      ? applianceKeyDecoration(
          c,
          filled: true,
          down: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          radius: radius,
        )
      : _keyFace(context, states, ink: day.inMonth ? c.text : c.textQuiet);
  final isWeek = days != null;
  final startCap = day.isRangeStart || isWeek;
  final endCap = day.isRangeEnd || previewEnd || isWeek;
  final rtl = Directionality.of(context) == TextDirection.rtl;
  final height = _dayHeightOf(context);
  return MouseRegion(
    cursor: day.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
    child: SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isWeek
              ? !day.isChosen && (day.inRange || day.inPreview)
              : day.inMonth && (day.inRange || day.inPreview))
            Positioned.fill(
              top: ApplianceSpacing.tight,
              bottom: ApplianceSpacing.tight,
              child: CustomPaint(
                painter: _TroughPainter(
                  color: day.inRange
                      ? c.trough
                      : c.trough.withValues(alpha: 0.6),
                  radius: radius,
                  left: rtl ? endCap : startCap,
                  right: rtl ? startCap : endCap,
                ),
              ),
            ),
          // The key of a day is square while its column allows, and keeps its
          // height in a narrower column, its figures scaled down to fit its
          // width.
          _DayKey(
            side: height - 2 * ApplianceSpacing.tight,
            isLong: day.unit != RawCalendarUnit.day,
            child: AnimatedApplianceSurface(
              decoration: _layered(
                context,
                day,
                states,
                style,
              ).on(face, colors: c),
              child: isWeek
                  ? const SizedBox.expand()
                  : _figure(context, day, states, style, face.foreground),
            ),
          ),
          ?days,
        ],
      ),
    ),
  );
}

RawStyleOf _layered(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
  ApplianceStyle? style,
) => RawStyleOf(
  [style, ApplianceTheme.of(context).calendarStyle],
  {...states, if (!day.enabled) WidgetState.disabled},
);

/// The number or the name of [day] in [ink]. Today has a small light.
Widget _figure(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
  ApplianceStyle? style,
  Color ink,
) {
  final theme = ApplianceTheme.of(context);
  final c = theme.colors;
  return Stack(
    alignment: Alignment.center,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: ApplianceSpacing.hair),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: RawCapCenter(
            capHeightFactor: theme.capHeightFactor,
            child: Text(
              day.label,
              maxLines: 1,
              softWrap: false,
              style: _layered(context, day, states, style).text(
                theme.textTheme.body.copyWith(
                  color: ink,
                  fontWeight: day.isToday || day.isChosen
                      ? FontWeight.w600
                      : FontWeight.w400,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
      if (day.isToday && day.inMonth)
        Positioned(
          bottom: 3,
          child: ApplianceLamp(
            lit: true,
            size: 4,
            color: day.isChosen ? c.onSignal : c.signal,
          ),
        ),
    ],
  );
}

/// A day where whole weeks are chosen, on the key of its week.
Widget _dayOfWeek(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
  ApplianceStyle? style,
) {
  final c = ApplianceTheme.of(context).colors;
  final height = _dayHeightOf(context);
  return SizedBox(
    height: height,
    child: Center(
      child: SizedBox(
        height: height - 2 * ApplianceSpacing.tight,
        child: _figure(
          context,
          day,
          states,
          style,
          !day.enabled
              ? c.textDisabled
              : day.isChosen
              ? c.onSignal
              : day.inMonth
              ? c.text
              : c.textQuiet,
        ),
      ),
    ),
  );
}

/// The number of a week beside its days.
Widget _weekNumber(BuildContext context, int number, String label) {
  final theme = ApplianceTheme.of(context);
  return Center(
    heightFactor: 1,
    child: Text(
      label,
      maxLines: 1,
      style: theme.textTheme.legend.copyWith(
        color: theme.colors.textQuiet,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}

// A day's length of a range's trough, round where the range ends. Its open
// sides are cut on whole pixels, so that a week's trough is one piece.
class _TroughPainter extends CustomPainter {
  const _TroughPainter({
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
  bool shouldRepaint(_TroughPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.left != left ||
      old.right != right;
}

// A day's key: square while its column allows; in a narrower column it
// keeps its height and takes the column's width.
class _DayKey extends StatelessWidget {
  const _DayKey({required this.side, required this.child, this.isLong = false});

  final double side;

  // Whether it fills its column, as a month does.
  final bool isLong;
  final Widget child;

  @override
  Widget build(BuildContext context) => isLong
      ? Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ApplianceSpacing.hair,
          ),
          child: SizedBox(width: double.infinity, height: side, child: child),
        )
      : LayoutBuilder(
          builder: (context, box) => SizedBox(
            width: math.min(side, box.maxWidth),
            height: side,
            child: child,
          ),
        );
}

// How many columns a month of [unit] has: a day's each, and one for the numbers
// of the weeks.
int _columnsOf(RawCalendarUnit unit, bool? showWeekNumbers) =>
    switch (unit) {
      RawCalendarUnit.day => showWeekNumbers ?? false,
      RawCalendarUnit.week => showWeekNumbers ?? true,
      _ => false,
    }
    ? 8
    : 7;

/// A calendar with the days of a month. The arrow keys move between the days,
/// Page Up and Page Down between the months, and Enter or Space chooses a day.
///
/// A [controller] sets the month and what can be chosen: one day, several or a
/// range, and whole weeks, months, quarters or years with its
/// [RawCalendarController.unit]. Without one, one day from 1900 to 2100 can be
/// chosen, and [onChanged] tells which.
///
/// ```dart
/// ApplianceCalendar(onChanged: (day) {})
/// ```
class ApplianceCalendar extends StatefulWidget {
  /// A calendar for [controller], or for one day without it.
  const ApplianceCalendar({
    super.key,
    this.controller,
    this.onChanged,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The month and the chosen days. You create it and dispose it; null creates
  /// one.
  final RawCalendarController? controller;

  /// Called with the day the user chose, after [controller] has it.
  final ValueChanged<DateTime>? onChanged;

  /// How many months stand side by side.
  final int months;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges with a name, as "Last 7 days", to choose beside or above the
  /// months; none by default. They need a [controller] for a range.
  final List<RawNamedDateRange> namedRanges;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether the days take the focus when it first appears.
  final bool autofocus;

  /// The style of a day, over [ApplianceThemeData.calendarStyle].
  ///
  /// Doesn't use `padding`, `minimumSize`, `maximumSize` and `fixedSize`. Also
  /// uses `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceCalendar> createState() => _ApplianceCalendarState();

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

class _ApplianceCalendarState extends State<ApplianceCalendar> {
  // The calendar's own controller, while none is handed in.
  RawCalendarController? _own;

  RawCalendarController _make() => RawCalendarController(
    firstDate: DateTime(1900),
    lastDate: DateTime(2100, 12, 31),
  );

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _own = _make();
  }

  @override
  void didUpdateWidget(ApplianceCalendar old) {
    super.didUpdateWidget(old);
    if (widget.controller == null && _own == null) {
      _own = _make();
    } else if (widget.controller != null && _own != null) {
      _own!.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  // The days grow with the text up to 2x, as Material's calendar's do, and
  // their keys with them.
  @override
  Widget build(BuildContext context) {
    final calendar = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: Builder(builder: _month),
    );
    final months = widget.months;
    return widget.namedRanges.isEmpty
        ? calendar
        : ApplianceNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: months,
            width:
                months *
                    _columnsOf(_controller.unit, widget.showWeekNumbers) *
                    40 +
                (months - 1) * ApplianceSpacing.large,
            onChanged: (range) => widget.onChanged?.call(range.end!),
            calendar: calendar,
          );
  }

  RawCalendarController get _controller => widget.controller ?? _own!;

  Widget _month(BuildContext context) {
    final style = widget.style;
    return RawCalendarDatePicker(
      controller: _controller,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers:
          _columnsOf(_controller.unit, widget.showWeekNumbers) == 8,
      onChanged: widget.onChanged,
      months: widget.months,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      minDayWidth: _dayHeight,
      headerBuilder: (context, header) =>
          _header(context, header, months: widget.months, style: style),
      weekdayBuilder: _weekday,
      weekNumberBuilder: _weekNumber,
      weekBuilder: (context, week, states, days) =>
          _key(context, week, states, style: style, days: days),
      dayBuilder: (context, day, states) => switch (day.unit) {
        RawCalendarUnit.day => _key(context, day, states, style: style),
        RawCalendarUnit.week => _dayOfWeek(context, day, states, style),
        // Where the page is as high as that of the days, it keeps its own height.
        _ => Center(
          heightFactor: 1,
          child: _key(context, day, states, style: style),
        ),
      },
      monthsBuilder: (context, grids) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, grid) in grids.indexed) ...[
            if (i > 0) const SizedBox(width: ApplianceSpacing.large),
            Expanded(child: grid),
          ],
        ],
      ),
    );
  }
}

/// A button that opens a calendar, for the date pickers.
class _PickerKey extends StatefulWidget {
  const _PickerKey({
    required this.text,
    required this.empty,
    required this.enabled,
    required this.error,
    required this.semanticLabel,
    required this.semanticValue,
    required this.plate,
    required this.style,
    this.labelText,
    this.label,
    this.sheetTitle,
    this.textWidget,
    this.focusNode,
    this.well = false,
  });

  /// The label above the button. The calendar doesn't cover it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// The title over the calendar in a sheet on a phone; null asks for a date.
  final String? sheetTitle;

  /// A widget in place of [text], as a hint.
  final Widget? textWidget;

  final String text;
  final bool empty;
  final bool enabled;
  final bool error;
  final String? semanticLabel;
  final String? semanticValue;
  final Widget Function(BuildContext context, VoidCallback close) plate;
  final ApplianceStyle? style;
  final FocusNode? focusNode;

  /// Whether it looks as a text field instead of a button.
  final bool well;

  @override
  State<_PickerKey> createState() => _PickerKeyState();
}

/// The largest width of a month in a sheet on a phone.
const double _sheetMonthWidth = 400;

class _PickerKeyState extends State<_PickerKey> {
  bool _sheetOpen = false;

  // Below 600 wide the calendar rises in a sheet, as Material's pickers
  // open full width on a phone: a plate narrower than the field would
  // stand over the labels round it.
  Future<void> _openSheet() async {
    setState(() => _sheetOpen = true);
    await showApplianceSheet<void>(
      context: context,
      semanticLabel: widget.semanticLabel ?? widget.labelText,
      builder: (context) {
        void close() => Navigator.of(context).pop();
        return ApplianceSheet(
          // As Material titles its date picker: Select date, in the app's
          // language.
          title: Text(
            widget.sheetTitle ??
                RawWidgetsLocalizations.of(context).datePickerHelpText,
          ),
          onClose: close,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _sheetMonthWidth),
              child: widget.plate(context, close),
            ),
          ),
        );
      },
    );
    if (mounted) setState(() => _sheetOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final empty = widget.empty;
    final enabled = widget.enabled;
    final error = widget.error;
    final semanticLabel = widget.semanticLabel;
    final semanticValue = widget.semanticValue;
    final plate = widget.plate;
    final style = widget.style;
    final labelText = widget.labelText;
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    Widget face({VoidCallback? onPressed, bool? expanded}) {
      final open = expanded ?? false;
      return RawButton(
        onPressed: onPressed,
        focusNode: widget.focusNode,
        expanded: expanded,
        // In error, the key says it is invalid.
        isError: error,
        // The field names the key; the label names the plate it opens.
        semanticValue: semanticValue,
        excludeSemantics: true,
        builder: (context, states, _) {
          final layered = RawStyleOf(
            [style, widget.well ? theme.textFieldStyle : theme.selectStyle],
            {...states, if (error) WidgetState.error},
          );
          final down = states.contains(WidgetState.pressed) || open;
          final ApplianceSurfaceDecoration base;
          if (widget.well) {
            // A text field's well: its backlight lights while the keys are
            // on it or its calendar is open, as a field's does while typed
            // in.
            base = ApplianceSurfaceDecoration.well(c, radius: theme.radiusWell)
                .copyWith(
                  lift: enabled ? -1 : -0.5,
                  focus: c.signal.withValues(
                    alpha: open ? 1 : applianceControlLight(states),
                  ),
                );
          } else {
            base = !enabled
                ? ApplianceSurfaceDecoration.key(
                    c,
                    radius: theme.radiusKey,
                  ).asDisabled(c)
                : down
                ? ApplianceSurfaceDecoration.keyDown(c, radius: theme.radiusKey)
                : ApplianceSurfaceDecoration.key(c, radius: theme.radiusKey);
          }
          final f = layered.on(
            widget.well
                ? base.copyWith(foreground: enabled ? c.text : c.textDisabled)
                : base.copyWith(
                    foreground: enabled ? c.text : c.textDisabled,
                    focus: states.contains(WidgetState.focused) && !open
                        ? c.focus
                        : c.focus.withValues(alpha: 0),
                  ),
            colors: c,
          );
          // The key's height, or taller as the text grows: the date wraps
          // before it is cut.
          final key = applianceTapTarget(
            context,
            layered,
            child: ConstrainedBox(
              constraints: layered.boxOf(
                BoxConstraints(
                  minHeight: applianceGrownHeight(context, theme.controlHeight),
                ),
              ),
              child: AnimatedApplianceSurface(
                decoration: f,
                child: Padding(
                  // Its words start where a text field's do.
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsetsDirectional.symmetric(
                        horizontal: ApplianceSpacing.medium,
                        vertical: ApplianceSpacing.tight,
                      ),
                  child: Row(
                    children: [
                      Expanded(
                        child: RawCapCenter(
                          capHeightFactor: theme.capHeightFactor,
                          child: applianceSlot(
                            widget.textWidget ?? Text(text),
                            layered.text(
                              theme.textTheme.body.copyWith(
                                color: !enabled
                                    ? c.textDisabled
                                    : empty
                                    ? c.textMuted
                                    : f.foreground,
                              ),
                            ),
                            (words, style) => Text(words, style: style),
                          ),
                        ),
                      ),
                      const SizedBox(width: ApplianceSpacing.small),
                      CustomPaint(
                        size: const Size(16, 16),
                        painter: _CalendarGlyph(
                          enabled ? c.textMuted : c.textDisabled,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          final label =
              widget.label ?? (labelText == null ? null : Text(labelText));
          if (label == null) return key;
          // The label is the key's: a press on it opens the plate, as a press
          // on a field's label focuses the field, so the node a screen
          // reader outlines (the label and the key) is what a tap reaches.
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: ApplianceFieldLabel(label, enabled: enabled),
              ),
              key,
            ],
          );
        },
      );
    }

    // The label and the key are what the plate opens from: above, it stands
    // clear of the label; below, it hangs from the key, over the help.
    if (!enabled) return face();
    if (MediaQuery.sizeOf(context).width < 600) {
      return face(onPressed: _openSheet, expanded: _sheetOpen);
    }
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
            .dampingRatio,
        stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
            .stiffness,
      ),
      closeMotion: applianceListCloses(ApplianceTheme.of(context).motion),
      semanticLabel: semanticLabel,
      placement: const RawPopoverPlacement(
        gap: ApplianceSpacing.tight + 2,
        margin: ApplianceSpacing.small,
        preferredExtent: 380,
        matchAnchorWidth: false,
        maxWidth: 380,
        fit: RawPopoverFit.whole,
      ),
      // The label and the key are what the plate opens from: above, it
      // stands clear of the label; below, it hangs from the key, over the help.
      anchorBuilder: (context, anchor) =>
          face(onPressed: anchor.toggle, expanded: anchor.isOpen),
      overlayBuilder: (context, info) => ApplianceMenuReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ApplianceMenuPlate(
          maxHeight: info.maxSize.height,
          child: Padding(
            padding: const EdgeInsets.all(ApplianceSpacing.medium),
            child: plate(context, info.close),
          ),
        ),
      ),
    );
  }
}

/// The icon of a calendar.
class _CalendarGlyph extends CustomPainter {
  _CalendarGlyph(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawRRect(
        RRect.fromLTRBR(
          s * 0.12,
          s * 0.2,
          s * 0.88,
          s * 0.88,
          Radius.circular(s * 0.12),
        ),
        line,
      )
      ..drawLine(Offset(s * 0.12, s * 0.4), Offset(s * 0.88, s * 0.4), line)
      ..drawLine(Offset(s * 0.34, s * 0.1), Offset(s * 0.34, s * 0.28), line)
      ..drawLine(Offset(s * 0.66, s * 0.1), Offset(s * 0.66, s * 0.28), line);
  }

  @override
  bool shouldRepaint(_CalendarGlyph old) => old.color != color;
}

/// The calendar that opens, with a controller for as long as it is open.
class _CalendarPlate extends StatefulWidget {
  const _CalendarPlate({
    required this.make,
    required this.firstWeekday,
    required this.showWeekNumbers,
    this.namedRanges = const [],
    required this.onChanged,
  });

  final int? firstWeekday;
  final bool? showWeekNumbers;

  final List<RawNamedDateRange> namedRanges;

  final RawCalendarController Function() make;
  final void Function(RawCalendarController controller) onChanged;

  @override
  State<_CalendarPlate> createState() => _CalendarPlateState();
}

class _CalendarPlateState extends State<_CalendarPlate> {
  late final RawCalendarController _controller = widget.make();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // A plate's month stands seven 40 px days wide, and one more with the numbers of
  // the weeks; a phone's sheet gives it the sheet's width.
  @override
  Widget build(BuildContext context) => SizedBox(
    width: MediaQuery.sizeOf(context).width < 600
        ? null
        : _columnsOf(_controller.unit, widget.showWeekNumbers) * 40 +
              (widget.namedRanges.isEmpty ? 0 : ApplianceNamedRanges.room),
    child: ApplianceCalendar(
      controller: _controller,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      namedRanges: widget.namedRanges,
      autofocus: true,
      onChanged: (_) => widget.onChanged(_controller),
    ),
  );
}

/// A button with a date, which opens a calendar to choose another. The calendar
/// closes when a day is chosen. With [unit] it is for a whole week, month, quarter
/// or year, and [value] is its first day. In a form with text fields,
/// [ApplianceDateField] looks as one of them.
///
/// ```dart
/// ApplianceDatePicker(labelText: 'Delivery day', value: DateTime(2026, 11, 20), firstDate: DateTime(2026, 11, 16), lastDate: DateTime(2030), onChanged: (day) {})
/// ```
class ApplianceDatePicker extends StatelessWidget {
  /// A picker for a day from [firstDate] to [lastDate].
  const ApplianceDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.selectable,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.focusNode,
    this.style,
  });

  /// The chosen day; null when there is none.
  final DateTime? value;

  /// Called with the day the user chose; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// Shown when no day is chosen; null says "Select date" in the user's
  /// language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]; with one the picker has an error. A
  /// screen reader still reads [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether a day can be chosen; null allows all from [firstDate] to
  /// [lastDate]. Of a month, a quarter or a year it gets the first day.
  final bool Function(DateTime day)? selectable;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses today.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// The focus node; null creates one. With it a `RawFormField` can move the
  /// focus here.
  final FocusNode? focusNode;

  /// The style of the button, over [ApplianceThemeData.selectStyle].
  ///
  /// Also uses `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => _dateFrame(
    context,
    well: false,
    value: value,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    label: label,
    hint: hint,
    helper: helper,
    error: error,
    semanticLabel: semanticLabel,
    selectable: selectable,
    unit: unit,
    currentDate: currentDate,
    firstWeekday: firstWeekday,
    showWeekNumbers: showWeekNumbers,
    focusNode: focusNode,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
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
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

/// A field for a day, which looks as an [ApplianceTextField]. A press opens a
/// calendar: in a panel below, or in a sheet on a phone. The calendar closes
/// when a day is chosen. With [unit] it is for a whole week, month, quarter or
/// year, and [value] is its first day.
///
/// ```dart
/// ApplianceDateField(labelText: 'Due date', value: DateTime(2026, 11, 20), firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (day) {})
/// ```
class ApplianceDateField extends StatelessWidget {
  /// A field for a day from [firstDate] to [lastDate].
  const ApplianceDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.selectable,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.focusNode,
    this.style,
  });

  /// The chosen day; null when there is none.
  final DateTime? value;

  /// Called with the day the user chose; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// Shown when no day is chosen; null says "Select date" in the user's
  /// language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]; with one the field has an error. A
  /// screen reader still reads [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether a day can be chosen; null allows all from [firstDate] to
  /// [lastDate]. Of a month, a quarter or a year it gets the first day.
  final bool Function(DateTime day)? selectable;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses today.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// The focus node; null creates one. With it a `RawFormField` can move the
  /// focus here.
  final FocusNode? focusNode;

  /// The style of the field, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Also uses `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => _dateFrame(
    context,
    well: true,
    value: value,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    label: label,
    hint: hint,
    helper: helper,
    error: error,
    semanticLabel: semanticLabel,
    selectable: selectable,
    unit: unit,
    currentDate: currentDate,
    firstWeekday: firstWeekday,
    showWeekNumbers: showWeekNumbers,
    focusNode: focusNode,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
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
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null));
  }
}

// The field round a date picker's key or a date field's well ([well]), and
// the month a press opens: on a plate under it, or in a sheet on a phone.
Widget _dateFrame(
  BuildContext context, {
  required bool well,
  required DateTime? value,
  required ValueChanged<DateTime>? onChanged,
  required DateTime firstDate,
  required DateTime lastDate,
  required String? labelText,
  required String? hintText,
  required String? helperText,
  required String? errorText,
  required Widget? label,
  required Widget? hint,
  required Widget? helper,
  required Widget? error,
  required String? semanticLabel,
  required bool Function(DateTime day)? selectable,
  required RawCalendarUnit unit,
  required DateTime? currentDate,
  required int? firstWeekday,
  required bool? showWeekNumbers,
  required FocusNode? focusNode,
  required ApplianceStyle? style,
}) {
  final enabled = onChanged != null;
  final words = RawWidgetsLocalizations.of(context);
  final named = semanticLabel ?? labelText ?? applianceTextOf(label);
  final period = value == null || unit == RawCalendarUnit.day
      ? null
      : RawPeriodWords.of(context).dateLabel(
          value,
          unit: unit,
          firstWeekday: firstWeekday,
          numbersWeeks: showWeekNumbers ?? true,
        );
  return applianceFieldFrame(
    // The key draws the label: the plate opens from both.
    semanticLabel: named,
    helperText: helperText,
    errorText: errorText,
    helper: helper,
    error: error,
    enabled: enabled,
    control: _PickerKey(
      well: well,
      labelText: labelText,
      label: label,
      sheetTitle: unit == RawCalendarUnit.day ? null : named,
      textWidget: value == null ? hint : null,
      text: value == null
          ? hintText ?? words.datePickerHelpText
          : period ?? _dateLabel(words, value),
      empty: value == null,
      enabled: enabled,
      error:
          errorText != null ||
          error != null ||
          RawInputDecorator.isErrorOf(context),
      semanticLabel: named,
      semanticValue: value == null
          ? null
          : period ?? words.formatFullDate(value),
      style: style,
      focusNode: focusNode,
      plate: (context, close) => _CalendarPlate(
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        make: () => RawCalendarController(
          firstDate: firstDate,
          lastDate: lastDate,
          unit: unit,
          selectedDate: value,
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

/// A button with two dates, which opens a calendar to choose a range. The first
/// press chooses the start and the second the end, and then the calendar
/// closes. With [unit] the range is of whole weeks, months, quarters or years.
///
/// ```dart
/// ApplianceDateRangePicker(labelText: 'Away', value: RawDateRange(DateTime(2026, 12, 20), DateTime(2026, 12, 28)), firstDate: DateTime(2026, 11, 16), lastDate: DateTime(2030), onChanged: (range) {})
/// ```
class ApplianceDateRangePicker extends StatelessWidget {
  /// A picker for a range from [firstDate] to [lastDate].
  const ApplianceDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.style,
  });

  /// The chosen range; null when there is none.
  final RawDateRange? value;

  /// Called with the range when its end is chosen; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// Shown when no range is chosen; null says "Select date" in the user's
  /// language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]; with one the picker has an error. A
  /// screen reader still reads [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses today.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges with a name, as "Last 7 days", to choose beside or above the
  /// calendar; none by default.
  final List<RawNamedDateRange> namedRanges;

  /// The style of the button, over [ApplianceThemeData.selectStyle].
  ///
  /// Also uses `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final range = value;
    final end = range?.end;
    final words = RawWidgetsLocalizations.of(context);
    final periods = unit == RawCalendarUnit.day || range == null
        ? null
        : RawPeriodWords.of(context).rangeLabel(
            range,
            unit: unit,
            firstWeekday: firstWeekday,
            numbersWeeks: showWeekNumbers ?? true,
          );
    String rangeText(RawDateRange dates) {
      if (periods != null) return periods;
      final last = dates.end;
      final start = last == null || dates.start.year == last.year
          ? words.formatShortMonthDay(dates.start)
          : _dateLabel(words, dates.start);
      return last == null ? start : '$start – ${_dateLabel(words, last)}';
    }

    return applianceFieldFrame(
      // The key draws the label: the plate opens from both.
      semanticLabel: semanticLabel ?? labelText ?? applianceTextOf(label),
      helperText: helperText,
      errorText: errorText,
      helper: helper,
      error: error,
      enabled: enabled,
      control: _PickerKey(
        labelText: labelText,
        label: label,
        sheetTitle: unit == RawCalendarUnit.day
            ? null
            : labelText ?? applianceTextOf(label),
        textWidget: range == null ? hint : null,
        text: range == null
            ? hintText ?? words.datePickerHelpText
            : rangeText(range),
        empty: range == null,
        enabled: enabled,
        error:
            errorText != null ||
            error != null ||
            RawInputDecorator.isErrorOf(context),
        semanticLabel: semanticLabel ?? labelText ?? applianceTextOf(label),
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
        plate: (context, close) => _CalendarPlate(
          namedRanges: namedRanges,
          firstWeekday: firstWeekday,
          showWeekNumbers: showWeekNumbers,
          make: () => RawCalendarController(
            firstDate: firstDate,
            lastDate: lastDate,
            unit: unit,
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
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
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(
        DiagnosticsProperty<RawDateRange>('value', value, defaultValue: null),
      );
  }
}

/// The hours or the minutes, with a button above for more and one below for
/// less. After the last value it goes on with the first.
class _TimeDigits extends StatelessWidget {
  const _TimeDigits({
    required this.value,
    required this.max,
    required this.step,
    required this.shown,
    required this.semanticLabel,
    required this.onChanged,
    required this.fill,
    this.invalid = false,
  });

  final int value;
  final int max;
  final int step;
  final String shown;
  final String semanticLabel;
  final ValueChanged<int>? onChanged;

  // The window's glass, which a focused figure's cell is backlit on.
  final Color fill;

  // Whether the picker is in error: the figure says it is invalid.
  final bool invalid;

  int _wrap(int v) {
    final n = max + 1;
    return ((v % n) + n) % n;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final change = onChanged;
    final figure = theme.textTheme.display.copyWith(
      color: enabled ? c.onDisplay : c.onDisplay.withValues(alpha: 0.4),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // The cell holds two figures whole as the text grows, so the keys over
    // and under it stay clear of them.
    final painter = TextPainter(
      text: TextSpan(
        text: RawWidgetsLocalizations.of(context).formatDecimal(0) * 2,
        style: figure,
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final cell = Size(
      math.max(48, painter.width + 2 * ApplianceSpacing.tight),
      math.max(44, painter.height + 2 * ApplianceSpacing.hair),
    );
    painter.dispose();
    Widget arrow({required bool up}) => _SmallKey(
      semanticLabel: ApplianceLocalizations.of(context)
          .stepLabel(semanticLabel, up: up),
      onPressed: change == null
          ? null
          : () => change(_wrap(value + (up ? step : -step))),
      size: 28,
      glyph: (ink) => applianceGlyph(
        context,
        up ? RawGlyph.collapse : RawGlyph.expand,
        size: 14,
        color: ink,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: ExcludeFocus(child: arrow(up: true))),
        const SizedBox(height: ApplianceSpacing.tight),
        RawValueHandle(
          value: value.toDouble(),
          min: 0,
          max: max.toDouble(),
          step: step.toDouble(),
          pageStep: (step * 2).toDouble(),
          axis: Axis.vertical,
          semanticLabel: semanticLabel,
          semanticFormatterCallback: (_) => shown,
          onChanged: change == null
              ? null
              : (v) => change(_wrap((v / step).round() * step)),
          onKeyEvent: change == null
              ? null
              : (node, event) {
                  if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
                    return KeyEventResult.ignored;
                  }
                  final key = event.logicalKey;
                  if (key == LogicalKeyboardKey.arrowUp && value + step > max) {
                    change(_wrap(value + step));
                    return KeyEventResult.handled;
                  }
                  if (key == LogicalKeyboardKey.arrowDown && value - step < 0) {
                    change(_wrap(value - step));
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
          // A focused figure's cell is backlit, as a key's rim is.
          builder: (context, states) => Semantics(
            validationResult: invalid
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: SizedBox.fromSize(
              size: cell,
              child: AnimatedApplianceSurface(
                decoration: ApplianceSurfaceDecoration(
                  top: fill,
                  bottom: fill,
                  radius: BorderRadius.circular(
                    applianceTightCorner(theme, ApplianceSpacing.tight),
                  ),
                  focus: states.contains(WidgetState.focused)
                      ? c.focus
                      : c.focus.withValues(alpha: 0),
                ),
                child: Center(
                  child: Text(
                    shown,
                    maxLines: 1,
                    softWrap: false,
                    style: figure,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: ApplianceSpacing.tight),
        ExcludeSemantics(child: ExcludeFocus(child: arrow(up: false))),
      ],
    );
  }
}

/// A time picker: hours and minutes on a display, each with a button above for
/// more and one below for less. The arrow keys change the one with the focus,
/// and Page Up and Page Down change it faster.
///
/// ```dart
/// ApplianceTimePicker(value: const RawTimeOfDay(hour: 18, minute: 30), onChanged: (time) {})
/// ```
class ApplianceTimePicker extends StatelessWidget {
  /// A time picker with [value].
  const ApplianceTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.minuteStep = 5,
    this.twentyFourHour,
    this.semanticLabel,
    this.style,
    this.errorText,
  }) : assert(minuteStep > 0 && minuteStep <= 30);

  /// The time.
  final RawTimeOfDay value;

  /// Called with the new time; null disables it.
  final ValueChanged<RawTimeOfDay>? onChanged;

  /// How many minutes a button or an arrow key adds.
  final int minuteStep;

  /// Whether the time has 24 hours, or 12 with buttons for morning and
  /// afternoon. Null follows the setting of the device, and then the user's
  /// language.
  final bool? twentyFourHour;

  /// The name for a screen reader; null uses the label of the [ApplianceField]
  /// round it. The hours and minutes have names of their own in the user's
  /// language.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.displayStyle].
  ///
  /// Also uses `tapTargetSize`.
  final ApplianceStyle? style;

  /// The error text under it.
  final String? errorText;

  // The figures grow with the text up to 2x, as Material's time picker's
  // do, their cells with them, so they show whole and the keys stay clear.
  @override
  Widget build(BuildContext context) => applianceFieldFrame(
    errorText: errorText,
    enabled: onChanged != null,
    stretch: false,
    control: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: Builder(builder: _picker),
    ),
  );

  Widget _picker(BuildContext context) {
    final look = RawStyleOf(
      [style, ApplianceTheme.of(context).displayStyle],
      {if (onChanged == null) WidgetState.disabled},
    );
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    // Its own error, or that of a field round it.
    final wrong = RawInputDecorator.isErrorOf(context);
    final hour12 = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final pm = value.hour >= 12;
    // Each figure named in the reader's words ("Hour", "Minute") and set in
    // the reader's digits (Arabic-Indic in Arabic): the figures are text in
    // the window, as Material's time picker sets its hours.
    final words = RawWidgetsLocalizations.of(context);
    // Null follows the device's setting, then the language's clock.
    final twentyFourHour =
        this.twentyFourHour ??
        (MediaQuery.alwaysUse24HourFormatOf(context) ||
            !RegExp('[hK]').hasMatch(words.timeFieldPattern()));
    String two(int n) => n < 10
        ? '${words.formatDecimal(0)}${words.formatDecimal(n)}'
        : words.formatDecimal(n);
    final window = look.constrain(
      ApplianceSurface(
        decoration: applianceWindowDecoration(
          theme,
          look.on(
            ApplianceSurfaceDecoration.well(
              c,
              fill: look.backgroundColor ?? c.display,
              radius: theme.radiusWell,
            ),
            colors: c,
          ),
        ),
        child: applianceWindowFigures(
          theme,
          Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: ApplianceSpacing.small,
                  vertical: ApplianceMetrics.windowInset,
                ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TimeDigits(
                  value: value.hour,
                  max: 23,
                  step: 1,
                  shown: twentyFourHour
                      ? two(value.hour)
                      : words.formatDecimal(hour12),
                  semanticLabel: words.timePickerHourLabel,
                  fill: look.backgroundColor ?? c.display,
                  invalid: wrong,
                  onChanged: change == null
                      ? null
                      : (h) => change(value.replacing(hour: h)),
                ),
                ExcludeSemantics(
                  child: Text(
                    ':',
                    style: look
                        .text(theme.textTheme.display)
                        .copyWith(color: look.foregroundColor ?? c.onDisplay),
                  ),
                ),
                _TimeDigits(
                  value: value.minute,
                  max: 59,
                  step: minuteStep,
                  shown: two(value.minute),
                  semanticLabel: words.timePickerMinuteLabel,
                  fill: look.backgroundColor ?? c.display,
                  invalid: wrong,
                  onChanged: change == null
                      ? null
                      : (m) => change(value.replacing(minute: m)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            window,
            if (!twentyFourHour) ...[
              const SizedBox(width: ApplianceSpacing.medium),
              _Meridiem(
                look: look,
                pm: pm,
                onChanged: change == null
                    ? null
                    : (afternoon) => change(
                        value.replacing(
                          hour: value.hour % 12 + (afternoon ? 12 : 0),
                        ),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeOfDay>('value', value))
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 5));
  }
}

/// The buttons for morning and afternoon, of which one is chosen.
class _Meridiem extends StatelessWidget {
  const _Meridiem({
    required this.look,
    required this.pm,
    required this.onChanged,
  });

  // The time picker's style: the keys' size, target and words.
  final RawStyleOf look;

  final bool pm;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    Widget key(String label, bool afternoon) {
      final on = pm == afternoon;
      final change = onChanged;
      return RawButton(
        onPressed: change == null ? null : () => change(afternoon),
        selected: on,
        // One choice of two: a radio in a group, checked when chosen, as a
        // toggle group's one choice reads.
        checked: on,
        role: RawButtonRole.radio,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) {
          final face = applianceKeyDecoration(
            c,
            down: on || states.contains(WidgetState.pressed),
            disabled: change == null,
            focused: states.contains(WidgetState.focused),
            radius: theme.radiusSmallKey,
          );
          return applianceTapTarget(
            context,
            look,
            child: SizedBox.fromSize(
              size: look.sizeOf(const Size(56, 36)),
              child: AnimatedApplianceSurface(
                decoration: face,
                // At the largest text its words are drawn smaller, whole.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      // Out of use, the chosen key keeps its lamp lit in the
                      // disabled print, as a radio's does.
                      ApplianceLamp(
                        lit: on,
                        size: ApplianceTheme.of(context).lamp.size - 2,
                        color: change == null ? c.textDisabled : null,
                      ),
                      const SizedBox(width: ApplianceSpacing.tight + 2),
                      Text(
                        label,
                        style: look.text(
                          theme.textTheme.legend.copyWith(
                            color: face.foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    // The halves of the day as the reader writes them.
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        key(words.anteMeridiemAbbreviation, false),
        const SizedBox(height: ApplianceSpacing.small),
        key(words.postMeridiemAbbreviation, true),
      ],
    );
  }
}
