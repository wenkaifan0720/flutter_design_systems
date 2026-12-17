import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import 'button.dart';
import 'common.dart';
import 'dates.dart';
import 'field.dart';
import 'menus.dart';
import 'pickers.dart';

/// A time of day, as the time pickers take it: an hour from 0 to 23 and a
/// minute.
typedef StreamlineTimeOfDay = RawTimeOfDay;

/// The glass a date or a time stands behind, with [glyph] at its end.
class _Dial extends StatelessWidget {
  const _Dial({
    required this.kind,
    required this.states,
    required this.enabled,
    required this.error,
    required this.glyph,
    required this.child,
    this.open,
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

  /// Whether the plate the window opens is open: its [glyph] is on a key
  /// that is held in meanwhile. Null where it opens nothing: the glyph is
  /// printed on the dial.
  final bool? open;

  /// The room over and under [child].
  final double air;

  /// The room before [child].
  final double start;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, kind);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final window = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: fieldHeight),
      child: MetalPart(
        states: enabled ? states : const {WidgetState.disabled},
        // With a key on it, the key answers the mouse, not the glass.
        reactive: open == null,
        travel: (_) => 0,
        paint: (c, s, v) {
          final r = rr(Offset.zero & s, m.theme.shapes.field);
          m.window(c, r, v, seated, error: error, rtl: rtl);
        },
        builder: (context, v) => Padding(
          padding: EdgeInsetsDirectional.only(
            start: start,
            end: open == null
                ? (error ? Metal.windowJewelRoom : 0) + 14
                : windowKeyEnd(error: error),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: air),
                  child: child,
                ),
              ),
              const Gap(8),
              if (open case final open?)
                DropKey(
                  v: PV(press: open ? 1 : v.press, enabled: v.enabled),
                  glyph: glyph,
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

/// A field's window that opens a plate: the value, or a hint.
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

/// The enamel plate a picker opens on, under its field, with its keys at its
/// [foot]. Where neither side of the field holds it, it keeps to the room
/// there: what is over the keys scrolls, and the keys stay in reach.
Widget _plate(
  BuildContext context,
  RawPopoverInfo info,
  Widget child, {
  Widget? foot,
}) => StreamlineMenuSurface(
  animation: info.animation,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: info.maxSize.width,
      maxHeight: info.maxSize.height,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(14, 12, 14, foot == null ? 14 : 10),
            child: child,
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
);

// A calendar keeps its own width (seven days, or two months of them) and
// its whole height, taking the other side of its field when it must.
const RawPopoverPlacement _under = RawPopoverPlacement(
  gap: 6,
  align: RawPopoverAlign.start,
  fit: RawPopoverFit.whole,
  matchAnchorWidth: false,
);

/// The keys at a plate's foot: one keeps the choice, one drops it.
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

/// A field that opens a calendar to choose a day. Choosing one closes it.
///
/// ```dart
/// StreamlineDatePicker(
///   label: 'Departs',
///   value: departure,
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2027, 12, 31),
///   onChanged: (d) => setState(() => departure = d),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineDatePicker extends StatelessWidget {
  /// A field holding [value], one of the days from [firstDate] to
  /// [lastDate].
  const StreamlineDatePicker({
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
    this.clearable = false,
    this.focusNode,
  });

  /// The chosen day.
  final DateTime? value;

  /// Called with the day chosen, or null when cleared; null turns it off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The words above the window.
  final String? label;

  /// Shown while no day is chosen.
  final String? hintText;

  /// Help below the window.
  final String? helperText;

  /// An error below the window, in place of [helperText].
  final String? errorText;

  /// Today; the clock's day when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the calendar offers a key to clear the day.
  final bool clearable;

  /// The focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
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
          text: v == null ? null : words.formatMediumDate(v),
          spoken: v == null ? null : words.formatFullDate(v),
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _plate(
          context,
          info,
          StreamlineCalendar(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedDate: v,
            currentDate: currentDate,
            selectableDayPredicate: selectableDayPredicate,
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
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate));
  }
}

/// A field that opens a calendar to choose a span of days: the first press
/// takes the start, the second the end and closes it. Two months stand side
/// by side where there is room.
///
/// {@category Inputs}
class StreamlineDateRangePicker extends StatelessWidget {
  /// A field holding [value], a span of the days from [firstDate] to
  /// [lastDate].
  const StreamlineDateRangePicker({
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
    this.focusNode,
  });

  /// The chosen span.
  final StreamlineDateRange? value;

  /// Called with the span chosen; null turns it off.
  final ValueChanged<StreamlineDateRange>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The words above the window.
  final String? label;

  /// Shown while no span is chosen.
  final String? hintText;

  /// Help below the window.
  final String? helperText;

  /// An error below the window, in place of [helperText].
  final String? errorText;

  /// Today; the clock's day when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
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
              : '${words.formatMediumDate(v.start)} – '
                    '${words.formatMediumDate(v.end)}',
          spoken: v == null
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
            currentDate: currentDate,
            selectableDayPredicate: selectableDayPredicate,
            months: info.maxSize.width >= 14 * CalendarFace.cellOf(context) + 60
                ? 2
                : 1,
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
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate));
  }
}

/// A time on drums: its hours, its minutes and, on a 12-hour clock, the half
/// of the day, in the order the language writes them.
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
      const SingleActivator(LogicalKeyboardKey.enter): commit,
      const SingleActivator(LogicalKeyboardKey.numpadEnter): commit,
    },
  },
  child: child,
);

/// A field that opens a clock's drums to choose a time. The choice is kept
/// with the OK key or Enter, and dropped with Cancel or Escape.
///
/// The system's 12- or 24-hour clock decides its form, unless
/// [alwaysUse24HourFormat] says. To type a time instead, use
/// [StreamlineTimeField].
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
  /// A field holding [value].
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
  }) : assert(minuteStep > 0 && 60 % minuteStep == 0);

  /// The chosen time.
  final StreamlineTimeOfDay? value;

  /// Called with the time chosen; null turns it off.
  final ValueChanged<StreamlineTimeOfDay>? onChanged;

  /// The words above the window.
  final String? label;

  /// Shown while no time is chosen.
  final String? hintText;

  /// Help below the window.
  final String? helperText;

  /// An error below the window, in place of [helperText].
  final String? errorText;

  /// The minutes between two rows of the minutes' drum; it divides 60.
  final int minuteStep;

  /// Whether it keeps a 24-hour clock; the system's choice when null.
  final bool? alwaysUse24HourFormat;

  /// The focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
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

/// A time picker's plate: the drums turn a draft.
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

/// A field that opens a calendar over a clock's drums to choose a moment.
/// The choice is kept with the OK key, and dropped with Cancel or Escape.
///
/// {@category Inputs}
class StreamlineDateTimePicker extends StatelessWidget {
  /// A field holding [value], on one of the days from [firstDate] to
  /// [lastDate].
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
  }) : assert(minuteStep > 0 && 60 % minuteStep == 0);

  /// The chosen moment.
  final DateTime? value;

  /// Called with the moment chosen; null turns it off.
  final ValueChanged<DateTime>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The words above the window.
  final String? label;

  /// Shown while no moment is chosen.
  final String? hintText;

  /// Help below the window.
  final String? helperText;

  /// An error below the window, in place of [helperText].
  final String? errorText;

  /// Today; the clock's day when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The minutes between two rows of the minutes' drum; it divides 60.
  final int minuteStep;

  /// Whether it keeps a 24-hour clock; the system's choice when null.
  final bool? alwaysUse24HourFormat;

  /// The focus node.
  final FocusNode? focusNode;

  static const StreamlineTimeOfDay _noon = StreamlineTimeOfDay(
    hour: 12,
    minute: 0,
  );

  @override
  Widget build(BuildContext context) {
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

/// Whether a typed date or time is being typed in. Its parts then stand
/// apart, room for the lit one; at rest they read as a picker's do, 10:00.
class _Typing extends InheritedWidget {
  const _Typing({required this.on, required super.child});

  final bool on;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Typing>()?.on ?? true;

  @override
  bool updateShouldNotify(_Typing old) => old.on != on;
}

/// How long the parts take to move apart or together.
Duration _apart(BuildContext context) => MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 120);

/// A typed date's or time's parts: apart while it is typed in, together at
/// rest, the first figure standing still where a picker's would.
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

/// One part of a typed date or time. The one that takes the typing is lit
/// in the accent from behind.
class _Segment extends StatelessWidget {
  const _Segment(this.segment);

  final RawDateSegmentDetails segment;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.colors;
    final lit = segment.states.contains(WidgetState.focused);
    return InkPaint(
      painter: lit ? _LitSegment(m) : null,
      child: AnimatedPadding(
        duration: _apart(context),
        curve: Curves.easeOut,
        // As high as the window, for a finger.
        padding: EdgeInsets.symmetric(
          horizontal: _Typing.of(context) ? 4 : 0,
          vertical: fieldAir,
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
    final pane = rr(glass, 5);
    c.rrect(pane, vgrad(glass, [lighten(m.accent, 0.08), m.accent]));
    innerShadowAll(c, pane, 1.4, const Color(0x4D000000), dy: 1);
  }

  @override
  bool shouldRepaint(_LitSegment old) => old.m != m;
}

Widget _literal(BuildContext context, String literal) =>
    literal.trim().isEmpty ? _Space(literal) : _Literal(literal);

/// The space between two parts: a word's at rest; none while they are typed
/// in, when the room inside their edges is one already.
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

/// The marks between a typed date's or time's parts: in the ink of the
/// figures at rest, softer while the parts are typed in.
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
}) => _Dial(
  kind: kind,
  states: states,
  enabled: enabled,
  error: error,
  glyph: glyph,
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

/// A time typed part by part: figures fill the part that is lit, the arrow
/// keys step it. The system's 12- or 24-hour clock decides its form, unless
/// [alwaysUse24HourFormat] says.
///
/// {@category Inputs}
class StreamlineTimeField extends StatelessWidget {
  /// A field holding [value].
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
  });

  /// The time.
  final StreamlineTimeOfDay? value;

  /// Called with each new time, or null when it is cleared; null turns it
  /// off.
  final ValueChanged<StreamlineTimeOfDay?>? onChanged;

  /// The words above the window.
  final String? label;

  /// Help below the window.
  final String? helperText;

  /// An error below the window, in place of [helperText].
  final String? errorText;

  /// Whether it takes seconds.
  final bool showSeconds;

  /// Whether it keeps a 24-hour clock; the system's choice when null.
  final bool? alwaysUse24HourFormat;

  /// What a screen reader calls it; [label] when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => FieldFrame(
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

/// A date typed part by part, in the order and with the marks of the app's
/// language: figures fill the part that is lit, the arrow keys step it.
///
/// {@category Inputs}
class StreamlineDateField extends StatelessWidget {
  /// A field holding [value].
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
  });

  /// The date.
  final DateTime? value;

  /// Called with each new date, or null when it is cleared; null turns it
  /// off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first date it takes.
  final DateTime? firstDate;

  /// The last date it takes.
  final DateTime? lastDate;

  /// The words above the window.
  final String? label;

  /// Help below the window.
  final String? helperText;

  /// An error below the window, in place of [helperText].
  final String? errorText;

  /// What a screen reader calls it; [label] when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => FieldFrame(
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
