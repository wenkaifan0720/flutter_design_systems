/// [BrutalDateTimePicker], a day and a time in one field, and
/// [BrutalTimeRangePicker], a start and an end.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart' show BrutalSegment, BrutalSegmentedButton;
import 'pickers.dart' show BrutalCalendar, BrutalTime, BrutalTimePicker;
import 'shared/field_frame.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'shared/slot.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';

/// A day and a time in one field, such as the start of a call. The user types
/// them, or opens a calendar with a time field below it.
///
/// In the calendar, OK or Enter calls [onChanged] once, and Cancel or Escape
/// changes nothing. In the field, [onChanged] is called when the day and the
/// time are both complete, and with null when one of them isn't any more. A day
/// before [firstDate] or after [lastDate] is an error.
///
/// ```dart
/// BrutalDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2030), onChanged: (when) {})
/// ```
///
/// {@category Inputs}
class BrutalDateTimePicker extends StatelessWidget {
  /// A field with the day and time [value].
  const BrutalDateTimePicker({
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
    this.initialTime = const BrutalTime(hour: 9, minute: 0),
    this.alwaysUse24HourFormat,
  });

  /// The day and time; null for none.
  final DateTime? value;

  /// Called with the new day and time, or with null when one of them is no
  /// longer complete; null disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above the field.
  final String? labelText;

  /// A label of your own, instead of [labelText].
  final Widget? label;

  /// The help text below the field.
  final String? helperText;

  /// A help text of your own, instead of [helperText].
  final Widget? helper;

  /// The error text below the field.
  final String? errorText;

  /// An error of your own, instead of [errorText].
  final Widget? error;

  /// The day marked as today; null uses the date of the device.
  final DateTime? currentDate;

  /// The time that the calendar starts with while [value] is null; null leaves
  /// it empty, so that the user has to type one.
  final BrutalTime? initialTime;

  /// Whether times have 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    return BrutalFieldFrame(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: theme.motion.overlaySpring.dampingRatio,
          stiffness: theme.motion.overlaySpring.stiffness,
        ),
        // The panel is named for what it is: the field already says its
        // label.
        semanticLabel: words.datePickerHelpText,
        // It meets the field on the field's own rule, below it or above it,
        // as the date picker's calendar does.
        placement: RawPopoverPlacement(
          gap: -theme.borderWidth,
          margin: BrutalSpacing.small,
          matchAnchorWidth: false,
          fit: RawPopoverFit.whole,
        ),
        anchorBuilder: (context, anchor) => RawDateTimeField(
          value: value,
          onChanged: onChanged,
          firstDate: firstDate,
          lastDate: lastDate,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          semanticLabel: labelText ?? brutalTextOf(label),
          frameBuilder: (context, states, parts) => _field(
            context,
            {...states, if (anchor.isOpen) WidgetState.focused},
            parts,
            wrong: wrong,
            end: _GlyphCell(
              glyph: RawGlyph.calendar,
              semanticLabel: words.datePickerHelpText,
              onPressed: enabled ? anchor.toggle : null,
              expanded: anchor.isOpen,
              wrong: wrong,
            ),
          ),
          literalBuilder: _literal,
          separatorBuilder: (context) =>
              const SizedBox(width: BrutalSpacing.small),
          segmentBuilder: _segment,
        ),
        overlayBuilder: (context, info) => _panel(
          context,
          info,
          RawDateTimePicker(
            initialValue: value,
            initialTime: switch (initialTime) {
              final time? => RawTimeOfDay(hour: time.hour, minute: time.minute),
              null => null,
            },
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: currentDate,
            onCommit: (when) {
              info.close();
              onChanged?.call(when);
            },
            onCancel: info.close,
            builder: (context, picker) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrutalCalendar(
                  firstDate: firstDate,
                  lastDate: lastDate,
                  selectedDate: picker.calendar.selectedDate,
                  currentDate: currentDate,
                  autofocus: true,
                  onDateChanged: picker.calendar.select,
                ),
                const SizedBox(height: BrutalSpacing.regular),
                // The time, typed in the field's figures; Enter commits.
                BrutalFieldFrame(
                  labelText: words.timePickerInputHelpText,
                  child: RawTimeField(
                    value: picker.time,
                    onChanged: picker.onTimeChanged,
                    onEditingComplete: picker.commit,
                    alwaysUse24HourFormat: alwaysUse24HourFormat,
                    semanticLabel: words.timePickerInputHelpText,
                    frameBuilder: (context, states, parts) =>
                        _field(context, states, parts, wrong: false),
                    literalBuilder: _literal,
                    segmentBuilder: _segment,
                  ),
                ),
                const SizedBox(height: BrutalSpacing.regular),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: BrutalSpacing.small,
                  runSpacing: BrutalSpacing.small,
                  children: [
                    BrutalButton(
                      onPressed: picker.cancel,
                      child: Text(words.cancelButtonLabel),
                    ),
                    BrutalButton.filled(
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
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A field to type a start and an end into, such as opening hours, with a button
/// that opens wheels for both. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// BrutalTimeRangePicker(labelText: 'Doors', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
///
/// {@category Inputs}
class BrutalTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const BrutalTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.minuteInterval = 5,
    this.alwaysUse24HourFormat,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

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
  final int minuteInterval;

  /// Whether times have 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    final errorText =
        this.errorText ?? (isWrong ? periods.sameTimesLabel : null);
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    return BrutalFieldFrame(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: theme.motion.overlaySpring.dampingRatio,
          stiffness: theme.motion.overlaySpring.stiffness,
        ),
        // The panel is named for what it is: the field already says its
        // label.
        semanticLabel: words.timePickerDialHelpText,
        // It meets the field on the field's own rule, below it or above it,
        // as the date picker's calendar does.
        placement: RawPopoverPlacement(
          gap: -theme.borderWidth,
          margin: BrutalSpacing.small,
          matchAnchorWidth: false,
          fit: RawPopoverFit.whole,
        ),
        anchorBuilder: (context, anchor) => RawTimeRangeField(
          value: range,
          onChanged: change,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          semanticLabel: labelText ?? brutalTextOf(label),
          frameBuilder: (context, states, times) => _field(
            context,
            {...states, if (anchor.isOpen) WidgetState.focused},
            // On one line, or under one another where that is too long.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: BrutalSpacing.small,
              children: [
                times,
                if (range != null && !isWrong)
                  // A screen reader hears it with the range.
                  ExcludeSemantics(
                    child: Padding(
                      // Where the figures begin, on a line of its own.
                      padding: const EdgeInsets.symmetric(
                        horizontal: BrutalSpacing.tight,
                        vertical: BrutalSpacing.tight,
                      ),
                      child: Text(
                        [
                          periods.durationLabel(range.duration),
                          if (range.endsNextDay) periods.nextDayLabel,
                        ].join(' · '),
                        style: theme.textTheme.caption.copyWith(
                          color: enabled ? c.textMuted : c.disabled,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            wrong: wrong,
            end: _GlyphCell(
              glyph: RawGlyph.clock,
              semanticLabel: words.timePickerDialHelpText,
              onPressed: enabled ? anchor.toggle : null,
              expanded: anchor.isOpen,
              wrong: wrong,
            ),
          ),
          separatorBuilder: (context) => Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BrutalSpacing.tight,
            ),
            child: _literal(context, '–'),
          ),
          literalBuilder: _literal,
          segmentBuilder: _segment,
        ),
        overlayBuilder: (context, info) => _panel(
          context,
          info,
          _TimeRangeWheels(
            value: range,
            h24:
                alwaysUse24HourFormat ??
                MediaQuery.alwaysUse24HourFormatOf(context),
            minuteInterval: minuteInterval,
            onCancel: info.close,
            onCommit: (next) {
              info.close();
              change?.call(next);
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
      ..add(
        DiagnosticsProperty<RawTimeRange>('value', value, defaultValue: null),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(IntProperty('minuteInterval', minuteInterval, defaultValue: 5));
  }
}

// What a time range picker opens: one set of wheels for the start and the end.
// They change a draft until OK.
class _TimeRangeWheels extends StatefulWidget {
  const _TimeRangeWheels({
    required this.value,
    required this.h24,
    required this.minuteInterval,
    required this.onCancel,
    required this.onCommit,
  });

  final RawTimeRange? value;
  final bool h24;
  final int minuteInterval;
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
        spacing: BrutalSpacing.regular,
        children: [
          BrutalSegmentedButton(
            expand: true,
            segments: [
              BrutalSegment(
                value: false,
                label: Text(named(periods.startTimeLabel, _draft.start)),
              ),
              BrutalSegment(
                value: true,
                label: Text(named(periods.endTimeLabel, _draft.end)),
              ),
            ],
            value: _isEnd,
            onChanged: (isEnd) => setState(() => _isEnd = isEnd),
          ),
          Center(
            heightFactor: 1,
            child: BrutalTimePicker(
              value: BrutalTime(
                hour: (_isEnd ? _draft.end : _draft.start).hour,
                minute: (_isEnd ? _draft.end : _draft.start).minute,
              ),
              minuteInterval: widget.minuteInterval,
              alwaysUse24HourFormat: widget.h24,
              onChanged: (time) =>
                  _setTime(RawTimeOfDay(hour: time.hour, minute: time.minute)),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: BrutalSpacing.small,
            runSpacing: BrutalSpacing.small,
            children: [
              BrutalButton(
                onPressed: widget.onCancel,
                child: Text(words.cancelButtonLabel),
              ),
              BrutalButton.filled(
                onPressed: commit,
                child: Text(words.okButtonLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// The text field's ruled surface round the figures, and [end] (the calendar
// cell) behind a rule at its end; it grows when the time moves under the day.
Widget _field(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required bool wrong,
  Widget? end,
}) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final enabled = !states.contains(WidgetState.disabled);
  final layered = RawStyleOf(
    [theme.textFieldStyle],
    {...states, if (wrong) WidgetState.error},
  );
  final rule =
      layered.ruleColor(c) ??
      (!enabled
          ? c.disabled
          : wrong
          ? c.danger
          : c.foreground);
  final fill = layered.backgroundColor ?? c.surface;
  final height = brutalGrownHeight(
    context,
    layered.minimumSize?.height ?? theme.controlHeight,
  );
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: BrutalRuledSurface(
      states: states,
      motion: theme.motion.color,
      decoration: layered.form(
        BrutalSurfaceDecoration(
          fill: fill,
          border: rule,
          foreground: c.foreground,
          focus: states.contains(WidgetState.focused)
              ? (wrong ? c.danger : theme.focusColorOn(fill))
              : rule.withValues(alpha: 0),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: BrutalSpacing.small,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: parts,
                ),
              ),
            ),
            if (end != null) ...[
              SizedBox(
                width: theme.borderWidth,
                child: ColoredBox(color: rule),
              ),
              SizedBox(width: height - 2 * theme.borderWidth, child: end),
            ],
          ],
        ),
      ),
    ),
  );
}

// The cell of the calendar or the clock at the field's end, as the date
// picker's: its glyph, turned over while held.
class _GlyphCell extends StatelessWidget {
  const _GlyphCell({
    required this.glyph,
    required this.semanticLabel,
    required this.onPressed,
    required this.expanded,
    required this.wrong,
  });

  final RawGlyph glyph;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool expanded;
  final bool wrong;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      expanded: expanded,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      mouseCursor: brutalCursor([theme.textFieldStyle]),
      builder: (context, states, _) {
        final enabled = !states.contains(WidgetState.disabled);
        final held = enabled && states.contains(WidgetState.pressed);
        final rule = !enabled
            ? c.disabled
            : wrong
            ? c.danger
            : c.foreground;
        final focused = states.contains(WidgetState.focused);
        return ColoredBox(
          color: held || focused ? rule : rule.withValues(alpha: 0),
          child: Center(
            child: brutalGlyph(
              context,
              glyph,
              size: 20,
              color: held || focused
                  ? c.surface
                  : enabled
                  ? c.foreground
                  : c.disabled,
            ),
          ),
        );
      },
    );
  }
}

// The date picker's panel: a surface on the rule with its hard shadow, as
// wide as a month.
Widget _panel(BuildContext context, RawPopoverInfo info, Widget child) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final inset = BrutalSpacing.medium + theme.borderWidth;
  // A month's width, growing with the reader's text up to half as wide
  // again, or the field's where that is wider.
  final grow = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
    1.0,
    1.5,
  );
  final width = math.min(
    math.max(info.anchorRect.width, (320.0 + 2 * inset) * grow),
    info.maxSize.width,
  );
  return FadeTransition(
    opacity: info.animation,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: info.maxSize.height,
        minWidth: width,
        maxWidth: width,
      ),
      child: BrutalSurface(
        decoration: BrutalSurfaceDecoration(
          fill: c.surface,
          border: theme.ruleColor,
          foreground: c.foreground,
          shadow: theme.shadowColor,
        ),
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.all(BrutalSpacing.medium),
          child: child,
        ),
      ),
    ),
  );
}

// What stands between two figures: a slash, a colon.
Widget _literal(BuildContext context, String literal) {
  final theme = BrutalTheme.of(context);
  return Text(
    literal,
    style: theme.textTheme.body.copyWith(
      color: theme.colors.foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}

// A figure: turned over, ink for paper, while it takes the typing; a
// finger's floor high, the field's whole line its target.
Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final on = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  return ConstrainedBox(
    constraints: BoxConstraints(
      // A finger's floor, as far as the field lets.
      minHeight: math.min(
        RawTapTargets.of(context).sizeOn().height,
        theme.controlHeight - 2 * theme.borderWidth,
      ),
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: ColoredBox(
        color: on ? c.foreground : c.foreground.withValues(alpha: 0),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BrutalSpacing.tight,
            vertical: 2,
          ),
          child: Text(
            segment.text,
            style: theme.textTheme.body.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: on
                  ? c.surface
                  : !enabled
                  ? c.disabled
                  : segment.isPlaceholder
                  ? c.textMuted
                  : c.foreground,
            ),
          ),
        ),
      ),
    ),
  );
}
