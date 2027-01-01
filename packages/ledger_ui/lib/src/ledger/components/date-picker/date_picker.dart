import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../parts/calendar_marks.dart';
import '../../parts/corners.dart';
import '../../parts/error_under.dart';
import '../../parts/field_frame.dart';
import '../../parts/state_face.dart';
import '../../localizations.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../date-range-picker/date_range_picker.dart';
import '../icon-button/icon_button.dart';
import '../money/money.dart';
import '../popover/popover.dart';
import '../pressable/pressable.dart';
import '../inputs/inputs.dart';
import '../sheet.dart';
import '../text-field/text_field.dart';

import '../../parts/cap_center.dart';
import '../../parts/end_glyph.dart';
import '../../parts/rules.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/face.dart';

// The space on both sides of a figure, for its highlight.
const double _figureRoom = 2;

/// What a [LedgerDatePicker] picks.
enum LedgerDatePickerMode {
  /// A day.
  date,

  /// A time of day.
  time,

  /// A day and a time.
  dateAndTime,
}

/// The form of a [LedgerDatePicker].
enum LedgerDatePickerPresentation {
  /// A row whose values open the picker in a sheet.
  compact,

  /// A calendar on the page.
  inline,

  /// Wheels on the page.
  wheel,
}

/// Picks a day, a time or both, from a row, a calendar or wheels.
///
/// In a form, use a [LedgerDateField]. Days and times are written in the app's
/// language. The current day is only marked if you give it as [currentDate]. With
/// [calendarUnit] it is for a whole week, month, quarter or year, in the calendar.
///
/// ```dart
/// LedgerDatePicker(labelText: 'Due', value: due, mode: LedgerDatePickerMode.dateAndTime, onChanged: setDue)
/// ```
class LedgerDatePicker extends StatefulWidget {
  /// A picker showing [value].
  const LedgerDatePicker({
    required this.value,
    required this.onChanged,
    this.labelText,
    this.mode = LedgerDatePickerMode.date,
    this.presentation = LedgerDatePickerPresentation.compact,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.calendarUnit = RawCalendarUnit.day,
    this.firstWeekday,
    this.showWeekNumbers,
    this.use24hFormat = false,
    this.onClear,
    this.style,
    this.errorText,
    super.key,
  }) : assert(
         calendarUnit == RawCalendarUnit.day ||
             mode == LedgerDatePickerMode.date &&
                 presentation != LedgerDatePickerPresentation.wheel,
         'Wheels and times are for days.',
       );

  /// The day and the time; null for none yet.
  final DateTime? value;

  /// Called with the new value; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// Called when the date is cleared; null shows no button for it.
  ///
  /// ```dart
  /// LedgerDatePicker(labelText: 'Date started', value: started, onChanged: (d) => setState(() => started = d), onClear: () => setState(() => started = null))
  /// ```
  final VoidCallback? onClear;

  /// The label, and the title of the sheet; null takes
  /// [LedgerLocalizations.date].
  final String? labelText;

  /// Whether it picks a day, a time or both.
  final LedgerDatePickerMode mode;

  /// Its form.
  final LedgerDatePickerPresentation presentation;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// The day marked as today; null marks none.
  final DateTime? currentDate;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit calendarUnit;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether to use the 24-hour clock where the app's language doesn't.
  final bool use24hFormat;

  /// Its style, over [LedgerComponentThemes.calendar].
  ///
  /// Doesn't use `iconSize`. Also uses `tapTargetSize`.
  final LedgerStyle? style;

  /// The error text under it.
  final String? errorText;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(EnumProperty<LedgerDatePickerMode>('mode', mode))
      ..add(
        EnumProperty<LedgerDatePickerPresentation>(
          'presentation',
          presentation,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'calendarUnit',
          calendarUnit,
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
        FlagProperty(
          'use24hFormat',
          value: use24hFormat,
          ifTrue: 'use24hFormat',
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onClear', onClear))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerDatePicker> createState() => _LedgerDatePickerState();
}

class _LedgerDatePickerState extends State<LedgerDatePicker> {
  /// The day in the middle of a wheel without limits.
  late final DateTime _anchor = _day(_shown);

  /// The value it shows: the chosen one, or the current day.
  DateTime get _shown =>
      widget.value ?? _kept(widget.currentDate ?? DateTime.now());

  bool get _hasDate => widget.mode != LedgerDatePickerMode.time;
  bool get _hasTime => widget.mode != LedgerDatePickerMode.date;

  /// [v], moved to a day that can be chosen.
  DateTime _kept(DateTime v) {
    final first = widget.firstDate;
    final last = widget.lastDate;
    var day = _day(v);
    if (first != null && day.isBefore(_day(first))) day = _day(first);
    if (last != null && day.isAfter(_day(last))) day = _day(last);
    return DateTime(day.year, day.month, day.day, v.hour, v.minute);
  }

  // A month is its first day, which may be before the first that can be chosen.
  void _set(DateTime v) => widget.onChanged?.call(
    widget.calendarUnit == RawCalendarUnit.day ? _kept(v) : v,
  );

  Future<void> _raise(LedgerDatePickerMode part) async {
    // A day's sheet stands on the chosen day; with none chosen it opens on
    // the current date (or today) with no day struck, and Done keeps it
    // unset until a day is picked. A clock's wheels always stand on a time.
    final onClear = widget.onClear;
    final picked = await ledgerShowDraftSheet<DateTime, DateTime?>(
      context,
      title: (widget.labelText ?? LedgerLocalizations.of(context).date),
      initial: part == LedgerDatePickerMode.date ? widget.value : _shown,
      builder: (draft) => ValueListenableBuilder<DateTime?>(
        valueListenable: draft,
        builder: (context, value, _) => LedgerDatePicker(
          value: value,
          labelText: (widget.labelText ?? LedgerLocalizations.of(context).date),
          mode: part,
          presentation: part == LedgerDatePickerMode.date
              ? LedgerDatePickerPresentation.inline
              : LedgerDatePickerPresentation.wheel,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          calendarUnit: widget.calendarUnit,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          use24hFormat: widget.use24hFormat,
          onChanged: (next) => draft.value = next,
        ),
      ),
      foot: (sheetContext, draft) => [
        if (onClear != null && widget.value != null)
          LedgerButton(
            Text(RawWidgetsLocalizations.of(sheetContext).clearButtonTooltip),
            expand: true,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              onClear();
            },
          ),
        LedgerButton.filled(
          Text(RawWidgetsLocalizations.of(sheetContext).doneButtonLabel),
          expand: true,
          onPressed: () => Navigator.of(sheetContext).pop(draft.value),
        ),
      ],
    );
    if (picked != null && mounted) _set(picked);
  }

  @override
  Widget build(BuildContext context) {
    final live = widget.onChanged != null;
    // Its own error, or the error of a field round it.
    final wrong =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    final body = switch (widget.presentation) {
      LedgerDatePickerPresentation.compact => _compact(context),
      LedgerDatePickerPresentation.inline => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          if (_hasDate)
            _Calendar(
              style: widget.style,
              value: _shown,
              chosen: widget.value != null,
              today: widget.currentDate,
              unit: widget.calendarUnit,
              firstWeekday: widget.firstWeekday,
              showWeekNumbers: widget.showWeekNumbers,
              first: widget.firstDate,
              last: widget.lastDate,
              live: live,
              wrong: wrong,
              onPick: (day) => _set(
                DateTime(
                  day.year,
                  day.month,
                  day.day,
                  _shown.hour,
                  _shown.minute,
                ),
              ),
            ),
          if (_hasTime)
            _Clock(value: _shown, use24h: widget.use24hFormat, onChanged: _set),
        ],
      ),
      LedgerDatePickerPresentation.wheel => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap / 2,
        children: [
          if (_hasDate)
            Expanded(
              child: _DayWheel(
                value: _shown,
                anchor: _anchor,
                first: widget.firstDate,
                last: widget.lastDate,
                year: !_hasTime,
                onChanged: widget.onChanged == null ? null : _set,
              ),
            ),
          if (_hasTime)
            _hasDate
                ? _Clock(
                    value: _shown,
                    use24h: widget.use24hFormat,
                    onChanged: widget.onChanged == null ? null : _set,
                    shrink: true,
                  )
                : Expanded(
                    child: _Clock(
                      value: _shown,
                      use24h: widget.use24hFormat,
                      onChanged: widget.onChanged == null ? null : _set,
                    ),
                  ),
        ],
      ),
    };
    // From 600 the month and the wheels stand at the width their own sheet
    // gives them, at the start of their slot: a calendar across a desktop
    // column spreads its days 150 apart. On a sheet's card the card is their
    // measure, as it is its acts': the month, its arrows and its rule span
    // the card under the title's rule (a tablet's 640 sheet, not 416 of it).
    // The error under the picker, in the danger ink; the picker's node says
    // it as its hint.
    final withError = LedgerErrorUnder(
      errorText: widget.errorText,
      spacing: _lineGap,
      child: body,
    );
    final measured =
        widget.presentation != LedgerDatePickerPresentation.compact &&
        MediaQuery.widthOf(context) >= LedgerLayout.measuredFrom &&
        !LedgerSheetShell.around(context);
    return Opacity(
      opacity: live ? 1 : LedgerChromeMetrics.disabledOpacity,
      child: Semantics(
        container: true,
        // A compact line's pills each say the label; the inline calendar and
        // the wheels are named here.
        label: widget.presentation == LedgerDatePickerPresentation.compact
            ? null
            : (widget.labelText ?? LedgerLocalizations.of(context).date),
        hint: widget.errorText,
        validationResult: wrong
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        child: measured
            ? Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _measure),
                  child: withError,
                ),
              )
            : withError,
      ),
    );
  }

  // A sheet's width on the desktop less its paper at each side (480 - 2 x 32).
  static const double _measure =
      LedgerChromeMetrics.dialogWidth - 2 * LedgerChromeMetrics.dialogPad;

  Widget _compact(BuildContext context) {
    final t = context.ledgerTheme;
    final live = widget.onChanged != null;
    final wrong =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    final v = widget.value;
    final dates = _Dates.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _lineGap),
      child: LedgerLeaderLine(
        centred: true,
        start: ExcludeSemantics(
          child: Text(
            (widget.labelText ?? LedgerLocalizations.of(context).date),
            style: t.rowTitle.colored(t.textPrimary),
          ),
        ),
        end: Wrap(
          alignment: WrapAlignment.end,
          spacing: _gap / 2,
          children: [
            // Each pill is named by the picker's label and read as its value:
            // the day or the clock in the reader's words. With none chosen,
            // one pill asks for it.
            if (v == null)
              _Pill(
                style: widget.style,
                wrong: wrong,
                _hasDate ? dates.ask : '--:--',
                label:
                    (widget.labelText ?? LedgerLocalizations.of(context).date),
                unset: true,
                onTap: live
                    ? () => _raise(
                        _hasDate
                            ? LedgerDatePickerMode.date
                            : LedgerDatePickerMode.time,
                      )
                    : null,
              )
            else ...[
              if (_hasDate)
                _Pill(
                  style: widget.style,
                  wrong: wrong,
                  widget.calendarUnit == RawCalendarUnit.day
                      ? dates.day(v)
                      : RawPeriodWords.of(context).dateLabel(
                          v,
                          unit: widget.calendarUnit,
                          firstWeekday: widget.firstWeekday,
                          numbersWeeks: widget.showWeekNumbers ?? true,
                        ),
                  label:
                      (widget.labelText ??
                      LedgerLocalizations.of(context).date),
                  onTap: live ? () => _raise(LedgerDatePickerMode.date) : null,
                ),
              if (_hasTime)
                _Pill(
                  style: widget.style,
                  wrong: wrong,
                  dates.clock(v, use24h: widget.use24hFormat),
                  label:
                      (widget.labelText ??
                      LedgerLocalizations.of(context).date),
                  onTap: live ? () => _raise(LedgerDatePickerMode.time) : null,
                ),
            ],
          ],
        ),
      ),
    );
  }

  // The calendar and
  // its time 12 apart, the pills 8 apart, the compact line 6 above and under.
  static const double _gap = 12;
  static const double _lineGap = 6;
}

/// A field for a day and a time, to type in or to pick in a sheet.
///
/// ```dart
/// LedgerDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (next) => setState(() => callAt = next))
/// ```
class LedgerDateTimePicker extends StatelessWidget {
  /// A field showing [value].
  const LedgerDateTimePicker({
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.helperText,
    this.errorText,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.currentDate,
    this.selectable,
    this.use24hFormat = false,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The day and the time; null while it isn't complete.
  final DateTime? value;

  /// Called with the new value, or with null while it isn't complete; null
  /// disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The time to begin with in the sheet; null leaves it empty.
  final RawTimeOfDay? initialTime;

  /// The day marked as today.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows every day.
  final bool Function(DateTime day)? selectable;

  /// Whether to use the 24-hour clock.
  final bool use24hFormat;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.textField]. `sideColor` is the line
  /// below the text; a `side` goes all around instead.
  final LedgerStyle? style;

  Future<void> _raise(BuildContext context) async {
    final raw = RawWidgetsLocalizations.of(context);
    RawDateTimePickerDetails? latest;
    final picked = await LedgerSheet.show<DateTime>(
      context,
      title: labelText ?? LedgerLocalizations.of(context).date,
      builder: (sheetContext) => [
        RawDateTimePicker(
          initialValue: value,
          initialTime: initialTime,
          firstDate: firstDate,
          lastDate: lastDate,
          currentDate: currentDate,
          selectable: selectable,
          onCancel: () => Navigator.of(sheetContext).pop(),
          onCommit: (when) => Navigator.of(sheetContext).pop(when),
          builder: (context, picker) {
            latest = picker;
            final time = _ruled(
              context,
              style: style,
              enabled: true,
              label: raw.timePickerInputHelpText,
              trailing: ledgerGlyph(
                context,
                LucideIcons.clock,
                size: 18,
                color: context.ledgerTheme.textSecondary,
              ),
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                LedgerDatePicker(
                  value: picker.calendar.selectedDate,
                  labelText: raw.datePickerHelpText,
                  presentation: LedgerDatePickerPresentation.inline,
                  firstDate: firstDate,
                  lastDate: lastDate,
                  currentDate: currentDate,
                  onChanged: picker.calendar.select,
                ),
                RawTimeField(
                  value: picker.time,
                  onChanged: picker.onTimeChanged,
                  onEditingComplete: picker.commit,
                  alwaysUse24HourFormat: use24hFormat ? true : null,
                  frameBuilder: time.frame,
                  literalBuilder: time.literal,
                  segmentBuilder: time.segment,
                ),
              ],
            );
          },
        ),
      ],
      foot: (sheetContext) => [
        LedgerButton(
          Text(raw.cancelButtonLabel),
          expand: true,
          onPressed: () => Navigator.of(sheetContext).pop(),
        ),
        LedgerButton.filled(
          Text(raw.doneButtonLabel),
          expand: true,
          onPressed: () => latest?.commit?.call(),
        ),
      ],
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final enabled = onChanged != null;
    final line = _ruled(
      context,
      style: style,
      enabled: enabled,
      label: labelText,
      helper: helperText,
      error: errorText,
      trailing: LedgerIconButton(
        ledgerGlyph(
          context,
          LucideIcons.calendar,
          size: 18,
          color: enabled ? t.textSecondary : t.textTertiary,
        ),
        semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
        size: LedgerIconButtonSize.small,
        onPressed: enabled ? () => _raise(context) : null,
      ),
    );
    return RawDateTimeField(
      value: value,
      onChanged: onChanged,
      firstDate: firstDate,
      lastDate: lastDate,
      alwaysUse24HourFormat: use24hFormat ? true : null,
      autofocus: autofocus,
      frameBuilder: line.frame,
      literalBuilder: line.literal,
      segmentBuilder: line.segment,
      // The time's line under the day's, where both do not fit.
      runSpacing: LedgerSpacing.s4,
      separatorBuilder: (context) => const SizedBox(width: 12),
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawTimeOfDay>(
          'initialTime',
          initialTime,
          defaultValue: const RawTimeOfDay(hour: 9, minute: 0),
        ),
      )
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
        FlagProperty('use24hFormat', value: use24hFormat, ifTrue: '24-hour'),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

// A ruled line, as a text field's, round the figures; [trailing] at its end.
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_ruled(
  BuildContext context, {
  required LedgerStyle? style,
  required bool enabled,
  required String? label,
  String? helper,
  String? error,
  required Widget trailing,
}) {
  final t = context.ledgerTheme;
  final words = LedgerTextField.textStyleOf(t)
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
  final so = LedgerStyleOf(
    [style, t.components.textField],
    {if (!enabled) WidgetState.disabled},
  );
  final ink = so.foregroundColor ?? (enabled ? t.textPrimary : t.textTertiary);
  final figures = so.textStyleIn(words, ink);
  return (
    frame: (context, states, segments) => RawInputDecorator(
      labelText: label,
      helperText: helper,
      errorText: error,
      isError: states.contains(WidgetState.error),
      enabled: enabled,
      builder: (context, parts) =>
          LedgerFieldFrame(parts: parts, line: parts.control, style: style),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: ledgerGrownHeight(context, LedgerTextField.heightOf(t)),
        ),
        child: Row(
          spacing: 6,
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                // The first figure stands where a text field's text starts,
                // and its highlight reaches past it.
                child: Transform.translate(
                  offset: Directionality.of(context) == TextDirection.rtl
                      ? const Offset(_figureRoom, 0)
                      : const Offset(-_figureRoom, 0),
                  child: segments,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    ),
    literal: (context, literal) =>
        Text(literal, style: figures.colored(t.textSecondary)),
    segment: (context, segment) {
      final on = enabled && segment.states.contains(WidgetState.focused);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: on ? t.textPrimary : null,
          borderRadius: BorderRadius.circular(2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _figureRoom),
          child: Text(
            segment.text,
            style: figures.colored(
              on
                  ? t.textInverse
                  : segment.isPlaceholder
                  ? t.textTertiary
                  : ink,
            ),
          ),
        ),
      );
    },
  );
}

/// The days, months and numbers of a picker in the app's language.
class _Dates {
  _Dates.of(BuildContext context)
    : _context = context,
      _words = RawWidgetsLocalizations.of(context),
      _english =
          (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

  final BuildContext _context;
  final RawWidgetsLocalizations _words;
  final bool _english;

  /// A day with its year.
  String day(DateTime d) => LedgerFormat.date(_context, d, showYear: true);

  /// The text when no day is chosen.
  String get ask => _words.datePickerHelpText;

  /// A day in full, for a screen reader.
  String longDay(DateTime d) => LedgerFormat.longDate(_context, d);

  /// A month with its year.
  String month(DateTime d) => LedgerFormat.month(_context, d, showYear: true);

  /// The name of a weekday above its column.
  String weekdayHead(int weekday) => _english
      ? _englishHeads[weekday - 1]
      : upperCaseFor(
          _words.formatShortWeekday(weekday),
          Localizations.maybeLocaleOf(_context),
        );

  /// A day on a wheel.
  String wheelDay(DateTime d, {required bool year}) =>
      LedgerFormat.date(_context, d, showWeekday: true, showYear: year);

  /// A time of day.
  String clock(DateTime d, {required bool use24h}) =>
      LedgerFormat.time(_context, d, alwaysUse24HourFormat: use24h);

  /// Whether the 24-hour clock is used.
  bool twentyFour({required bool use24h}) =>
      use24h || (!_english && _words.timeFieldPattern().contains('H'));

  /// A number.
  String figure(int n) => _english ? '$n' : _words.formatDecimal(n);

  /// A number with two digits.
  String twoFigures(int n) => n < 10 ? figure(0) + figure(n) : figure(n);

  /// Morning or afternoon.
  String period({required bool pm}) => _english
      ? (pm ? 'PM' : 'AM')
      : (pm
            ? _words.postMeridiemAbbreviation
            : _words.anteMeridiemAbbreviation);

  /// The name of the wheel of days.
  String get dayLabel => _english ? 'Day' : _words.dateFieldDayLabel;

  /// The name of the wheel of hours.
  String get hourLabel => _english ? 'Hour' : _words.timePickerHourLabel;

  /// The name of the wheel of minutes.
  String get minuteLabel => _english ? 'Minute' : _words.timePickerMinuteLabel;

  /// The name of the wheel for morning and afternoon.
  String get periodLabel =>
      _english ? 'AM or PM' : _words.timeFieldDayPeriodLabel;

  static const List<String> _englishHeads = [
    'MO',
    'TU',
    'WE',
    'TH',
    'FR',
    'SA',
    'SU',
  ];
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// A value in the row, which opens the picker.
class _Pill extends StatelessWidget {
  const _Pill(
    this.text, {
    required this.label,
    required this.onTap,
    this.unset = false,
    this.wrong = false,
    this.style,
  });

  final String text;
  final String label;
  final VoidCallback? onTap;

  // In error: its rim in the danger red, heard as invalid.
  final bool wrong;

  // The picker's style, over `components.calendar`.
  final LedgerStyle? style;

  /// Whether nothing is chosen yet.
  final bool unset;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.calendar],
      {if (onTap == null) WidgetState.disabled},
    );
    final corners = ledgerRadius(t, so, RawCorner.full);
    return RawTapTargetPadding(
      minSize: so.tapTargetSize,
      child: LedgerPressable(
        onTap: onTap,
        semanticLabel: label,
        value: text,
        isError: wrong,
        borderRadius: corners,
        child: Container(
          constraints: so.sized(const BoxConstraints(minHeight: _height)),
          padding:
              so.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: _pad),
          decoration: so.paper(
            BoxDecoration(
              color: t.surface,
              borderRadius: corners,
              border: Border.all(color: wrong ? t.danger : t.border),
            ),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: so.textStyleIn(
                t.pill.sized(_words),
                so.foregroundColor ?? (unset ? t.textSecondary : t.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const double _height = 32;
  static const double _pad = 12;
  static const double _words = 13;
}

/// The calendar of a month.
class _Calendar extends StatefulWidget {
  const _Calendar({
    required this.value,
    required this.chosen,
    required this.today,
    required this.unit,
    required this.firstWeekday,
    required this.showWeekNumbers,
    required this.first,
    required this.last,
    required this.live,
    required this.onPick,
    this.wrong = false,
    this.style,
  });

  // In error: the closing rule in the danger red.
  final bool wrong;

  final DateTime value;

  /// Whether [value] is chosen, or only says which month to show.
  final bool chosen;
  final DateTime? today;
  final RawCalendarUnit unit;
  final int? firstWeekday;
  final bool? showWeekNumbers;
  final DateTime? first;
  final DateTime? last;

  /// Whether days can be chosen.
  final bool live;
  final ValueChanged<DateTime> onPick;

  // The picker's style, over `components.calendar`: each day's mark.
  final LedgerStyle? style;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  late RawCalendarController _controller = _make();

  DateTime? get _chosen => widget.chosen ? _day(widget.value) : null;

  // Whether the calendar holds another day than its owner.
  bool get _isStale => switch (_chosen) {
    null => _controller.selectedDate != null,
    final day => !_controller.isSelected(day),
  };

  // The month opens on the value, which is where the keyboard's day starts;
  // the day is struck only when it is chosen.
  RawCalendarController _make() {
    final first = _day(widget.first ?? _earliest);
    final last = _day(widget.last ?? _latest);
    return RawCalendarController(
      firstDate: first,
      lastDate: last.isBefore(first) ? first : last,
      unit: widget.unit,
      selectedDate: _chosen,
      initialMonth: widget.value,
      // Nothing here reads the clock: a day is ringed only when one is given.
      currentDate: widget.today ?? widget.value,
      selectable: widget.live ? null : (_) => false,
    );
  }

  @override
  void didUpdateWidget(_Calendar old) {
    super.didUpdateWidget(old);
    // A day chosen elsewhere brings the calendar with it; one picked here is
    // already the controller's, and leaves the shown month where it is.
    if (_isStale ||
        old.unit != widget.unit ||
        old.first != widget.first ||
        old.last != widget.last ||
        old.today != widget.today ||
        old.live != widget.live) {
      _renew();
    }
  }

  void _renew() {
    _controller.dispose();
    _controller = _make();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _picked(DateTime day) {
    widget.onPick(day);
    // The picker shows its owner's day: where the owner kept its own, the
    // struck day goes back to it once the owner has had its say.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isStale) setState(_renew);
    });
  }

  bool _inRange(DateTime d) =>
      (widget.first == null || !d.isBefore(_day(widget.first!))) &&
      (widget.last == null || !d.isAfter(_day(widget.last!)));

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final dates = _Dates.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RawCalendarDatePicker(
          controller: _controller,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: ledgerNumbersWeeks(
            widget.unit,
            widget.showWeekNumbers,
          ),
          // A month shows its own days alone. A week is chosen whole.
          showOutsideDays: widget.unit == RawCalendarUnit.week,
          onChanged: _picked,
          monthLabel: dates.month,
          dayLabel: dates.longDay,
          weekdayLabel: dates.weekdayHead,
          headerBuilder: (context, header) => Padding(
            padding: const EdgeInsets.only(bottom: _headFoot),
            child: Row(
              spacing: _arrowGap,
              children: [
                Expanded(child: LedgerCalendarName(header)),
                LedgerIconButton.outlined(
                  const LedgerRoleGlyph(
                    RawGlyph.chevronStart,
                    LucideIcons.chevronLeft,
                  ),
                  semanticLabel: header.previousLabel,
                  size: LedgerIconButtonSize.small,
                  // Both on the reading end, so the last stands on the
                  // keyline.
                  tapAlignment: AlignmentDirectional.centerEnd,
                  onPressed: header.previous,
                ),
                LedgerIconButton.outlined(
                  const LedgerRoleGlyph(
                    RawGlyph.chevronEnd,
                    LucideIcons.chevronRight,
                  ),
                  semanticLabel: header.nextLabel,
                  size: LedgerIconButtonSize.small,
                  tapAlignment: AlignmentDirectional.centerEnd,
                  onPressed: header.next,
                ),
              ],
            ),
          ),
          weekdayBuilder: (context, weekday, label) => Padding(
            padding: const EdgeInsets.only(bottom: _weekFoot),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: t.tag.colored(t.textTertiary),
                ),
              ),
            ),
          ),
          weekNumberBuilder: (context, number, label) =>
              LedgerWeekNumber(label),
          weekBuilder: (context, week, states, days) => LedgerPeriodMark(
            day: week,
            states: states,
            style: widget.style,
            child: days,
          ),
          dayBuilder: (context, day, states) {
            // Nothing here reads the clock.
            final isRinged = widget.today != null && day.isToday;
            return switch (day.unit) {
              RawCalendarUnit.day => _CalendarDay(
                day: day,
                states: states,
                figure: dates.figure(day.date.day),
                open: _inRange(day.date),
                ringed: isRinged,
                style: widget.style,
              ),
              RawCalendarUnit.week => LedgerWeekDay(
                day: day,
                isRinged: isRinged,
              ),
              // Where the page is as high as that of the days, it keeps its own
              // height.
              _ => Center(
                heightFactor: 1,
                child: LedgerPeriodMark(
                  day: day,
                  states: states,
                  isRinged: isRinged,
                  style: widget.style,
                ),
              ),
            };
          },
        ),
        // In a card at its field the card's edge closes the month.
        if (!_AtField.around(context)) ...[
          const SizedBox(height: _ruleTop),
          ledgerTotalRule(t, color: widget.wrong ? t.danger : null),
        ],
      ],
    );
  }

  // With no bound given the months run on either way.
  static final DateTime _earliest = DateTime(1);
  static final DateTime _latest = DateTime(9999, 12, 31);

  // The head stands 12 over the weekdays, the arrows 8 apart.
  static const double _arrowGap = 8;
  static const double _headFoot = 12;
  static const double _weekFoot = 4;
  static const double _ruleTop = 8;
}

/// A day of the calendar.
class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.states,
    required this.figure,
    required this.open,
    required this.ringed,
    this.style,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;

  /// Its number.
  final String figure;

  /// Whether it can be chosen.
  final bool open;

  /// Whether it is today.
  final bool ringed;

  // The picker's style, over `components.calendar`: each day's mark.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final chosen = day.selected;
    return LayoutBuilder(
      builder: (context, box) {
        final so = LedgerStyleOf(
          [style, t.components.calendar],
          {if (chosen) WidgetState.selected, if (!open) WidgetState.disabled},
        );
        final box0 = so.sized(
          BoxConstraints.tight(
            Size.square(
              LedgerChromeMetrics.calendarDayDiameter(
                box.maxWidth,
                MediaQuery.textScalerOf(context).scale(t.amount.fontSize!),
              ),
            ),
          ),
        );
        final mark = box0.minWidth;
        final face = so.dress(
          LedgerSurfaceStyle(
            foregroundColor: chosen
                ? t.textInverse
                : open
                ? t.textPrimary
                : t.textFaint,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: chosen ? t.surfaceInverse : null,
              border: ringed && !chosen
                  ? Border.all(color: t.textPrimary, width: _ring)
                  : null,
            ),
          ),
        );
        return SizedBox(
          height: math.max(
            (so.tapTargetSize ?? RawTapTargets.of(context).sizeOn()).height,
            box0.minHeight + 4,
          ),
          child: Center(
            child: LedgerStateSurface(
              states: states,
              borderRadius:
                  face.decoration.borderRadius ??
                  BorderRadius.circular(mark / 2),
              child: Container(
                constraints: box0,
                alignment: Alignment.center,
                decoration: face.decoration,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    figure,
                    maxLines: 1,
                    style: so.textStyleIn(t.amount, face.foregroundColor),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static const double _ring = 1.25;
}

/// The wheels for a time of day.
class _Clock extends StatelessWidget {
  const _Clock({
    required this.value,
    required this.use24h,
    required this.onChanged,
    this.shrink = false,
  });

  final DateTime value;
  final bool use24h;

  /// Called with the new time; null disables the wheels.
  final ValueChanged<DateTime>? onChanged;

  /// Whether it is only as wide as its wheels.
  final bool shrink;

  DateTime _at(int hour, int minute) =>
      DateTime(value.year, value.month, value.day, hour, minute);

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final dates = _Dates.of(context);
    // On the twenty-four-hour face when asked, or where the reader's clock
    // is one (German's 21:05), as the pill prints it.
    final h24 = dates.twentyFour(use24h: use24h);
    final change = onChanged;
    final pm = value.hour >= 12;
    final twelve = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final gap = shrink ? 0.0 : _gap;
    // The hour, the colon and the minute read left to right in either
    // direction ("9 : 30"); AM or PM stands at the reading end.
    final clock = <Widget>[
      _Wheel(
        label: dates.hourLabel,
        count: h24 ? 24 : 12,
        index: h24 ? value.hour : twelve - 1,
        text: (i) => h24 ? dates.twoFigures(i) : dates.figure(i + 1),
        width: _digits,
        onIndex: change == null
            ? null
            : (i) => change(
                h24
                    ? _at(i, value.minute)
                    : _at((i + 1) % 12 + (pm ? 12 : 0), value.minute),
              ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s2),
        // The wheels' figures keep their size in their rows; so does the
        // colon between them.
        child: Text(
          ':',
          textScaler: TextScaler.noScaling,
          style: t.figureSmall.sized(24).line(24),
        ),
      ),
      _Wheel(
        label: dates.minuteLabel,
        count: 60,
        index: value.minute,
        text: dates.twoFigures,
        width: _digits,
        onIndex: change == null ? null : (i) => change(_at(value.hour, i)),
      ),
    ];
    final wheels = <Widget>[
      Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        spacing: gap,
        children: clock,
      ),
      if (!h24)
        _Wheel(
          label: dates.periodLabel,
          count: 2,
          index: pm ? 1 : 0,
          text: (i) => dates.period(pm: i == 1),
          width: _meridiem,
          onIndex: change == null
              ? null
              : (i) => change(
                  _at(value.hour % 12 + (i == 1 ? 12 : 0), value.minute),
                ),
        ),
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: gap,
      children: wheels,
    );
  }

  static const double _digits = 56;
  static const double _meridiem = 64;
  static const double _gap = 4;
}

/// The wheel of days.
class _DayWheel extends StatelessWidget {
  const _DayWheel({
    required this.value,
    required this.anchor,
    required this.first,
    required this.last,
    required this.year,
    required this.onChanged,
  });

  final DateTime value;
  final DateTime anchor;
  final DateTime? first;
  final DateTime? last;

  /// Whether each day is written with its year.
  final bool year;

  /// Called with the new day; null disables the wheel.
  final ValueChanged<DateTime>? onChanged;

  @override
  Widget build(BuildContext context) {
    final from = first == null
        ? DateTime(anchor.year, anchor.month, anchor.day - _window)
        : _day(first!);
    final to = last == null
        ? DateTime(anchor.year, anchor.month, anchor.day + _window)
        : _day(last!);
    final count = to.difference(from).inDays + 1;
    final at = _day(value).difference(from).inDays.clamp(0, count - 1);
    DateTime dayAt(int i) => DateTime(from.year, from.month, from.day + i);
    final dates = _Dates.of(context);
    return _Wheel(
      label: dates.dayLabel,
      count: count,
      index: at,
      text: (i) => dates.wheelDay(dayAt(i), year: year),
      onIndex: switch (onChanged) {
        final change? => (i) {
          final d = dayAt(i);
          change(DateTime(d.year, d.month, d.day, value.hour, value.minute));
        },
        null => null,
      },
    );
  }

  static const int _window = 366;
}

/// One wheel.
class _Wheel extends StatelessWidget {
  const _Wheel({
    required this.label,
    required this.count,
    required this.index,
    required this.text,
    required this.onIndex,
    this.width,
  });

  final String label;
  final int count;
  final int index;
  final String Function(int index) text;

  /// Called with the index of the new value; null disables the wheel.
  final ValueChanged<int>? onIndex;

  /// Its width; null fills the space.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return SizedBox(
      width: width,
      child: RawPicker(
        columns: (_) => [
          RawPickerColumn(
            itemCount: count,
            itemLabel: text,
            semanticLabel: label,
          ),
        ],
        selection: [index.clamp(0, count - 1)],
        onChanged: switch (onIndex) {
          final pick? => (selection) => pick(selection.first),
          null => null,
        },
        itemExtent: _item,
        visibleItemCount: _shown,
        diameterRatio: _flat,
        perspective: _perspective,
        squeeze: 1,
        overAndUnderCenterOpacity: _fade,
        itemBuilder: (context, row) => Center(
          child: Text(
            row.label,
            maxLines: 1,
            softWrap: false,
            textScaler: TextScaler.noScaling,
            style: t.amount
                .sized(_words)
                .colored(row.selected ? t.textPrimary : t.textTertiary),
          ),
        ),
        columnBuilder: (context, column, wheel) => LedgerStateSurface(
          states: column.states,
          borderRadius: ledgerStep(t, RawCorner.small),
          sinks: false,
          child: Stack(
            children: [
              wheel,
              // The rules at the wheel's middle: the column is as tall as
              // the wheel, but ui_core lays it out unbounded.
              Positioned.fill(
                child: Center(
                  child: IgnorePointer(
                    child: Container(
                      height: _item,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: t.headRule),
                          bottom: BorderSide(color: t.headRule),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Five 40 point rows, the
  // chosen one between two ink rules, the others fading to .45; the column
  // stands flat (a wheel so wide its rows never visibly curve: paper does not
  // bend into a drum).
  static const double _item = 40;
  static const int _shown = 5;
  static const double _words = 17;
  static const double _flat = 1000;
  static const double _perspective = .002;
  static const double _fade = .45;
}

/// A form field for a day; pressing it opens a calendar. With [calendarUnit] it
/// is for a whole week, month, quarter or year, and [value] is its first day.
///
/// ```dart
/// LedgerDateField(labelText: 'Due date', value: due, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (d) => setState(() => due = d))
/// ```
class LedgerDateField extends StatefulWidget {
  /// A field showing [value].
  const LedgerDateField({
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.calendarUnit = RawCalendarUnit.day,
    this.firstWeekday,
    this.showWeekNumbers,
    this.onClear,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The day; null for none yet.
  final DateTime? value;

  /// Called with the new day; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The label above it, and the title of the sheet.
  final String? labelText;

  /// Shown while it is empty; null says "Select date" in the app's language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether a day must be chosen.
  final bool isRequired;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// The day marked as today; null marks none.
  final DateTime? currentDate;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit calendarUnit;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// Called when the day is cleared; null shows no button for it.
  final VoidCallback? onClear;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.textField].
  ///
  /// Doesn't use `overlayColor`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'isRequired'))
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'calendarUnit',
          calendarUnit,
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onClear', onClear))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  State<LedgerDateField> createState() => _LedgerDateFieldState();
}

class _LedgerDateFieldState extends State<LedgerDateField> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  bool _open = false;

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  // In a narrow window the month comes in a sheet, as the picker's day pill
  // raises it: it stands on the chosen day, or, with none, on the current date
  // with no day struck.
  Future<void> _raise() async {
    final onClear = widget.onClear;
    final title = widget.labelText ?? LedgerLocalizations.of(context).date;
    setState(() => _open = true);
    final picked = await ledgerShowDraftSheet<DateTime, DateTime?>(
      context,
      title: title,
      initial: widget.value,
      builder: (draft) => ValueListenableBuilder<DateTime?>(
        valueListenable: draft,
        builder: (context, value, _) => LedgerDatePicker(
          value: value,
          labelText: title,
          presentation: LedgerDatePickerPresentation.inline,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          calendarUnit: widget.calendarUnit,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          onChanged: (next) => draft.value = next,
        ),
      ),
      foot: (sheetContext, draft) => [
        if (onClear != null && widget.value != null)
          LedgerButton(
            Text(RawWidgetsLocalizations.of(sheetContext).clearButtonTooltip),
            expand: true,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              onClear();
            },
          ),
        LedgerButton.filled(
          Text(RawWidgetsLocalizations.of(sheetContext).doneButtonLabel),
          expand: true,
          onPressed: () => Navigator.of(sheetContext).pop(draft.value),
        ),
      ],
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final raw = RawWidgetsLocalizations.of(context);
    final day = widget.value;
    final title = widget.labelText ?? LedgerLocalizations.of(context).date;
    final onClear = widget.onClear;
    return _MonthAtField(
      label: title,
      onRaise: widget.onChanged == null ? null : _raise,
      field: (context, isOpen, onTap) => _ledgerPickedLine(
        context,
        labelText: widget.labelText,
        hintText: widget.hintText ?? raw.datePickerHelpText,
        helperText: widget.helperText,
        errorText: widget.errorText,
        isRequired: widget.isRequired,
        focusNode: _focus,
        autofocus: widget.autofocus,
        open: _open || isOpen,
        style: widget.style,
        onTap: onTap,
        shown: day == null
            ? null
            : RawPeriodWords.of(context).dateLabel(
                day,
                unit: widget.calendarUnit,
                firstWeekday: widget.firstWeekday,
                numbersWeeks: widget.showWeekNumbers ?? true,
              ),
        // A day is heard with its weekday.
        spoken: day == null || widget.calendarUnit != RawCalendarUnit.day
            ? null
            : raw.formatFullDate(day),
      ),
      month: (context, close) => [
        LedgerDatePicker(
          value: day,
          labelText: title,
          presentation: LedgerDatePickerPresentation.inline,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          calendarUnit: widget.calendarUnit,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          onChanged: (next) {
            close();
            widget.onChanged?.call(next);
          },
        ),
        if (onClear != null && day != null)
          LedgerButton(
            Text(raw.clearButtonTooltip),
            expand: true,
            onPressed: () {
              close();
              onClear();
            },
          ),
      ],
    );
  }
}

/// A form field for a range of days; pressing it opens a calendar. With
/// [calendarUnit] the range is of whole weeks, months, quarters or years.
///
/// ```dart
/// LedgerDateRangeField(labelText: 'Statement period', value: period, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (span) => setState(() => period = span))
/// ```
class LedgerDateRangeField extends StatefulWidget {
  /// A field showing [value].
  const LedgerDateRangeField({
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.currentDate,
    this.calendarUnit = RawCalendarUnit.day,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.unit = 'nights',
    this.spanLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The range; null, or a range without an end, for none yet.
  final LedgerDateRange? value;

  /// Called with the new range once both its days are chosen; null disables it.
  final ValueChanged<LedgerDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it, and the title of the sheet.
  final String? labelText;

  /// Shown while it is empty; null says "Select range" in the app's language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether a range must be chosen.
  final bool isRequired;

  /// The day marked as today; null marks none.
  final DateTime? currentDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit calendarUnit;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where
  /// weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, such as "Last 7 days".
  final List<RawNamedDateRange> namedRanges;

  /// As [LedgerDateRangePicker.unit].
  final String unit;

  /// As [LedgerDateRangePicker.spanLabel].
  final String Function(int nights)? spanLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.textField].
  ///
  /// Doesn't use `overlayColor`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<LedgerDateRange>(
          'value',
          value,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<LedgerDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'required'))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'calendarUnit',
          calendarUnit,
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
      ..add(StringProperty('unit', unit, defaultValue: 'nights'))
      ..add(
        ObjectFlagProperty<String Function(int nights)>.has(
          'spanLabel',
          spanLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  State<LedgerDateRangeField> createState() => _LedgerDateRangeFieldState();
}

class _LedgerDateRangeFieldState extends State<LedgerDateRangeField> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  bool _open = false;

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  // The first day of a range whose last one isn't chosen yet, in the month at
  // the field.
  LedgerDateRange? _begun;

  // In a narrow window the month comes in a sheet, standing on the span: a press
  // there starts a new one, the next ends it, and Done takes it once both ends
  // are struck.
  Future<void> _raise() async {
    final title =
        widget.labelText ??
        RawWidgetsLocalizations.of(context).dateRangePickerHelpText;
    setState(() => _open = true);
    final picked =
        await ledgerShowDraftSheet<LedgerDateRange, LedgerDateRange?>(
          context,
          title: title,
          initial: widget.value,
          // The draft goes back in, so the month keeps a half-chosen span
          // whenever the sheet builds again.
          builder: (draft) => ValueListenableBuilder<LedgerDateRange?>(
            valueListenable: draft,
            builder: (context, span, _) => LedgerDateRangePicker(
              value: span,
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              currentDate: widget.currentDate,
              calendarUnit: widget.calendarUnit,
              firstWeekday: widget.firstWeekday,
              showWeekNumbers: widget.showWeekNumbers,
              namedRanges: widget.namedRanges,
              unit: widget.unit,
              spanLabel: widget.spanLabel,
              onChanged: (next) => draft.value = next,
            ),
          ),
          foot: (sheetContext, draft) => [
            ValueListenableBuilder<LedgerDateRange?>(
              valueListenable: draft,
              builder: (context, span, _) => LedgerButton.filled(
                Text(RawWidgetsLocalizations.of(sheetContext).doneButtonLabel),
                expand: true,
                onPressed: span?.end == null
                    ? null
                    : () => Navigator.of(sheetContext).pop(span),
              ),
            ),
          ],
        );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final raw = RawWidgetsLocalizations.of(context);
    final start = widget.value?.start;
    final end = widget.value?.end;
    final whole = start != null && end != null;
    final periods = whole && widget.calendarUnit != RawCalendarUnit.day
        ? RawPeriodWords.of(context).rangeLabel(
            widget.value!,
            unit: widget.calendarUnit,
            firstWeekday: widget.firstWeekday,
            numbersWeeks: widget.showWeekNumbers ?? true,
          )
        : null;
    return _MonthAtField(
      label: widget.labelText ?? raw.dateRangePickerHelpText,
      onRaise: widget.onChanged == null ? null : _raise,
      onClosed: () => setState(() => _begun = null),
      // The names stand beside the month.
      width: widget.namedRanges.isEmpty ? 360 : 540,
      field: (context, isOpen, onTap) => _ledgerPickedLine(
        context,
        labelText: widget.labelText,
        hintText: widget.hintText ?? raw.dateRangePickerHelpText,
        helperText: widget.helperText,
        errorText: widget.errorText,
        isRequired: widget.isRequired,
        focusNode: _focus,
        autofocus: widget.autofocus,
        open: _open || isOpen,
        style: widget.style,
        onTap: onTap,
        shown:
            periods ??
            (whole
                ? '${start.year == end.year ? raw.formatShortMonthDay(start) : raw.formatMediumDate(start)}'
                      ' – ${raw.formatMediumDate(end)}'
                : null),
        spoken: whole && periods == null
            ? '${raw.formatFullDate(start)} – ${raw.formatFullDate(end)}'
            : null,
      ),
      month: (context, close) => [
        LedgerDateRangePicker(
          value: _begun ?? widget.value,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          calendarUnit: widget.calendarUnit,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          namedRanges: widget.namedRanges,
          unit: widget.unit,
          spanLabel: widget.spanLabel,
          onChanged: (next) {
            if (next.end == null) {
              setState(() => _begun = next);
              return;
            }
            close();
            widget.onChanged?.call(next);
          },
        ),
      ],
    );
  }
}

// A date field with its month: right under it from 600 wide, and in the sheet
// that [onRaise] brings in a narrower window or a low one.
class _MonthAtField extends StatelessWidget {
  const _MonthAtField({
    required this.label,
    required this.onRaise,
    required this.field,
    required this.month,
    this.onClosed,
    this.width = 360,
  });

  final String label;
  final double width;

  // Null while nothing can be chosen.
  final VoidCallback? onRaise;
  final VoidCallback? onClosed;
  final Widget Function(BuildContext context, bool isOpen, VoidCallback? onTap)
  field;
  final List<Widget> Function(BuildContext context, VoidCallback close) month;

  @override
  Widget build(BuildContext context) {
    final roomy =
        MediaQuery.sizeOf(context).shortestSide >= LedgerLayout.measuredFrom;
    late VoidCallback close;
    return LedgerPopover(
      semanticLabel: label,
      width: width,
      onOpenChanged: (open) {
        if (!open) onClosed?.call();
      },
      anchor: (context, anchor) {
        close = anchor.close;
        return field(
          context,
          anchor.isOpen,
          onRaise == null
              ? null
              : roomy || anchor.isOpen
              ? anchor.toggle
              : onRaise,
        );
      },
      child: _AtField(
        child: Builder(
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LedgerSpacing.s12,
            children: month(context, () => close()),
          ),
        ),
      ),
    );
  }
}

// Marks the month in the card at a date field.
class _AtField extends InheritedWidget {
  const _AtField({required super.child});

  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_AtField>() != null;

  @override
  bool updateShouldNotify(_AtField old) => false;
}

// A value chosen in a sheet, on a form's line: the date fields' one line.
// [shown] (or [hintText], in the tertiary text colour) on the line with the
// calendar glyph at its end, ruled under as a field is; the whole line one
// target that [onTap] presses (null holds it and dims it), heard by
// [labelText] with [spoken] as its value.
Widget _ledgerPickedLine(
  BuildContext context, {
  required String? labelText,
  required String hintText,
  required String? helperText,
  required String? errorText,
  required bool isRequired,
  required FocusNode focusNode,
  required bool autofocus,
  required bool open,
  required LedgerStyle? style,
  required VoidCallback? onTap,
  required String? shown,
  required String? spoken,
}) {
  final t = context.ledgerTheme;
  final words = LedgerTextField.textStyleOf(t);
  final enabled = onTap != null;
  final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
  final so = LedgerStyleOf(
    [style, t.components.textField],
    {if (!enabled) WidgetState.disabled, if (wrong) WidgetState.error},
  );
  return RawInputDecorator(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: isRequired,
    enabled: enabled,
    focusNode: focusNode,
    builder: (context, parts) => LedgerFieldFrame(
      parts: parts,
      focusNode: focusNode,
      open: open,
      line: parts.control,
      style: ledgerLayered(style, t.components.textField),
    ),
    child: LedgerPressable(
      onTap: onTap,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: labelText == null ? hintText : null,
      value: spoken ?? shown,
      expanded: open,
      isError: wrong,
      child: ConstrainedBox(
        constraints: so.sized(
          BoxConstraints.tightFor(
            height: ledgerGrownHeight(context, LedgerTextField.heightOf(t)),
          ),
        ),
        child: Row(
          spacing: LedgerSpacing.s8,
          children: [
            Expanded(
              // The node says the value in full.
              child: ledgerCapCenter(
                words,
                ExcludeSemantics(
                  excluding: shown != null,
                  child: Text(
                    shown ?? hintText,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: shown == null
                        ? so.textStyleIn(
                            words.copyWith(fontWeight: FontWeight.w400),
                            t.textTertiary,
                          )
                        : so.textStyleIn(
                            words,
                            so.foregroundColor ??
                                (enabled ? t.textPrimary : t.textTertiary),
                          ),
                  ),
                ),
              ),
            ),
            LedgerEndGlyph(
              LucideIcons.calendar,
              role: RawGlyph.calendar,
              size: so.iconSize ?? 18,
              color:
                  so.foregroundColor ??
                  (enabled ? t.textSecondary : t.textTertiary),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A field for a start and an end, such as opening hours, to type in or to pick on
/// wheels. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// LedgerTimeRangePicker(labelText: 'Open', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
class LedgerTimeRangePicker extends StatelessWidget {
  /// A field showing [value].
  const LedgerTimeRangePicker({
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.use24hFormat = false,
    this.style,
    super.key,
  });

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label above it, and the title of the sheet.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether to use the 24-hour clock where the app's language doesn't.
  final bool use24hFormat;

  /// Its style, over [LedgerComponentThemes.textField]. `sideColor` is the line
  /// below the text; a `side` goes all around instead.
  final LedgerStyle? style;

  // In a narrow window the wheels come in a sheet.
  Future<void> _raise(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?> change,
  ) async {
    final words = RawWidgetsLocalizations.of(context);
    final picked = await ledgerShowDraftSheet<RawTimeRange, RawTimeRange>(
      context,
      title: labelText ?? words.timePickerDialHelpText,
      initial: range ?? _next(),
      builder: (draft) => ValueListenableBuilder(
        valueListenable: draft,
        builder: (context, range, _) => _TimeRangeWheels(
          value: range,
          use24h: use24hFormat,
          onChanged: (next) => draft.value = next,
        ),
      ),
      foot: (sheetContext, draft) => [
        ValueListenableBuilder(
          valueListenable: draft,
          builder: (context, range, _) => LedgerButton.filled(
            Text(words.doneButtonLabel),
            expand: true,
            onPressed: range.isEmpty
                ? null
                : () => Navigator.of(sheetContext).pop(range),
          ),
        ),
      ],
    );
    if (picked != null) change(picked);
  }

  // Without a range the hour that comes.
  static RawTimeRange _next() {
    final hour = DateTime.now().hour + 1;
    return RawTimeRange(
      RawTimeOfDay(hour: hour % 24, minute: 0),
      RawTimeOfDay(hour: (hour + 1) % 24, minute: 0),
    );
  }

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final t = context.ledgerTheme;
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    return _MonthAtField(
      label: labelText ?? words.timePickerDialHelpText,
      onRaise: enabled ? () => _raise(context, range, change) : null,
      field: (context, isOpen, onTap) {
        final line = _ruled(
          context,
          style: style,
          enabled: enabled,
          label: labelText,
          helper: helperText,
          error: errorText ?? (isWrong ? periods.sameTimesLabel : null),
          trailing: LedgerIconButton(
            ledgerGlyph(
              context,
              LucideIcons.clock,
              size: 18,
              color: enabled ? t.textSecondary : t.textTertiary,
            ),
            semanticLabel: words.timePickerDialHelpText,
            size: LedgerIconButtonSize.small,
            onPressed: onTap,
          ),
        );
        return RawTimeRangeField(
          value: range,
          onChanged: change,
          alwaysUse24HourFormat: use24hFormat ? true : null,
          semanticLabel: labelText,
          frameBuilder: (context, states, times) => line.frame(
            context,
            states,
            // On one line, or under one another where that is too long.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: LedgerSpacing.s12,
              children: [
                times,
                if (range != null && !isWrong)
                  // A screen reader hears it with the range.
                  ExcludeSemantics(
                    child: Padding(
                      // Where the figures begin, and clear of the line on one of
                      // its own.
                      padding: const EdgeInsets.symmetric(
                        horizontal: _figureRoom,
                        vertical: LedgerSpacing.s6,
                      ),
                      child: Text(
                        [
                          periods.durationLabel(range.duration),
                          if (range.endsNextDay) periods.nextDayLabel,
                        ].join(' · '),
                        style: t.bodySmall.colored(
                          enabled ? t.textSecondary : t.textTertiary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          separatorBuilder: (context) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s4),
            child: line.literal(context, '–'),
          ),
          literalBuilder: line.literal,
          segmentBuilder: line.segment,
        );
      },
      month: (context, close) => [
        _TimeRangeDraft(
          value: range ?? _next(),
          use24h: use24hFormat,
          onCancel: close,
          onCommit: (next) {
            close();
            change?.call(next);
          },
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('use24hFormat', value: use24hFormat, ifTrue: '24-hour'),
      )
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

// The wheels at the field. They change a draft until Done.
class _TimeRangeDraft extends StatefulWidget {
  const _TimeRangeDraft({
    required this.value,
    required this.use24h,
    required this.onCancel,
    required this.onCommit,
  });

  final RawTimeRange value;
  final bool use24h;
  final VoidCallback onCancel;
  final ValueChanged<RawTimeRange> onCommit;

  @override
  State<_TimeRangeDraft> createState() => _TimeRangeDraftState();
}

class _TimeRangeDraftState extends State<_TimeRangeDraft> {
  late RawTimeRange _draft = widget.value;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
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
        spacing: LedgerSpacing.s16,
        children: [
          _TimeRangeWheels(
            value: _draft,
            use24h: widget.use24h,
            onChanged: (next) => setState(() => _draft = next),
          ),
          Row(
            spacing: LedgerSpacing.s8,
            children: [
              Expanded(
                child: LedgerButton(
                  Text(words.cancelButtonLabel),
                  expand: true,
                  onPressed: widget.onCancel,
                ),
              ),
              Expanded(
                child: LedgerButton.filled(
                  Text(words.doneButtonLabel),
                  expand: true,
                  onPressed: commit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// One set of wheels for the start and the end of a range.
class _TimeRangeWheels extends StatefulWidget {
  const _TimeRangeWheels({
    required this.value,
    required this.use24h,
    required this.onChanged,
  });

  final RawTimeRange value;
  final bool use24h;
  final ValueChanged<RawTimeRange> onChanged;

  @override
  State<_TimeRangeWheels> createState() => _TimeRangeWheelsState();
}

class _TimeRangeWheelsState extends State<_TimeRangeWheels> {
  bool _isEnd = false;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final RawTimeRange(:start, :end) = widget.value;
    final time = _isEnd ? end : start;
    final h24 = _Dates.of(context).twentyFour(use24h: widget.use24h);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LedgerSpacing.s12,
      children: [
        LedgerSegmentedControl(
          options: const [false, true],
          value: _isEnd,
          labelOf: (isEnd) => isEnd
              ? '${periods.endTimeLabel} ${words.formatTimeOfDay(end, alwaysUse24HourFormat: h24)}'
              : '${periods.startTimeLabel} ${words.formatTimeOfDay(start, alwaysUse24HourFormat: h24)}',
          onChanged: (isEnd) => setState(() => _isEnd = isEnd),
        ),
        Center(
          heightFactor: 1,
          child: _Clock(
            value: DateTime(2000, 1, 1, time.hour, time.minute),
            use24h: widget.use24h,
            onChanged: (at) {
              final next = RawTimeOfDay(hour: at.hour, minute: at.minute);
              widget.onChanged(
                _isEnd ? RawTimeRange(start, next) : RawTimeRange(next, end),
              );
            },
          ),
        ),
      ],
    );
  }
}
