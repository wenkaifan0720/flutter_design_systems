import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small icon for the state of a task: waiting, running, paused, done, failed
/// or waiting for the user.
///
/// ```dart
/// const PixelWorkMark(state: RawWorkState.working)
/// ```
class PixelWorkMark extends StatelessWidget {
  /// A mark for [state].
  const PixelWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// The width and height. It grows with the user's text size.
  final double size;

  /// The name for a screen reader; the state in words when null, nothing when
  /// empty.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.workMarkStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `slots` and
  /// `motion`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.workMarkStyle], const {});
    final side = math.max(
      7,
      PixelGrid.of(context).round(size * PixelTheme.textScaleOf(context)),
    );
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: look.motion ?? theme.motion.travel(4),
      turnTime: theme.motion.frames(8),
      builder: (context, details) => PixelPaint(
        size: (side, side),
        repaint: details.repaint,
        painter: (canvas) => _paintMark(
          canvas,
          details,
          state,
          c,
          ink: look.words(c.text),
          coin: look.ramp(c.fill),
          asks: look.ramp(c.warning),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawWorkState>('state', state))
      ..add(DoubleProperty('size', size, defaultValue: 20.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}

// The signs, five and seven pixels across: at any size one of them stands in the middle of its box in whole pixels.
final Map<RawWorkState, (PixelBitmap, PixelBitmap)> _signs = {
  RawWorkState.waiting: (
    PixelBitmap(const ['.....', '.....', '#.#.#', '.....', '.....']),
    PixelBitmap(const [
      '.......',
      '.......',
      '.......',
      '#..#..#',
      '.......',
      '.......',
      '.......',
    ]),
  ),
  RawWorkState.paused: (
    PixelBitmap(const ['##.##', '##.##', '##.##', '##.##', '##.##']),
    PixelBitmap(const [
      '.##.##.',
      '.##.##.',
      '.##.##.',
      '.##.##.',
      '.##.##.',
      '.##.##.',
      '.##.##.',
    ]),
  ),
  RawWorkState.needsYou: (
    PixelBitmap(const ['.###.', '#...#', '..##.', '.....', '..#..']),
    PixelBitmap(const [
      '.#####.',
      '##...##',
      '....###',
      '..###..',
      '..###..',
      '.......',
      '..###..',
    ]),
  ),
  RawWorkState.done: (
    PixelBitmap(const ['....#', '...##', '#.##.', '###..', '.#...']),
    PixelBitmap(const [
      '.......',
      '......#',
      '.....##',
      '#...##.',
      '##.##..',
      '.###...',
      '..#....',
    ]),
  ),
  RawWorkState.failed: (
    PixelBitmap(const ['#...#', '.#.#.', '..#..', '.#.#.', '#...#']),
    PixelBitmap(const [
      '##...##',
      '###.###',
      '.#####.',
      '..###..',
      '.#####.',
      '###.###',
      '##...##',
    ]),
  ),
};

void _paintMark(
  PixelCanvas canvas,
  RawWorkMarkDetails details,
  RawWorkState now,
  PixelColors c, {
  required Color ink,
  required PixelRamp coin,
  required PixelRamp asks,
}) {
  final side = canvas.width;
  final u = canvas.grid.unit;
  // The new sprite unrolls over the one before it.
  RawWorkState? before;
  for (final state in RawWorkState.values) {
    final least = before == null ? 0 : details.shareOf(before);
    if (state != now && details.shareOf(state) > least) {
      before = state;
    }
  }
  final cut = before == null
      ? side
      : (side * details.shareOf(now).clamp(0.0, 1.0)).round();
  void rows(int from, int to, RawWorkState state) {
    if (to <= from) return;
    canvas.canvas
      ..save()
      ..clipRect(
        Rect.fromLTWH(
          canvas.origin.dx,
          canvas.origin.dy + from * u,
          side * u,
          (to - from) * u,
        ),
        doAntiAlias: false,
      );
    _paintSprite(
      canvas,
      state,
      details.turn,
      c,
      ink: ink,
      coin: coin,
      asks: asks,
    );
    canvas.canvas.restore();
  }

  rows(0, cut, now);
  if (before != null) rows(cut, side, before);
}

void _paintSprite(
  PixelCanvas canvas,
  RawWorkState state,
  double turn,
  PixelColors c, {
  required Color ink,
  required PixelRamp coin,
  required PixelRamp asks,
}) {
  final side = canvas.width;
  final dot = math.max(1, (side - 2) ~/ 8);
  if (state == RawWorkState.working) {
    // A coin in four frames: its face, half turned, its edge, half turned.
    final wide = switch ((turn * 4).floor() % 4) {
      0 => side,
      2 => side.isEven ? 4 : 3,
      _ => side - 2 * (side * .22).round(),
    };
    final x = (side - wide) ~/ 2;
    final round = wide > 6 * dot
        ? PixelCorners.circle(side).take(side ~/ 2).toList()
        : PixelCorners.small;
    canvas
      ..shape(
        PixelShape.box(wide, side, wide == side ? round : PixelCorners.medium),
        coin.edge,
        dx: x,
      )
      ..shape(
        PixelShape.box(
          wide - 2,
          side - 2,
          wide == side ? PixelCorners.circle(side - 2) : PixelCorners.small,
        ),
        coin.face,
        dx: x + 1,
        dy: 1,
      );
    if (wide > 4) {
      canvas
        ..rect(x + 2, side ~/ 3, 1, side - 2 * (side ~/ 3), coin.light)
        ..rect(
          side ~/ 2 - (side.isEven ? 1 : 0),
          side ~/ 3,
          side.isEven ? 2 : 1,
          side - 2 * (side ~/ 3),
          coin.onFace,
        );
    }
    return;
  }
  final (small, large) = _signs[state]!;
  final sign = large.width * dot <= side - 4 * dot ? large : small;
  final across = sign.width * dot;
  final box = (side - across).isEven ? side : side - 1;
  final at = (box - across) ~/ 2;
  final (face, edge, line) = switch (state) {
    RawWorkState.needsYou => (asks.face, asks.edge, asks.onFace),
    RawWorkState.done => (c.success.face, c.success.edge, c.success.onFace),
    RawWorkState.failed => (c.danger.face, c.danger.edge, c.danger.onFace),
    _ => (c.well.face, c.edge, ink),
  };
  // Its outline where the sign leaves room for one.
  final outlined = at >= 2 * dot;
  canvas.shape(
    PixelShape.box(
      box,
      box,
      outlined ? PixelCorners.medium : PixelCorners.small,
    ),
    outlined ? edge : face,
  );
  if (outlined) {
    canvas.shape(
      PixelShape.box(box - 2 * dot, box - 2 * dot, PixelCorners.small),
      face,
      dx: dot,
      dy: dot,
    );
  }
  if (state == RawWorkState.needsYou && at >= 3 * dot) {
    // The block's four rivets.
    for (final x in [2 * dot, box - 3 * dot]) {
      for (final y in [2 * dot, box - 3 * dot]) {
        canvas.rect(x, y, dot, dot, edge);
      }
    }
  }
  if (state == RawWorkState.failed && outlined) {
    // The crack, from the lid down past the cross.
    canvas
      ..rect(box - 4 * dot, 0, dot, 2 * dot, edge)
      ..rect(box - 3 * dot, 2 * dot, dot, dot, edge)
      ..rect(3 * dot, box - 2 * dot, dot, 2 * dot, edge);
  }
  canvas.bitmap(sign, at, at, line, scale: dot);
}
