import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/state_face.dart';
import '../../localizations.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../date-range-picker/date_range_picker.dart';
import '../icon-button/icon_button.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';
import '../sheet.dart';
import '../text-field/text_field.dart';

import '../../parts/cap_center.dart';
import '../../parts/end_glyph.dart';
import '../../parts/rules.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/face.dart';

/// What a [LedgerDatePicker] sets: the day, the time of day, or both.
enum LedgerDatePickerMode {
  /// The day.
  date,

  /// The time of day.
  time,

  /// The day and the time of day.
  dateAndTime,
}

/// How a [LedgerDatePicker] stands: [compact] a line on the dot leader whose
/// value pills raise the picker in a sheet; [inline] the month's calendar on
/// the page (with the time's wheels under it for a date and a time); [wheel]
/// scrolling columns alone.
enum LedgerDatePickerPresentation {
  /// A line on the dot leader whose value pills raise the picker in a sheet.
  compact,

  /// The month's calendar on the page, the time's wheels under it.
  inline,

  /// Scrolling columns alone.
  wheel,
}

/// A day and a time of day chosen from a calendar or from wheels, in the
/// ledger's hand. [LedgerDatePickerPresentation.compact] prints the [labelText] on
/// the dot leader to the value in mono pills (`Nov 4, 2026`, `7:40 PM`), each
/// raising its own picker in a sheet that commits on Done;
/// [LedgerDatePickerPresentation.inline] is the month itself: its name in the
/// serif with the two ringed arrows, the weekdays in the small capitals, the
/// days in 44 point cells with the chosen one struck on the text colour and [currentDate]
/// ringed, closed on the accountant's double rule;
/// [LedgerDatePickerPresentation.wheel] is the day, or the hour, the minute and
/// AM or PM, as flat columns of figures that settle between two dark rules, as a
/// ledger's column stands (never curved away like a drum). From 600 the month
/// and the wheels stand at most 416 across (a desktop sheet's width), at the
/// start of their slot; on a sheet's card they span the card. A day outside [firstDate] and [lastDate] is faint and takes
/// no press, and every change is kept inside them. Weeks start on Monday.
/// In English it writes as above; in another language, the days, months,
/// clock and figures are that language's, in its order and its digits, from
/// ui_core's [RawWidgetsLocalizations] (`٢٠ نوفمبر ٢٠٢٦`, `٠٩:٣٠`, `20. Nov. 2026`).
/// Nothing here reads the clock: pass [currentDate] to have it ringed. A null
/// [onChanged] dims the whole picker and holds it. An optional date's sheet
/// opens with no day struck and its Done keeps it unset until a day is
/// picked; with [onClear], a chosen date's sheet offers Clear beside Done.
/// Each wheel is an adjustable value for a screen reader, and each day a
/// button named by its full date. The month's days are one stop for the
/// keyboard: the arrow keys move its day (Home and End to the week's ends,
/// Page Up and Page Down by a month), and Enter or Space picks it.
///
/// ```dart
/// LedgerDatePicker(labelText: 'Due', value: due, mode: LedgerDatePickerMode.dateAndTime, onChanged: setDue)
/// ```
class LedgerDatePicker extends StatefulWidget {
  /// A picker named [labelText] showing [value]; null shows none chosen.
  const LedgerDatePicker({
    required this.value,
    required this.onChanged,
    this.labelText,
    this.mode = LedgerDatePickerMode.date,
    this.presentation = LedgerDatePickerPresentation.compact,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.use24hFormat = false,
    this.onClear,
    this.style,
    this.errorText,
    super.key,
  });

  /// The day and time chosen; null while none is (an optional date): the
  /// compact line asks for one, and its picker opens on [currentDate], or
  /// today, with no day struck.
  final DateTime? value;

  /// Told the new value; null holds the picker and dims it.
  final ValueChanged<DateTime>? onChanged;

  /// Called when the reader clears a chosen date (an optional one): its
  /// sheet then offers Clear beside Done once a date is chosen. Null offers
  /// none, as for a date a form requires.
  ///
  /// ```dart
  /// LedgerDatePicker(labelText: 'Date started', value: started, onChanged: (d) => setState(() => started = d), onClear: () => setState(() => started = null))
  /// ```
  final VoidCallback? onClear;

  /// What the picker is of: the compact line's text, its pills' and its
  /// wheels' spoken names and its sheet's title. A compact line's pills say
  /// it, so the text drawn before them are silent and it is heard once.
  /// Null says `LedgerLocalizations.date` ("Date" in English).
  final String? labelText;

  /// Whether it sets the day, the time or both.
  final LedgerDatePickerMode mode;

  /// How it stands.
  final LedgerDatePickerPresentation presentation;

  /// The earliest day that may be chosen.
  final DateTime? firstDate;

  /// The latest day that may be chosen.
  final DateTime? lastDate;

  /// The day the calendar rings; none when null.
  final DateTime? currentDate;

  /// Whether the clock is read on the twenty-four hour face, as it is anyway
  /// where the reader's language reads one (German's 21:05).
  final bool use24hFormat;

  /// Its look, over `components.calendar`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  /// What is wrong, under the picker in the danger ink, as a field writes its
  /// error: the pills' rims, or the calendar's closing rule, in the danger
  /// red, and the picker heard as invalid, the error as its hint. A picker
  /// in a [LedgerField] in error shows it too.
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
  /// Where an unbounded day wheel is centred: the value it started on, so a
  /// change never moves the window under the finger.
  late final DateTime _anchor = _day(_shown);

  /// The value the picker stands on: the chosen one, or, with none chosen,
  /// [LedgerDatePicker.currentDate] or today, inside the range.
  DateTime get _shown =>
      widget.value ?? _kept(widget.currentDate ?? DateTime.now());

  bool get _hasDate => widget.mode != LedgerDatePickerMode.time;
  bool get _hasTime => widget.mode != LedgerDatePickerMode.date;

  /// [v] moved inside [LedgerDatePicker.firstDate] and
  /// [LedgerDatePicker.lastDate], its time of day kept.
  DateTime _kept(DateTime v) {
    final first = widget.firstDate;
    final last = widget.lastDate;
    var day = _day(v);
    if (first != null && day.isBefore(_day(first))) day = _day(first);
    if (last != null && day.isAfter(_day(last))) day = _day(last);
    return DateTime(day.year, day.month, day.day, v.hour, v.minute);
  }

  void _set(DateTime v) => widget.onChanged?.call(_kept(v));

  Future<void> _raise(LedgerDatePickerMode part) async {
    // A day's sheet stands on the chosen day; with none chosen it opens on
    // the current date (or today) with no day struck, and Done keeps it
    // unset until a day is picked. A clock's wheels always stand on a time.
    final draft = ValueNotifier<DateTime?>(
      part == LedgerDatePickerMode.date ? widget.value : _shown,
    );
    final onClear = widget.onClear;
    final picked = await LedgerSheet.show<DateTime>(
      context,
      title: (widget.labelText ?? LedgerLocalizations.of(context).date),
      builder: (sheetContext) => [
        ValueListenableBuilder<DateTime?>(
          valueListenable: draft,
          builder: (context, value, _) => LedgerDatePicker(
            value: value,
            labelText:
                (widget.labelText ?? LedgerLocalizations.of(context).date),
            mode: part,
            presentation: part == LedgerDatePickerMode.date
                ? LedgerDatePickerPresentation.inline
                : LedgerDatePickerPresentation.wheel,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            currentDate: widget.currentDate,
            use24hFormat: widget.use24hFormat,
            onChanged: (next) => draft.value = next,
          ),
        ),
      ],
      foot: (sheetContext) => [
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
    draft.dispose();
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
    final errorText = widget.errorText;
    final withError = errorText == null
        ? body
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _lineGap,
            children: [
              body,
              ExcludeSemantics(
                child: Text(
                  errorText,
                  style: context.ledgerTheme.bodySmall
                      .sized(12)
                      .line(16)
                      .colored(context.ledgerTheme.over),
                ),
              ),
            ],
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
                  dates.day(v),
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

/// A day and a time written on one ruled line, as a text field is: the
/// date's figures, then the clock's, the one the keys are on struck on the
/// text colour, as the calendar strikes its chosen day; the rule under the
/// line doubles while the keys are in it. The calendar act at the line's end
/// raises the month and the time in a sheet; its Done sets both at once,
/// Cancel or Escape leaves the value as it was.
///
/// [onChanged] gets the moment once every figure is set, and null when one
/// is cleared. [initialTime] is the time the sheet offers before one is set
/// (null leaves it to be typed).
///
/// ```dart
/// LedgerDateTimePicker(labelText: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (next) => setState(() => callAt = next))
/// ```
class LedgerDateTimePicker extends StatelessWidget {
  /// A date-time line showing [value].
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

  /// The moment; null while a figure is empty.
  final DateTime? value;

  /// Told the moment typed or chosen; null when a figure is cleared. Null
  /// holds the line and dims it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The label in the small capitals over the line, and its name.
  final String? labelText;

  /// Help under the rule.
  final String? helperText;

  /// What is wrong, under the rule in the danger red; the rule turns red.
  final String? errorText;

  /// The time the sheet offers while [value] is null; null leaves it to be
  /// typed.
  final RawTimeOfDay? initialTime;

  /// The day the sheet's month rings as today.
  final DateTime? currentDate;

  /// Which days can be chosen, beside the bounds; null for all.
  final bool Function(DateTime day)? selectable;

  /// Whether the clock stands on its twenty-four-hour face.
  final bool use24hFormat;

  /// Whether it takes the focus as it first shows, on its first figure.
  final bool autofocus;

  /// The line's style, over `components.textField`: its `edge` colours the
  /// rule, `fill` lays a paper behind the line, `side` rings it in place
  /// of the rule, and `textStyle` and `foreground` the figures.
  final LedgerStyle? style;

  // A ruled line, as a text field's, round the figures; [trailing] at its end.
  ({
    RawDateFieldFrameBuilder frame,
    RawDateLiteralBuilder literal,
    RawDateSegmentBuilder segment,
  })
  _ruled(
    BuildContext context, {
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
    final ink =
        so.foregroundColor ?? (enabled ? t.textPrimary : t.textTertiary);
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
                  child: segments,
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
            padding: const EdgeInsets.symmetric(horizontal: 2),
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

/// The picker's days, months, clock and figures in the reader's language, as
/// [LedgerFormat] writes them from ui_core's [RawWidgetsLocalizations]: its
/// month and day with its year ("Nov 20, 2026"; the year first where the
/// language marks it, "2026年11月20日"), its full date, its clock and its
/// digits. In English the weekday heads ("MO"), the figures and the wheels'
/// names are Ledger's own.
class _Dates {
  _Dates.of(BuildContext context)
    : _context = context,
      _words = RawWidgetsLocalizations.of(context),
      _english =
          (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

  final BuildContext _context;
  final RawWidgetsLocalizations _words;
  final bool _english;

  /// A day with its year, as a pill prints it: "Nov 20, 2026",
  /// "٢٠ نوفمبر ٢٠٢٦", "20. Nov. 2026", "2026年11月20日".
  String day(DateTime d) => LedgerFormat.date(_context, d, showYear: true);

  /// What a pill with no day chosen says: "Select date".
  String get ask => _words.datePickerHelpText;

  /// A day in full, as a calendar's day is read: "Friday, November 20, 2026".
  String longDay(DateTime d) => LedgerFormat.longDate(_context, d);

  /// A month and its year, a calendar's title: "November 2026".
  String month(DateTime d) => LedgerFormat.month(_context, d, showYear: true);

  /// A weekday's head over a calendar's column, in capitals: "MO".
  String weekdayHead(int weekday) => _english
      ? _englishHeads[weekday - 1]
      : upperCaseFor(
          _words.formatShortWeekday(weekday),
          Localizations.maybeLocaleOf(_context),
        );

  /// A day on a wheel: "Fri, Nov 20", with its year "Fri, Nov 20, 2026".
  String wheelDay(DateTime d, {required bool year}) =>
      LedgerFormat.date(_context, d, showWeekday: true, showYear: year);

  /// The clock on its twelve-hour face, or on twenty-four with [use24h]:
  /// "9:05 PM", "09:30", "٠٩:٣٠".
  String clock(DateTime d, {required bool use24h}) =>
      LedgerFormat.time(_context, d, alwaysUse24HourFormat: use24h);

  /// Whether the clock stands on its twenty-four-hour face: when [use24h]
  /// asks, or where the language's own clock is one.
  bool twentyFour({required bool use24h}) =>
      use24h || (!_english && _words.timeFieldPattern().contains('H'));

  /// A whole number in the language's digits: "20", "٢٠".
  String figure(int n) => _english ? '$n' : _words.formatDecimal(n);

  /// A number of two digits, a clock's minute: "05", "٠٥".
  String twoFigures(int n) => n < 10 ? figure(0) + figure(n) : figure(n);

  /// Morning's or afternoon's mark: "AM", "PM".
  String period({required bool pm}) => _english
      ? (pm ? 'PM' : 'AM')
      : (pm
            ? _words.postMeridiemAbbreviation
            : _words.anteMeridiemAbbreviation);

  /// The day wheel's spoken name.
  String get dayLabel => _english ? 'Day' : _words.dateFieldDayLabel;

  /// The hour wheel's spoken name.
  String get hourLabel => _english ? 'Hour' : _words.timePickerHourLabel;

  /// The minute wheel's spoken name.
  String get minuteLabel => _english ? 'Minute' : _words.timePickerMinuteLabel;

  /// The AM or PM wheel's spoken name.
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

/// A value pill of the compact line: the mono text on the raised paper in a
/// ring, 32 tall, laid out at the minimum tap target round it.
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

  /// Whether it asks for a value none has chosen: its text in the secondary
  /// text colour.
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

/// The month on the page: its name and the ringed arrows, the weekdays, the
/// days in rows of seven, the double rule under them. It stands on ui_core's
/// calendar, as the range picker's months do: the days are one stop for the
/// keyboard, whose arrows move its day and whose Enter or Space picks it.
class _Calendar extends StatefulWidget {
  const _Calendar({
    required this.value,
    required this.chosen,
    required this.today,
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

  /// Whether [value] is chosen (struck), or only where the month opens.
  final bool chosen;
  final DateTime? today;
  final DateTime? first;
  final DateTime? last;

  /// Whether a day can be picked; a held picker's days take no press.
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

  // The month opens on the value, which is where the keyboard's day starts;
  // the day is struck only when it is chosen.
  RawCalendarController _make() {
    final first = _day(widget.first ?? _earliest);
    final last = _day(widget.last ?? _latest);
    return RawCalendarController(
      firstDate: first,
      lastDate: last.isBefore(first) ? first : last,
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
    if (_controller.selectedDate != _chosen ||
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
      if (mounted && _controller.selectedDate != _chosen) setState(_renew);
    });
  }

  bool _inRange(DateTime d) =>
      (widget.first == null || !d.isBefore(_day(widget.first!))) &&
      (widget.last == null || !d.isAfter(_day(widget.last!)));

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final dates = _Dates.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RawCalendarDatePicker(
          controller: _controller,
          // Weeks start on Monday, and a month shows its own days alone.
          firstWeekday: DateTime.monday,
          showOutsideDays: false,
          onChanged: _picked,
          monthLabel: dates.month,
          dayLabel: dates.longDay,
          weekdayLabel: dates.weekdayHead,
          headerBuilder: (context, header) => Padding(
            padding: const EdgeInsets.only(bottom: _headFoot),
            child: Row(
              spacing: _arrowGap,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    // The month's name wraps at the reader's larger text,
                    // never cut short.
                    child: Text(
                      header.label,
                      style: t.barTitle.colored(t.textPrimary),
                    ),
                  ),
                ),
                LedgerIconButton.outlined(
                  const LedgerRoleGlyph(
                    RawGlyph.chevronStart,
                    LucideIcons.chevronLeft,
                  ),
                  semanticLabel: words.previousMonthTooltip,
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
                  semanticLabel: words.nextMonthTooltip,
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
          dayBuilder: (context, day, states) => _CalendarDay(
            day: day,
            states: states,
            figure: dates.figure(day.date.day),
            open: _inRange(day.date),
            ringed: widget.today != null && day.isToday,
            style: widget.style,
          ),
        ),
        const SizedBox(height: _ruleTop),
        ledgerTotalRule(t, color: widget.wrong ? t.danger : null),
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

/// One day of the month: its figure in the mono in a 36 mark, in a cell at
/// the tap floor. The chosen day is struck on the text colour and today is
/// ringed; a pointer, a press and the keyboard's day are said as a pressable
/// says them ([LedgerStateSurface]): the impression, and the double rule
/// under the round.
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

  /// The day's number in the reader's digits.
  final String figure;

  /// Whether the day is inside the picker's bounds; outside them it is faint.
  final bool open;

  /// Whether it is today, ringed.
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

/// The time of day as wheels: the hour, the minute and (on the twelve hour
/// face) AM or PM, the colon between hour and minute.
class _Clock extends StatelessWidget {
  const _Clock({
    required this.value,
    required this.use24h,
    required this.onChanged,
    this.shrink = false,
  });

  final DateTime value;
  final bool use24h;

  /// Null: the wheels are off, as their picker is.
  final ValueChanged<DateTime>? onChanged;

  /// Whether it takes only the space its wheels need (beside a day wheel).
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

/// The day as a wheel: one item a day from [first] to [last], or a year
/// either side of [anchor] without them.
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

  /// Whether each day is named with its year (a wheel with no time beside it).
  final bool year;

  /// Null: the wheel is off, as its picker is.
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

/// One scrolling column, flat on the paper: [count] items of [text] settling
/// between two dark rules, the chosen one in the text colour and the rest in the faint.
/// The column is ui_core's [RawPicker]: a tab stop and one adjustable
/// value to a screen reader, the arrows, Page Up and Down, Home and End and
/// typing turning it on ui_core's spring, a fling settling on a row; the
/// keyboard's focus draws Ledger's double rule under it.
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

  /// Null: the wheel is off, as its picker is.
  final ValueChanged<int>? onIndex;

  /// Null takes the space the wheel is given.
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

/// A day on a form's line, as a [LedgerTextField] is written: its label in
/// the small capitals above, the day in the field's words on the line
/// (`Nov 20, 2026`) with a calendar glyph at its end, ruled under as a field
/// is (the double rule with focus, the danger red when wrong). A press, or
/// Enter or Space, raises the month in a sheet, as a [LedgerDatePicker]'s
/// pill does; Done sets the day struck. Where a form's other fields take a
/// label above their line, it stands as one of them, where the compact
/// picker's dot leader and pill would read as a line of another kind. A null
/// [onChanged] holds it and dims it.
///
/// ```dart
/// LedgerDateField(labelText: 'Due date', value: due, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (d) => setState(() => due = d))
/// ```
class LedgerDateField extends StatefulWidget {
  /// A field named [labelText] showing [value]; null shows [hintText].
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
    this.onClear,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The day chosen, or null while none is.
  final DateTime? value;

  /// Told the day chosen; null holds the field and dims it.
  final ValueChanged<DateTime>? onChanged;

  /// What the day is of, over the line in the small capitals; its spoken
  /// name and its sheet's title.
  final String? labelText;

  /// Shown while no day is chosen; ui_core's `datePickerHelpText` ("Select
  /// date" in English) when null.
  final String? hintText;

  /// Help under the rule.
  final String? helperText;

  /// What is wrong, under the rule in the danger red.
  final String? errorText;

  /// Whether a day must be chosen.
  final bool isRequired;

  /// The earliest day that may be chosen.
  final DateTime? firstDate;

  /// The latest day that may be chosen.
  final DateTime? lastDate;

  /// The day the calendar rings; none when null.
  final DateTime? currentDate;

  /// Called when the reader clears the day (an optional one): its sheet then
  /// offers Clear beside Done once a day is chosen.
  final VoidCallback? onClear;

  /// Its focus; the field's own when null. The caller's to dispose.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.textField`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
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

  // The month in a sheet, as the picker's day pill raises it: it stands on
  // the chosen day, or, with none, on the current date with no day struck.
  Future<void> _raise() async {
    final draft = ValueNotifier<DateTime?>(widget.value);
    final onClear = widget.onClear;
    final title = widget.labelText ?? LedgerLocalizations.of(context).date;
    setState(() => _open = true);
    final picked = await LedgerSheet.show<DateTime>(
      context,
      title: title,
      builder: (sheetContext) => [
        ValueListenableBuilder<DateTime?>(
          valueListenable: draft,
          builder: (context, value, _) => LedgerDatePicker(
            value: value,
            labelText: title,
            presentation: LedgerDatePickerPresentation.inline,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            currentDate: widget.currentDate,
            onChanged: (next) => draft.value = next,
          ),
        ),
      ],
      foot: (sheetContext) => [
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
    draft.dispose();
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final raw = RawWidgetsLocalizations.of(context);
    final day = widget.value;
    return _ledgerPickedLine(
      context,
      labelText: widget.labelText,
      hintText: widget.hintText ?? raw.datePickerHelpText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      isRequired: widget.isRequired,
      focusNode: _focus,
      autofocus: widget.autofocus,
      open: _open,
      style: widget.style,
      onTap: widget.onChanged == null ? null : _raise,
      shown: day == null ? null : raw.formatMediumDate(day),
      spoken: day == null ? null : raw.formatFullDate(day),
    );
  }
}

/// A span of days on a form's line, as a [LedgerDateField] holds one day: its
/// label in the small capitals above, the span in the field's words on the
/// line (`Sep 7 – Dec 18, 2026`, the first day's year left off when the two
/// share it) with a calendar glyph at its end, ruled under as a field is (the
/// double rule with focus, the danger red when wrong). A press, or Enter or
/// Space, raises a [LedgerDateRangePicker] in a sheet standing on the span, as
/// the date field raises its month; Done takes the span once both its ends are
/// struck. Beside a form's other fields it stands as one of them, where the
/// open month would read as a part of another kind. A null [onChanged] holds
/// it and dims it. A screen reader hears a button named [labelText] with the
/// span, each day in full, as its value.
///
/// ```dart
/// LedgerDateRangeField(labelText: 'Statement period', value: period, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (span) => setState(() => period = span))
/// ```
class LedgerDateRangeField extends StatefulWidget {
  /// A field named [labelText] showing [value]; null shows [hintText].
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
    this.unit = 'nights',
    this.spanLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The span chosen, or null while none is; a span with no end yet shows as
  /// none.
  final LedgerDateRange? value;

  /// Told the span chosen, both its ends set; null holds the field and dims
  /// it.
  final ValueChanged<LedgerDateRange>? onChanged;

  /// The earliest day that may be chosen.
  final DateTime firstDate;

  /// The latest day that may be chosen.
  final DateTime lastDate;

  /// What the span is of, over the line in the small capitals; its spoken
  /// name and its sheet's title.
  final String? labelText;

  /// Shown while no span is chosen; ui_core's `dateRangePickerHelpText`
  /// ("Select range" in English) when null.
  final String? hintText;

  /// Help under the rule.
  final String? helperText;

  /// What is wrong, under the rule in the danger red.
  final String? errorText;

  /// Whether a span must be chosen.
  final bool isRequired;

  /// The day the sheet's month rings; none when null.
  final DateTime? currentDate;

  /// The word after the count in the sheet's head, as
  /// [LedgerDateRangePicker.unit] reads it.
  final String unit;

  /// The count's words in the sheet's head, as
  /// [LedgerDateRangePicker.spanLabel] writes them.
  final String Function(int nights)? spanLabel;

  /// Its focus; the field's own when null. The caller's to dispose.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.textField`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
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

  // The month in a sheet, standing on the span: a press there starts a new
  // one, the next ends it, and Done takes it once both ends are struck.
  Future<void> _raise() async {
    final draft = ValueNotifier<LedgerDateRange?>(widget.value);
    final title =
        widget.labelText ??
        RawWidgetsLocalizations.of(context).dateRangePickerHelpText;
    setState(() => _open = true);
    final picked = await LedgerSheet.show<LedgerDateRange>(
      context,
      title: title,
      builder: (sheetContext) => [
        // The draft goes back in, so the month keeps a half-chosen span
        // whenever the sheet builds again.
        ValueListenableBuilder<LedgerDateRange?>(
          valueListenable: draft,
          builder: (context, span, _) => LedgerDateRangePicker(
            value: span,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            currentDate: widget.currentDate,
            unit: widget.unit,
            spanLabel: widget.spanLabel,
            onChanged: (next) => draft.value = next,
          ),
        ),
      ],
      foot: (sheetContext) => [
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
    draft.dispose();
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
    return _ledgerPickedLine(
      context,
      labelText: widget.labelText,
      hintText: widget.hintText ?? raw.dateRangePickerHelpText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      isRequired: widget.isRequired,
      focusNode: _focus,
      autofocus: widget.autofocus,
      open: _open,
      style: widget.style,
      onTap: widget.onChanged == null ? null : _raise,
      shown: whole
          ? '${start.year == end.year ? raw.formatShortMonthDay(start) : raw.formatMediumDate(start)}'
                ' – ${raw.formatMediumDate(end)}'
          : null,
      spoken: whole
          ? '${raw.formatFullDate(start)} – ${raw.formatFullDate(end)}'
          : null,
    );
  }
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
      line: parts.control,
      style: ledgerLayered(style, t.components.textField),
    ),
    child: LedgerPressable(
      onTap: onTap,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: labelText == null ? hintText : null,
      value: spoken,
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
