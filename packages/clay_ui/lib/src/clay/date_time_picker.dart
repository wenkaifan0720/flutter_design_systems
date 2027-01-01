/// A field for a date and a time.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'pickers.dart' show ClayCalendar, ClayTime;
import 'select.dart' show ClayMenuReveal;
import 'shared/corners.dart';
import 'shared/date_figure.dart';
import 'shared/entry_parts.dart';
import 'shared/glyph_slot.dart';
import 'shared/menu.dart';
import 'shared/pointed_well.dart';
import 'shared/slot.dart';
import 'surface.dart';
import 'theme.dart';

/// A field to type a date and a time in, with a button that opens a calendar.
/// There OK sets both, and Cancel or Escape keeps the old value.
///
/// ```dart
/// ClayDateTimePicker(labelText: 'Call starts', value: DateTime(2026, 11, 12, 9), firstDate: DateTime(2026, 11), lastDate: DateTime(2026, 12, 31), onChanged: (when) {})
/// ```
class ClayDateTimePicker extends StatelessWidget {
  /// A field with [value].
  const ClayDateTimePicker({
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
    this.initialTime = const ClayTime(hour: 9, minute: 0),
    this.alwaysUse24HourFormat,
  });

  /// The date and time; null while something in it is missing.
  final DateTime? value;

  /// Called with the new date and time, or with null when something in it is
  /// cleared; null disables it.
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

  /// A widget in place of [errorText].
  final Widget? error;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The time that the calendar begins with while [value] is null; null leaves
  /// it to be typed.
  final ClayTime? initialTime;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final inError =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    // The pills, and the well round them, grow by as much as the figures'
    // line grows at a large text size, as the time field's do.
    double lineAt(TextScaler scaler) {
      final painter = TextPainter(
        text: TextSpan(text: words.formatDecimal(0), style: type.body),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      );
      final line = painter.preferredLineHeight;
      painter.dispose();
      return line;
    }

    final grown = math.max(
      0.0,
      lineAt(MediaQuery.textScalerOf(context)) - lineAt(TextScaler.noScaling),
    );
    final height = theme.controlHeight + grown;
    final pill = height - 12;
    return ClayFieldDecorator(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      child: RawPopover(
        motion: RawMotion.spring(
          dampingRatio: theme.motion.panelSpring.dampingRatio,
          stiffness: theme.motion.panelSpring.stiffness,
        ),
        closeMotion: clayListCloses(context),
        // The slab is named for what it is: the field already says its
        // label.
        semanticLabel: words.datePickerHelpText,
        // The month wants its whole slab before it picks a side: low on a
        // phone it opens above the field rather than below in a sliver.
        placement: const RawPopoverPlacement(
          gap: ClaySpacing.small,
          margin: ClaySpacing.small,
          fit: RawPopoverFit.whole,
          matchAnchorWidth: false,
        ),
        anchorBuilder: (context, anchor) => RawDateTimeField(
          value: value,
          onChanged: onChanged,
          firstDate: firstDate,
          lastDate: lastDate,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
          semanticLabel: labelText ?? clayTextOf(label),
          frameBuilder: (context, states, parts) => _well(
            context,
            {
              ...states,
              if (anchor.isOpen) WidgetState.focused,
              if (inError) WidgetState.error,
            },
            parts,
            height: height,
            end: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: _CalendarBall(
                anchor: anchor,
                enabled: enabled,
                size: theme.controlHeight - 12,
              ),
            ),
          ),
          literalBuilder: (context, literal) =>
              _literal(context, literal, enabled: enabled),
          separatorBuilder: (context) =>
              const SizedBox(width: ClaySpacing.small),
          segmentBuilder: (context, segment) => _segment(
            context,
            segment,
            enabled: enabled,
            height: height,
            pill: pill,
          ),
        ),
        overlayBuilder: (context, info) => ClayMenuReveal(
          info: info,
          child: ClaySurface(
            decoration: clayMenuDecoration(theme),
            child: SingleChildScrollView(
              primary: false,
              padding: const EdgeInsets.all(ClaySpacing.medium),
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
                // The month's width: the time and the keys under it span it.
                builder: (context, picker) => ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClayCalendar(
                        firstDate: firstDate,
                        lastDate: lastDate,
                        selectedDate: picker.calendar.selectedDate,
                        currentDate: currentDate,
                        autofocus: true,
                        onDateChanged: picker.calendar.select,
                      ),
                      const SizedBox(height: ClaySpacing.regular),
                      // The time typed in a well of its own, as the time
                      // field's: Enter in it commits.
                      ClayFieldDecorator(
                        labelText: words.timePickerInputHelpText,
                        child: RawTimeField(
                          value: picker.time,
                          onChanged: picker.onTimeChanged,
                          onEditingComplete: picker.commit,
                          alwaysUse24HourFormat: alwaysUse24HourFormat,
                          semanticLabel: words.timePickerInputHelpText,
                          frameBuilder: (context, states, parts) => _well(
                            context,
                            states,
                            parts,
                            height: height,
                            end: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                end: ClaySpacing.regular,
                              ),
                              child: clayGlyph(
                                context,
                                RawGlyph.clock,
                                size: 18,
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                          literalBuilder: (context, literal) =>
                              _literal(context, literal, enabled: true),
                          segmentBuilder: (context, segment) => _segment(
                            context,
                            segment,
                            enabled: true,
                            height: height,
                            pill: pill,
                          ),
                        ),
                      ),
                      const SizedBox(height: ClaySpacing.regular),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: ClaySpacing.small,
                        runSpacing: ClaySpacing.small,
                        children: [
                          ClayButton.text(
                            onPressed: picker.cancel,
                            child: Text(words.cancelButtonLabel),
                          ),
                          ClayButton.filled(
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

// A field's well: pressed into the clay, its figures at its start and
// [end] at its end; it grows when the time moves under the day.
Widget _well(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required double height,
  required Widget end,
}) {
  final theme = ClayTheme.of(context);
  final well = clayEntryDecoration(theme, states);
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: AnimatedClaySurface(
      // Under a pointer the well gives a little, as a field's does.
      decoration:
          states.contains(WidgetState.hovered) &&
              !states.contains(WidgetState.focused)
          ? clayPointedWell(theme.colors, well)
          : well,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ClayDateFigure.start,
                end: ClaySpacing.small,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: parts,
              ),
            ),
          ),
          end,
        ],
      ),
    ),
  );
}

// What stands between two figures: a slash, a colon.
Widget _literal(BuildContext context, String literal, {required bool enabled}) {
  final theme = ClayTheme.of(context);
  final c = theme.colors;
  return Text(
    literal,
    style: theme.textTheme.body.copyWith(
      color: enabled ? c.textSecondary : c.textDisabled,
    ),
  );
}

// A figure of the day or the time: a pill of raised clay under focus, as the
// time field's figures are.
Widget _segment(
  BuildContext context,
  RawDateSegmentDetails segment, {
  required bool enabled,
  required double height,
  required double pill,
}) {
  final theme = ClayTheme.of(context);
  final c = theme.colors;
  final focused = segment.states.contains(WidgetState.focused);
  return ClayDateFigure(
    enabled: enabled,
    height: height,
    pill: pill,
    decoration: focused
        ? ClaySurfaceDecoration.raised(c, radius: clayHeldCorner(theme, 10))
        : ClaySurfaceDecoration.flat(
            c,
            radius: clayHeldCorner(theme, 10),
          ).copyWith(
            color: c.clay.withValues(alpha: 0),
            shadowOpacity: 0,
            lightOpacity: 0,
            shadeOpacity: 0,
          ),
    child: Text(
      segment.text,
      style: theme.textTheme.body.copyWith(
        color: !enabled
            ? c.textDisabled
            : segment.isPlaceholder
            ? c.textSecondary
            : c.text,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}

// The ball at the well's end that opens the slab: pressed while it is open,
// rimmed under focus.
class _CalendarBall extends StatelessWidget {
  const _CalendarBall({
    required this.anchor,
    required this.enabled,
    required this.size,
  });

  final RawOverlayAnchor anchor;
  final bool enabled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final round = clayRoundEnd(theme, size / 2);
    final words = RawWidgetsLocalizations.of(context);
    return RawButton(
      onPressed: enabled ? anchor.toggle : null,
      semanticLabel: words.datePickerHelpText,
      expanded: anchor.isOpen,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) {
        final open = anchor.isOpen;
        return SizedBox.square(
          dimension: size,
          child: AnimatedClaySurface(
            decoration: enabled
                ? ClaySurfaceDecoration.raised(c, radius: round).copyWith(
                    elevation: 0.7,
                    press: states.contains(WidgetState.pressed) || open ? 1 : 0,
                    focus: states.contains(WidgetState.focused) ? 1 : 0,
                    focusColor: c.focus,
                  )
                : ClaySurfaceDecoration.flat(c, radius: round),
            child: Center(
              child: clayGlyph(
                context,
                RawGlyph.calendar,
                size: 18,
                color: !enabled
                    ? c.textDisabled
                    : open
                    ? c.accentText
                    : c.textSecondary,
              ),
            ),
          ),
        );
      },
    );
  }
}
