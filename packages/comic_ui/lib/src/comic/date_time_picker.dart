/// The field for a day and a time, and the one for a range of times.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart';
import 'knobs.dart' show ComicSpace;
import 'localizations.dart';
import 'parts/corners.dart';
import 'parts/field_error.dart';
import 'parts/glyph.dart';
import 'parts/style_guard.dart';
import 'parts/track.dart' show comicFieldTextStartAt;
import 'pickers.dart'
    show
        ComicDatePicker,
        ComicTime,
        ComicTimePicker,
        comicMonthDialogStyleOf,
        comicMonthDialogWidthOf,
        comicMonthWidthOf;
import 'press.dart';
import 'raised.dart';
import 'rows.dart' show ComicFormField;
import 'styled.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawTimeOfDay, RawTimeRange;

/// A day and a time in one field. Both can be typed, or chosen in a dialog that
/// opens from the button at the end and takes effect with Choose.
///
/// [onChanged] is called once both are complete, never with the day alone.
///
/// ```dart
/// ComicDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2030), onChanged: (when) {})
/// ```
class ComicDateTimePicker extends StatelessWidget {
  /// A field with [value].
  const ComicDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.initialTime = const ComicTime(9, 0),
    this.alwaysUse24HourFormat,
  });

  /// The day and time; null while a part of it is empty.
  final DateTime? value;

  /// Called with the day and time once both are complete, and with null when a
  /// part is deleted; null disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it, also the title of the dialog.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The time the dialog offers while [value] is null; null leaves it empty.
  final ComicTime? initialTime;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  Future<void> _open(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final time = initialTime;
    return showComicDialog<void>(
      context,
      builder: (context) => Center(
        // As wide as the month's seven days and the dialog's margins, as
        // the date field's dialog is: the time field measures its room, so
        // the dialog can't ask its content for an intrinsic width.
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: comicMonthDialogWidthOf(context),
          ),
          child: RawDateTimePicker(
            initialValue: value,
            initialTime: time == null
                ? null
                : RawTimeOfDay(hour: time.hour, minute: time.minute),
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: currentDate,
            onCommit: (when) {
              Navigator.of(context).pop();
              onChanged?.call(when);
            },
            onCancel: () => Navigator.of(context).pop(),
            builder: (context, picker) => ComicDialog(
              style: comicMonthDialogStyleOf(context),
              title: Text(
                labelText ?? ComicLocalizations.of(context).chooseDate,
              ),
              content: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: comicMonthWidthOf(context),
                  ),
                  child: ComicDatePicker(
                    value: picker.calendar.selectedDate,
                    onChanged: picker.calendar.select,
                    firstDate: firstDate,
                    lastDate: lastDate,
                    currentDate: currentDate,
                    // The keys start on the chosen day.
                    autofocus: true,
                  ),
                ),
                // The time in a field of its own; Enter commits.
                ComicFormField(
                  Text(words.timePickerInputHelpText),
                  group: true,
                  child: RawTimeField(
                    value: picker.time,
                    onChanged: picker.onTimeChanged,
                    onEditingComplete: picker.commit,
                    alwaysUse24HourFormat: alwaysUse24HourFormat,
                    frameBuilder: (context, states, parts) =>
                        _frame(context, states, parts),
                    literalBuilder: _literal,
                    segmentBuilder: _segment,
                  ),
                ),
              ],
              actions: [
                ComicButton(
                  onPressed: picker.cancel,
                  child: Text(words.cancelButtonLabel),
                ),
                ComicButton.filled(
                  size: ComicButtonSize.small,
                  onPressed: picker.commit,
                  child: Text(ComicLocalizations.of(context).choose),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final field = RawDateTimeField(
      value: value,
      onChanged: onChanged,
      firstDate: firstDate,
      lastDate: lastDate,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
      frameBuilder: (context, states, parts) => _frame(
        context,
        states,
        parts,
        end: ComicIconButton(
          const ComicGlyph(RawGlyph.calendar),
          semanticLabel: words.datePickerHelpText,
          size: _button,
          onPressed: enabled ? () => _open(context) : null,
        ),
      ),
      literalBuilder: _literal,
      separatorBuilder: (context) => const SizedBox(width: ComicSpace.near),
      segmentBuilder: _segment,
    );
    final label = labelText;
    if (label == null) return field;
    // A group: the figures and the button are each their own node, and the
    // label is read once, from it.
    return ComicFormField(
      Text(label),
      group: true,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: field,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicTime>(
          'initialTime',
          initialTime,
          defaultValue: const ComicTime(9, 0),
        ),
      )
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour',
          ifFalse: '12-hour',
        ),
      );
  }
}

/// A field to type a start and an end into, such as opening hours, with a button
/// that opens a dialog with lists for both. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// ComicTimeRangePicker(labelText: 'Doors', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
class ComicTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const ComicTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.minuteStep = 5,
    this.alwaysUse24HourFormat,
    this.required = false,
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

  /// The name for a screen reader, where there is no [labelText].
  final String? semanticLabel;

  /// The step between minutes on the lists.
  final int minuteStep;

  /// Whether times have 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final t = ComicTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    final errorText =
        this.errorText ?? (isWrong ? periods.sameTimesLabel : null);
    final field = RawTimeRangeField(
      value: range,
      onChanged: change,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
      semanticLabel: labelText == null ? semanticLabel : null,
      frameBuilder: (context, states, times) => _frame(
        context,
        {...states, if (errorText != null) WidgetState.error},
        // On one line, or under one another where that is too long.
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: ComicSpace.near,
          children: [
            times,
            if (range != null && !isWrong)
              // A screen reader hears it with the range.
              ExcludeSemantics(
                child: Padding(
                  // Where the figures begin, on a line of its own.
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: ComicSpace.tight,
                  ),
                  child: Text(
                    [
                      periods.durationLabel(range.duration),
                      if (range.endsNextDay) periods.nextDayLabel,
                    ].join(' · '),
                    style: t.type.small.copyWith(
                      color: enabled
                          ? t.colors.textSecondary
                          : t.colors.inactive,
                    ),
                  ),
                ),
              ),
          ],
        ),
        end: ComicIconButton(
          const ComicGlyph(RawGlyph.clock),
          semanticLabel: words.timePickerDialHelpText,
          size: _button,
          onPressed: change == null
              ? null
              : () => showComicDialog<void>(
                  context,
                  builder: (context) => _TimesDialog(
                    title:
                        labelText ?? ComicLocalizations.of(context).chooseTime,
                    value: range,
                    minuteStep: minuteStep,
                    alwaysUse24HourFormat: alwaysUse24HourFormat,
                    onCommit: change,
                  ),
                ),
        ),
      ),
      separatorBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: ComicSpace.tight),
        child: _literal(context, '–'),
      ),
      literalBuilder: _literal,
      segmentBuilder: _segment,
    );
    final label = labelText;
    if (label == null) {
      return comicErrorField(
        errorText: errorText,
        enabled: enabled,
        mergeSemantics: false,
        child: field,
      );
    }
    return ComicFormField(
      Text(label),
      group: true,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: field,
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
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24 hours',
          ifFalse: '12 hours',
        ),
      )
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 5));
  }
}

// Lists for the start and the end. They change a draft until it is chosen.
class _TimesDialog extends StatefulWidget {
  const _TimesDialog({
    required this.title,
    required this.value,
    required this.minuteStep,
    required this.alwaysUse24HourFormat,
    required this.onCommit,
  });

  final String title;
  final RawTimeRange? value;
  final int minuteStep;
  final bool? alwaysUse24HourFormat;
  final ValueChanged<RawTimeRange> onCommit;

  @override
  State<_TimesDialog> createState() => _TimesDialogState();
}

class _TimesDialogState extends State<_TimesDialog> {
  late RawTimeRange _draft;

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

  Widget _picker(
    String name,
    RawTimeOfDay time,
    ValueChanged<RawTimeOfDay> onChanged, {
    String? errorText,
  }) => ComicFormField(
    Text(name),
    group: true,
    errorText: errorText,
    child: ComicTimePicker(
      value: ComicTime(time.hour, time.minute),
      minuteStep: widget.minuteStep,
      use24hFormat: widget.alwaysUse24HourFormat,
      onChanged: (time) => setState(
        () => onChanged(RawTimeOfDay(hour: time.hour, minute: time.minute)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    return ComicDialog(
      title: Text(widget.title),
      content: [
        _picker(
          periods.startTimeLabel,
          _draft.start,
          (time) => _draft = RawTimeRange(time, _draft.end),
        ),
        _picker(
          periods.endTimeLabel,
          _draft.end,
          (time) => _draft = RawTimeRange(_draft.start, time),
          errorText: _draft.isEmpty ? periods.sameTimesLabel : null,
        ),
      ],
      actions: [
        ComicButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(words.cancelButtonLabel),
        ),
        ComicButton.filled(
          size: ComicButtonSize.small,
          onPressed: _draft.isEmpty
              ? null
              : () {
                  Navigator.of(context).pop();
                  widget.onCommit(_draft);
                },
          child: Text(ComicLocalizations.of(context).choose),
        ),
      ],
    );
  }
}

// The calendar button's side, inside the field.
const double _button = 36;

// The text field's inked slot round the figures, and [end] (the calendar
// button) at its end; it grows when the time moves under the day.
Widget _frame(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  Widget? end,
}) {
  final t = ComicTheme.of(context), c = t.colors;
  final error = states.contains(WidgetState.error);
  final look = comicStyleOf([t.components.textFieldStyle], states);
  final shape = comicPartShape(t, look, RawCorner.small);
  final rim = comicBorderSide(t, look, error ? c.tones.danger : c.darkModeLine);
  final off = states.contains(WidgetState.disabled);
  final keyline = comicFieldTextStartAt(t) - rim.strokeInset;
  return ComicScreened(
    on: off,
    child: ComicHighlight(
      // Under a pointer the slot takes the page's even tint, as a text
      // field's; under the keyboard it pops.
      states: {
        if (states.contains(WidgetState.focused))
          WidgetState.focused
        else if (states.contains(WidgetState.hovered) && !off)
          WidgetState.hovered,
      },
      shape: shape,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: look.backgroundColor ?? (c.dark ? c.card : c.control),
          shape: shape.copyWith(side: rim),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(comicTargetOf(context), t.density.height(48)),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: keyline,
              end: end == null ? keyline : ComicSpace.tight,
              top: ComicSpace.tight,
              bottom: ComicSpace.tight,
            ).add(shape.copyWith(side: rim).dimensions),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: parts,
                  ),
                ),
                ?end,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

TextStyle _figures(ComicThemeData t) => t.type
    .text(
      16,
      1.3,
      weight: FontWeight.w600,
      color: t.colors.dark ? t.colors.text : t.colors.onPaper,
    )
    .tabular;

// What stands between two figures: a slash, a colon.
Widget _literal(BuildContext context, String literal) {
  final t = ComicTheme.of(context);
  return Text(
    literal,
    style: _figures(t).copyWith(color: t.colors.textSecondary),
  );
}

// A figure: under the typing it wears the text selection's tint, a
// finger's floor high.
Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
  final t = ComicTheme.of(context), c = t.colors;
  final on = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  // Each figure a finger's target in height, its mark tight round its figures.
  return ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: RawTapTargets.of(context).touch.height,
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: on
              ? c.shade.withValues(alpha: .35)
              : c.shade.withValues(alpha: 0),
          borderRadius: const BorderRadius.all(Radius.circular(3)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
          child: Text(
            segment.text,
            style: _figures(t).copyWith(
              color: !enabled
                  ? c.inactive
                  : segment.isPlaceholder
                  ? c.textSecondary
                  : null,
            ),
          ),
        ),
      ),
    ),
  );
}
