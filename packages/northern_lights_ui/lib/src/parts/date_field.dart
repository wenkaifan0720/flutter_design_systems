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
typedef AuroraTimeOfDay = RawTimeOfDay;

/// A field for typing a date, in the order of the app's language, with a button
/// that opens a calendar. The arrow keys change the day, the month or the year.
///
/// ```dart
/// AuroraDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraDateField extends StatelessWidget {
  /// A field with the date [value].
  const AuroraDateField({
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

  /// Its style, over [AuroraThemeData.textFieldStyle].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: AuroraChooser(
        title: labelText ?? semanticLabel ?? words.datePickerHelpText,
        builder: (context, close) => AuroraCalendar(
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
              frameBuilder: (context, states, segments) => auroraSegmentWell(
                context,
                layers,
                segments,
                icon: AuroraIcons.calendar,
                iconLabel: words.datePickerHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
              ),
              literalBuilder: (context, literal) =>
                  auroraDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  auroraDateSegment(context, layers, segment, enabled: enabled),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field for typing a time, with a button that opens wheels to choose it.
///
/// ```dart
/// AuroraTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraTimeField extends StatelessWidget {
  /// A field with the time [value].
  const AuroraTimeField({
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
  final AuroraTimeOfDay? value;

  /// Called with the new time, or with null while it isn't complete; null
  /// disables it.
  final ValueChanged<AuroraTimeOfDay?>? onChanged;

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

  /// Its style, over [AuroraThemeData.textFieldStyle].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = onChanged != null;
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: AuroraChooser(
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        builder: (context, close) => AuroraTimeWheels(
          initialValue: value,
          showSeconds: showSeconds,
          alwaysUse24HourFormat: long,
          style: AuroraPart(context, layers, const {}).effects.asStyle(),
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
              frameBuilder: (context, states, segments) => auroraSegmentWell(
                context,
                layers,
                segments,
                icon: AuroraIcons.clock,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
              ),
              literalBuilder: (context, literal) =>
                  auroraDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  auroraDateSegment(context, layers, segment, enabled: enabled),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AuroraTimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field to type a start and an end in, such as opening hours, with a button
/// that opens wheels for both. It shows how long the range is, and that it ends
/// on the next day.
///
/// ```dart
/// AuroraTimeRangePicker(
///   labelText: 'Open',
///   value: hours,
///   onChanged: (next) => setState(() => hours = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraTimeRangePicker extends StatelessWidget {
  /// A field for a range of times.
  const AuroraTimeRangePicker({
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

  /// Its style, over [AuroraThemeData.textFieldStyle].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final layers = [style, AuroraTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = change != null;
    final periods = RawPeriodWords.of(context);
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? periods.sameTimesLabel : null);
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: error,
      required: required,
      enabled: enabled,
      child: AuroraChooser(
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        builder: (context, close) => AuroraTimeRangeWheels(
          initialValue: range,
          alwaysUse24HourFormat: long,
          style: AuroraPart(context, layers, const {}).effects.asStyle(),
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
              frameBuilder: (context, states, segments) => auroraSegmentWell(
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
                            horizontal: 3,
                            vertical: 6,
                          ),
                          child: auroraDateLiteral(
                            context,
                            layers,
                            auroraLengthOf(context, range),
                            enabled: enabled,
                          ),
                        ),
                      ),
                  ],
                ),
                icon: AuroraIcons.clock,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: error != null,
              ),
              separatorBuilder: (context) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: auroraDateLiteral(
                  context,
                  layers,
                  '–',
                  enabled: enabled,
                ),
              ),
              literalBuilder: (context, literal) =>
                  auroraDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  auroraDateSegment(context, layers, segment, enabled: enabled),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// How long [range] is, such as "8 hr 30 min · next day".
String auroraLengthOf(BuildContext context, RawTimeRange range) {
  final words = RawPeriodWords.of(context);
  return [
    words.durationLabel(range.duration),
    if (range.endsNextDay) words.nextDayLabel,
  ].join(' · ');
}

/// The box around the numbers of a date or a time.
Widget auroraSegmentWell(
  BuildContext context,
  List<AuroraStyle?> layers,
  Widget segments, {
  AuroraIconData? icon,
  String? iconLabel,
  VoidCallback? onOpen,
  bool enabled = true,
  bool wrong = false,
}) {
  final part = AuroraPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  // The first part's words stand where a field's do: 3 in from their own wash.
  const start = 11.0;
  return AuroraWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    padding: part.isTouch
        ? EdgeInsetsDirectional.fromSTEB(start, 1, icon == null ? 12 : 1, 1)
        : EdgeInsetsDirectional.fromSTEB(start, 4, icon == null ? 12 : 6, 4),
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
          AuroraFieldButton(
            icon: AuroraIcon(icon),
            semanticLabel: iconLabel!,
            onPressed: enabled ? onOpen : null,
            style: part.effects.asStyle(),
          ),
        ],
      ],
    ),
  );
}

TextStyle _segmentText(AuroraPart part, Color ink) => part.text(
  part.theme.textTheme.body.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(ink),
);

/// What is between the numbers of a date.
Widget auroraDateLiteral(
  BuildContext context,
  List<AuroraStyle?> layers,
  String literal, {
  bool enabled = true,
}) {
  final part = AuroraPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  return Text(
    literal,
    style: part.text(part.theme.textTheme.body, part.ink(part.colors.inkMuted)),
  );
}

/// A number of a date or a time, such as the day or the hour.
Widget auroraDateSegment(
  BuildContext context,
  List<AuroraStyle?> layers,
  RawDateSegmentDetails segment, {
  bool enabled = true,
}) {
  final part = AuroraPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  final c = part.colors;
  final here = segment.states.contains(WidgetState.focused);
  return RawTapTargetPadding(
    child: AuroraWellSpot(
      active: here,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: here ? c.chosenOver : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
          child: Text(
            segment.text,
            style: _segmentText(
              part,
              segment.isPlaceholder ? c.inkFaint : c.ink,
            ),
          ),
        ),
      ),
    ),
  );
}
