/// Fields for a date and a time, and for a range of times.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'layer.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/words.dart' show carbonTextOf;
import 'pickers.dart' show CarbonCalendar, CarbonTime;
import 'text_field.dart';
import 'theme.dart';

/// A field for a date and a time, such as when a call starts, which can be
/// typed or chosen from a calendar.
///
/// What is chosen in the calendar counts once OK is pressed.
///
/// ```dart
/// CarbonDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2030), onChanged: (when) {})
/// ```
///
/// {@category Forms}
class CarbonDateTimePicker extends StatelessWidget {
  /// A field at [value].
  const CarbonDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.currentDate,
    this.initialTime = const CarbonTime(hour: 9, minute: 0),
    this.alwaysUse24HourFormat,
  });

  /// The date and time; null while a part of it is empty.
  final DateTime? value;

  /// Called with the new date and time, or with null while it isn't complete;
  /// null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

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

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// The time the calendar offers while [value] is null; null leaves it empty.
  final CarbonTime? initialTime;

  /// Whether it shows 24 hours instead of AM and PM; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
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
        child: RawPopover(
          motion: RawMotion.spring(
            dampingRatio: CarbonMotion.of(context).panelSpring.dampingRatio,
            stiffness: CarbonMotion.of(context).panelSpring.stiffness,
          ),
          // The plane is named for what it is: the field already says its
          // label.
          semanticLabel: words.datePickerHelpText,
          placement: const RawPopoverPlacement(
            gap: CarbonSpacing.spacing02,
            margin: CarbonSpacing.spacing03,
            matchAnchorWidth: false,
            maxWidth: 760,
            fit: RawPopoverFit.whole,
          ),
          anchorBuilder: (context, anchor) => RawDateTimeField(
            value: value,
            onChanged: onChanged,
            firstDate: firstDate,
            lastDate: lastDate,
            alwaysUse24HourFormat: alwaysUse24HourFormat,
            frameBuilder: (context, states, parts) => _box(
              context,
              {...states, if (anchor.isOpen) WidgetState.focused},
              parts,
              wrong: wrong,
              // Carbon's date picker keeps its calendar glyph at the field's
              // end; here it is a key of its own, after the figures.
              end: RawOpener(
                isOpen: anchor.isOpen,
                child: CarbonIconButton(
                  icon: carbonGlyph(context, RawGlyph.calendar),
                  semanticLabel: words.datePickerHelpText,
                  onPressed: enabled ? anchor.toggle : null,
                ),
              ),
            ),
            literalBuilder: _literal,
            separatorBuilder: (context) =>
                const SizedBox(width: CarbonSpacing.spacing03),
            segmentBuilder: _segment,
          ),
          overlayBuilder: (context, info) => CarbonPanelReveal(
            animation: info.animation,
            below: info.side != RawPopoverSide.above,
            child: CarbonPanel(
              style: RawStyleOf([theme.popoverStyle], const {}),
              padding: const EdgeInsets.all(CarbonSpacing.spacing04),
              // On the plane's `layer-01`, its field takes the next field
              // colour, as a modal's do.
              child: SingleChildScrollView(
                child: CarbonLayer(
                  level: 1,
                  child: RawDateTimePicker(
                    initialValue: value,
                    initialTime: initialTime,
                    firstDate: firstDate,
                    lastDate: lastDate,
                    currentDate: currentDate,
                    onCommit: (when) {
                      info.close();
                      onChanged?.call(when);
                    },
                    onCancel: info.close,
                    builder: (context, picker) => ConstrainedBox(
                      // The month's width: the time and the keys under it span
                      // it.
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CarbonCalendar(
                            firstDate: firstDate,
                            lastDate: lastDate,
                            selectedDate: picker.calendar.selectedDate,
                            currentDate: currentDate,
                            autofocus: true,
                            onDateChanged: picker.calendar.select,
                          ),
                          const SizedBox(height: CarbonSpacing.spacing05),
                          // Carbon's time input, Enter in it commits.
                          CarbonField(
                            labelText: words.timePickerInputHelpText,
                            mergeSemantics: false,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: RawTimeField(
                                value: picker.time,
                                onChanged: picker.onTimeChanged,
                                onEditingComplete: picker.commit,
                                alwaysUse24HourFormat: alwaysUse24HourFormat,
                                semanticLabel: words.timePickerInputHelpText,
                                frameBuilder: (context, states, parts) =>
                                    _box(context, states, parts, wrong: false),
                                literalBuilder: _literal,
                                segmentBuilder: _segment,
                              ),
                            ),
                          ),
                          const SizedBox(height: CarbonSpacing.spacing05),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: CarbonSpacing.spacing03,
                            runSpacing: CarbonSpacing.spacing03,
                            children: [
                              CarbonButton.text(
                                small: true,
                                onPressed: picker.cancel,
                                child: Text(words.cancelButtonLabel),
                              ),
                              CarbonButton.primary(
                                small: true,
                                onPressed: picker.commit,
                                child: Text(words.okButtonLabel),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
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
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A field to type a range of times in a day, such as opening hours. It shows the
/// length beside them.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// CarbonTimeRangePicker(labelText: 'Opening hours', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
///
/// {@category Forms}
class CarbonTimeRangePicker extends StatelessWidget {
  /// A field at [value].
  const CarbonTimeRangePicker({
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
  });

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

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

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = CarbonTheme.of(context);
    final words = RawPeriodWords.of(context);
    final isWrong = range != null && range.isEmpty;
    final wrongText = errorText ?? (isWrong ? words.sameTimesLabel : null);
    return CarbonField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: wrongText,
      error: error,
      enabled: change != null,
      mergeSemantics: false,
      child: CarbonOwnFocus(
        child: RawTimeRangeField(
          value: range,
          onChanged: change,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          // Its label names it already.
          semanticLabel: labelText == null && label == null
              ? semanticLabel
              : null,
          frameBuilder: (context, states, times) => _box(
            context,
            states,
            // On one line, or under one another where that is too long.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: CarbonSpacing.spacing05,
              children: [
                times,
                if (range != null && !isWrong)
                  // A screen reader hears it with the range.
                  ExcludeSemantics(
                    child: Text(
                      [
                        words.durationLabel(range.duration),
                        if (range.endsNextDay) words.nextDayLabel,
                      ].join(' · '),
                      style: theme.textTheme.bodyCompact01.copyWith(
                        color: change == null
                            ? theme.colors.textDisabled
                            : theme.colors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            wrong:
                wrongText != null ||
                error != null ||
                RawInputDecorator.isErrorOf(context),
          ),
          literalBuilder: _literal,
          separatorBuilder: (context) => Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CarbonSpacing.spacing02,
            ),
            child: _literal(context, '–'),
          ),
          segmentBuilder: _segment,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

// A field's box, as the time input's: the figures at its start, [end] (the
// calendar key) at its end; it grows when the time moves under the day.
Widget _box(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required bool wrong,
  Widget? end,
}) {
  final theme = CarbonTheme.of(context);
  return CarbonFieldBox(
    style: RawStyleOf(
      [theme.timeFieldStyle, theme.textFieldStyle],
      {...states, if (wrong) WidgetState.error},
    ),
    enabled: !states.contains(WidgetState.disabled),
    focused: states.contains(WidgetState.focused),
    focusShown: states.contains(WidgetState.focused),
    hovered: states.contains(WidgetState.hovered),
    isError: wrong || states.contains(WidgetState.error),
    padding: const EdgeInsetsDirectional.only(start: 13),
    child: Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: parts,
          ),
        ),
        // As high as the field at most, whatever its size elsewhere.
        if (end != null)
          ConstrainedBox(
            constraints: BoxConstraints.loose(Size.square(theme.fieldHeight)),
            child: end,
          ),
      ],
    ),
  );
}

// What stands between two figures: a slash, a colon.
Widget _literal(BuildContext context, String literal) {
  final theme = CarbonTheme.of(context);
  return Text(
    literal,
    style: theme.textTheme.bodyCompact01.tabular.copyWith(
      color: theme.colors.textSecondary,
    ),
  );
}

// A figure, as the time input's: the keys' segment washed in `interactive`,
// each a finger's floor at least.
Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
  final theme = CarbonTheme.of(context);
  final c = theme.colors;
  final on = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  final touch = RawTapTargets.of(context).touch;
  return ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: touch.width,
      minHeight: RawTapTargets.of(context).sizeOn().height,
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: on ? CarbonColors.mix(c.interactive, 0.18, c.layer01) : null,
          borderRadius: const BorderRadius.all(Radius.circular(3)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Text(
            segment.text,
            style: theme.textTheme.bodyCompact01.tabular.copyWith(
              color: !enabled || segment.isPlaceholder
                  ? c.textDisabled
                  : c.textPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}
