/// A range of times in a day, and a field in which the user types one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'date_field.dart';
import 'internal/announce.dart';
import 'internal/joined_segments.dart';
import 'period_words.dart';

/// A range of times, such as 9:00 to 17:30 for working hours.
///
/// One that ends before it begins ends on the next day, such as a night from 22:00
/// to 6:00. It has no date, so its length is that of a day on which the clocks don't
/// change. For the hours between two moments use two [DateTime]s.
///
/// ```dart
/// const night = RawTimeRange(
///   RawTimeOfDay(hour: 22, minute: 0),
///   RawTimeOfDay(hour: 6, minute: 0),
/// );
/// final length = night.duration; // 8 hours
/// ```
///
/// {@category Forms & fields}
@immutable
class RawTimeRange {
  /// The range from [start] to [end].
  const RawTimeRange(this.start, this.end);

  /// The time at which it begins.
  final RawTimeOfDay start;

  /// The time at which it ends, which isn't in it any more.
  final RawTimeOfDay end;

  /// Whether it begins and ends at the same time, and so has no length. People
  /// may mean a whole day by it: ask for that in another way, such as with a
  /// checkbox "All day".
  bool get isEmpty => start == end;

  /// Whether it ends on the day after the one it begins on.
  bool get endsNextDay => end.isBefore(start);

  /// Its length, which is less than a day.
  Duration get duration => Duration(
    seconds: (_secondsOf(end) - _secondsOf(start)) % Duration.secondsPerDay,
  );

  /// Whether [time] is in it.
  bool contains(RawTimeOfDay time) => endsNextDay
      ? !time.isBefore(start) || time.isBefore(end)
      : !time.isBefore(start) && time.isBefore(end);

  /// The range with another [start]. A start at the end or after it takes the end
  /// along, and the length stays: 9:00 to 10:00 becomes 11:00 to 12:00. Otherwise,
  /// and of a range that ends on the next day, the end stays.
  RawTimeRange withStart(RawTimeOfDay start) {
    final range = RawTimeRange(start, end);
    final passed = range.isEmpty || range.endsNextDay && !endsNextDay;
    if (!passed || isEmpty) return range;
    final to = _secondsOf(start) + duration.inSeconds;
    return RawTimeRange(
      start,
      RawTimeOfDay(
        hour: to ~/ Duration.secondsPerHour % 24,
        minute: to ~/ 60 % 60,
        second: to % 60,
      ),
    );
  }

  static int _secondsOf(RawTimeOfDay time) =>
      (time.hour * 60 + time.minute) * 60 + time.second;

  @override
  bool operator ==(Object other) =>
      other is RawTimeRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'RawTimeRange($start, $end)';
}

/// Keeps a range of times while the user is choosing it, for a picker of your own.
///
/// With the same time twice it is no range yet: [onChanged] gets null, and
/// [builder] still gets both times to show, with [RawTimeRange.isEmpty]. Say what is
/// wrong there ([RawPeriodWords.sameTimesLabel]).
///
/// ```dart
/// RawTimeRangeDraft(
///   value: const RawTimeRange(
///     RawTimeOfDay(hour: 9, minute: 0),
///     RawTimeOfDay(hour: 17, minute: 30),
///   ),
///   onChanged: (range) {},
///   builder: (context, range, onChanged) => RawTimeRangeField(
///     value: range,
///     onChanged: onChanged,
///     segmentBuilder: (context, segment) => Text(segment.text),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawTimeRangeDraft extends StatefulWidget {
  /// A draft that begins with [value].
  const RawTimeRangeDraft({
    super.key,
    required this.value,
    required this.onChanged,
    required this.builder,
  });

  /// The range that the app has; null for none.
  final RawTimeRange? value;

  /// Called with the range when it is another one, or null when it is none.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<RawTimeRange?>? onChanged;

  /// Builds the picker for the range to show. Call its `onChanged` with what the user
  /// chooses; it is null when the picker is disabled.
  final Widget Function(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? onChanged,
  )
  builder;

  @override
  State<RawTimeRangeDraft> createState() => _RawTimeRangeDraftState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(ObjectFlagProperty.has('builder', builder));
  }
}

class _RawTimeRangeDraftState extends State<RawTimeRangeDraft> {
  // What the user sees, and what the app has.
  late RawTimeRange? _shown = widget.value, _given = widget.value;

  @override
  void didUpdateWidget(RawTimeRangeDraft oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _given) _shown = _given = widget.value;
  }

  void _choose(RawTimeRange? range) {
    setState(() => _shown = range);
    final next = range == null || range.isEmpty ? null : range;
    if (next == _given) return;
    _given = next;
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _shown,
    widget.onChanged == null ? null : _choose,
  );
}

/// A field for a range of times that the user types: two [RawTimeField]s in one.
///
/// [onChanged] gets the range when both times are complete, and null when a segment
/// is cleared. An end before the start is on the next day; say so beside the field
/// ([RawPeriodWords.nextDayLabel]), as a screen reader hears it. When the user
/// leaves a start that has passed the end, the end goes along
/// ([RawTimeRange.withStart]). The same time twice is shown as an error, but
/// [onChanged] gets it too.
///
/// ```dart
/// RawTimeRangeField(
///   value: const RawTimeRange(
///     RawTimeOfDay(hour: 9, minute: 0),
///     RawTimeOfDay(hour: 17, minute: 30),
///   ),
///   onChanged: (range) {},
///   segmentBuilder: (context, segment) => Text(segment.text),
/// )
/// ```
///
/// {@category Forms & fields}
class RawTimeRangeField extends StatefulWidget {
  /// A field with [value].
  const RawTimeRangeField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.segmentBuilder,
    this.literalBuilder,
    this.separatorBuilder,
    this.timeBuilder,
    this.frameBuilder,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.autofocus = false,
    this.onEditingComplete,
    this.mouseCursor,
    this.runSpacing = 0,
  });

  /// The range; null for an empty field.
  final RawTimeRange? value;

  /// Called with the range when both times are complete, and with null when a
  /// segment is cleared.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<RawTimeRange?>? onChanged;

  /// Builds a segment of either time.
  final RawDateSegmentBuilder segmentBuilder;

  /// Builds the text between segments; null uses a plain [Text].
  final RawDateLiteralBuilder? literalBuilder;

  /// Builds what stands between the two times; null uses a dash.
  final WidgetBuilder? separatorBuilder;

  /// Builds what is round each of the two times, such as a line below the one that
  /// people type in. The states are those of that time. Null shows only the time.
  final Widget Function(
    BuildContext context,
    bool isEnd,
    Set<WidgetState> states,
    Widget time,
  )?
  timeBuilder;

  /// Builds the box round the two times; null draws none.
  final RawDateFieldFrameBuilder? frameBuilder;

  /// Whether the times have seconds.
  final bool showSeconds;

  /// Whether to use a 24-hour clock. Null does when the platform's setting or
  /// the user's language says so.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader, such as "Working hours".
  final String? semanticLabel;

  /// Whether the first segment takes the focus when the field first appears.
  final bool autofocus;

  /// Called on Enter, or on Done of a phone's keyboard.
  final VoidCallback? onEditingComplete;

  /// The mouse cursor, as in a [RawTimeField].
  final MouseCursor? mouseCursor;

  /// The space between the two times when the end stands below the start.
  final double runSpacing;

  @override
  State<RawTimeRangeField> createState() => _RawTimeRangeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeRange>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDateSegmentBuilder>.has(
          'segmentBuilder',
          segmentBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDateLiteralBuilder>.has(
          'literalBuilder',
          literalBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has(
          'separatorBuilder',
          separatorBuilder,
        ),
      )
      ..add(ObjectFlagProperty.has('timeBuilder', timeBuilder))
      ..add(
        ObjectFlagProperty<RawDateFieldFrameBuilder>.has(
          'frameBuilder',
          frameBuilder,
        ),
      )
      ..add(
        FlagProperty(
          'showSeconds',
          value: showSeconds,
          ifTrue: 'seconds',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour',
          ifFalse: 'locale clock',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('runSpacing', runSpacing, defaultValue: 0));
  }
}

class _RawTimeRangeFieldState extends State<RawTimeRangeField> {
  RawTimeOfDay? _start;
  RawTimeOfDay? _end;
  // What was last sent, so the app's echo of it keeps the times as typed.
  RawTimeRange? _sent;
  // The range as it was when the start took the focus, until the end is typed.
  RawTimeRange? _before;
  // Typing goes on from the start's last segment to the end's first.
  final List<SegmentedField?> _joined = [null, null];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(RawTimeRangeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _sent) _load();
  }

  void _load() {
    _sent = widget.value;
    _start = widget.value?.start;
    _end = widget.value?.end;
    _before = null;
  }

  RawTimeRange? get _range => switch ((_start, _end)) {
    (final start?, final end?) => RawTimeRange(start, end),
    _ => null,
  };

  void _send() {
    final next = _range;
    if (next == _sent) return;
    final wasEmpty = _sent?.isEmpty ?? false;
    _sent = next;
    widget.onChanged?.call(next);
    if (next != null && next.isEmpty && !wasEmpty) {
      rawAnnounce(context, RawPeriodWords.of(context).sameTimesLabel);
    }
  }

  void _startFocused(bool focused) {
    final before = _before;
    _before = focused ? _range : null;
    final start = _start;
    if (focused || before == null || start == null) return;
    setState(() => _end = before.withStart(start).end);
    _send();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final words = RawPeriodWords.of(context);
    final range = _range;
    Widget time(
      int place,
      RawTimeOfDay? value,
      String label,
      void Function(RawTimeOfDay? time) changed,
    ) => JoinedSegments(
      fields: _joined,
      place: place,
      between: '-–—~〜～至',
      child: RawTimeField(
        value: value,
        onChanged: enabled
            ? (time) {
                setState(() => changed(time));
                _send();
              }
            : null,
        segmentBuilder: widget.segmentBuilder,
        literalBuilder: widget.literalBuilder,
        frameBuilder: switch (widget.timeBuilder) {
          null => null,
          final round => (context, states, segments) => round(
            context,
            place == 1,
            states,
            segments,
          ),
        },
        showSeconds: widget.showSeconds,
        alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
        semanticLabel: label,
        autofocus: place == 0 && widget.autofocus,
        onEditingComplete: widget.onEditingComplete,
        mouseCursor: widget.mouseCursor,
      ),
    );
    return JoinedFrame(
      fields: _joined,
      enabled: enabled,
      hasError: range != null && range.isEmpty,
      semanticLabel: widget.semanticLabel,
      semanticHint: switch (range) {
        null => null,
        RawTimeRange(isEmpty: true) => words.sameTimesLabel,
        _ => [
          words.durationLabel(range.duration),
          if (range.endsNextDay) words.nextDayLabel,
        ].join('\n'),
      },
      mouseCursor: widget.mouseCursor,
      frameBuilder: widget.frameBuilder,
      // The end goes below the start where both do not fit; the dash stays with
      // the start.
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: widget.runSpacing,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  includeSemantics: false,
                  onFocusChange: _startFocused,
                  child: time(
                    0,
                    _start,
                    words.startTimeLabel,
                    (time) => _start = time,
                  ),
                ),
              ),
              ExcludeSemantics(
                child:
                    widget.separatorBuilder?.call(context) ?? const Text(' – '),
              ),
            ],
          ),
          time(1, _end, words.endTimeLabel, (time) {
            _end = time;
            _before = null;
          }),
        ],
      ),
    );
  }
}
