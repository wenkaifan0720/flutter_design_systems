import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'choices.dart';
import 'common.dart';
import 'dates.dart';
import 'field.dart';
import 'menus.dart';
import 'named_ranges.dart';
import 'pickers.dart';

/// A time of day, as the time pickers take it: an hour from 0 to 23 and a
/// minute.
typedef StreamlineTimeOfDay = RawTimeOfDay;

/// The box of a date or time field, with [glyph] at its end.
class _Dial extends StatelessWidget {
  const _Dial({
    required this.kind,
    required this.states,
    required this.enabled,
    required this.error,
    required this.glyph,
    required this.child,
    this.open,
    this.button,
    this.air = fieldAir,
    this.start = 18,
  });

  // The kind of part it is drawn for, whose choice to sit in a seat it
  // follows (StreamlineMerges.byKind).
  final Type kind;

  final Set<WidgetState> states;
  final bool enabled;
  final bool error;
  final StreamlineIconData glyph;
  final Widget child;

  /// Whether what the field opens is open, which keeps the button with [glyph]
  /// down. Null for a field that opens nothing: it shows [glyph] without a
  /// button.
  final bool? open;

  /// A button of its own in place of [glyph], for a field that is typed in.
  final Widget? button;

  /// The space above and below [child].
  final double air;

  /// The space before [child].
  final double start;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, kind);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final window = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: m.theme.density.height(fieldHeight, least: 24),
      ),
      child: MetalPart(
        states: enabled ? states : const {WidgetState.disabled},
        // With a key on it, the key answers the mouse, not the glass.
        reactive: open == null && button == null,
        travel: (_) => 0,
        paint: (c, s, v) {
          final r = rr(Offset.zero & s, m.theme.shapes.field);
          m.window(c, r, v, seated, error: error, rtl: rtl);
        },
        builder: (context, v) => Padding(
          padding: EdgeInsetsDirectional.only(
            start: start,
            end: open == null && button == null
                ? (error ? Metal.windowJewelRoom : 0) + 14
                : windowKeyEnd(error: error),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: airOf(m.theme, air)),
                  child: child,
                ),
              ),
              const Gap(8),
              if (button case final button?)
                AppContent.lit(child: button)
              else if (open case final open?)
                AppContent.lit(
                  child: DropKey(
                    v: PV(press: open ? 1 : v.press, enabled: v.enabled),
                    glyph: glyph,
                  ),
                )
              else
                StreamlineIcon(glyph, size: 20, color: m.colors.inkSoft),
            ],
          ),
        ),
      ),
    );
    return open == null ? window : PartHover(child: window);
  }
}

/// The box of a field that opens a picker, with the value or a hint.
class _Opener extends StatelessWidget {
  const _Opener({
    required this.kind,
    required this.anchor,
    required this.enabled,
    required this.error,
    required this.glyph,
    this.text,
    this.spoken,
    this.hint,
    this.focusNode,
  });

  // The kind of part it is drawn for, whose choice to sit in a seat it
  // follows (StreamlineMerges.byKind).
  final Type kind;

  final RawOverlayAnchor anchor;
  final bool enabled;
  final bool error;
  final StreamlineIconData glyph;
  final String? text;
  final String? spoken;
  final String? hint;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    // Its frame names it by the field's label, with the help or error as
    // its hint; the button says only its value.
    return RawButton(
      focusNode: focusNode,
      onPressed: enabled ? anchor.toggle : null,
      expanded: anchor.isOpen,
      semanticValue: spoken ?? text,
      isError: error,
      builder: (context, states, _) => _Dial(
        kind: kind,
        states: {...states, if (anchor.isOpen) WidgetState.focused},
        enabled: enabled,
        error: error,
        glyph: glyph,
        open: anchor.isOpen,
        // A value is heard once, in full, as the button's value.
        child: ExcludeSemantics(
          excluding: text != null,
          child: Text(
            spacedTime(text ?? hint ?? ''),
            style: m.theme.textTheme.body.copyWith(
              fontSize: 16,
              color: text == null ? m.colors.inkSoft : m.colors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(RawPopoverInfo info) {
  final field = info.anchorRect.width;
  return info.maxSize.width < 464 && field >= 304 && field < info.maxSize.width
      ? field
      : info.maxSize.width;
}

/// The surface a picker opens on, under its field, with its buttons at the
/// [foot]. Where there isn't enough height, what is above the buttons scrolls.
Widget _plate(
  BuildContext context,
  RawPopoverInfo info,
  Widget child, {
  Widget? foot,
}) => AppContent(
  // The plate is a menu's, not the window's: in the app's own theme.
  child: StreamlineMenuSurface(
    animation: info.animation,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: _widest(info),
        maxHeight: info.maxSize.height,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              // The bezel's room on its own: names in a row run on up to it.
              padding: EdgeInsets.fromLTRB(4, 12, 4, foot == null ? 14 : 10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: child,
              ),
            ),
          ),
          if (foot != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: SizedBox(
                width: 7 * CalendarFace.cellOf(context),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  heightFactor: 1,
                  child: foot,
                ),
              ),
            ),
        ],
      ),
    ),
  ),
);

// A calendar keeps its own width (seven days, or two months of them) and
// its whole height, taking the other side of its field when it must.
const RawPopoverPlacement _under = RawPopoverPlacement(
  gap: 6,
  align: RawPopoverAlign.start,
  fit: RawPopoverFit.whole,
  matchAnchorWidth: false,
);

/// The buttons of a picker, Cancel and OK.
class _Keys extends StatelessWidget {
  const _Keys({required this.onCancel, required this.onCommit});

  final VoidCallback onCancel;
  final VoidCallback? onCommit;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return OverflowBar(
      alignment: MainAxisAlignment.end,
      spacing: 8,
      overflowSpacing: 8,
      overflowAlignment: OverflowBarAlignment.end,
      children: [
        StreamlineButton.text(
          small: true,
          onPressed: onCancel,
          child: Text(words.cancelButtonLabel),
        ),
        StreamlineButton.primary(
          small: true,
          onPressed: onCommit,
          child: Text(words.okButtonLabel),
        ),
      ],
    );
  }
}

/// A field that opens a calendar to choose a day. Choosing one closes it. With
/// [unit] it is for a whole week, month, quarter or year, and [value] is its
/// first day.
///
/// ```dart
/// StreamlineDatePicker(
///   label: 'Departs',
///   value: departure,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2030),
///   onChanged: (d) => setState(() => departure = d),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineDatePicker extends StatelessWidget {
  /// A field with [value], a day from [firstDate] to [lastDate].
  const StreamlineDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.clearable = false,
    this.focusNode,
    this.style,
  });

  /// The chosen day.
  final DateTime? value;

  /// Called with the chosen day, or with null when it is cleared; null disables
  /// the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The label above it.
  final String? label;

  /// Shown while no day is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen. Of a month, a quarter or a year it gets the
  /// first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether the calendar has a button that clears the day.
  final bool clearable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [StreamlineThemeData.datePickerStyle]. Uses
  /// `backgroundColor` for the field, `foregroundColor`, `textStyle`,
  /// `borderRadius` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).datePickerStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final v = value;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      labelCursor: SystemMouseCursors.click,
      window: RawPopover(
        semanticLabel: label,
        placement: _under,
        anchorBuilder: (context, anchor) => _Opener(
          kind: StreamlineDatePicker,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: StreamlineIcons.calendar,
          text: v == null
              ? null
              : RawPeriodWords.of(context).dateLabel(
                  v,
                  unit: unit,
                  firstWeekday: firstWeekday,
                  numbersWeeks: showWeekNumbers ?? true,
                ),
          // A day is heard with its weekday.
          spoken: v == null || unit != RawCalendarUnit.day
              ? null
              : words.formatFullDate(v),
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _plate(
          context,
          info,
          StreamlineCalendar(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedDate: v,
            unit: unit,
            currentDate: currentDate,
            selectableDayPredicate: selectableDayPredicate,
            firstWeekday: firstWeekday,
            showWeekNumbers: showWeekNumbers,
            autofocus: true,
            onDateChanged: (day) {
              info.close();
              change?.call(day);
            },
          ),
          foot: clearable && v != null
              ? StreamlineButton.text(
                  small: true,
                  onPressed: () {
                    info.close();
                    change?.call(null);
                  },
                  child: Text(words.clearButtonTooltip),
                )
              : null,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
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
      );
  }
}

/// A field that opens a calendar to choose a range of days. The first press
/// chooses the start, the second the end and closes it. Two months stand side
/// by side where there is space. With [unit] the range is of whole weeks, months,
/// quarters or years.
///
/// {@category Inputs}
class StreamlineDateRangePicker extends StatelessWidget {
  /// A field with [value], a range of days from [firstDate] to [lastDate].
  const StreamlineDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.selectableDayPredicate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.focusNode,
    this.style,
  });

  /// The chosen range.
  final StreamlineDateRange? value;

  /// Called with the chosen range; null disables the field.
  final ValueChanged<StreamlineDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The label above it.
  final String? label;

  /// Shown while no range is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen. Of a month, a quarter or a year it gets the
  /// first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the user's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the
  /// numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges to choose by name, as "Last 7 days". They stand beside the calendar
  /// or in a row above it, and the one with the chosen days is marked. The
  /// default is none.
  final List<RawNamedDateRange> namedRanges;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [StreamlineThemeData.datePickerStyle]. Uses the same as
  /// [StreamlineDatePicker.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).datePickerStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final v = value;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      labelCursor: SystemMouseCursors.click,
      window: RawPopover(
        semanticLabel: label,
        placement: _under,
        anchorBuilder: (context, anchor) => _Opener(
          kind: StreamlineDateRangePicker,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: StreamlineIcons.calendar,
          text: v == null
              ? null
              : unit != RawCalendarUnit.day
              ? RawPeriodWords.of(context).rangeLabel(
                  RawDateRange(v.start, v.end),
                  unit: unit,
                  firstWeekday: firstWeekday,
                  numbersWeeks: showWeekNumbers ?? true,
                )
              : '${words.formatMediumDate(v.start)} – '
                    '${words.formatMediumDate(v.end)}',
          spoken: v == null || unit != RawCalendarUnit.day
              ? null
              : '${words.dateRangeStartLabel} ${words.formatFullDate(v.start)}'
                    '${words.listSeparator}${words.dateRangeEndLabel} '
                    '${words.formatFullDate(v.end)}',
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _plate(
          context,
          info,
          StreamlineCalendar.range(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedRange: v,
            unit: unit,
            currentDate: currentDate,
            selectableDayPredicate: selectableDayPredicate,
            firstWeekday: firstWeekday,
            showWeekNumbers: showWeekNumbers,
            months:
                info.maxSize.width >=
                    2 *
                            CalendarFace.columnsOf(unit, showWeekNumbers) *
                            CalendarFace.cellOf(context) +
                        60 +
                        (namedRanges.isEmpty ? 0 : StreamlineNamedRanges.room)
                ? 2
                : 1,
            namedRanges: namedRanges,
            autofocus: true,
            onRangeChanged: (span) {
              info.close();
              change?.call(span);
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
      ..add(DiagnosticsProperty<StreamlineDateRange>('value', value))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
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
      );
  }
}

/// The wheels for a time: hours, minutes and, in a 12-hour clock, AM or PM, in
/// the order of the user's language.
class _TimeDrums extends StatelessWidget {
  const _TimeDrums({
    required this.value,
    required this.onChanged,
    required this.h24,
    required this.minuteStep,
    required this.rows,
    this.autofocus = false,
  });

  final StreamlineTimeOfDay value;
  final ValueChanged<StreamlineTimeOfDay> onChanged;
  final bool h24;
  final int minuteStep;
  final int rows;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final pattern = words.timeFieldPattern(
      alwaysUse24HourFormat: h24,
      showSeconds: false,
    );
    final clock = RegExp('[hHkK]').firstMatch(pattern)?.group(0) ?? 'H';
    final twelve = clock == 'h' || clock == 'K';
    final padded = pattern.contains('$clock$clock');
    // The clock starts at 1 where midnight is 12 or 24.
    final named = clock == 'h' || clock == 'k';
    String two(int v) => v < 10
        ? '${words.formatDecimal(0)}${words.formatDecimal(v)}'
        : words.formatDecimal(v);
    final half = twelve ? 12 : 24;
    final hours = StreamlineWheelColumn(
      itemCount: half,
      itemLabel: (i) {
        final shown = named && i == 0 ? half : i;
        return padded ? two(shown) : words.formatDecimal(shown);
      },
      looping: true,
      semanticLabel: words.timePickerHourLabel,
    );
    final minutes = StreamlineWheelColumn(
      itemCount: 60 ~/ minuteStep,
      itemLabel: (i) => two(i * minuteStep),
      looping: true,
      semanticLabel: words.timePickerMinuteLabel,
    );
    final day = StreamlineWheelColumn(
      itemCount: 2,
      itemLabel: (i) => i == 0
          ? words.anteMeridiemAbbreviation
          : words.postMeridiemAbbreviation,
      semanticLabel: words.timeFieldDayPeriodLabel,
    );
    final first = twelve && pattern.indexOf('a') < pattern.indexOf(clock);
    final at = [
      value.hour % half,
      value.minute ~/ minuteStep,
      if (twelve) value.hour ~/ 12,
    ];
    // A clock's hours stand left of its minutes in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: StreamlineWheelPicker(
        visibleItemCount: rows,
        autofocus: autofocus,
        columns: [if (first) day, hours, minutes, if (twelve && !first) day],
        selection: first ? [at[2], at[0], at[1]] : at,
        onChanged: (s) {
          final [hour, minute, ...rest] = first ? [s[1], s[2], s[0]] : s;
          onChanged(
            StreamlineTimeOfDay(
              hour: hour + (rest.isEmpty ? 0 : 12 * rest.single),
              minute: minute * minuteStep,
            ),
          );
        },
      ),
    );
  }
}

// Enter keeps the choice from any drum.
Widget _commits(VoidCallback? commit, Widget child) => CallbackShortcuts(
  bindings: {
    if (commit != null) ...{
      // Not as it repeats: Enter may still be down from opening the wheels.
      const SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
          commit,
      const SingleActivator(
        LogicalKeyboardKey.numpadEnter,
        includeRepeats: false,
      ): commit,
    },
  },
  child: child,
);

/// A field that opens wheels to choose a time. OK or Enter keeps the choice,
/// Cancel or Escape drops it.
///
/// It follows the platform's 12- or 24-hour clock unless
/// [alwaysUse24HourFormat] is given. To type a time, use [StreamlineTimeField].
///
/// ```dart
/// StreamlineTimePicker(
///   label: 'Leaves at',
///   value: leaves,
///   onChanged: (t) => setState(() => leaves = t),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineTimePicker extends StatelessWidget {
  /// A field with [value].
  const StreamlineTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.minuteStep = 1,
    this.alwaysUse24HourFormat,
    this.focusNode,
    this.style,
  }) : assert(minuteStep > 0 && 60 % minuteStep == 0);

  /// The chosen time.
  final StreamlineTimeOfDay? value;

  /// Called with the chosen time; null disables the field.
  final ValueChanged<StreamlineTimeOfDay>? onChanged;

  /// The label above it.
  final String? label;

  /// Shown while no time is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The steps of the minutes, a number that divides 60.
  final int minuteStep;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [StreamlineThemeData.timeFieldStyle]. Uses the same as
  /// [StreamlineTimeField.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).timeFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final h24 =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final change = onChanged;
    final v = value;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      labelCursor: SystemMouseCursors.click,
      window: RawPopover(
        semanticLabel: label,
        placement: _under,
        anchorBuilder: (context, anchor) => _Opener(
          kind: StreamlineTimePicker,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: StreamlineIcons.clock,
          text: v == null
              ? null
              : words.formatTimeOfDay(v, alwaysUse24HourFormat: h24),
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _TimeDraft(
          info: info,
          value: v ?? const StreamlineTimeOfDay(hour: 12, minute: 0),
          h24: h24,
          minuteStep: minuteStep,
          onCommit: (t) {
            info.close();
            change?.call(t);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<StreamlineTimeOfDay>('value', value))
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 1));
  }
}

/// What a time picker opens. The wheels change a draft until OK.
class _TimeDraft extends StatefulWidget {
  const _TimeDraft({
    required this.info,
    required this.value,
    required this.h24,
    required this.minuteStep,
    required this.onCommit,
  });

  final RawPopoverInfo info;
  final StreamlineTimeOfDay value;
  final bool h24;
  final int minuteStep;
  final ValueChanged<StreamlineTimeOfDay> onCommit;

  @override
  State<_TimeDraft> createState() => _TimeDraftState();
}

class _TimeDraftState extends State<_TimeDraft> {
  late StreamlineTimeOfDay _draft = StreamlineTimeOfDay(
    hour: widget.value.hour,
    minute: widget.value.minute ~/ widget.minuteStep * widget.minuteStep,
  );

  void _commit() => widget.onCommit(_draft);

  @override
  Widget build(BuildContext context) => _plate(
    context,
    widget.info,
    SizedBox(
      width: 7 * CalendarFace.cellOf(context),
      child: _commits(
        _commit,
        _TimeDrums(
          value: _draft,
          h24: widget.h24,
          minuteStep: widget.minuteStep,
          rows: 5,
          autofocus: true,
          onChanged: (t) => setState(() => _draft = t),
        ),
      ),
    ),
    foot: _Keys(onCancel: widget.info.close, onCommit: _commit),
  );
}

/// A field that opens a calendar over wheels to choose a day and a time. OK
/// keeps the choice, Cancel or Escape drops it.
///
/// {@category Inputs}
class StreamlineDateTimePicker extends StatelessWidget {
  /// A field with [value], on a day from [firstDate] to [lastDate].
  const StreamlineDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.selectableDayPredicate,
    this.minuteStep = 1,
    this.alwaysUse24HourFormat,
    this.focusNode,
    this.style,
  }) : assert(minuteStep > 0 && 60 % minuteStep == 0);

  /// The chosen day and time.
  final DateTime? value;

  /// Called with the chosen day and time; null disables the field.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The steps of the minutes, a number that divides 60.
  final int minuteStep;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  static const StreamlineTimeOfDay _noon = StreamlineTimeOfDay(
    hour: 12,
    minute: 0,
  );

  /// Its style, over [StreamlineThemeData.datePickerStyle]. Uses the same as
  /// [StreamlineDatePicker.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).datePickerStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final h24 =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final change = onChanged;
    final v = value;
    // A day and its time are joined as a list's parts are, but for the
    // languages whose lists take an ideographic comma: there, by a space.
    final join = words.listSeparator == '、' ? ' ' : words.listSeparator;
    String time(DateTime t) => words.formatTimeOfDay(
      StreamlineTimeOfDay.fromDateTime(t),
      alwaysUse24HourFormat: h24,
    );
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      labelCursor: SystemMouseCursors.click,
      window: RawPopover(
        semanticLabel: label,
        placement: _under,
        anchorBuilder: (context, anchor) => _Opener(
          kind: StreamlineDateTimePicker,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: StreamlineIcons.calendar,
          text: v == null
              ? null
              : '${words.formatMediumDate(v)}$join${time(v)}',
          spoken: v == null
              ? null
              : '${words.formatFullDate(v)}$join${time(v)}',
          hint: hintText,
        ),
        overlayBuilder: (context, info) => RawDateTimePicker(
          initialValue: v,
          initialTime: v == null ? _noon : null,
          firstDate: firstDate,
          lastDate: lastDate,
          currentDate: currentDate,
          selectable: selectableDayPredicate,
          onCommit: (when) {
            info.close();
            change?.call(when);
          },
          onCancel: info.close,
          builder: (context, picker) => _plate(
            context,
            info,
            // As wide as the month over the drums.
            SizedBox(
              width: 7 * CalendarFace.cellOf(context),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CalendarFace(
                    controller: picker.calendar,
                    range: false,
                    autofocus: true,
                  ),
                  const Gap(12),
                  _commits(
                    picker.commit,
                    _TimeDrums(
                      value: picker.time ?? _noon,
                      h24: h24,
                      minuteStep: minuteStep,
                      rows: 3,
                      onChanged: picker.onTimeChanged,
                    ),
                  ),
                ],
              ),
            ),
            foot: _Keys(onCancel: picker.cancel, onCommit: picker.commit),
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
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 1));
  }
}

/// Whether a date or time is being typed. The pieces then move apart, to make
/// space for the lit one.
class _Typing extends InheritedWidget {
  const _Typing({required this.on, required super.child});

  final bool on;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Typing>()?.on ?? true;

  @override
  bool updateShouldNotify(_Typing old) => old.on != on;
}

/// How long the pieces take to move.
Duration _apart(BuildContext context) => rawReduceMotionOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 120);

/// The pieces of a typed date or time. They stand apart while it is typed, and
/// close together otherwise.
class _Parts extends StatelessWidget {
  const _Parts({required this.typing, required this.child});

  final bool typing;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedPadding(
    duration: _apart(context),
    curve: Curves.easeOut,
    // Each part keeps 4 to its sides while typed in.
    padding: EdgeInsetsDirectional.only(start: typing ? 0 : 4),
    child: _Typing(on: typing, child: child),
  );
}

/// One piece of a typed date or time, as the hour. The one being typed has the
/// accent colour behind it.
class _Segment extends StatelessWidget {
  const _Segment(this.segment);

  final RawDateSegmentDetails segment;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.colors;
    final lit = segment.states.contains(WidgetState.focused);
    return StreamlinePaint(
      painter: lit ? _LitSegment(m) : null,
      child: AnimatedPadding(
        duration: _apart(context),
        curve: Curves.easeOut,
        // As high as the window, for a finger.
        padding: EdgeInsets.symmetric(
          horizontal: _Typing.of(context) ? 4 : 0,
          vertical: airOf(m.theme),
        ),
        child: Text(
          segment.text,
          style: m.theme.textTheme.body.copyWith(
            fontSize: 16,
            color: lit
                ? c.onAccent
                : segment.isPlaceholder
                ? c.inkSoft
                : c.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _LitSegment extends CustomPainter {
  _LitSegment(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    // Clear of the stroke or the colon on either side.
    final glass = Rect.fromLTRB(1, 11, s.width - 1, s.height - 11);
    final pane = rr(glass, m.corner(5));
    c.rrect(pane, vgrad(glass, [lighten(m.accent, 0.08), m.accent]));
    innerShadowAll(c, pane, 1.4, const Color(0x4D000000), dy: 1);
  }

  @override
  bool shouldRepaint(_LitSegment old) => old.m != m;
}

Widget _literal(BuildContext context, String literal) =>
    literal.trim().isEmpty ? _Space(literal) : _Literal(literal);

/// The space between two pieces, which goes while they stand apart.
class _Space extends StatelessWidget {
  const _Space(this.literal);

  final String literal;

  @override
  Widget build(BuildContext context) => AnimatedAlign(
    duration: _apart(context),
    curve: Curves.easeOut,
    alignment: AlignmentDirectional.centerStart,
    widthFactor: _Typing.of(context) ? 0 : 1,
    heightFactor: 1,
    child: _Literal(spacedTime(literal)),
  );
}

/// The sign between two pieces, as a colon, fainter while they are typed.
class _Literal extends StatelessWidget {
  const _Literal(this.literal);

  final String literal;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return AnimatedDefaultTextStyle(
      duration: _apart(context),
      style: m.theme.textTheme.body.copyWith(
        fontSize: 16,
        color: _Typing.of(context) ? m.colors.inkSoft : m.colors.ink,
      ),
      child: Text(literal),
    );
  }
}

Widget _typed(
  Set<WidgetState> states,
  Widget segments, {
  required Type kind,
  required bool enabled,
  required bool error,
  required StreamlineIconData glyph,
  Widget? button,
}) => _Dial(
  kind: kind,
  states: states,
  enabled: enabled,
  error: error,
  glyph: glyph,
  button: button,
  air: 0,
  // The first figure stands where a picker's does.
  start: 14,
  child: Align(
    alignment: AlignmentDirectional.centerStart,
    heightFactor: 1,
    child: _Parts(
      typing: states.contains(WidgetState.focused),
      child: segments,
    ),
  ),
);

/// A field to type a time into, piece by piece. Digits fill the lit piece, and
/// the arrow keys change it.
///
/// It follows the platform's 12- or 24-hour clock unless
/// [alwaysUse24HourFormat] is given.
///
/// {@category Inputs}
class StreamlineTimeField extends StatelessWidget {
  /// A field with [value].
  const StreamlineTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.helperText,
    this.errorText,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.style,
  });

  /// The time.
  final StreamlineTimeOfDay? value;

  /// Called with each new time, or with null when it is cleared; null disables
  /// the field.
  final ValueChanged<StreamlineTimeOfDay?>? onChanged;

  /// The label above it.
  final String? label;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.timeFieldStyle]. Uses
  /// `backgroundColor` for the field, `foregroundColor`, `textStyle`,
  /// `borderRadius` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).timeFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) => FieldFrame(
    label: label,
    helperText: helperText,
    errorText: errorText,
    enabled: onChanged != null,
    window: RawTimeField(
      value: value,
      onChanged: onChanged,
      showSeconds: showSeconds,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
      semanticLabel: semanticLabel ?? label,
      frameBuilder: (context, states, segments) => _typed(
        kind: StreamlineTimeField,
        states,
        segments,
        enabled: onChanged != null,
        error: errorText != null,
        glyph: StreamlineIcons.clock,
      ),
      literalBuilder: _literal,
      segmentBuilder: (context, segment) => _Segment(segment),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<StreamlineTimeOfDay>('value', value));
  }
}

/// A field to type a date into, piece by piece, in the order of the user's
/// language. Digits fill the lit piece, and the arrow keys change it.
///
/// {@category Inputs}
class StreamlineDateField extends StatelessWidget {
  /// A field with [value].
  const StreamlineDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.label,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  });

  /// The date.
  final DateTime? value;

  /// Called with each new date, or with null when it is cleared; null disables
  /// the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// The label above it.
  final String? label;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.timeFieldStyle]. Uses the same as
  /// [StreamlineTimeField.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).timeFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) => FieldFrame(
    label: label,
    helperText: helperText,
    errorText: errorText,
    enabled: onChanged != null,
    window: RawDateField(
      value: value,
      onChanged: onChanged,
      firstDate: firstDate,
      lastDate: lastDate,
      semanticLabel: semanticLabel ?? label,
      frameBuilder: (context, states, segments) => _typed(
        kind: StreamlineDateField,
        states,
        segments,
        enabled: onChanged != null,
        error: errorText != null,
        glyph: StreamlineIcons.calendar,
      ),
      literalBuilder: _literal,
      segmentBuilder: (context, segment) => _Segment(segment),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateTime>('value', value));
  }
}

/// A field to type a start and an end into, such as opening hours, with a button
/// that opens wheels for both. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the
/// field says so.
///
/// ```dart
/// StreamlineTimeRangePicker(
///   label: 'Open',
///   value: hours,
///   onChanged: (next) => setState(() => hours = next),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const StreamlineTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.helperText,
    this.errorText,
    this.minuteStep = 1,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.style,
  }) : assert(minuteStep > 0 && 60 % minuteStep == 0);

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label above it.
  final String? label;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The steps of the minutes on the wheels, a number that divides 60.
  final int minuteStep;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.timeFieldStyle]. Uses the same as
  /// [StreamlineTimeField.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).timeFieldStyle],
    (context) =>
        RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build),
    ground: DressedGround.window,
  );

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final h24 =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? periods.sameTimesLabel : null);
    final m = Metal.of(context);
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: error,
      enabled: enabled,
      window: RawPopover(
        semanticLabel: label ?? semanticLabel,
        placement: _under,
        anchorBuilder: (context, anchor) => RawTimeRangeField(
          value: range,
          onChanged: change,
          alwaysUse24HourFormat: h24,
          semanticLabel: semanticLabel ?? label,
          frameBuilder: (context, states, times) => _typed(
            kind: StreamlineTimeRangePicker,
            states,
            // On one line, or under one another where that is too long.
            RawWrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                times,
                if (range != null && !isWrong)
                  // A screen reader hears it with the range.
                  ExcludeSemantics(
                    child: Padding(
                      // Clear of the window's foot on a line of its own.
                      padding: EdgeInsetsDirectional.only(
                        start: states.contains(WidgetState.focused) ? 4 : 0,
                        top: 6,
                        bottom: 6,
                      ),
                      child: Text(
                        [
                          periods.durationLabel(range.duration),
                          if (range.endsNextDay) periods.nextDayLabel,
                        ].join(' · '),
                        style: m.theme.textTheme.body.copyWith(
                          color: m.colors.inkSoft,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            enabled: enabled,
            error: error != null,
            glyph: StreamlineIcons.clock,
            button: RawButton(
              onPressed: enabled ? anchor.toggle : null,
              semanticLabel: words.timePickerDialHelpText,
              expanded: anchor.isOpen,
              minimumSize: const Size.square(40),
              builder: (context, states, _) => MetalPart(
                // The window dims the key with the rest of it.
                states: enabled ? states : const {},
                // The key in it answers the mouse.
                reactive: false,
                paint: (c, s, v) {},
                builder: (context, v) => DropKey(
                  v: PV(
                    press: anchor.isOpen ? 1 : v.press,
                    focus: v.focus,
                    enabled: enabled,
                  ),
                  glyph: StreamlineIcons.clock,
                ),
              ),
            ),
          ),
          separatorBuilder: (context) => const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: _Literal('–'),
          ),
          literalBuilder: _literal,
          segmentBuilder: (context, segment) => _Segment(segment),
        ),
        overlayBuilder: (context, info) => _TimeRangeDraft(
          info: info,
          value: range,
          h24: h24,
          minuteStep: minuteStep,
          onCommit: (next) {
            info.close();
            change?.call(next);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 1));
  }
}

/// What a time range picker opens: one set of wheels for the start and the end.
/// They change a draft until OK.
class _TimeRangeDraft extends StatefulWidget {
  const _TimeRangeDraft({
    required this.info,
    required this.value,
    required this.h24,
    required this.minuteStep,
    required this.onCommit,
  });

  final RawPopoverInfo info;
  final RawTimeRange? value;
  final bool h24;
  final int minuteStep;
  final ValueChanged<RawTimeRange> onCommit;

  @override
  State<_TimeRangeDraft> createState() => _TimeRangeDraftState();
}

class _TimeRangeDraftState extends State<_TimeRangeDraft> {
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
          StreamlineTimeOfDay(hour: next % 24, minute: 0),
          StreamlineTimeOfDay(hour: (next + 1) % 24, minute: 0),
        );
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    String named(String name, StreamlineTimeOfDay time) =>
        '$name ${words.formatTimeOfDay(time, alwaysUse24HourFormat: widget.h24)}';
    final commit = _draft.isEmpty ? null : () => widget.onCommit(_draft);
    return _plate(
      context,
      widget.info,
      SizedBox(
        width: 7 * CalendarFace.cellOf(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            StreamlineSegmentedButton(
              expanded: true,
              options: [
                StreamlineToggleOption(
                  value: false,
                  label: named(periods.startTimeLabel, _draft.start),
                ),
                StreamlineToggleOption(
                  value: true,
                  label: named(periods.endTimeLabel, _draft.end),
                ),
              ],
              value: _isEnd,
              onChanged: (isEnd) => setState(() => _isEnd = isEnd),
            ),
            _commits(
              commit,
              _TimeDrums(
                value: _isEnd ? _draft.end : _draft.start,
                h24: widget.h24,
                minuteStep: widget.minuteStep,
                rows: 5,
                autofocus: true,
                onChanged: (time) => setState(
                  () => _draft = _isEnd
                      ? RawTimeRange(_draft.start, time)
                      : RawTimeRange(time, _draft.end),
                ),
              ),
            ),
          ],
        ),
      ),
      foot: _Keys(onCancel: widget.info.close, onCommit: commit),
    );
  }
}
