/// Appliance's date-time picker: [ApplianceDateTimePicker], a day and a time
/// typed in one well, or picked on one plate and committed once.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'dates.dart' show ApplianceCalendar;
import 'finish.dart';
import 'material.dart';
import 'overlays.dart' show ApplianceSheet, showApplianceSheet;
import 'select.dart' show ApplianceMenuPlate, ApplianceMenuReveal;
import 'shared/control_light.dart';
import 'shared/field_frame.dart';
import 'shared/glyphs.dart';
import 'theme.dart';

/// A day and a time as one value, such as when a call starts: the day's
/// figures and the time's typed in one moulded well, and a small key at its
/// end that opens a plate (on a phone, a sheet, as the date picker's does)
/// with the month, an Enter time well, Cancel and OK. It is the date
/// picker's calendar and the text field's well together, committed once as
/// MUI X's and Ant Design's are.
///
/// The plate holds a draft: a day picked and a time typed change only the
/// draft, OK (or Enter in the time) sends it to [onChanged] once, Cancel or
/// Escape drops it. The well sends a value once both its day and its time
/// are complete, and null when a figure is cleared. The day is kept between
/// [firstDate] and [lastDate]; one typed outside them puts the well in
/// error.
///
/// Tab goes through the day's figures and the time's, then to the key; the
/// figure being typed lights in the signal colour. A screen reader hears
/// the field's label and its value, the plate as a dialog and each day by
/// its date. Right to left the figures and the month's days run from the
/// right; where the well is too narrow the time moves under the day.
///
/// ```dart
/// ApplianceDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2026, 12, 31), onChanged: (when) {})
/// ```
///
/// {@category Inputs}
class ApplianceDateTimePicker extends StatefulWidget {
  /// A date-time field at [value].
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

  /// The day and time; null while there is none.
  final DateTime? value;

  /// A day and a time committed or typed, or null when a figure is cleared;
  /// null turns the field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// What it asks for, over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// The time the plate offers while [value] is null; null leaves it empty,
  /// so OK waits for one to be typed.
  final RawTimeOfDay? initialTime;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  State<ApplianceDateTimePicker> createState() =>
      _ApplianceDateTimePickerState();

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

class _ApplianceDateTimePickerState extends State<ApplianceDateTimePicker> {
  bool _sheetOpen = false;

  Future<void> _openSheet() async {
    setState(() => _sheetOpen = true);
    await showApplianceSheet<void>(
      context: context,
      semanticLabel: widget.labelText,
      builder: (context) {
        void close() => Navigator.of(context).pop();
        return ApplianceSheet(
          title: Text(RawWidgetsLocalizations.of(context).datePickerHelpText),
          onClose: close,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _sheetMonthWidth),
              child: _plate(context, close),
            ),
          ),
        );
      },
    );
    if (mounted) setState(() => _sheetOpen = false);
  }

  // The month, the time and the keys; [close] puts it away.
  Widget _plate(BuildContext context, VoidCallback close) {
    final words = RawWidgetsLocalizations.of(context);
    return RawDateTimePicker(
      initialValue: widget.value,
      initialTime: widget.initialTime,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.currentDate,
      onCommit: (when) {
        close();
        widget.onChanged?.call(when);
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
              alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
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
    final theme = ApplianceTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final enabled = widget.onChanged != null;
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    Widget field({VoidCallback? onKey, bool open = false}) => RawDateTimeField(
      value: widget.value,
      onChanged: widget.onChanged,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
      semanticLabel: widget.labelText,
      frameBuilder: (context, states, parts) => _well(
        context,
        {...states, if (open) WidgetState.focused},
        parts,
        wrong: wrong,
        end: _CalendarKey(
          semanticLabel: words.datePickerHelpText,
          onPressed: enabled ? onKey : null,
          open: open,
        ),
      ),
      literalBuilder: _literal,
      separatorBuilder: (context) =>
          const SizedBox(width: ApplianceSpacing.small),
      segmentBuilder: _segment,
    );
    final Widget control;
    if (!enabled) {
      control = field();
    } else if (MediaQuery.sizeOf(context).width < _sheetBelow) {
      control = field(onKey: _openSheet, open: _sheetOpen);
    } else {
      control = RawPopover(
        motion: RawMotion.spring(
          dampingRatio: applianceSpringOf(theme.motion.lid).dampingRatio,
          stiffness: applianceSpringOf(theme.motion.lid).stiffness,
        ),
        // The plate is named for what it is: the field already says its
        // label.
        semanticLabel: words.datePickerHelpText,
        placement: const RawPopoverPlacement(
          gap: ApplianceSpacing.tight + 2,
          margin: ApplianceSpacing.small,
          preferredExtent: 380,
          matchAnchorWidth: false,
          fit: RawPopoverFit.whole,
        ),
        anchorBuilder: (context, anchor) =>
            field(onKey: anchor.toggle, open: anchor.isOpen),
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
                child: _plate(context, info.close),
              ),
            ),
          ),
        ),
      );
    }
    return applianceFieldFrame(
      labelText: widget.labelText,
      label: widget.label,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: widget.errorText,
      error: widget.error,
      enabled: enabled,
      mergeSemantics: false,
      control: control,
    );
  }
}

// The text field's moulded well round the figures, and [end] (the calendar
// key) at its end; it grows when the time moves under the day.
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
          start: ApplianceSpacing.medium,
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

// The small key at the well's end that opens the month: moulded, it goes
// down under a press and while the month is open.
class _CalendarKey extends StatelessWidget {
  const _CalendarKey({
    required this.semanticLabel,
    required this.onPressed,
    required this.open,
  });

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
          dimension: _key,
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
                RawGlyph.calendar,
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

// The calendar key's side, inside the well.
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

// A figure: lit in the signal colour while it takes the typing, a finger's
// floor high, the well's whole line its target.
Widget _segment(BuildContext context, RawDateSegmentDetails segment) {
  final theme = ApplianceTheme.of(context);
  final c = theme.colors;
  final on = segment.states.contains(WidgetState.focused);
  final enabled = !segment.states.contains(WidgetState.disabled);
  final touch = RawTapTargets.of(context).touch;
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: touch.height - 8),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: on
              ? c.signal.withValues(alpha: 0.22)
              : c.signal.withValues(alpha: 0),
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ApplianceSpacing.tight,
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
