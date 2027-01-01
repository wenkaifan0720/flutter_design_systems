import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../parts/cap_label.dart';
import '../parts/measure.dart';
import '../parts/time_text.dart';
import '../styled.dart';
import '../theme.dart';
import 'dropdown/dropdown.dart';
import 'input/field_core.dart';

/// Two fields to choose when something starts and ends in a day, such as working hours. The list of the end says how
/// long each choice is.
///
/// An end before the start is on the next day, such as for a night shift. A start that passes the end takes it along.
/// For a start and an end on certain days, use two [Fluent2DateTimePicker]s.
///
/// ```dart
/// Fluent2TimeRangePicker(semanticLabel: 'Working hours', value: hours, onChanged: (v) => setState(() => hours = v))
/// ```
class Fluent2TimeRangePicker extends StatefulWidget {
  /// Two fields for the start and the end of [value].
  const Fluent2TimeRangePicker({
    this.style,
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.minuteStep = 30,
    this.use24Hour,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.invalid = false,
  }) : assert(minuteStep > 0 && minuteStep <= 60);

  /// The selected range. Its times are in the lists even when [minuteStep] would leave them out.
  final RawTimeRange? value;

  /// Called with the new range, for the first time once both times are chosen; null disables it. The end is never the
  /// same time as the start.
  final ValueChanged<RawTimeRange>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The minutes from one time in the lists to the next.
  final int minuteStep;

  /// Whether times are written as 14:30 instead of 2:30 PM; the device's setting when null.
  final bool? use24Hour;

  /// How its boxes are drawn.
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// Whether it has a red border for an error. A form field with an error sets it too.
  final bool invalid;

  /// Its style, over [Fluent2ComponentThemes.pickers], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  State<Fluent2TimeRangePicker> createState() => _Fluent2TimeRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawTimeRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 30))
      ..add(
        DiagnosticsProperty<bool>('use24Hour', use24Hour, defaultValue: null),
      )
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

class _Fluent2TimeRangePickerState extends State<Fluent2TimeRangePicker> {
  // The time that is chosen while the other one is missing.
  RawTimeOfDay? _start, _end;

  @override
  void didUpdateWidget(Fluent2TimeRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _start = _end = null;
  }

  void _chooseStart(RawTimeOfDay start) {
    final value = widget.value;
    if (value != null) {
      widget.onChanged!(value.withStart(start));
    } else if (_end case final end? when end != start) {
      widget.onChanged!(RawTimeRange(start, end));
    } else {
      setState(() {
        _start = start;
        _end = null;
      });
    }
  }

  void _chooseEnd(RawTimeOfDay end) {
    if (widget.value?.start ?? _start case final start?) {
      widget.onChanged!(RawTimeRange(start, end));
    } else {
      setState(() => _end = end);
    }
  }

  /// The length of [range], and that it ends on the next day.
  static String _lengthOf(RawPeriodWords words, RawTimeRange range) => [
    words.durationLabel(range.duration),
    if (range.endsNextDay) words.nextDayLabel,
  ].join(' · ');

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.pickers],
    child: Builder(builder: _buildPart),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final words = RawPeriodWords.of(context);
    final textOf = fluent2TimeText(context, use24Hour: widget.use24Hour);
    final value = widget.value;
    final start = value?.start ?? _start;
    final end = value?.end ?? _end;
    final live = widget.onChanged != null;
    final isWrong = value?.isEmpty ?? false;
    final times = {
      for (var m = 0; m < 24 * 60; m += widget.minuteStep)
        RawTimeOfDay(hour: m ~/ 60, minute: m % 60),
      ?start,
      ?end,
    }.toList()..sort();

    Fluent2Option<RawTimeOfDay> endOption(RawTimeOfDay time) => Fluent2Option(
      time,
      textOf(time),
      secondary: start == null
          ? null
          : _lengthOf(words, RawTimeRange(start, time)),
      enabled: time != start,
    );

    Widget select(
      String name,
      RawTimeOfDay? chosen,
      List<Fluent2Option<RawTimeOfDay>> options,
      ValueChanged<RawTimeOfDay> onChanged,
    ) => Fluent2Select<RawTimeOfDay>(
      options: options,
      value: chosen,
      onChanged: live ? onChanged : null,
      semanticLabel: name,
      prompt: name,
      appearance: widget.appearance,
      size: widget.size,
      invalid: widget.invalid || isWrong,
    );

    final starts = select(words.startTimeLabel, start, [
      for (final time in times) Fluent2Option(time, textOf(time)),
    ], _chooseStart);
    final ends = select(words.endTimeLabel, end, [
      if (start == null)
        ...times.map(endOption)
      else ...[
        // Only a range that the app gave has no length.
        if (start == end) endOption(start),
        ...times.where(start.isBefore).map(endOption),
        // On the next day.
        ...times.where(start.isAfter).map(endOption),
      ],
    ], _chooseEnd);

    final type = Fluent2FieldMetrics.typeOf(t, widget.size);
    final metrics = Fluent2FieldMetrics.of(widget.size, t, widget.appearance);
    // The text, the room at both sides, the edges, and the arrow with its gap.
    final least =
        fluent2TextWidth(context, [
          words.startTimeLabel,
          words.endTimeLabel,
          ...times.map(textOf),
        ], type) +
        metrics.combined +
        metrics.root +
        2 * t.strokes.thin +
        24 +
        t.spacing.s;
    final dash = ExcludeSemantics(
      child: fluent2CapCentred(
        Text('–', style: type.c(t.colors.neutralForeground3)),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: fluent2FieldWidth(
        context,
        content: fluent2ControlMax,
        child: Fluent2FormColumn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: t.spacing.xs,
            children: [
              LayoutBuilder(
                builder: (context, box) {
                  // A line has no room of its own at its ends.
                  final gap = fluent2FieldIsLine(t, widget.appearance)
                      ? t.spacing.m
                      : t.spacing.s;
                  final dashWidth = fluent2TextWidth(context, ['–'], type);
                  return box.maxWidth < 2 * (least + gap) + dashWidth
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: gap,
                          children: [starts, ends],
                        )
                      : Row(
                          spacing: gap,
                          children: [
                            Expanded(child: starts),
                            dash,
                            Expanded(child: ends),
                          ],
                        );
                },
              ),
              // Its line is there from the start, so that nothing moves.
              Semantics(
                liveRegion: true,
                child: Text(
                  value == null
                      ? ''
                      : isWrong
                      ? words.sameTimesLabel
                      : _lengthOf(words, value),
                  style: t.caption1.c(
                    isWrong
                        ? t.colors.statusDangerForeground1
                        : t.colors.neutralForeground3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
