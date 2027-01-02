import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chooser.dart';
import 'common.dart';
import 'day_panel.dart';
import 'field.dart';
import 'time_wheels.dart';
import 'well.dart';

/// A time of day, an hour and a minute.
///
/// {@category Inputs}
typedef WeTimeOfDay = RawTimeOfDay;

/// A field to type a date in, with a button that opens a calendar.
///
/// ```dart
/// WeDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class WeDateField extends StatelessWidget {
  /// A field for [value].
  const WeDateField({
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

  /// Called with the date when it is complete, and with null when a part of it
  /// is deleted; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      inside: true,
      child: weDayChooser(
        title: labelText ?? semanticLabel ?? words.datePickerHelpText,
        value: value,
        firstDate: firstDate ?? DateTime(1900),
        lastDate: lastDate ?? DateTime(2100, 12, 31),
        onChanged: onChanged,
        fieldBuilder: (context, {required isOpen, required open}) =>
            RawDateField(
              value: value,
              onChanged: onChanged,
              firstDate: firstDate,
              lastDate: lastDate,
              semanticLabel: semanticLabel ?? labelText,
              frameBuilder: (context, states, segments) => weSegmentWell(
                context,
                layers,
                segments,
                icon: WeIcons.calendar,
                iconLabel: words.datePickerHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
              ),
              literalBuilder: (context, literal) =>
                  weDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  weDateSegment(context, layers, segment, enabled: enabled),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A field to type a time in, with a button that opens wheels to choose one.
///
/// ```dart
/// WeTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class WeTimeField extends StatelessWidget {
  /// A field for [value].
  const WeTimeField({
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
  final WeTimeOfDay? value;

  /// Called with the time when it is complete, and with null when a part of it
  /// is deleted; null disables it.
  final ValueChanged<WeTimeOfDay?>? onChanged;

  /// Whether it has seconds too.
  final bool showSeconds;

  /// Whether it uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = onChanged != null;
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      inside: true,
      child: WeChooser(
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        spreads: true,
        builder: (context, close) => WeTimeWheels(
          initialValue: value,
          showSeconds: showSeconds,
          alwaysUse24HourFormat: long,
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
              frameBuilder: (context, states, segments) => weSegmentWell(
                context,
                layers,
                segments,
                icon: WeIcons.time,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
              ),
              literalBuilder: (context, literal) =>
                  weDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  weDateSegment(context, layers, segment, enabled: enabled),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<WeTimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A field to type a start and an end in, such as opening hours, with a button
/// that opens wheels for both. It shows how long the range is, and that it ends
/// on the next day.
///
/// ```dart
/// WeTimeRangePicker(
///   labelText: 'Open',
///   value: hours,
///   onChanged: (next) => setState(() => hours = next),
/// )
/// ```
///
/// {@category Inputs}
class WeTimeRangePicker extends StatelessWidget {
  /// A field for a range of times.
  const WeTimeRangePicker({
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

  /// Whether it uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final layers = [style, WeTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = change != null;
    final periods = RawPeriodWords.of(context);
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? periods.sameTimesLabel : null);
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: error,
      required: required,
      enabled: enabled,
      inside: true,
      child: WeChooser(
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        spreads: true,
        builder: (context, close) => WeTimeRangeWheels(
          initialValue: range,
          alwaysUse24HourFormat: long,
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
              frameBuilder: (context, states, segments) => weSegmentWell(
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
                          child: weDateLiteral(
                            context,
                            layers,
                            weLengthOf(context, range),
                            enabled: enabled,
                          ),
                        ),
                      ),
                  ],
                ),
                icon: WeIcons.time,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: error != null,
              ),
              separatorBuilder: (context) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: weDateLiteral(context, layers, '–', enabled: enabled),
              ),
              literalBuilder: (context, literal) =>
                  weDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  weDateSegment(context, layers, segment, enabled: enabled),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// How long [range] is, such as "8 hr 30 min · next day".
String weLengthOf(BuildContext context, RawTimeRange range) {
  final words = RawPeriodWords.of(context);
  return [
    words.durationLabel(range.duration),
    if (range.endsNextDay) words.nextDayLabel,
  ].join(' · ');
}

/// The box of a field for a date or a time.
Widget weSegmentWell(
  BuildContext context,
  List<WeStyle?> layers,
  Widget segments, {
  WeIconData? icon,
  String? iconLabel,
  VoidCallback? onOpen,
  bool enabled = true,
  bool wrong = false,
}) {
  final under = weNameIsOver(context);
  return WeWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    writes: true,
    whole: true,
    // The first part's words stand where a field's do.
    lead: _segmentPad,
    padding: EdgeInsetsDirectional.fromSTEB(
      weSide,
      under ? 0 : 1,
      icon == null ? weSide : weKeySide(context),
      1,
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
          WeFieldButton(
            icon: WeIcon(icon),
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

TextStyle _segmentText(WePart part, Color ink) => part.text(
  part.type.body.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
  part.ink(ink),
);

/// The text between two numbers of a date, such as a slash.
Widget weDateLiteral(
  BuildContext context,
  List<WeStyle?> layers,
  String literal, {
  bool enabled = true,
}) {
  final part = WePart(context, layers, {if (!enabled) WidgetState.disabled});
  return Text(
    literal,
    style: part.text(part.type.body, part.ink(part.colors.inkMuted)),
  );
}

/// A number of a date or a time, such as the day.
Widget weDateSegment(
  BuildContext context,
  List<WeStyle?> layers,
  RawDateSegmentDetails segment, {
  bool enabled = true,
}) {
  final part = WePart(context, layers, {if (!enabled) WidgetState.disabled});
  final c = part.colors;
  final here = segment.states.contains(WidgetState.focused);
  return RawTapTargetPadding(
    // No room beside a part: it would spread the figures. A press beside them all
    // goes to the first.
    minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
    child: WeWellSpot(
      active: here,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _segmentPad,
          vertical: 2,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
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
