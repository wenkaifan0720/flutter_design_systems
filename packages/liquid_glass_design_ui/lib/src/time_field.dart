import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'step_pane.dart';
import 'glass.dart';

const _white = Color(0xFFFFFFFF);

/// Hours and minutes to type, with a small stepper beside them: how a date picker shows a time at a Mac's sizes.
///
/// The stepper moves the part that was typed in last, the hour before that. It is for a pointer: with the keyboard the arrows step the part
/// that has the focus, and a screen reader raises and lowers each part.
class TimeField extends StatefulWidget {
  /// Creates it.
  const TimeField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.use24HourFormat,
    required this.height,
    required this.style,
    required this.fill,
    this.line,
    required this.dark,
    required this.strong,
    this.semanticLabel,
  });

  /// The day whose time it shows.
  final DateTime value;

  /// Called with [value] at another time; null: it can't be used.
  final ValueChanged<DateTime>? onChanged;

  /// Whether the hours go to 23.
  final bool use24HourFormat;

  /// How high the capsule round the words is.
  final double height;

  /// The words' style, its size as it is drawn.
  final TextStyle style;

  /// The colour of the capsule or the box.
  final Color fill;

  /// The line round a Mac's box, one point wide; null: a capsule with no line.
  final Color? line;

  /// How dark it is, and how much contrast it has.
  final double dark, strong;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  State<TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<TimeField> {
  // The part the stepper moves.
  RawDateSegmentType _part = RawDateSegmentType.hour;
  // The time last asked for, until the parent gives it back: steps held down may come faster than frames.
  DateTime? _asked;
  // Whether a part was emptied and not filled again; left so, the field starts anew with the time it had.
  bool _emptied = false;
  int _start = 0;

  void _choose(int hour, int minute) {
    final day = widget.value,
        next = DateTime(day.year, day.month, day.day, hour, minute);
    _asked = next;
    widget.onChanged!(next);
  }

  // Each part goes round within itself, as with the arrow keys: a minute past 59 leaves the hour as it is.
  bool _step(bool up) {
    final now = _asked ?? widget.value, by = up ? 1 : -1;
    switch (_part) {
      case RawDateSegmentType.minute:
        _choose(now.hour, (now.minute + by) % 60);
      case RawDateSegmentType.dayPeriod:
        _choose((now.hour + 12) % 24, now.minute);
      default:
        _choose((now.hour + by) % 24, now.minute);
    }
    return true;
  }

  void _typed(RawTimeOfDay? time) {
    _emptied = time == null;
    if (time != null) _choose(time.hour, time.minute);
  }

  @override
  void didUpdateWidget(TimeField old) {
    super.didUpdateWidget(old);
    _asked = null;
  }

  @override
  Widget build(BuildContext context) {
    final TimeField(:value, :style, :height) = widget;
    final on = widget.onChanged != null;
    return _Typed(
      style: style,
      boxed: widget.line != null,
      dark: widget.dark,
      strong: widget.strong,
      onStep: on ? _step : null,
      onLeft: () {
        if (!_emptied) return;
        setState(() {
          _emptied = false;
          _start++;
        });
      },
      field: (segment, literal) => RawTimeField(
        key: ValueKey(_start),
        value: RawTimeOfDay(hour: value.hour, minute: value.minute),
        onChanged: on ? _typed : null,
        alwaysUse24HourFormat: widget.use24HourFormat,
        semanticLabel: widget.semanticLabel,
        frameBuilder: (context, states, parts) =>
            _frame(widget.fill, widget.line, height, parts),
        segmentBuilder: (context, part) {
          if (part.states.contains(WidgetState.focused)) _part = part.type;
          return segment(part);
        },
        literalBuilder: (context, text) => literal(text),
      ),
    );
  }
}

/// A day to type, its month, day and year in the reader's order, with a small stepper beside it: how a date picker shows a day at a Mac's
/// sizes, as AppKit's date picker in its text style does.
///
/// The stepper moves the part that was typed in last, the day before that; a day past the month's end moves back to its last day. Steps and
/// days typed stay between [firstDate] and [lastDate]. With the keyboard the arrows step the part that has the focus, and a screen reader
/// raises and lowers each part.
class DateField extends StatefulWidget {
  /// Creates it.
  const DateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    required this.height,
    required this.style,
    required this.fill,
    this.line,
    required this.dark,
    required this.strong,
    this.semanticLabel,
  });

  /// The day it shows, whose time it keeps.
  final DateTime value;

  /// Called with another day at [value]'s time; null: it can't be used.
  final ValueChanged<DateTime>? onChanged;

  /// The earliest and the latest day it takes.
  final DateTime firstDate, lastDate;

  /// How high the capsule round the words is.
  final double height;

  /// The words' style, its size as it is drawn.
  final TextStyle style;

  /// The colour of the capsule or the box.
  final Color fill;

  /// The line round a Mac's box, one point wide; null: a capsule with no line.
  final Color? line;

  /// How dark it is, and how much contrast it has.
  final double dark, strong;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  State<DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<DateField> {
  // The part the stepper moves.
  RawDateSegmentType _part = RawDateSegmentType.day;
  // The day last asked for, until the parent gives it back: steps held down may come faster than frames.
  DateTime? _asked;
  // Whether a part was emptied and not filled again; left so, the field starts anew with the day it had.
  bool _emptied = false;
  int _start = 0;

  static int _last(int year, int month) => DateTime(year, month + 1, 0).day;

  // [year], [month] and [day] as a day at the value's time, its day kept within the month and the whole within the first and last days.
  void _choose(int year, int month, int day) {
    final time = widget.value, first = widget.firstDate, last = widget.lastDate;
    var next = DateTime(
      year,
      month,
      math.min(day, _last(year, month)),
      time.hour,
      time.minute,
    );
    final from = DateTime(
          first.year,
          first.month,
          first.day,
          time.hour,
          time.minute,
        ),
        to = DateTime(last.year, last.month, last.day, time.hour, time.minute);
    if (next.isBefore(from)) next = from;
    if (next.isAfter(to)) next = to;
    _asked = next;
    widget.onChanged!(next);
  }

  // Each part goes round within itself, as with the arrow keys: a day past the month's last goes to its first, and the month stays.
  bool _step(bool up) {
    final now = _asked ?? widget.value, by = up ? 1 : -1;
    switch (_part) {
      case RawDateSegmentType.month:
        _choose(now.year, (now.month - 1 + by) % 12 + 1, now.day);
      case RawDateSegmentType.year:
        _choose(now.year + by, now.month, now.day);
      default:
        final days = _last(now.year, now.month);
        _choose(now.year, now.month, (now.day - 1 + by) % days + 1);
    }
    return true;
  }

  void _typed(DateTime? day) {
    _emptied = day == null;
    if (day != null) _choose(day.year, day.month, day.day);
  }

  @override
  void didUpdateWidget(DateField old) {
    super.didUpdateWidget(old);
    _asked = null;
  }

  @override
  Widget build(BuildContext context) {
    final DateField(:value, :style, :height) = widget;
    final on = widget.onChanged != null;
    return _Typed(
      style: style,
      boxed: widget.line != null,
      dark: widget.dark,
      strong: widget.strong,
      onStep: on ? _step : null,
      onLeft: () {
        if (!_emptied) return;
        setState(() {
          _emptied = false;
          _start++;
        });
      },
      field: (segment, literal) => RawDateField(
        key: ValueKey(_start),
        value: value,
        onChanged: on ? _typed : null,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        semanticLabel: widget.semanticLabel,
        frameBuilder: (context, states, parts) =>
            _frame(widget.fill, widget.line, height, parts),
        segmentBuilder: (context, part) {
          if (part.states.contains(WidgetState.focused)) _part = part.type;
          return segment(part);
        },
        literalBuilder: (context, text) => literal(text),
      ),
    );
  }
}

// A typed field's capsule round its parts, or a Mac's box with a line and small corners, its words 8 from its sides as AppKit's.
Widget _frame(Color fill, Color? line, double height, Widget parts) =>
    DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shape: line == null
            ? const StadiumBorder()
            : RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(Radius.circular(5)),
                side: BorderSide(color: line),
              ),
      ),
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: line == null ? 9 : 6.5),
          child: Center(widthFactor: 1, child: parts),
        ),
      ),
    );

// A typed field and the small upright stepper beside it, 4 apart: a part with the focus on a faint accent, its words and the text between
// parts in the field's style; in a Mac's box on the accent with white words, as AppKit's.
class _Typed extends StatelessWidget {
  const _Typed({
    required this.style,
    required this.boxed,
    required this.dark,
    required this.strong,
    required this.onStep,
    required this.onLeft,
    required this.field,
  });

  final TextStyle style;
  // Whether it lies in a Mac's box.
  final bool boxed;
  final double dark, strong;
  final bool Function(bool up)? onStep;

  // Called when the focus leaves the field.
  final VoidCallback onLeft;

  final Widget Function(
    Widget Function(RawDateSegmentDetails part) segment,
    Widget Function(String text) literal,
  )
  field;

  @override
  Widget build(BuildContext context) {
    // The part being typed in lies on the accent, as in AppKit's, deep enough for white words to read.
    final chosen = RawPalette.readableTone(
      accentUnderWhite(context, dark, strong),
      on: const [_white],
      ratio: 4.6,
    );
    Widget words(String text, {bool lit = false}) => Text(
      text,
      maxLines: 1,
      softWrap: false,
      textScaler: TextScaler.noScaling,
      style: lit ? style.copyWith(color: _white) : style,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) {
            if (!focused) onLeft();
          },
          child: field(
            (part) {
              final focused = part.states.contains(WidgetState.focused);
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: focused ? chosen : null,
                  borderRadius: BorderRadius.all(
                    Radius.circular(boxed ? 3 : 4),
                  ),
                ),
                child: Padding(
                  padding: boxed
                      ? const EdgeInsets.symmetric(horizontal: 1.5)
                      : const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                  child: words(part.text, lit: focused),
                ),
              );
            },
            // The day period stands a narrow space after the minutes, as Apple writes it.
            (text) => words(text.replaceAll(' ', String.fromCharCode(0x202F))),
          ),
        ),
        StepPane(
          size: const Size(20, 24),
          upright: true,
          dark: dark,
          strong: strong,
          onStep: onStep,
        ),
      ],
    );
  }
}
