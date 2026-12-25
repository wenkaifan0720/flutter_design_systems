import 'dart:ui' show ClipOp;

import 'package:flutter/widgets.dart';

import 'tones.dart';

// AppKit's stepper and pop-up button, drawn off screen (macOS 27.3, 26C62, at 2 pixels a point): a ground 24 high with corners 6 round,
// of the ink (black in the light, white in the dark) at 20 of 255, at 43 where it is held and 10 where it can't be used. With more contrast
// an iPhone's, as a Mac's switch takes: AppKit draws no difference off screen, and this Mac's own setting stays as it is.

/// The grey ground of a Mac's stepper and pop-up button.
const macGround = Tones(
  Color(0x14000000),
  Color(0x14FFFFFF),
  Color(0x99767680),
  Color(0x66767680),
);

/// Where it is held.
const macHeld = Tones(
  Color(0x2B000000),
  Color(0x2BFFFFFF),
  Color(0xC4767680),
  Color(0x83767680),
);

/// Where it can't be used.
const macOffGround = Tones(
  Color(0x0A000000),
  Color(0x0AFFFFFF),
  Color(0x4D767680),
  Color(0x33767680),
);

// The stepper's line between its halves, 14 long and 1 high across its middle: 13.6 % of the ink over the ground (52 of 255 in all),
// 13 % (0x21) where the stepper can't be used, gone while a half is held.
const _line = Tones(
  Color(0x23000000),
  Color(0x23FFFFFF),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);

/// A pop-up button's words and chevrons: the label's 85 % in the light and the dark.
const macInk = Tones(
  Color(0xD8000000),
  Color(0xD8FFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// A stepper's arrows: 85 % in the light, 90 % in the dark.
const macArrowInk = Tones(
  Color(0xD8000000),
  Color(0xE5FFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// Words and signs that can't be used, and a stepper's arrow at its end: 25 %.
const macOffInk = Tones(
  Color(0x42000000),
  Color(0x3FFFFFFF),
  Color(0x993C3C43),
  Color(0x99EBEBF5),
);

/// The corners of a Mac's stepper and pop-up button.
const macCorner = 6.0;

/// A Mac's stepper, as AppKit's: 20 by 24.
const macStepper = Size(20, 24);

/// The grey ground of a Mac's stepper, [held] a half (true the upper one) or none, and its line; where it can't be used ([off]) fainter.
class MacStepPainter extends CustomPainter {
  /// Paints it in [rect] of the box, or all of it.
  const MacStepPainter({
    required this.dark,
    required this.strong,
    required this.held,
    required this.off,
    this.before = 0,
    this.rtl = false,
  });

  /// How dark it is, and how much contrast it has.
  final double dark, strong;

  /// The half held down: true the upper one, false the lower one; null for none.
  final bool? held;

  /// Whether it can't be used.
  final bool off;

  /// How far in from the box's leading side it starts, towards a field beside it.
  final double before;

  /// Whether the leading side is the right.
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Rect.fromLTWH(
          rtl ? 0 : before,
          0,
          size.width - before,
          size.height,
        ),
        pane = RRect.fromRectAndRadius(whole, const Radius.circular(macCorner)),
        ground = Paint()
          ..color = (off ? macOffGround : macGround).at(dark, strong);
    switch (off ? null : held) {
      case null:
        canvas.drawRRect(pane, ground);
        // AppKit's line: 14 long, centred.
        canvas.drawRect(
          Rect.fromCenter(center: whole.center, width: 14, height: 1),
          Paint()
            ..color = _line
                .at(dark, strong)
                .withValues(
                  alpha: _line.at(dark, strong).a * (off ? 33 / 35 : 1),
                ),
        );
      case final up:
        // The held half takes its own grey in place of the ground, and the line goes.
        final half = up
            ? Rect.fromLTRB(whole.left, whole.top, whole.right, whole.center.dy)
            : Rect.fromLTRB(
                whole.left,
                whole.center.dy,
                whole.right,
                whole.bottom,
              );
        canvas
          ..save()
          ..clipRRect(pane)
          ..drawRect(half, Paint()..color = macHeld.at(dark, strong))
          ..clipRect(half, clipOp: ClipOp.difference)
          ..drawRect(whole, ground)
          ..restore();
    }
  }

  @override
  bool shouldRepaint(MacStepPainter old) =>
      old.dark != dark ||
      old.strong != strong ||
      old.held != held ||
      old.off != off ||
      old.before != before ||
      old.rtl != rtl;
}

/// One of a Mac's stepper's arrows, filling its half of the stepper: AppKit's chevron, 7.5 across and 3.9 high along its line, the line
/// 1.45, round at its ends, its tip 4.375 in from the top (the upper one) or 3.75 from the bottom (the lower one).
class MacArrow extends StatelessWidget {
  /// Creates it.
  const MacArrow({super.key, required this.up, required this.color});

  /// Whether it points up.
  final bool up;

  /// Its ink.
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ArrowPainter(up, color),
    child: const SizedBox.expand(),
  );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.up, this.color);

  final bool up;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // AppKit's lower arrow sits lower than the upper one's mirror: its tip 3.75 from the bottom, the upper one's 4.375 from the top.
    const across = 3.75, high = 3.875, top = 4.375, bottom = 3.75;
    final x = size.width / 2,
        apex = up ? top : size.height - bottom,
        ends = up ? apex + high : apex - high;
    canvas.drawPath(
      Path()
        ..moveTo(x - across, ends)
        ..lineTo(x, apex)
        ..lineTo(x + across, ends),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.45
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.up != up || old.color != color;
}

/// A Mac's pop-up chevrons, a chevron up over a chevron down as AppKit draws them at a pop-up button's end: each 5.75 across and 2.75 high
/// along its line, the line 1.5, their bases 3.5 apart, a quarter point below the middle. 8 by 11.
class MacPopUpChevrons extends StatelessWidget {
  /// Creates them.
  const MacPopUpChevrons({super.key, required this.color});

  /// Their ink.
  final Color color;

  /// How large they are.
  static const size = Size(8, 11);

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: size, painter: _ChevronsPainter(color));
}

class _ChevronsPainter extends CustomPainter {
  const _ChevronsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const across = 2.875, high = 2.75, apart = 1.75;
    // A quarter point below the middle, as AppKit's.
    final c = size.center(Offset.zero) + const Offset(0, .25);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final way in const [-1, 1]) {
      final base = c.dy + way * apart;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - across, base)
          ..lineTo(c.dx, base + way * high)
          ..lineTo(c.dx + across, base),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_ChevronsPainter old) => old.color != color;
}
