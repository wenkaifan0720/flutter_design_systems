import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The raised button inside a field, with an arrow. It fills its box.
class Win95ArrowFace extends StatelessWidget {
  /// A button with [arrow] on it, [at] so many pixels from its top; the middle
  /// of its height when null.
  const Win95ArrowFace({
    super.key,
    required this.arrow,
    this.times = 1,
    this.at,
    this.sinks = false,
    this.states = const {},
  });

  /// The arrow.
  final Win95Bitmap arrow;

  /// How many times as large the arrow is, beside larger text.
  final int times;

  /// How far from the top the arrow is.
  final int? at;

  /// Whether its edge turns round while it is pressed; otherwise it gets flat.
  final bool sinks;

  /// The states it shows.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final Win95Colors c = Win95Theme.of(context).colors;
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    return Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, c.face);
        if (pressed && sinks) {
          canvas.edge(Win95Edge.field, c);
        } else if (pressed) {
          canvas.outline(0, 0, w, h, c.shadow);
        } else {
          canvas.edge(Win95Edge.window, c);
        }
        final by = pressed ? 1 : 0;
        final x = (w - arrow.width * times) ~/ 2 + by;
        final y = (at ?? (h - arrow.height * times + 1) ~/ 2 - 1) + by;
        if (disabled) {
          canvas.bitmap(arrow, x + 1, y + 1, c.cut, times: times);
        }
        canvas.bitmap(
          arrow,
          x,
          y,
          disabled ? c.disabledText : c.text,
          times: times,
        );
      },
      child: const SizedBox.expand(),
    );
  }
}
