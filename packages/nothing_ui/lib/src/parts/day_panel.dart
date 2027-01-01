import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'calendar.dart';
import 'chooser.dart';
import 'common.dart';
import 'dialog.dart';
import 'opening.dart';

/// Opens a dialog with a calendar, and returns the chosen day, or null. For a
/// field, use a [NothingDatePicker].
///
/// With [unit] it is for a whole week, month, quarter or year, and returns its
/// first day. [firstWeekday] and [showWeekNumbers] are as in a
/// [NothingCalendar].
///
/// [calendarStyle] is the style of the calendar, over
/// [NothingThemeData.calendarStyle].
///
/// ```dart
/// final day = await showNothingDatePicker(
///   context: context,
///   initialDate: due,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
/// );
/// ```
///
/// {@category Inputs}
Future<DateTime?> showNothingDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  RawCalendarUnit unit = RawCalendarUnit.day,
  DateTime? currentDate,
  bool Function(DateTime day)? selectableDayPredicate,
  int? firstWeekday,
  bool? showWeekNumbers,
  NothingStyle? calendarStyle,
  String? semanticLabel,
}) => showNothingDialog<DateTime>(
  context: context,
  semanticLabel:
      semanticLabel ?? RawWidgetsLocalizations.of(context).datePickerHelpText,
  builder: (context) => _DayPanel(
    value: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    unit: unit,
    firstWeekday: firstWeekday,
    showWeekNumbers: showWeekNumbers,
    currentDate: currentDate,
    selectable: selectableDayPredicate,
    calendarStyle: calendarStyle,
    asks: true,
    onCancel: () => Navigator.pop(context),
    onChanged: (day) => Navigator.pop(context, day),
    onClear: null,
  ),
);

/// Opens the calendar of a date field: a popover, or a dialog on a phone.
NothingChooser nothingDayChooser({
  required String title,
  required NothingChooserFieldBuilder fieldBuilder,
  required DateTime? value,
  required DateTime firstDate,
  required DateTime lastDate,
  RawCalendarUnit unit = RawCalendarUnit.day,
  int? firstWeekday,
  bool? showWeekNumbers,
  DateTime? currentDate,
  bool Function(DateTime day)? selectableDayPredicate,
  NothingStyle? calendarStyle,
  required ValueChanged<DateTime>? onChanged,
  VoidCallback? onClear,
}) {
  Widget panel(VoidCallback close, {required bool asks}) => _DayPanel(
    value: value,
    firstDate: firstDate,
    lastDate: lastDate,
    unit: unit,
    firstWeekday: firstWeekday,
    showWeekNumbers: showWeekNumbers,
    currentDate: currentDate,
    selectable: selectableDayPredicate,
    calendarStyle: calendarStyle,
    asks: asks,
    onCancel: close,
    onChanged: (day) {
      close();
      onChanged?.call(day);
    },
    onClear: onClear == null
        ? null
        : () {
            close();
            onClear();
          },
  );
  return NothingChooser(
    title: title,
    calendar: true,
    fieldBuilder: fieldBuilder,
    builder: (context, close) => panel(close, asks: false),
    dialogBuilder: (context, close) => panel(close, asks: true),
  );
}

class _DayPanel extends StatefulWidget {
  const _DayPanel({
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.unit,
    required this.firstWeekday,
    required this.showWeekNumbers,
    required this.currentDate,
    required this.selectable,
    required this.calendarStyle,
    required this.asks,
    required this.onCancel,
    required this.onChanged,
    required this.onClear,
  });

  final DateTime? value;
  final DateTime firstDate, lastDate;
  final RawCalendarUnit unit;
  final int? firstWeekday;
  final bool? showWeekNumbers;
  final DateTime? currentDate;
  final bool Function(DateTime day)? selectable;
  final NothingStyle? calendarStyle;

  // Whether a day counts only once OK is pressed.
  final bool asks;

  final VoidCallback onCancel;
  final ValueChanged<DateTime> onChanged;

  // Takes the day away; null where that can't be.
  final VoidCallback? onClear;

  @override
  State<_DayPanel> createState() => _DayPanelState();
}

class _DayPanelState extends State<_DayPanel> {
  late DateTime? _day = widget.value;
  late final RawCalendarController _controller = RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    unit: widget.unit,
    selectedDate: _day,
    currentDate: widget.currentDate,
    selectable: widget.selectable,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _choose(DateTime day) {
    if (!widget.asks) return widget.onChanged(day);
    setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final asks = widget.asks;
    final day = _day;
    final clear = widget.onClear;
    final unit = widget.unit;
    final numbers =
        (widget.showWeekNumbers ?? unit == RawCalendarUnit.week) &&
        unit.index <= RawCalendarUnit.week.index;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Band(
          day ?? widget.currentDate ?? DateTime.now(),
          unit: unit,
          firstWeekday: widget.firstWeekday,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: NothingMonths(
            controller: _controller,
            firstWeekday: widget.firstWeekday,
            showWeekNumbers: numbers,
            autofocus: true,
            dense: true,
            onChanged: _choose,
            style: widget.calendarStyle,
          ),
        ),
        if (asks || clear != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Wrap(
              alignment: WrapAlignment.end,
              children: [
                if (clear != null)
                  NothingButton.text(
                    onPressed: clear,
                    child: Text(words.clearButtonTooltip),
                  ),
                if (asks) ...[
                  NothingButton.text(
                    onPressed: widget.onCancel,
                    child: Text(words.cancelButtonLabel),
                  ),
                  NothingButton.text(
                    onPressed: day == null ? null : () => widget.onChanged(day),
                    child: Text(words.okButtonLabel),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
    final wide = SizedBox(
      width: NothingSpread.of(context)
          ? null
          : (numbers ? 8 : 7) * NothingMonths.dayOf(context, dense: true) + 24,
      child: content,
    );
    if (!asks) return wide;
    final theme = NothingTheme.of(context);
    final round = theme.corners.dialog;
    return NothingOpening(
      part: NothingPart(context, const [], const {}),
      animation: nothingDialogOpening(context),
      from: nothingDialogFrom,
      fromAtEnd: nothingDialogFromAtEnd,
      face: NothingFace(fill: theme.colors.page, radius: round),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(round),
        child: SingleChildScrollView(child: wide),
      ),
    );
  }
}

// The year, and under it the day in large letters, or what else is chosen.
class _Band extends StatelessWidget {
  const _Band(this.day, {required this.unit, required this.firstWeekday});

  final DateTime day;
  final RawCalendarUnit unit;
  final int? firstWeekday;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, const [], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final period = periods.dateLabel(
      day,
      unit: unit,
      firstWeekday: firstWeekday,
    );
    final small = part.isCompact;
    TextStyle style(double size) => NothingTextTheme.sized(
      part.type.title,
      size,
    ).copyWith(fontWeight: FontWeight.w500, height: 1.2, color: c.onBand);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: ColoredBox(
        color: c.band,
        child: Padding(
          padding: small
              ? const EdgeInsets.fromLTRB(20, 13, 20, 13)
              : const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Semantics(
            label: unit == RawCalendarUnit.day
                ? words.formatFullDate(day)
                : period,
            liveRegion: true,
            excludeSemantics: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The name of a week has its year.
                if (unit != RawCalendarUnit.year &&
                    unit != RawCalendarUnit.week)
                  Text(
                    words.formatYear(day),
                    style: style(small ? 14 : 16).copyWith(
                      color: c.onBand.withValues(alpha: c.isDark ? 0.39 : 0.88),
                    ),
                  ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    switch (unit) {
                      RawCalendarUnit.day => words.formatShortMonthDay(day),
                      RawCalendarUnit.month => words.formatMonth(day),
                      RawCalendarUnit.quarter => periods.quarterLabel(day),
                      RawCalendarUnit.week || RawCalendarUnit.year => period,
                    },
                    maxLines: 1,
                    style: style(small ? 27 : 34),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
