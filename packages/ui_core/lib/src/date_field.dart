/// Fields for a date or a time, typed in segments: month, day and year, or hour
/// and minute.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'arrow_key_control.dart';
import 'form_field.dart' show RawInputDecorator;
import 'internal/announce.dart';
import 'internal/dates.dart';
import 'internal/focus_leaving.dart';
import 'internal/joined_segments.dart';
import 'internal/key_owner.dart';
import 'internal/web_semantics.dart';
import 'internal/segments.dart';
import 'localizations.dart';
import 'value_semantics.dart';
import 'tap_target.dart'
    show RawTapTargetPadding, RawTapTargetScope, RawTapTargets;

/// A time of day without a date, such as 14:30. A [RawTimeField] uses it.
///
/// ```dart
/// Text(
///   RawWidgetsLocalizations.of(context)
///       .formatTimeOfDay(const RawTimeOfDay(hour: 15, minute: 5)),
/// )
/// ```
///
/// {@category Forms & fields}
@immutable
class RawTimeOfDay implements Comparable<RawTimeOfDay> {
  /// The time [hour]:[minute]:[second].
  const RawTimeOfDay({
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : assert(hour >= 0 && hour < 24, 'an hour is 0 to 23'),
       assert(minute >= 0 && minute < 60, 'a minute is 0 to 59'),
       assert(second >= 0 && second < 60, 'a second is 0 to 59');

  /// The time of day of [time].
  RawTimeOfDay.fromDateTime(DateTime time)
    : hour = time.hour,
      minute = time.minute,
      second = time.second;

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  /// The second, from 0 to 59.
  final int second;

  /// The hour on a 12-hour clock, from 1 to 12.
  int get hourOfPeriod => hour % 12 == 0 ? 12 : hour % 12;

  /// Whether it is noon or later.
  bool get isPm => hour >= 12;

  /// A copy with the given fields replaced.
  RawTimeOfDay replacing({int? hour, int? minute, int? second}) => RawTimeOfDay(
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    second: second ?? this.second,
  );

  /// Whether it is earlier than [other].
  bool isBefore(RawTimeOfDay other) => compareTo(other) < 0;

  /// Whether it is later than [other].
  bool isAfter(RawTimeOfDay other) => compareTo(other) > 0;

  int get _seconds => (hour * 60 + minute) * 60 + second;

  @override
  int compareTo(RawTimeOfDay other) => _seconds.compareTo(other._seconds);

  @override
  bool operator ==(Object other) =>
      other is RawTimeOfDay && other._seconds == _seconds;

  @override
  int get hashCode => _seconds.hashCode;

  @override
  String toString() {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'RawTimeOfDay(${two(hour)}:${two(minute)}:${two(second)})';
  }
}

/// What a segment of a date or time field can hold.
///
/// {@category Forms & fields}
enum RawDateSegmentType {
  /// The year.
  year,

  /// The month, as a number.
  month,

  /// The day of the month.
  day,

  /// The hour: 1 to 12, or 0 to 23.
  hour,

  /// The minute.
  minute,

  /// The second.
  second,

  /// AM or PM, on a 12-hour clock.
  dayPeriod,
}

/// What a [RawDateSegmentBuilder] gets to draw one segment.
///
/// {@category Forms & fields}
@immutable
class RawDateSegmentDetails {
  /// Made by the field.
  const RawDateSegmentDetails({
    required this.type,
    required this.text,
    required this.isPlaceholder,
    required this.states,
  });

  /// What the segment holds.
  final RawDateSegmentType type;

  /// The text to show: the value in the user's digits, such as "07" or "PM", or
  /// a placeholder such as "mm" with [isPlaceholder].
  final String text;

  /// Whether the segment is empty and [text] is a placeholder.
  final bool isPlaceholder;

  /// The segment's states: [WidgetState.focused], [WidgetState.disabled], and
  /// [WidgetState.error] when the date is out of range or a `RawInputDecorator`
  /// round the field has an error.
  final Set<WidgetState> states;
}

/// Builds one segment of a date or time field.
///
/// The whole field is one tap target. A [RawTapTargetPadding] in here therefore
/// adds only height, no width.
///
/// {@category Forms & fields}
typedef RawDateSegmentBuilder = Widget Function(
  BuildContext context,
  RawDateSegmentDetails details,
);

/// Builds the text between two segments, such as "/" or ":".
///
/// {@category Forms & fields}
typedef RawDateLiteralBuilder = Widget Function(
  BuildContext context,
  String literal,
);

/// Builds the box round the laid-out [segments]. [states] are the field's:
/// focused, hovered, disabled or error.
///
/// {@category Forms & fields}
typedef RawDateFieldFrameBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments,
);

/// A field for a date that the user types: month, day and year, in the order of
/// the user's language. With [showDay] false it is a month, such as 11/2026.
///
/// [onChanged] gets the date when it is complete, and null when a segment is
/// cleared. A date before [firstDate] or after [lastDate] is shown as an error,
/// but [onChanged] gets it too. Up and Down change a segment, Left and Right
/// move between them.
///
/// ```dart
/// RawDateField(
///   value: DateTime(2026, 11, 16),
///   onChanged: (day) {},
///   segmentBuilder: (context, details) => Text(details.text),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawDateField extends StatefulWidget {
  /// A date field with [value].
  const RawDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.segmentBuilder,
    this.literalBuilder,
    this.frameBuilder,
    this.showDay = true,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.semanticLabel,
    this.autofocus = false,
    this.onEditingComplete,
    this.mouseCursor,
  });

  /// The date, without its time; null for an empty field.
  final DateTime? value;

  /// Called with the date when it is complete, and with null when a segment is
  /// cleared.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<DateTime?>? onChanged;

  /// The mouse cursor; a [WidgetStateMouseCursor] can differ by state. Null
  /// uses the text cursor.
  final MouseCursor? mouseCursor;

  /// Builds a segment.
  final RawDateSegmentBuilder segmentBuilder;

  /// Builds the text between segments; null uses a plain [Text].
  final RawDateLiteralBuilder? literalBuilder;

  /// Builds the box round the segments; null draws none.
  final RawDateFieldFrameBuilder? frameBuilder;

  /// Whether it has the day. Without it [value] is the first day of the month, and
  /// a month is right when one of its days is.
  final bool showDay;

  /// The first date that is right; null for no limit.
  final DateTime? firstDate;

  /// The last date that is right; null for no limit.
  final DateTime? lastDate;

  /// Today; null uses [DateTime.now]. A year typed with two digits is from 80
  /// years back to 19 years ahead of it, or in the century that [firstDate] and
  /// [lastDate] allow.
  final DateTime? currentDate;

  /// The name for a screen reader, such as "Date of birth".
  final String? semanticLabel;

  /// Whether the first segment takes the focus when the field first appears.
  final bool autofocus;

  /// Called on Enter, or on Done of a phone's keyboard.
  final VoidCallback? onEditingComplete;

  @override
  State<RawDateField> createState() => _RawDateFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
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
        ObjectFlagProperty<RawDateFieldFrameBuilder>.has(
          'frameBuilder',
          frameBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(
        FlagProperty(
          'showDay',
          value: showDay,
          ifFalse: 'without the day',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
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
      );
  }
}

/// A field for a time that the user types: hour, minute and, on a 12-hour
/// clock, AM or PM.
///
/// [onChanged] gets the time when it is complete, and null when a segment is
/// cleared. A 12-hour clock takes 24-hour times too: "18:30" becomes 6:30 PM.
///
/// ```dart
/// RawTimeField(
///   value: const RawTimeOfDay(hour: 9, minute: 30),
///   onChanged: (time) {},
///   segmentBuilder: (context, details) => Text(details.text),
/// )
/// ```
///
/// {@category Forms & fields}
class RawTimeField extends StatefulWidget {
  /// A time field with [value].
  const RawTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.segmentBuilder,
    this.literalBuilder,
    this.frameBuilder,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.autofocus = false,
    this.onEditingComplete,
    this.mouseCursor,
  });

  /// The time; null for an empty field.
  final RawTimeOfDay? value;

  /// Called with the time when it is complete, and with null when a segment is
  /// cleared.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<RawTimeOfDay?>? onChanged;

  /// The mouse cursor; a [WidgetStateMouseCursor] can differ by state. Null
  /// uses the text cursor.
  final MouseCursor? mouseCursor;

  /// Builds a segment.
  final RawDateSegmentBuilder segmentBuilder;

  /// Builds the text between segments; null uses a plain [Text].
  final RawDateLiteralBuilder? literalBuilder;

  /// Builds the box round the segments; null draws none.
  final RawDateFieldFrameBuilder? frameBuilder;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether to use a 24-hour clock. Null does when the platform's setting or
  /// the user's language says so.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader, such as "Start time".
  final String? semanticLabel;

  /// Whether the first segment takes the focus when the field first appears.
  final bool autofocus;

  /// Called on Enter, or on Done of a phone's keyboard.
  final VoidCallback? onEditingComplete;

  @override
  State<RawTimeField> createState() => _RawTimeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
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
        ObjectFlagProperty<RawDateFieldFrameBuilder>.has(
          'frameBuilder',
          frameBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(DiagnosticsProperty<RawTimeOfDay>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeOfDay?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        FlagProperty(
          'showSeconds',
          value: showSeconds,
          ifTrue: 'showSeconds',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'alwaysUse24HourFormat',
          alwaysUse24HourFormat,
          defaultValue: null,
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
      );
  }
}

class _RawDateFieldState extends _SegmentedFieldState<RawDateField> {
  bool _wasOutOfRange = false;

  @override
  bool get enabled => widget.onChanged != null;
  @override
  bool get autofocus => widget.autofocus;
  @override
  String? get semanticLabel => widget.semanticLabel;
  @override
  VoidCallback? get onEditingComplete => widget.onEditingComplete;
  @override
  RawDateSegmentBuilder get segmentBuilder => widget.segmentBuilder;
  @override
  RawDateLiteralBuilder? get literalBuilder => widget.literalBuilder;
  @override
  RawDateFieldFrameBuilder? get frameBuilder => widget.frameBuilder;
  @override
  MouseCursor? get mouseCursor => widget.mouseCursor;

  @override
  List<PatternPart> partsOf(RawWidgetsLocalizations l) {
    final parts = parsePattern(l.dateFieldPattern);
    return widget.showDay ? parts : withoutDay(parts);
  }

  @override
  void load() {
    final v = widget.value;
    values
      ..[RawDateSegmentType.year] = v?.year
      ..[RawDateSegmentType.month] = v?.month
      ..[RawDateSegmentType.day] = widget.showDay ? v?.day : null;
  }

  @override
  void didUpdateWidget(RawDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final v = widget.value;
    final day = v == null
        ? null
        : DateTime(v.year, v.month, widget.showDay ? v.day : 1);
    // Not what the field sent itself: more may have been typed since.
    if (oldWidget.value != v && day != sent) {
      if (_at == RawDateSegmentType.year) _typed = '';
      load();
      sent = day;
    }
  }

  DateTime? _composed() {
    if (_halfTyped) return null;
    final y = values[RawDateSegmentType.year];
    final m = values[RawDateSegmentType.month];
    final d = widget.showDay ? values[RawDateSegmentType.day] : 1;
    if (y == null || m == null || d == null) return null;
    if (d > daysInMonth(y, m)) return null;
    return DateTime(y, m, d);
  }

  @override
  Object? compose() => _composed();

  @override
  void send(Object? value) => widget.onChanged?.call(value as DateTime?);

  // ICU's window for a year of two digits: 80 years back to 19 ahead.
  @override
  int yearOf(int digits) {
    final first = (widget.currentDate ?? DateTime.now()).year - 80;
    final usual = first + (digits - first) % 100;
    bool inRange(int year) =>
        year >= (widget.firstDate?.year ?? year) &&
        year <= (widget.lastDate?.year ?? year);
    return [
      usual,
      usual - 100,
      usual + 100,
    ].firstWhere(inRange, orElse: () => usual);
  }

  @override
  int maxOf(PatternPart part) => segmentMax(
    part.letter,
    year: values[RawDateSegmentType.year],
    month: values[RawDateSegmentType.month],
  );

  // Only a month and a year that come before the day bound what is typed: one
  // after it is still that of the old date.
  @override
  int typedReach(PatternPart part) {
    if (part.type != RawDateSegmentType.day || !_hasNext(part.type!)) {
      return typedMax(part);
    }
    final toCome = _after(part.type!);
    int? known(RawDateSegmentType type) =>
        toCome.contains(type) ? null : values[type];
    return segmentMax(
      part.letter,
      year: known(RawDateSegmentType.year),
      month: known(RawDateSegmentType.month),
    );
  }

  // The day is past the month's end, and what comes after it can still change
  // that.
  @override
  bool get waits {
    final m = values[RawDateSegmentType.month];
    final d = values[RawDateSegmentType.day];
    return super.waits ||
        (m != null &&
            d != null &&
            d > daysInMonth(values[RawDateSegmentType.year], m));
  }

  @override
  void settle(RawDateSegmentType changed, {bool more = false}) {
    // A day past the month's end moves back to its last day (iOS's rule), but
    // a typed one waits for the month and the year typed after it: "31.03."
    // over 30 April, "2/29/2028" over a date in 2026.
    final m = values[RawDateSegmentType.month];
    final d = values[RawDateSegmentType.day];
    if (m == null || d == null || _halfTyped) return;
    final last = daysInMonth(values[RawDateSegmentType.year], m);
    if (d <= last) return;
    final toCome = more && _typedIn.contains(RawDateSegmentType.day)
        ? _after(changed)
        : const <RawDateSegmentType>[];
    if (toCome.contains(RawDateSegmentType.month)) return;
    final leap = daysInMonth(null, m);
    values[RawDateSegmentType.day] = toCome.contains(RawDateSegmentType.year)
        ? (d < leap ? d : leap)
        : last;
  }

  bool get _outOfRange {
    final day = _composed();
    if (day == null) return false;
    final first = widget.firstDate;
    final last = widget.lastDate;
    final end = widget.showDay ? day : DateTime(day.year, day.month + 1, 0);
    return (first != null && end.isBefore(dateOnly(first))) ||
        (last != null && day.isAfter(dateOnly(last)));
  }

  @override
  bool get hasError => _outOfRange;

  @override
  void afterChange() {
    final out = _outOfRange;
    if (out && !_wasOutOfRange) {
      rawAnnounce(
        context,
        RawWidgetsLocalizations.of(context).dateOutOfRangeLabel,
      );
    }
    _wasOutOfRange = out;
  }

  @override
  String? fieldValue(RawWidgetsLocalizations l) {
    final day = _composed();
    if (day == null) return null;
    return widget.showDay ? l.formatFullDate(day) : l.formatMonthYear(day);
  }

  @override
  int stepFrom(PatternPart part, int delta) {
    final type = part.type!;
    final v = values[type];
    if (v == null) {
      if (type == RawDateSegmentType.year) {
        return (widget.firstDate ?? widget.lastDate ?? DateTime.now()).year;
      }
      return delta > 0 ? segmentMin(part.letter) : maxOf(part);
    }
    final most = maxOf(part);
    return stepSegment(
      v < most ? v : most,
      delta,
      segmentMin(part.letter),
      most,
      wrap: type != RawDateSegmentType.year,
    );
  }

  @override
  String spoken(PatternPart part, int value, RawWidgetsLocalizations l) =>
      part.type == RawDateSegmentType.month
      ? l.formatMonth(DateTime(2000, value))
      : digitsOf(l, value);
}

class _RawTimeFieldState extends _SegmentedFieldState<RawTimeField> {
  // The clock the hour is held on: its pattern letter.
  String _clock = 'h';

  @override
  bool get enabled => widget.onChanged != null;
  @override
  bool get autofocus => widget.autofocus;
  @override
  String? get semanticLabel => widget.semanticLabel;
  @override
  VoidCallback? get onEditingComplete => widget.onEditingComplete;
  @override
  RawDateSegmentBuilder get segmentBuilder => widget.segmentBuilder;
  @override
  RawDateLiteralBuilder? get literalBuilder => widget.literalBuilder;
  @override
  RawDateFieldFrameBuilder? get frameBuilder => widget.frameBuilder;
  @override
  MouseCursor? get mouseCursor => widget.mouseCursor;

  @override
  List<PatternPart> partsOf(RawWidgetsLocalizations l) => parsePattern(
    l.timeFieldPattern(
      alwaysUse24HourFormat:
          widget.alwaysUse24HourFormat ??
          MediaQuery.alwaysUse24HourFormatOf(context),
      showSeconds: widget.showSeconds,
    ),
  );

  @override
  void partsChanged(List<PatternPart> parts) {
    final clock =
        parts
            .where((p) => p.type == RawDateSegmentType.hour)
            .firstOrNull
            ?.letter ??
        'H';
    if (clock == _clock) return;
    // The hour moves to the new clock through a 24-hour one.
    final hour = _hour24();
    _clock = clock;
    _setHour(hour);
  }

  bool get _twelve => _clock == 'h' || _clock == 'K';

  // The hour on a 24-hour clock, from the held clock (AM when not chosen).
  int? _hour24() {
    final h = values[RawDateSegmentType.hour];
    if (h == null) return null;
    final pm = values[RawDateSegmentType.dayPeriod] == 1;
    return switch (_clock) {
      'h' => h % 12 + (pm ? 12 : 0),
      'K' => h + (pm ? 12 : 0),
      'k' => h % 24,
      _ => h,
    };
  }

  void _setHour(int? hour) {
    if (hour == null) {
      values[RawDateSegmentType.hour] = null;
      return;
    }
    values[RawDateSegmentType.hour] = switch (_clock) {
      'h' => hour % 12 == 0 ? 12 : hour % 12,
      'K' => hour % 12,
      'k' => hour == 0 ? 24 : hour,
      _ => hour,
    };
    if (_twelve) values[RawDateSegmentType.dayPeriod] = hour >= 12 ? 1 : 0;
  }

  @override
  void load() {
    final v = widget.value;
    _setHour(v?.hour);
    if (v == null) values[RawDateSegmentType.dayPeriod] = null;
    values
      ..[RawDateSegmentType.minute] = v?.minute
      ..[RawDateSegmentType.second] = v?.second;
  }

  @override
  void didUpdateWidget(RawTimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Not what the field sent itself: more may have been typed since.
    if (oldWidget.value != widget.value && widget.value != sent) {
      load();
      sent = widget.value;
    }
  }

  RawTimeOfDay? _composed() {
    if (_halfTyped) return null;
    final hour = _hour24();
    final minute = values[RawDateSegmentType.minute];
    if (hour == null || minute == null) return null;
    if (_twelve && values[RawDateSegmentType.dayPeriod] == null) return null;
    final second = widget.showSeconds
        ? values[RawDateSegmentType.second]
        : (values[RawDateSegmentType.second] ?? 0);
    if (second == null) return null;
    return RawTimeOfDay(hour: hour, minute: minute, second: second);
  }

  @override
  Object? compose() => _composed();

  @override
  void send(Object? value) => widget.onChanged?.call(value as RawTimeOfDay?);

  @override
  int maxOf(PatternPart part) => segmentMax(part.letter);

  // A 12-hour clock takes the day's 24 hours too: "18:30" is 6:30 PM, and
  // "00:30" 12:30 AM.
  @override
  int typedMax(PatternPart part) =>
      part.type == RawDateSegmentType.hour && _twelve
      ? 23
      : super.typedMax(part);

  @override
  int typedReach(PatternPart part) => maxOf(part);

  @override
  void take(PatternPart part, int value, {required bool whole}) {
    if (part.type == RawDateSegmentType.hour &&
        (value > maxOf(part) || (whole && value < segmentMin(part.letter)))) {
      _setHour(value);
    } else {
      super.take(part, value, whole: whole);
    }
  }

  @override
  int stepFrom(PatternPart part, int delta) {
    final v = values[part.type!];
    final min = segmentMin(part.letter);
    final max = maxOf(part);
    if (v == null) return delta > 0 ? min : max;
    return stepSegment(v, delta, min, max);
  }

  // Between 11 and 12 the hour crosses into the day's other half.
  @override
  void _step(PatternPart part, int delta) {
    final hour = part.type == RawDateSegmentType.hour ? _hour24() : null;
    if (hour != null && values[RawDateSegmentType.dayPeriod] != null) {
      values[RawDateSegmentType.dayPeriod] = (hour + delta) % 24 ~/ 12;
    }
    super._step(part, delta);
  }

  @override
  String spoken(PatternPart part, int value, RawWidgetsLocalizations l) =>
      part.type == RawDateSegmentType.dayPeriod
      ? (value == 0 ? l.anteMeridiemAbbreviation : l.postMeridiemAbbreviation)
      : digitsOf(l, value);

  @override
  String? fieldValue(RawWidgetsLocalizations l) {
    final time = _composed();
    if (time == null) return null;
    return l.formatTimeOfDay(
      time,
      alwaysUse24HourFormat: !_twelve,
      showSeconds: widget.showSeconds,
    );
  }
}

// What a typed character did: the segment it changed (null: it belongs to the
// text between two), and whether its digit did not fit those before it and
// began another number.
typedef _Typed = ({RawDateSegmentType? changed, bool anew});

// The machinery both fields share: the segments from the locale's pattern,
// their focus, the keys, typing (the keyboard's keys, or a phone's keyboard
// through one text input), the semantics and the layout.
//
// It stays alive in a list while it has the focus, as an EditableText does.
abstract class _SegmentedFieldState<W extends StatefulWidget> extends State<W>
    with AutomaticKeepAliveClientMixin<W>
    implements TextInputClient, SegmentedField {
  /// The value of each segment; AM is 0 and PM is 1.
  final Map<RawDateSegmentType, int?> values = {};

  /// The value the parent last gave or got.
  Object? sent;

  final Map<RawDateSegmentType, FocusNode> _nodes = {};
  List<PatternPart> _parts = const [];
  RawDateSegmentType? _focused;
  // Where typing is: the focused segment, or the one it has just gone on to
  // (the focus follows).
  RawDateSegmentType? _at;
  // The digits typed at [_at] since it was reached.
  String _typed = '';
  // The text typed between [_at] and the segment before it: '' when typing
  // went on by itself and none has been typed yet, null when [_at] was
  // reached another way (a tap, Tab, an arrow).
  String? _gap;
  // Where typing went on from by itself, the digits typed there, and what
  // [_at] held then.
  ({RawDateSegmentType type, String typed, int? held})? _from;
  // The text typed after the last segment, when typing goes on to the field
  // after this one.
  String? _beyond;
  // The letters of AM or PM still to come after the one that chose it.
  String _word = '';
  // The segments typed into since the field took the focus.
  final Set<RawDateSegmentType> _typedIn = {};
  JoinedSegments? _joined;
  late final RawFocusLeaving _leaving = RawFocusLeaving(
    hasFocus: () => !mounted || _hasFocus,
    left: () => _left(_focused),
  );
  bool _hovered = false;
  TextInputConnection? _connection;
  // The keyboard [_connection] was opened with.
  TextInputType? _keyboard;

  // A phone keyboard edits two invisible characters: fewer is a Backspace,
  // more is typing.
  static final RegExp _unseen = RegExp(
    '[\u{200B}\u{200E}\u{200F}\u{061C}\u{2066}-\u{2069}]',
  );
  static const TextEditingValue _idle = TextEditingValue(
    text: '​​',
    selection: TextSelection.collapsed(offset: 2),
  );

  bool get enabled;
  bool get autofocus;
  String? get semanticLabel;
  VoidCallback? get onEditingComplete;
  RawDateSegmentBuilder get segmentBuilder;
  RawDateLiteralBuilder? get literalBuilder;
  RawDateFieldFrameBuilder? get frameBuilder;
  MouseCursor? get mouseCursor;
  bool get hasError => false;

  // In its error state: its own (a date out of range), or that of a field
  // round it (RawInputDecorator.isErrorOf).
  bool get _wrong => hasError || RawInputDecorator.isErrorOf(context);

  List<PatternPart> partsOf(RawWidgetsLocalizations l);
  void partsChanged(List<PatternPart> parts) {}
  void load();
  Object? compose();
  void send(Object? value);

  /// The year that two [digits] stand for.
  int yearOf(int digits) => digits;
  int maxOf(PatternPart part);
  int stepFrom(PatternPart part, int delta);

  /// The largest number that can be typed into [part].
  int typedMax(PatternPart part) => segmentMax(part.letter);

  /// The largest number that typing into [part] waits for before it goes on to
  /// the next segment.
  int typedReach(PatternPart part) => typedMax(part);

  /// Puts the typed [value] into [part]. [whole] is true when all its digits
  /// are typed.
  void take(PatternPart part, int value, {required bool whole}) =>
      values[part.type!] = value;

  /// Adjusts the other segments to [changed]. With [more], those after it may
  /// still be typed.
  void settle(RawDateSegmentType changed, {bool more = false}) {}

  /// Whether the value isn't complete yet.
  bool get waits => _halfTyped;

  void afterChange() {}
  String spoken(PatternPart part, int value, RawWidgetsLocalizations l);
  String? fieldValue(RawWidgetsLocalizations l);

  Iterable<PatternPart> get _segments => _parts.where((p) => p.type != null);

  SegmentedField? get _next => _joined?.place == 0 ? _joined!.fields[1] : null;
  SegmentedField? get _previous =>
      _joined?.place == 1 ? _joined!.fields[0] : null;

  bool get _hasFocus => _nodes.values.any((node) => node.hasFocus);

  @override
  bool get wantKeepAlive => _hasFocus || _focused != null;

  @override
  void initState() {
    super.initState();
    load();
    sent = compose();
    RawWebSemantics.ensure();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _joined = JoinedSegments.maybeOf(context);
    if (_joined case final joined?) joined.fields[joined.place] = this;
    _readParts();
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    _readParts();
    if (!enabled) {
      _closeInput();
      for (final node in _nodes.values) {
        if (node.hasFocus) node.unfocus();
      }
    }
  }

  void _readParts() {
    final parts = partsOf(RawWidgetsLocalizations.of(context));
    if (listEquals(parts, _parts)) return;
    _parts = parts;
    partsChanged(_parts);
    for (final part in _segments) {
      _nodes.putIfAbsent(part.type!, () {
        final node = FocusNode(debugLabel: 'date segment ${part.type!.name}');
        node.addListener(() => _focusChanged(part.type!, node));
        return node;
      });
    }
  }

  @override
  void dispose() {
    if (_joined case final joined? when joined.fields[joined.place] == this) {
      joined.fields[joined.place] = null;
    }
    _leaving.dispose();
    _closeInput();
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  PatternPart _part(RawDateSegmentType type) =>
      _segments.firstWhere((p) => p.type == type);

  // Digits in the reader's script, ungrouped ("2026", not "2,026").
  String digitsOf(RawWidgetsLocalizations l, int value, {int width = 1}) =>
      digitsFrom(l.formatDecimal(0), value, width: width);

  // A typed digit's value: ASCII or the reader's; null when not a digit.
  int? _digit(String character, RawWidgetsLocalizations l) {
    if (character.length != 1) return null;
    final c = character.codeUnitAt(0);
    if (c >= 0x30 && c <= 0x39) return c - 0x30;
    final d = c - l.formatDecimal(0).codeUnitAt(0);
    return d >= 0 && d <= 9 ? d : null;
  }

  void _focusChanged(RawDateSegmentType type, FocusNode node) {
    if (!mounted) return;
    if (node.hasFocus) {
      if (_focused != type) {
        final left = _focused;
        _focused = type;
        if (_at != type) _reach(type);
        if (left != null) _commit(left, more: true);
        _openInput();
      } else if (!(_connection?.attached ?? false)) {
        // Back from another window.
        _openInput();
      }
    } else if (_focused == type) {
      _leaving.lost();
    }
    updateKeepAlive();
    setState(() {});
  }

  // Focus moved on from [type] within the field, or left it.
  void _left(RawDateSegmentType? type) {
    if (type == null) return;
    _focused = null;
    final within = _hasFocus;
    if (!within || _at == type) _reach(null);
    _commit(type, more: within);
    if (!within) _typedIn.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focused == null) _closeInput();
    });
    updateKeepAlive();
  }

  // Typing is at [type], the text [gap] typed before it. A year it leaves with
  // two digits is the one meant by them.
  void _reach(RawDateSegmentType? type, [String? gap]) {
    if (_at == RawDateSegmentType.year && _typed.length == 2) {
      values[RawDateSegmentType.year] = yearOf(int.parse(_typed));
    }
    _at = type;
    _typed = '';
    _gap = gap;
    _from = null;
    _word = '';
  }

  // [type] is no longer as it was typed.
  void _drop(RawDateSegmentType type) {
    _typedIn.remove(type);
    if (_at == type) _reach(type);
  }

  // Whether [type] holds a value, a month's first "0" not being one (a year's
  // "00" is 2000).
  bool _holds(RawDateSegmentType type) {
    final v = values[type];
    if (v == null) return false;
    return v >= segmentMin(_part(type).letter) ||
        (type == RawDateSegmentType.year && _at == type && _typed == '00');
  }

  // Whether the digits typed so far are the start of a number: a month's "0",
  // a year's "20".
  bool get _halfTyped {
    final at = _at;
    if (at == null || _typed.isEmpty) return false;
    return !_holds(at) || (at == RawDateSegmentType.year && _typed.length < 4);
  }

  // A segment left with a number below its least (a month's "0") is empty; a
  // year of one or three digits is taken as typed, as browsers take it.
  void _commit(RawDateSegmentType type, {bool more = false}) {
    final part = _segments.where((p) => p.type == type).firstOrNull;
    if (part == null) return;
    final v = values[type];
    if (v != null && v < segmentMin(part.letter)) values[type] = null;
    _changed(type, more: more);
  }

  // After [type] changed: the other segments settle, and the parent hears of
  // it.
  void _changed(RawDateSegmentType type, {bool more = false}) {
    settle(type, more: more);
    _tell();
  }

  // The parent hears of a new whole value, not of one half typed.
  void _tell() {
    if (!waits) {
      final now = compose();
      if (now != sent) {
        sent = now;
        send(now);
      }
    }
    afterChange();
    setState(() {});
  }

  void _set(RawDateSegmentType type, int? value) {
    values[type] = value;
    _changed(type);
  }

  void _focus(RawDateSegmentType type) => _nodes[type]?.requestFocus();

  // The segment after (or before) [type] in the pattern.
  RawDateSegmentType? _beside(RawDateSegmentType type, int way) {
    final list = _segments.map((p) => p.type!).toList();
    final i = list.indexOf(type) + way;
    return i >= 0 && i < list.length ? list[i] : null;
  }

  // The segments typed after [type].
  Iterable<RawDateSegmentType> _after(RawDateSegmentType type) =>
      _segments.map((p) => p.type!).skipWhile((t) => t != type).skip(1);

  // Whether typing can go on from [type].
  bool _hasNext(RawDateSegmentType type) =>
      _beside(type, 1) != null || _next != null;

  // The segment drawn nearest [type] to the right (or left).
  RawDateSegmentType? _drawnBeside(RawDateSegmentType type, bool right) {
    Offset? centre(RawDateSegmentType t) {
      final box = _nodes[t]?.context?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return null;
      return box.localToGlobal(box.size.center(Offset.zero));
    }

    final from = centre(type);
    if (from == null) return null;
    RawDateSegmentType? best;
    var bestDx = double.infinity;
    for (final p in _segments) {
      final c = centre(p.type!);
      if (c == null || p.type == type) continue;
      final dx = right ? c.dx - from.dx : from.dx - c.dx;
      if (dx > 0 && dx < bestDx) {
        bestDx = dx;
        best = p.type;
      }
    }
    return best;
  }

  KeyEventResult _onKey(RawDateSegmentType type, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!enabled || isShortcutHeld) return KeyEventResult.ignored;
    if (_at != type) _reach(type);
    final part = _part(type);
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.tab) {
      // "06 Tab 20 Tab 2026": typing went on by itself after the 06, and this
      // Tab does no more than that. The next one moves the focus.
      final gone = _gap == '' && _typed.isEmpty && event is KeyDownEvent;
      if (!gone || HardwareKeyboard.instance.isShiftPressed) {
        return KeyEventResult.ignored;
      }
      _gap = null;
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _step(part, 1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _step(part, -1);
    } else if (key == LogicalKeyboardKey.home) {
      _drop(type);
      _set(type, segmentMin(part.letter));
    } else if (key == LogicalKeyboardKey.end) {
      _drop(type);
      _set(type, maxOf(part));
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      final to = _drawnBeside(type, key == LogicalKeyboardKey.arrowRight);
      if (to != null) _focus(to);
    } else if (key == LogicalKeyboardKey.backspace) {
      _backspace(type);
    } else if (key == LogicalKeyboardKey.delete) {
      _drop(type);
      _set(type, null);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (event is KeyDownEvent) _done();
    } else {
      final character = event.character;
      if (character == null || character.isEmpty) {
        return KeyEventResult.ignored;
      }
      if (character.codeUnitAt(0) < 0x20) return KeyEventResult.ignored;
      _type(character);
    }
    return KeyEventResult.handled;
  }

  void _step(PatternPart part, int delta) {
    _drop(part.type!);
    _set(part.type!, stepFrom(part, delta));
  }

  void _backspace(RawDateSegmentType type) {
    if (values[type] != null || _typed.isNotEmpty) {
      _drop(type);
      _set(type, null);
      return;
    }
    final before = _beside(type, -1);
    if (before != null) {
      _focus(before);
    } else {
      _previous?.typeBack();
    }
  }

  void _done() {
    final type = _focused;
    if (type != null) {
      _reach(type);
      _typedIn.clear();
      _commit(type);
    }
    onEditingComplete?.call();
  }

  // ---- Typing: a digit, AM/PM's letter, the text between two segments.

  static final RegExp _noLetter = RegExp(r'[^\p{L}]', unicode: true);
  static final RegExp _restOfWord = RegExp(r'^[\p{L}.]+', unicode: true);

  // AM (0) or PM (1) by its letter, and the letters of the word after it: the
  // first where the two words differ (a, p; the second of Japanese's two, as
  // U+5348 U+524D and U+5348 U+5F8C share the first), and a and p in any
  // language.
  (int, String)? _periodOf(String character, RawWidgetsLocalizations l) {
    final words = [
      for (final word in [
        l.anteMeridiemAbbreviation,
        l.postMeridiemAbbreviation,
      ])
        word.toLowerCase().replaceAll(_noLetter, ''),
    ];
    final [am, pm] = words;
    var at = 0;
    while (at < am.length && at < pm.length && am[at] == pm[at]) {
      at++;
    }
    final c = character.toLowerCase();
    final int period;
    if (c == 'a' || (at < am.length && c == am[at])) {
      period = 0;
    } else if (c == 'p' || (at < pm.length && c == pm[at])) {
      period = 1;
    } else {
      return null;
    }
    final word = words[period];
    final i = at < word.length && word[at] == c ? at : word.indexOf(c);
    return (period, i < 0 ? '' : word.substring(i + 1));
  }

  // Whether [character] goes on with the text between two segments, [gap]
  // being typed of it so far and [text] what the pattern has there: one
  // separator, with spaces round it.
  static bool _isBetween(String text, String gap, String character) {
    if (character.trim().isEmpty) return true;
    final typed = gap.trim();
    return typed.isEmpty
        ? text.contains(character) || '/.-:,'.contains(character)
        : text.contains('$typed$character');
  }

  // The text before or after [part], with what parts this field from the one
  // beside it.
  String _textBeside(PatternPart part, int way) {
    final i = _parts.indexOf(part) + way;
    final text = i >= 0 && i < _parts.length ? _parts[i].literal ?? '' : '';
    final isLast = _beside(part.type!, way) == null;
    final beside = way < 0 ? _previous : _next;
    return isLast && beside != null ? '$text${_joined!.between}' : text;
  }

  // Typing goes on from [type] to the next segment, or to the field after
  // this one, [gap] being typed of the text between.
  void _goOn(RawDateSegmentType type, String gap) {
    final next = _beside(type, 1);
    final typed = _typed;
    _reach(next ?? type, next == null ? null : gap);
    if (next == null) {
      if (_next != null) _beyond = gap;
    } else if (gap.isEmpty) {
      _from = (type: type, typed: typed, held: values[next]);
    }
  }

  // Takes [character] typed at [_at] into the segments, and typing on to
  // where it is then; the focus and the parent follow later ([_type],
  // [_insert]). Null when it has no place there.
  _Typed? _enter(String character, RawWidgetsLocalizations l) {
    final at = _at!;
    final part = _part(at);
    final period = _periodOf(character, l);
    if (at == RawDateSegmentType.dayPeriod) {
      // The rest of the word is no other choice: Greek's AM is a pi and a mu,
      // its PM two mus.
      if (_word.isNotEmpty) {
        final c = character.toLowerCase();
        final goesOn = _word.startsWith(c);
        if (goesOn) _word = _word.substring(1);
        if (goesOn || _noLetter.hasMatch(c)) {
          return (changed: null, anew: false);
        }
      }
      if (period != null) {
        values[at] = period.$1;
        _goOn(at, '');
        if (_at == at) _word = period.$2;
        return (changed: at, anew: false);
      }
    } else if (_digit(character, l) case final digit?) {
      final before = _typed;
      final typed = typeDigit(
        before,
        digit,
        min: segmentMin(part.letter),
        max: typedMax(part),
        digits: segmentDigits(part.letter),
        reach: typedReach(part),
      );
      take(
        part,
        typed.value,
        whole: typed.typed.length >= segmentDigits(part.letter),
      );
      _typedIn.add(at);
      _typed = typed.typed;
      if (!_holds(at)) {
        // "00" is no month: still the start of one. It is a year, 2000.
        if (at != RawDateSegmentType.year) _typed = '0';
      } else if (typed.advance) {
        _goOn(at, '');
      }
      return (
        changed: at,
        anew: before.isNotEmpty && typed.typed.length <= before.length,
      );
    } else if (period != null &&
        _beside(at, 1) == RawDateSegmentType.dayPeriod &&
        _holds(at)) {
      // "6:5PM"
      values[RawDateSegmentType.dayPeriod] = period.$1;
      _reach(RawDateSegmentType.dayPeriod);
      _word = period.$2;
      return (changed: at, anew: false);
    }
    final gap = _gap;
    final before = _textBeside(part, -1);
    if (gap != null && _isBetween(before, gap, character)) {
      // Typing is here already: "/" after "06", which went on by itself, or
      // the space of ". ".
      if (_typed.isEmpty) {
        _gap = '$gap$character';
        return (changed: null, anew: false);
      }
      // It went on after a first digit, but both are one number: the "30/" of
      // February, the "20:" of a 12-hour clock.
      if (_from case (:final type, :final typed, :final held)?) {
        final from = _part(type);
        final number = '$typed$_typed';
        if (number.length <= segmentDigits(from.letter) &&
            int.parse(number) <= typedMax(from)) {
          values[at] = held;
          take(from, int.parse(number), whole: true);
          _reach(at, character);
          return (changed: type, anew: false);
        }
      }
    }
    if (!_isBetween(_textBeside(part, 1), '', character) || !_holds(at)) {
      return null;
    }
    _goOn(at, character);
    return (changed: at, anew: false);
  }

  void _type(String character) {
    final typed = _enter(character, RawWidgetsLocalizations.of(context));
    if (typed == null) return;
    if (typed.changed case final changed?) _changed(changed, more: true);
    _follow();
  }

  // The focus goes where typing is.
  void _follow() {
    final beyond = _beyond;
    _beyond = null;
    if (beyond != null) {
      _next?.typeFrom(beyond);
    } else if (_at != _focused) {
      _focus(_at!);
    }
  }

  // Several characters at once: pasted, or a keyboard's suggestion. They are
  // taken as if typed, a whole date or time from the first segment, and only
  // where all of them fit: a part of "2026-06-20" would be another date where
  // the month comes first.
  void _insert(String text) {
    final l = RawWidgetsLocalizations.of(context);
    var numbers = 0;
    for (var i = 0; i < text.length; i++) {
      final starts = i == 0 || _digit(text[i - 1], l) == null;
      if (starts && _digit(text[i], l) != null) numbers++;
    }
    final segments = _segments
        .where((p) => p.type != RawDateSegmentType.dayPeriod)
        .length;
    if (numbers >= segments && _take(text, from: _segments.first.type)) return;
    _take(text);
  }

  // Types [text], from [from] or where typing is; false, and nothing changed,
  // where not all of it fits. With [dry] it only says whether it does.
  bool _take(
    String text, {
    RawDateSegmentType? from,
    String? gap,
    bool dry = false,
  }) {
    final held = {...values}, typedIn = {..._typedIn};
    final (at, typed, before, start) = (_at, _typed, _gap, _from);
    if (from != null) _reach(from, gap);
    final rest = _enterAll(text);
    final beyond = _beyond ?? '';
    final fits =
        rest != null &&
        (rest.isEmpty || (_next?.insertFrom(beyond, rest, dry: true) ?? false));
    if (dry || !fits) {
      values.addAll(held);
      _typedIn
        ..clear()
        ..addAll(typedIn);
      _at = at;
      _typed = typed;
      _gap = before;
      _from = start;
      _beyond = null;
      return fits;
    }
    _tell();
    if (rest.isEmpty) {
      _follow();
    } else {
      _beyond = null;
      _next!.insertFrom(beyond, rest);
    }
    return true;
  }

  // Enters [text] character by character. Returns what is left of it for the
  // field after this one, null where a character does not fit.
  String? _enterAll(String text) {
    final l = RawWidgetsLocalizations.of(context);
    var ended = false;
    // One digit, or three; two are a year too.
    bool yearInPart() => _at == RawDateSegmentType.year && _typed.length.isOdd;
    for (var i = 0; i < text.length; i++) {
      final at = _at!;
      final isDigit = _digit(text[i], l) != null;
      if (isDigit ? ended : yearInPart()) return null;
      final typed = _enter(text[i], l);
      if (typed == null) {
        // The other letters of AM and PM.
        final inWord =
            at == RawDateSegmentType.dayPeriod ||
            _beside(at, -1) == RawDateSegmentType.dayPeriod;
        if (isDigit || !inWord) return null;
        continue;
      }
      if (typed.anew) return null;
      if (typed.changed case final changed?) settle(changed, more: true);
      if (_beyond case final beyond?) {
        // "26-06-20" is no date with an hour after it; Korean's date ends with
        // a full stop.
        if (!_textBeside(_part(at), 1).contains(beyond.trim())) return null;
        final rest = text.substring(i + 1);
        // The other letters of AM and PM belong to this field.
        return at == RawDateSegmentType.dayPeriod
            ? rest.replaceFirst(_restOfWord, '')
            : rest;
      }
      ended = typed.changed != null && _typed.isEmpty && _beside(at, 1) == null;
    }
    if (text.length <= _typed.length) return '';
    if (yearInPart()) return null;
    if (_at == RawDateSegmentType.year) _reach(_at);
    return '';
  }

  // ---- Joined with the field beside it (a day and its time).

  @override
  void typeFrom(String gap) {
    final first = _segments.first.type!;
    _reach(first, gap);
    _focus(first);
  }

  @override
  bool insertFrom(String gap, String text, {bool dry = false}) =>
      _take(text, from: _segments.first.type, gap: gap, dry: dry);

  @override
  void typeBack() => _focus(_segments.last.type!);

  // ---- A phone's keyboard: one text input while a segment has the focus.

  TextInputConfiguration get _configuration => TextInputConfiguration(
    // Windows throws without it, and connects nothing.
    viewId: View.of(context).viewId,
    inputType: _focused == RawDateSegmentType.dayPeriod
        ? TextInputType.text
        : TextInputType.number,
    autocorrect: false,
    enableSuggestions: false,
  );

  // Between two numbers the connection stays, so the keyboard does too. For
  // another keyboard it is closed and opened again, which a phone shows as the
  // one change: told of the new one instead (TextInputConnection.updateConfig),
  // Flutter's web engine throws while a screen reader is on.
  void _openInput() {
    if (!enabled) return;
    final configuration = _configuration;
    final open = _connection?.attached ?? false;
    if (!open || _keyboard != configuration.inputType) {
      _closeInput();
      _connection = TextInput.attach(this, configuration);
      _keyboard = configuration.inputType;
    }
    _connection!
      ..setEditingState(_idle)
      ..show();
  }

  void _closeInput() {
    _connection?.close();
    _connection = null;
  }

  @override
  TextEditingValue get currentTextEditingValue => _idle;

  @override
  AutofillScope? get currentAutofillScope => null;

  @override
  void updateEditingValue(TextEditingValue value) {
    final type = _focused;
    if (type == null || value.text == _idle.text) return;
    if (value.text.length < _idle.text.length) {
      _backspace(type);
    } else {
      final typed = value.text.replaceAll(_unseen, '');
      if (typed.length == 1) {
        _type(typed);
      } else if (typed.isNotEmpty) {
        _insert(typed);
      }
    }
    _connection?.setEditingState(_idle);
  }

  @override
  void performAction(TextInputAction action) => _done();

  @override
  void connectionClosed() => _connection = null;

  @override
  bool onFocusReceived() => false;

  @override
  void performPrivateCommand(String action, Map<String, dynamic> data) {}

  @override
  void updateFloatingCursor(RawFloatingCursorPoint point) {}

  @override
  void showAutocorrectionPromptRect(int start, int end) {}

  @override
  void insertTextPlaceholder(Size size) {}

  @override
  void removeTextPlaceholder() {}

  @override
  void showToolbar() {}

  @override
  void didChangeInputControl(
    TextInputControl? oldControl,
    TextInputControl? newControl,
  ) {}

  @override
  void performSelector(String selectorName) {}

  @override
  void insertContent(KeyboardInsertedContent content) {}

  // ---- Building.

  String _placeholder(RawDateSegmentType type, RawWidgetsLocalizations l) =>
      switch (type) {
        RawDateSegmentType.year => l.dateFieldYearPlaceholder,
        RawDateSegmentType.month => l.dateFieldMonthPlaceholder,
        RawDateSegmentType.day => l.dateFieldDayPlaceholder,
        _ => '––',
      };

  String _label(RawDateSegmentType type, RawWidgetsLocalizations l) =>
      switch (type) {
        RawDateSegmentType.year => l.dateFieldYearLabel,
        RawDateSegmentType.month => l.dateFieldMonthLabel,
        RawDateSegmentType.day => l.dateFieldDayLabel,
        RawDateSegmentType.hour => l.timePickerHourLabel,
        RawDateSegmentType.minute => l.timePickerMinuteLabel,
        RawDateSegmentType.second => l.timeFieldSecondLabel,
        RawDateSegmentType.dayPeriod => l.timeFieldDayPeriodLabel,
      };

  String _text(PatternPart part, RawWidgetsLocalizations l) {
    final type = part.type!;
    if (_at == type && _typed.isNotEmpty) {
      return digitsOf(l, int.parse(_typed), width: _typed.length);
    }
    final v = values[type]!;
    if (type == RawDateSegmentType.dayPeriod) {
      return v == 0 ? l.anteMeridiemAbbreviation : l.postMeridiemAbbreviation;
    }
    return digitsOf(l, v, width: part.width >= 2 ? 2 : 1);
  }

  // A press on the segment [type].
  void _press(RawDateSegmentType type) {
    final node = _nodes[type]!;
    if (!enabled) return;
    if (node.hasFocus) {
      _gap = null;
      _openInput();
    } else {
      node.requestFocus();
    }
  }

  @override
  Rect get place {
    final box = context.findRenderObject()! as RenderBox;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  @override
  bool get isIncomplete => _segments.any((p) => values[p.type!] == null);

  @override
  void pressBeside(Offset position) {
    final empty = _segments.where((p) => values[p.type!] == null);
    if (empty.isNotEmpty) {
      if (_focused == null) _focus(empty.first.type!);
      return;
    }
    // On its own line first, where they stand on more than one.
    bool nearer(PatternPart a, PatternPart b) {
      double off(double at, double from, double to) =>
          (at - at.clamp(from, to)).abs();
      final x = _nodes[a.type!]!.rect, y = _nodes[b.type!]!.rect;
      final line =
          off(position.dy, x.top, x.bottom) - off(position.dy, y.top, y.bottom);
      return line != 0
          ? line < 0
          : off(position.dx, x.left, x.right) <
                off(position.dx, y.left, y.right);
    }

    _press(_segments.reduce((a, b) => nearer(b, a) ? b : a).type!);
  }

  Widget _segment(
    BuildContext context,
    PatternPart part,
    RawWidgetsLocalizations l,
  ) {
    final type = part.type!;
    final value = values[type];
    final empty = value == null && !(_at == type && _typed.isNotEmpty);
    final node = _nodes[type]!;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (enabled && node.hasFocus) WidgetState.focused,
      if (_wrong) WidgetState.error,
    };
    final up = enabled ? stepFrom(part, 1) : null;
    final down = enabled ? stepFrom(part, -1) : null;
    String say(int v) => spoken(part, v, l);
    void tap() => _press(type);

    final details = RawDateSegmentDetails(
      type: type,
      text: empty ? _placeholder(type, l) : _text(part, l),
      isPlaceholder: empty,
      states: states,
    );
    // The parts share one target, the field, so none has a width to keep.
    return RawTapTargetScope(
      targets: RawTapTargets.of(context).inLine,
      child: RawValueSemantics(
        container: true,
        label: _label(type, l),
        value: value == null ? l.emptyValueLabel : say(value),
        increasedValue: up == null ? null : say(up),
        decreasedValue: down == null ? null : say(down),
        onIncrease: up == null ? null : () => _step(part, 1),
        onDecrease: down == null ? null : () => _step(part, -1),
        onTap: enabled ? tap : null,
        enabled: enabled,
        child: RawArrowKeyControl(
          child: Focus(
            focusNode: node,
            canRequestFocus: enabled,
            skipTraversal: !enabled,
            autofocus: autofocus && part == _segments.first,
            onKeyEvent: (_, event) => _onKey(type, event),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: enabled ? tap : null,
              child: ExcludeSemantics(
                child: Builder(
                  builder: (context) => segmentBuilder(context, details),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = RawWidgetsLocalizations.of(context);
    var order = 0.0;
    Widget part(PatternPart p) {
      if (p.literal != null) {
        // Without the mark of direction Arabic writes before a separator: the
        // parts are laid in their order here, and in a browser some text
        // styles lose the separator with the mark (Ant Design's dates stood
        // without their slashes).
        final text = p.literal!.replaceAll(_unseen, '');
        return ExcludeSemantics(
          child: literalBuilder?.call(context, text) ?? Text(text),
        );
      }
      return FocusTraversalOrder(
        order: NumericFocusOrder(order++),
        child: _segment(context, p, l),
      );
    }

    final built = [for (final p in _parts) part(p)];
    // The segments lie on one line when they fit, and wrap between parts
    // when the frame is narrower: each segment kept with the text after it
    // ("16 /", "11 /", "2026"), so that no line starts with a separator.
    // Right to left, a run of digits still reads left to right
    // ("16.11.2026", "3:05"), as the bidi algorithm reads a number, and
    // wraps the same way within itself, its lines kept to the right as the
    // field's are; a run with text after it keeps to one line with that
    // text.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    bool text(int i) => _parts[i].literal != null;
    Widget row(List<Widget> children, [TextDirection? direction]) =>
        children.length == 1
        ? children.single
        : Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: direction,
            children: children,
          );
    Widget wrap(
      List<Widget> children, [
      TextDirection? direction,
      WrapAlignment alignment = WrapAlignment.start,
    ]) => Wrap(
      textDirection: direction,
      alignment: alignment,
      runAlignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
    Widget kept(List<int> parts, [TextDirection? direction]) =>
        row([for (final i in parts) built[i]], direction);
    final segments = rtl
        ? wrap([
            for (final runs in unbreakable(
              numberRuns(_parts),
              (run) => run.length == 1 && text(run.single),
            ))
              if (runs case [final run] when run.length > 1)
                wrap(
                  [
                    for (final parts in unbreakable(run, text))
                      kept(parts, TextDirection.ltr),
                  ],
                  TextDirection.ltr,
                  WrapAlignment.end,
                )
              else
                row([
                  for (final run in runs)
                    run.length == 1
                        ? built[run.single]
                        : kept(run, TextDirection.ltr),
                ]),
          ])
        : wrap([
            for (final parts in unbreakable([
              for (var i = 0; i < _parts.length; i++) i,
            ], text))
              kept(parts),
          ]);
    final focused = _focused != null;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (enabled && focused) WidgetState.focused,
      if (enabled && _hovered) WidgetState.hovered,
      if (_wrong) WidgetState.error,
    };
    final value = fieldValue(l);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      value: value,
      hint: hasError ? l.dateOutOfRangeLabel : null,
      validationResult: _wrong
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(
          requestFocusCallback: FocusTraversalGroup.maybeOf(context)
              ?.requestFocusCallback,
        ),
        child: MouseRegion(
          // The text cursor over the whole field while it takes input, as
          // over Material's date field (a text field); off, it defers.
          cursor: switch (mouseCursor) {
            null => enabled ? SystemMouseCursors.text : MouseCursor.defer,
            final cursor => WidgetStateProperty.resolveAs<MouseCursor>(cursor, {
              if (!enabled) WidgetState.disabled,
              if (_hovered) WidgetState.hovered,
              if (_focused != null) WidgetState.focused,
            }),
          },
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: enabled
                ? (press) => pressBeside(press.globalPosition)
                : null,
            child: frameBuilder?.call(context, states, segments) ?? segments,
          ),
        ),
      ),
    );
  }
}
