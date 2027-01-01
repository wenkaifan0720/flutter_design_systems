import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'calendar.dart';
import 'chooser.dart';
import 'common.dart';
import 'field.dart';
import 'time_wheels.dart';
import 'well.dart';

/// A time of day, with an hour and a minute.
///
/// {@category Inputs}
typedef HyperTimeOfDay = RawTimeOfDay;

/// A field for typing a date, in the order of the app's language, with a button
/// that opens a calendar. The arrow keys change the day, the month or the year.
///
/// ```dart
/// HyperDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperDateField extends StatelessWidget {
  /// A field with the date [value].
  const HyperDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.semanticLabel,
    this.style,
  });

  /// The date; null while it isn't complete.
  final DateTime? value;

  /// Called with the new date, or with null while it isn't complete; null
  /// disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.textFieldStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    return hyperField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: HyperChooser(
        spreads: true,
        title: labelText ?? semanticLabel ?? words.datePickerHelpText,
        builder: (context, close) => HyperCalendar(
          firstDate: firstDate ?? DateTime(1900),
          lastDate: lastDate ?? DateTime(2100, 12, 31),
          selectedDate: value,
          autofocus: true,
          onDateChanged: (next) {
            close();
            onChanged?.call(next);
          },
        ),
        fieldBuilder: (context, {required isOpen, required open}) =>
            RawDateField(
              value: value,
              onChanged: onChanged,
              firstDate: firstDate,
              lastDate: lastDate,
              semanticLabel: semanticLabel ?? labelText,
              frameBuilder: (context, states, segments) => hyperSegmentWell(
                context,
                layers,
                segments,
                icon: HyperIcons.calendar,
                iconLabel: words.datePickerHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
              ),
              literalBuilder: (context, literal) =>
                  hyperDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  hyperDateSegment(context, layers, segment, enabled: enabled),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field for typing a time, with a button that opens wheels to choose it.
///
/// ```dart
/// HyperTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperTimeField extends StatelessWidget {
  /// A field with the time [value].
  const HyperTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.semanticLabel,
    this.style,
  });

  /// The time; null while it isn't complete.
  final HyperTimeOfDay? value;

  /// Called with the new time, or with null while it isn't complete; null
  /// disables it.
  final ValueChanged<HyperTimeOfDay?>? onChanged;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether it has 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.textFieldStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = onChanged != null;
    return hyperField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: HyperChooser(
        spreads: true,
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        builder: (context, close) => HyperTimeWheels(
          initialValue: value,
          showSeconds: showSeconds,
          alwaysUse24HourFormat: long,
          style: HyperPart(context, layers, const {}).feel.asStyle(),
          onCancel: close,
          onCommit: (next) {
            close();
            onChanged?.call(next);
          },
        ),
        fieldBuilder: (context, {required isOpen, required open}) =>
            RawTimeField(
              value: value,
              onChanged: onChanged,
              showSeconds: showSeconds,
              alwaysUse24HourFormat: long,
              semanticLabel: semanticLabel ?? labelText,
              frameBuilder: (context, states, segments) => hyperSegmentWell(
                context,
                layers,
                segments,
                icon: HyperIcons.clock,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
              ),
              literalBuilder: (context, literal) =>
                  hyperDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  hyperDateSegment(context, layers, segment, enabled: enabled),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HyperTimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field to type a start and an end in, such as opening hours, with a button
/// that opens wheels for both. It shows how long the range is, and that it ends
/// on the next day.
///
/// ```dart
/// HyperTimeRangePicker(
///   labelText: 'Open',
///   value: hours,
///   onChanged: (next) => setState(() => hours = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperTimeRangePicker extends StatelessWidget {
  /// A field for a range of times.
  const HyperTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.alwaysUse24HourFormat,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.semanticLabel,
    this.style,
  });

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// Whether it has 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.textFieldStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final layers = [style, HyperTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = change != null;
    final periods = RawPeriodWords.of(context);
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? periods.sameTimesLabel : null);
    return hyperField(
      labelText: labelText,
      helperText: helperText,
      errorText: error,
      required: required,
      enabled: enabled,
      child: HyperChooser(
        spreads: true,
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        builder: (context, close) => HyperTimeRangeWheels(
          initialValue: range,
          alwaysUse24HourFormat: long,
          style: HyperPart(context, layers, const {}).feel.asStyle(),
          onCancel: close,
          onCommit: (next) {
            close();
            change?.call(next);
          },
        ),
        fieldBuilder: (context, {required isOpen, required open}) =>
            RawTimeRangeField(
              value: range,
              onChanged: change,
              alwaysUse24HourFormat: long,
              semanticLabel: semanticLabel ?? labelText,
              frameBuilder: (context, states, segments) => hyperSegmentWell(
                context,
                layers,
                // On one line, or under one another where that is too long.
                RawWrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    segments,
                    // A screen reader hears it with the range.
                    if (range != null && !isWrong)
                      ExcludeSemantics(
                        child: Padding(
                          // On a line of its own it begins where the times do.
                          padding: const EdgeInsets.symmetric(
                            horizontal: _segmentPad,
                            vertical: 6,
                          ),
                          child: hyperDateLiteral(
                            context,
                            layers,
                            hyperLengthOf(context, range),
                            enabled: enabled,
                          ),
                        ),
                      ),
                  ],
                ),
                icon: HyperIcons.clock,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: error != null,
              ),
              separatorBuilder: (context) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: hyperDateLiteral(context, layers, '–', enabled: enabled),
              ),
              literalBuilder: (context, literal) =>
                  hyperDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  hyperDateSegment(context, layers, segment, enabled: enabled),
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// How long [range] is, such as "8 hr 30 min · next day".
String hyperLengthOf(BuildContext context, RawTimeRange range) {
  final words = RawPeriodWords.of(context);
  return [
    words.durationLabel(range.duration),
    if (range.endsNextDay) words.nextDayLabel,
  ].join(' · ');
}

/// The box around the numbers of a date or a time.
Widget hyperSegmentWell(
  BuildContext context,
  List<HyperStyle?> layers,
  Widget segments, {
  HyperIconData? icon,
  String? iconLabel,
  VoidCallback? onOpen,
  bool enabled = true,
  bool wrong = false,
}) {
  final part = HyperPart(context, layers, {if (!enabled) WidgetState.disabled});
  final painter = TextPainter(
    text: TextSpan(
      text: RawWidgetsLocalizations.of(context).formatDecimal(0),
      style: DefaultTextStyle.of(context).style
          .merge(_segmentText(part, part.colors.ink)),
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final line = painter.height;
  painter.dispose();
  // As tall as a field with a line of text, in large text too.
  final tallest = [
    RawTapTargets.of(context).sizeOn().height,
    line + 4,
    if (icon != null) hyperKeyExtent(context),
  ].reduce(math.max);
  final room = HyperPart(context, layers, const {}).room(15);
  final above = math.max(4.0, (line + room * 2 - tallest) / 2);
  return HyperWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    padding: EdgeInsetsDirectional.fromSTEB(
      // The first part's words stand where a field's do.
      16 - _segmentPad,
      above,
      icon == null ? 16 : hyperKeySide(context),
      above,
    ),
    child: Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: segments,
          ),
        ),
        if (icon != null) ...[
          const SizedBox(width: 8),
          HyperFieldButton(
            icon: HyperIcon(icon),
            semanticLabel: iconLabel!,
            onPressed: enabled ? onOpen : null,
          ),
        ],
      ],
    ),
  );
}

// The room at both sides of a part's words.
const double _segmentPad = 3;

TextStyle _segmentText(HyperPart part, Color ink) => part.text(
  part.theme.textTheme.body.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(ink),
);

/// What is between the numbers of a date.
Widget hyperDateLiteral(
  BuildContext context,
  List<HyperStyle?> layers,
  String literal, {
  bool enabled = true,
}) {
  final part = HyperPart(context, layers, {if (!enabled) WidgetState.disabled});
  return Text(
    literal,
    style: part.text(part.theme.textTheme.body, part.ink(part.colors.inkMuted)),
  );
}

/// A number of a date or a time, such as the day or the hour.
Widget hyperDateSegment(
  BuildContext context,
  List<HyperStyle?> layers,
  RawDateSegmentDetails segment, {
  bool enabled = true,
}) {
  final part = HyperPart(context, layers, {if (!enabled) WidgetState.disabled});
  final c = part.colors;
  final here = segment.states.contains(WidgetState.focused);
  return RawTapTargetPadding(
    child: HyperWellSpot(
      active: here,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _segmentPad,
          vertical: 2,
        ),
        child: Text(
          segment.text,
          style: _segmentText(part, segment.isPlaceholder ? c.hint : c.ink),
        ),
      ),
    ),
  );
}
