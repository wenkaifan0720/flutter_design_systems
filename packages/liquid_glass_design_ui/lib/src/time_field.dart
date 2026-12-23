import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'float.dart' show MenuChevron;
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

  /// The capsule's colour.
  final Color fill;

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
    final on = widget.onChanged != null,
        // The part being typed in lies on the accent, as in AppKit's, deep enough for white words to read.
        chosen = RawPalette.readableTone(
          accentUnderWhite(context, widget.dark, widget.strong),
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
    Widget sign(AxisDirection way) =>
        MenuChevron(way: way, color: style.color!, height: 6, weight: 1.5);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) {
            if (focused || !_emptied) return;
            setState(() {
              _emptied = false;
              _start++;
            });
          },
          child: RawTimeField(
            key: ValueKey(_start),
            value: RawTimeOfDay(hour: value.hour, minute: value.minute),
            onChanged: on ? _typed : null,
            alwaysUse24HourFormat: widget.use24HourFormat,
            semanticLabel: widget.semanticLabel,
            frameBuilder: (context, states, parts) => DecoratedBox(
              decoration: ShapeDecoration(
                color: widget.fill,
                shape: const StadiumBorder(),
              ),
              child: SizedBox(
                height: height,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  child: Center(widthFactor: 1, child: parts),
                ),
              ),
            ),
            segmentBuilder: (context, part) {
              final focused = part.states.contains(WidgetState.focused);
              if (focused) _part = part.type;
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: focused ? chosen : null,
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 1,
                    vertical: 2,
                  ),
                  child: words(part.text, lit: focused),
                ),
              );
            },
            // The day period stands a narrow space after the minutes, as Apple writes it.
            literalBuilder: (context, literal) =>
                words(literal.replaceAll(' ', '\u202F')),
          ),
        ),
        StepPane(
          size: const Size(20, 24),
          upright: true,
          dark: widget.dark,
          strong: widget.strong,
          onStep: on ? _step : null,
          up: sign(AxisDirection.up),
          down: sign(AxisDirection.down),
        ),
      ],
    );
  }
}
