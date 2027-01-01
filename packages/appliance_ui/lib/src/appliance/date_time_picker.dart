/// [ApplianceDateTimePicker], for a day and a time in one field, and
/// [ApplianceTimeRangePicker], for a start and an end.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'choices.dart' show ApplianceSegment, ApplianceSegmentedButton;
import 'button.dart';
import 'dates.dart' show ApplianceCalendar, ApplianceTimePicker;
import 'finish.dart';
import 'material.dart';
import 'overlays.dart' show ApplianceSheet, showApplianceSheet;
import 'select.dart' show ApplianceMenuPlate, ApplianceMenuReveal;
import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'shared/field_frame.dart';
import 'shared/glyphs.dart';
import 'theme.dart';

/// A field for a day and a time, as when a call begins. Both can be typed, and
/// the button at its end opens a calendar with a field for the time: in a panel
/// below, or in a sheet on a phone.
///
/// What the user picks there is sent to [onChanged] once, with OK. Cancel or
/// Escape changes nothing. Typing sends the value as soon as the day and the
/// time are complete, and null when some of it is deleted. A typed day before
/// [firstDate] or after [lastDate] is an error.
///
/// ```dart
/// ApplianceDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2030), onChanged: (when) {})
/// ```
///
/// {@category Inputs}
class ApplianceDateTimePicker extends StatelessWidget {
  /// A field with [value].
  const ApplianceDateTimePicker({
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
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.alwaysUse24HourFormat,
  });

  /// The day and time; null when there is none.
  final DateTime? value;

  /// Called with the new day and time, or null when some of it was deleted; null
  /// disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText]; with one the field has an error.
  final Widget? error;

  /// The day marked as today; null uses today.
  final DateTime? currentDate;

  /// The time that the panel shows when [value] is null; with null it is empty,
  /// and OK waits until one is typed.
  final RawTimeOfDay? initialTime;

  /// Whether the time has 24 hours; null follows the platform.
  final bool? alwaysUse24HourFormat;

  // The month, the time and the keys; [close] puts it away.
  Widget _plate(BuildContext context, VoidCallback close) {
    final words = RawWidgetsLocalizations.of(context);
    return RawDateTimePicker(
      initialValue: value,
      initialTime: initialTime,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      onCommit: (when) {
        close();
        onChanged?.call(when);
      },
      onCancel: close,
      builder: (context, picker) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ApplianceCalendar(controller: picker.calendar, autofocus: true),
          const SizedBox(height: ApplianceSpacing.regular),
          // The time in a well of its own; Enter commits.
          applianceFieldFrame(
            labelText: words.timePickerInputHelpText,
            control: RawTimeField(
              value: picker.time,
              onChanged: picker.onTimeChanged,
              onEditingComplete: picker.commit,
              alwaysUse24HourFormat: alwaysUse24HourFormat,
              semanticLabel: words.timePickerInputHelpText,
              frameBuilder: (context, states, parts) =>
                  _well(context, states, parts, wrong: false),
              literalBuilder: _literal,
              segmentBuilder: _segment,
            ),
          ),
          const SizedBox(height: ApplianceSpacing.regular),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: ApplianceSpacing.small,
            runSpacing: ApplianceSpacing.small,
            children: [
              ApplianceButton(
                onPressed: picker.cancel,
                child: Text(words.cancelButtonLabel),
              ),
              ApplianceButton.filled(
                onPressed: picker.commit,
                child: Text(words.okButtonLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    return applianceFieldFrame(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      mergeSemantics: false,
      control: _Opener(
        semanticLabel: labelText,
        name: words.datePickerHelpText,
        enabled: enabled,
        field: (onKey, {required isOpen}) => RawDateTimeField(
          value: value,
          onChanged: onChanged,
          firstDate: firstDate,
          lastDate: lastDate,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          semanticLabel: labelText,
          frameBuilder: (context, states, parts) => _well(
            context,
            {...states, if (isOpen) WidgetState.focused},
            parts,
            wrong: wrong,
            end: _WellKey(
              glyph: RawGlyph.calendar,
              semanticLabel: words.datePickerHelpText,
              onPressed: onKey,
              open: isOpen,
            ),
          ),
          literalBuilder: _literal,
          separatorBuilder: (context) =>
              const SizedBox(width: ApplianceSpacing.small),
          segmentBuilder: _segment,
        ),
        plate: _plate,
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

// Below this width the plate rises in a sheet, as the date picker's does.
const double _sheetBelow = 600;

// The sheet's month at most this wide, as the date picker's.
const double _sheetMonthWidth = 400;

// The plate's width beside a wide screen's field.
const double _plateWidth = 360;

/// A typed field and what its key opens: a plate below it, or a sheet on a phone.
class _Opener extends StatefulWidget {
  const _Opener({
    required this.semanticLabel,
    required this.name,
    required this.enabled,
    required this.field,
    required this.plate,
  });

  /// The name of the plate, and the title of the sheet.
  final String name;

  /// What the field is called.
  final String? semanticLabel;
  final bool enabled;

  /// The field, whose key calls `onKey`.
  final Widget Function(VoidCallback? onKey, {required bool isOpen}) field;

  /// What opens; `close` puts it away.
  final Widget Function(BuildContext context, VoidCallback close) plate;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  bool _sheetOpen = false;

  Future<void> _openSheet() async {
    setState(() => _sheetOpen = true);
    await showApplianceSheet<void>(
      context: context,
      semanticLabel: widget.semanticLabel,
      builder: (context) {
        void close() => Navigator.of(context).pop();
        return ApplianceSheet(
          title: Text(widget.name),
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
    if (!widget.enabled) return widget.field(null, isOpen: false);
    if (MediaQuery.sizeOf(context).width < _sheetBelow) {
      return widget.field(_openSheet, isOpen: _sheetOpen);
    }
    final theme = ApplianceTheme.of(context);
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: applianceSpringOf(theme.motion.lid).dampingRatio,
        stiffness: applianceSpringOf(theme.motion.lid).stiffness,
      ),
      closeMotion: applianceListCloses(theme.motion),
      // The plate is named for what it is: the field already says its label.
      semanticLabel: widget.name,
      placement: const RawPopoverPlacement(
        gap: ApplianceSpacing.tight + 2,
        margin: ApplianceSpacing.small,
        preferredExtent: 380,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) =>
          widget.field(anchor.toggle, isOpen: anchor.isOpen),
      // The plate keeps a month's width, as the date picker's does.
      overlayBuilder: (context, info) => SizedBox(
        width: math.min(_plateWidth, info.maxSize.width),
        child: ApplianceMenuReveal(
          animation: info.animation,
          below: info.side != RawPopoverSide.above,
          child: ApplianceMenuPlate(
            maxHeight: info.maxSize.height,
            child: Padding(
              padding: const EdgeInsets.all(ApplianceSpacing.medium),
              child: widget.plate(context, info.close),
            ),
          ),
        ),
      ),
    );
  }
}

/// A field for a start and an end, such as opening hours. Both can be typed, and
/// the button at its end opens a display for both: in a panel below, or in a sheet
/// on a phone. The field shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// ApplianceTimeRangePicker(labelText: 'Quiet hours', value: const RawTimeRange(RawTimeOfDay(hour: 22, minute: 0), RawTimeOfDay(hour: 7, minute: 0)), onChanged: (range) {})
/// ```
///
/// {@category Inputs}
class ApplianceTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const ApplianceTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.minuteStep = 5,
    this.alwaysUse24HourFormat,
  }) : assert(minuteStep > 0 && minuteStep <= 30);

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText]; with one the field has an error.
  final Widget? error;

  /// How many minutes a button of the display adds.
  final int minuteStep;

  /// Whether the time has 24 hours; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final h24 =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = change != null;
    final isSame = range != null && range.isEmpty;
    final errorText =
        this.errorText ?? (isSame ? periods.sameTimesLabel : null);
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    return applianceFieldFrame(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      mergeSemantics: false,
      control: _Opener(
        semanticLabel: labelText,
        name: words.timePickerDialHelpText,
        enabled: enabled,
        field: (onKey, {required isOpen}) => RawTimeRangeField(
          value: range,
          onChanged: change,
          alwaysUse24HourFormat: h24,
          semanticLabel: labelText,
          frameBuilder: (context, states, times) => _well(
            context,
            {...states, if (isOpen) WidgetState.focused},
            // On one line, or under one another where that is too long.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: ApplianceSpacing.small,
              children: [
                times,
                if (range != null && !isSame)
                  // A screen reader hears it with the range.
                  ExcludeSemantics(
                    child: Padding(
                      // Where the figures begin, and clear of the well's foot on
                      // a line of its own.
                      padding: const EdgeInsets.symmetric(
                        horizontal: _figureRoom,
                        vertical: ApplianceSpacing.tight,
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
            wrong: wrong,
            end: _WellKey(
              glyph: RawGlyph.clock,
              semanticLabel: words.timePickerDialHelpText,
              onPressed: onKey,
              open: isOpen,
            ),
          ),
          literalBuilder: _literal,
          separatorBuilder: (context) => Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ApplianceSpacing.tight,
            ),
            child: _literal(context, '–'),
          ),
          segmentBuilder: _segment,
        ),
        plate: (context, close) => _TimeRangePlate(
          value: range,
          h24: h24,
          minuteStep: minuteStep,
          onCancel: close,
          onCommit: (next) {
            close();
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 5));
  }
}

// One display for the start and the end, and the keys. It changes a draft until
// OK.
class _TimeRangePlate extends StatefulWidget {
  const _TimeRangePlate({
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
  State<_TimeRangePlate> createState() => _TimeRangePlateState();
}

class _TimeRangePlateState extends State<_TimeRangePlate> {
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
          // Not as it repeats: Enter may still be down from opening the plate.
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
        spacing: ApplianceSpacing.regular,
        children: [
          ApplianceSegmentedButton(
            expand: true,
            segments: [
              ApplianceSegment(
                value: false,
                label: Text(named(periods.startTimeLabel, _draft.start)),
              ),
              ApplianceSegment(
                value: true,
                label: Text(named(periods.endTimeLabel, _draft.end)),
              ),
            ],
            value: _isEnd,
            onChanged: (isEnd) => setState(() => _isEnd = isEnd),
          ),
          // At the largest text it is drawn a little smaller, whole.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: ApplianceTimePicker(
              value: _isEnd ? _draft.end : _draft.start,
              minuteStep: widget.minuteStep,
              twentyFourHour: widget.h24,
              semanticLabel: _isEnd
                  ? periods.endTimeLabel
                  : periods.startTimeLabel,
              onChanged: (time) => setState(
                () => _draft = _isEnd
                    ? RawTimeRange(_draft.start, time)
                    : RawTimeRange(time, _draft.end),
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: ApplianceSpacing.small,
            runSpacing: ApplianceSpacing.small,
            children: [
              ApplianceButton(
                onPressed: widget.onCancel,
                child: Text(words.cancelButtonLabel),
              ),
              ApplianceButton.filled(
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

// The text field's moulded well round the figures, and [end] (the key) at
// its end; it grows when the time moves under the day.
Widget _well(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required bool wrong,
  Widget? end,
}) {
  final theme = ApplianceTheme.of(context);
  final c = theme.colors;
  final enabled = !states.contains(WidgetState.disabled);
  final lit = {...states, if (wrong) WidgetState.error};
  final layered = RawStyleOf([theme.textFieldStyle], lit);
  final face = layered.on(
    ApplianceSurfaceDecoration.well(c, radius: theme.radiusWell).copyWith(
      lift: enabled ? -1 : -0.5,
      foreground: enabled ? c.text : c.textDisabled,
      focus: c.signal.withValues(alpha: applianceControlLight(lit)),
    ),
    colors: c,
  );
  final height = applianceGrownHeight(
    context,
    layered.minimumSize?.height ?? theme.controlHeight,
  );
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: AnimatedApplianceSurface(
      decoration: face,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          // The first figure starts where a text field's text does.
          start: ApplianceSpacing.medium - _figureRoom,
          end: end == null ? ApplianceSpacing.medium : ApplianceSpacing.tight,
          top: ApplianceSpacing.tight,
          bottom: ApplianceSpacing.tight,
        ),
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
  );
}

// The small key at the well's end that opens the plate: moulded, it goes
// down under a press and while the plate is open.
class _WellKey extends StatelessWidget {
  const _WellKey({
    required this.glyph,
    required this.semanticLabel,
    required this.onPressed,
    required this.open,
  });

  final RawGlyph glyph;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      expanded: open,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      builder: (context, states, _) {
        final enabled = onPressed != null;
        final down = states.contains(WidgetState.pressed) || open;
        final base = !enabled
            ? ApplianceSurfaceDecoration.key(
                c,
                radius: theme.radiusKey,
              ).asDisabled(c)
            : down
            ? ApplianceSurfaceDecoration.keyDown(c, radius: theme.radiusKey)
            : ApplianceSurfaceDecoration.key(c, radius: theme.radiusKey);
        return SizedBox.square(
          // In a pointer's lower field, as high as it lets.
          dimension: math.min(
            _key,
            theme.controlHeight - 2 * ApplianceSpacing.tight,
          ),
          child: AnimatedApplianceSurface(
            decoration: base.copyWith(
              foreground: enabled ? c.textMuted : c.textDisabled,
              focus: states.contains(WidgetState.focused) && !open
                  ? c.focus
                  : c.focus.withValues(alpha: 0),
            ),
            child: Center(
              child: applianceGlyph(
                context,
                glyph,
                size: 16,
                color: enabled ? c.textMuted : c.textDisabled,
              ),
            ),
          ),
        );
      },
    );
  }
}

// The key's side, inside the well.
const double _key = 36;

// What stands between two figures: a slash, a colon.
Widget _literal(BuildContext context, String literal) {
  final theme = ApplianceTheme.of(context);
  return Text(
    literal,
    style: theme.textTheme.body.copyWith(
      color: theme.colors.textMuted,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}

// The space on both sides of a figure, for its light.
const double _figureRoom = ApplianceSpacing.tight;

// A figure: lit in the signal colour while it takes the typing, a finger's
// floor high, the well's whole line its target.
Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
  final theme = ApplianceTheme.of(context);
  final c = theme.colors;
  final on = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  return ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: RawTapTargets.of(context).sizeOn().height - 8,
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: on
              ? c.signal.withValues(alpha: 0.22)
              : c.signal.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(applianceTightCorner(theme, 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _figureRoom,
            vertical: 2,
          ),
          child: Text(
            segment.text,
            style: theme.textTheme.body.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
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
}
