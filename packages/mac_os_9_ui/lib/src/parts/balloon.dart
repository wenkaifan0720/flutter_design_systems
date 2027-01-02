// Only for this package, so its small members go without a comment.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The side of a control on which its balloon lies, which is the one with more
/// room.
@immutable
class MacOs9BalloonSide {
  const MacOs9BalloonSide({this.isBefore = false, this.isAbove = false});

  /// The side for a balloon of [width] pixels about [target] in an overlay of
  /// [size].
  factory MacOs9BalloonSide.of(
    BuildContext context,
    Rect target,
    Size size, {
    required int width,
  }) {
    final grid = MacOs9Grid.of(context);
    final left = target.left, right = size.width - target.right;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (before, after) = rtl ? (right, left) : (left, right);
    final above = target.top, below = size.height - target.bottom;
    return MacOs9BalloonSide(
      isBefore: after < grid.size(width) && before > after,
      isAbove: below < grid.size(120) && above > below,
    );
  }

  final bool isBefore, isAbove;

  /// Where a balloon of [size] begins, so that its tip points at a corner of
  /// [target], a little in from its edges.
  Offset place(BuildContext context, Rect target, Size size, Size overlay) {
    final grid = MacOs9Grid.of(context);
    final left = isBefore != (Directionality.of(context) == TextDirection.rtl);
    final tip = Offset(
      left ? target.left + grid.size(3) : target.right - grid.size(3),
      isAbove ? target.top + grid.size(2) : target.bottom - grid.size(2),
    );
    // A phone's window ends where the glass does.
    final edge = MacOs9Theme.isTouched(context) ? grid.size(6) : 0.0;
    return Offset(
      (left ? tip.dx - size.width : tip.dx).clamp(
        edge,
        math.max(edge, overlay.width - size.width - edge),
      ),
      (isAbove ? tip.dy + grid.size(5) - size.height : tip.dy - grid.size(4))
          .clamp(edge, math.max(edge, overlay.height - size.height - edge)),
    );
  }
}

final MacOs9Picture _body = MacOs9Picture(const [
  '.....000000.....',
  '...000ffff000...',
  '..00ffffffff00..',
  '.00ffffffffff00.',
  '.0fffffffffff00.',
  '00ffffffffffff00',
  '0fffffffffffff00',
  '0fffffffffffff00',
  '0fffffffffffff00',
  '0ffffffffffff000',
  '00fffffffffff000',
  '.0ffffffffff000.',
  '.00ffffffff0000.',
  '..000ffff00000..',
  '...0000000000...',
  '....00000000....',
]);

// The tip and the gap that it makes in the edge of the balloon.
const List<String> _tipRows = [
  '00..........',
  '0000........',
  '.0f000......',
  '..0ff000....',
  '...0fff000..',
  '...00ffff000',
  '....00ffffff',
  '.....00fffff',
  '......00ffff',
  '.......00fff',
  '........00ff',
  '.........00f',
  '..........00',
];
String _turned(String row) => row.split('').reversed.join();
final Map<(bool, bool), MacOs9Picture> _tips = {
  for (final before in const [false, true])
    for (final above in const [false, true])
      (before, above): MacOs9Picture([
        for (final row in above ? _tipRows.reversed : _tipRows)
          before ? _turned(row) : row,
      ]),
};

MacOs9Colors _filled(MacOs9Colors c, Color ground) =>
    c.copyWith(shades: [...c.shades.take(15), ground]);

/// A balloon, as round as its tip is sharp.
class MacOs9Balloon extends StatelessWidget {
  const MacOs9Balloon({
    super.key,
    required this.side,
    this.hasTip = true,
    required this.width,
    required this.layers,
    required this.child,
  });

  /// From the edge to what stands in it.
  static const int edge = 11;

  final MacOs9BalloonSide side;
  final bool hasTip;

  /// What stands in it is as wide as this at most.
  final int width;

  final List<MacOs9Style?> layers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(layers, const {});
    final MacOs9BalloonSide(isBefore: before, isAbove: above) = side;
    return MacOs9Paint(
      painter: (canvas) {
        final colors = switch (look.backgroundColor) {
          final ground? => _filled(c, ground),
          null when c.isDark => _filled(c, c.shades[9]),
          null => c,
        };
        final x = before ? 0 : 11, w = canvas.width - 11, h = canvas.height;
        canvas.stretch(_body, x, 0, w, h, colors, column: 7, row: 7);
        if (!hasTip) return;
        canvas.picture(
          _tips[(before, above)]!,
          before ? w - 2 : 0,
          above ? h - 1 - 17 : 4,
          colors,
          directional: true,
        );
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: grid.size(width + 2 * edge + 12)),
        child: macOs9Padding(
          context,
          DefaultTextStyle.merge(
            style: look
                .text(theme.textTheme.caption)
                .copyWith(color: look.foregroundColor ?? c.text),
            child: child,
          ),
          start: edge + (before ? 0 : 11),
          top: edge,
          end: edge + 1 + (before ? 11 : 0),
          bottom: edge + 1,
        ),
      ),
    );
  }
}
