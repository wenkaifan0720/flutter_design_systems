import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The raised face of a button that stands close to others. Pressed, it goes in
/// with what is on it; while it [isOn], it stays pressed.
class Win95Plate extends StatelessWidget {
  /// A raised surface round [child].
  const Win95Plate({
    super.key,
    required this.states,
    this.isOn = false,
    this.color,
    this.minSize,
    required this.child,
  });

  /// The states it shows.
  final Set<WidgetState> states;

  /// Whether it stays pressed.
  final bool isOn;

  /// The colour of the surface; null takes that of every button.
  final Color? color;

  /// The smallest width and height, in pixels.
  final (int, int)? minSize;

  /// What is on it, in its middle.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final pressed = states.contains(WidgetState.pressed);
    final sunk = isOn || pressed;
    return Win95Paint(
      minSize: minSize,
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, color ?? c.face);
        if (isOn && color == null) {
          win95StaysPressed(canvas, c);
        } else {
          canvas.edge(sunk ? Win95Edge.pressed : Win95Edge.button, c);
        }
        if (states.contains(WidgetState.focused)) {
          canvas.dots(3, 3, w - 6, h - 6, c.text);
        }
      },
      child: Win95Align(child: sunk ? win95Shift(context, 1, 1, child) : child),
    );
  }
}
