// What a part paints in a state, read back as pixels and set against what it
// paints at rest: the measure an eye takes of a hover, a focus or a press.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final GlobalKey _stage = GlobalKey();

/// [app] in the boundary [paintOf] reads: the whole app, so a menu or a
/// sheet it opens is read too.
Widget stage(Widget app) => RepaintBoundary(key: _stage, child: app);

/// The pixels of a box of the stage, as RGBA.
class StatePaint {
  /// [rgba], [width] pixels a row.
  const StatePaint(this.rgba, this.width, this.height);

  /// Four bytes a pixel, row by row.
  final Uint8List rgba;

  /// Pixels a row.
  final int width;

  /// Rows.
  final int height;

  /// How this differs from [rest], pixel by pixel.
  PaintChange since(StatePaint rest) {
    assert(rest.width == width && rest.height == height);
    var over8 = 0, over24 = 0, sum = 0, most = 0;
    for (var i = 0; i < rgba.length; i += 4) {
      var d = 0;
      for (var k = 0; k < 3; k++) {
        final e = (rgba[i + k] - rest.rgba[i + k]).abs();
        if (e > d) d = e;
      }
      sum += d;
      if (d > most) most = d;
      if (d > 8) over8++;
      if (d > 24) over24++;
    }
    return PaintChange(
      pixels: width * height,
      over8: over8,
      over24: over24,
      mean: sum / (width * height),
      most: most,
    );
  }

  /// Whether a pixel within [within] levels of [color] a channel is painted.
  bool shows(Color color, {int within = 6}) {
    final r = (color.r * 255).round();
    final g = (color.g * 255).round();
    final b = (color.b * 255).round();
    for (var i = 0; i < rgba.length; i += 4) {
      if ((rgba[i] - r).abs() <= within &&
          (rgba[i + 1] - g).abs() <= within &&
          (rgba[i + 2] - b).abs() <= within) {
        return true;
      }
    }
    return false;
  }
}

/// How far one paint is from another: the pixels whose strongest channel
/// moved by more than 8 and by more than 24 of 255, the mean move and the
/// greatest.
class PaintChange {
  /// A change over [pixels].
  const PaintChange({
    required this.pixels,
    required this.over8,
    required this.over24,
    required this.mean,
    required this.most,
  });

  /// How many pixels were compared.
  final int pixels;

  /// Pixels that moved by more than 8.
  final int over8;

  /// Pixels that moved by more than 24.
  final int over24;

  /// The mean move.
  final double mean;

  /// The greatest move.
  final int most;

  /// Nothing an eye could find: no pixel moved by more than 3, or a few
  /// moved a little.
  bool get missing => most <= 3 || (over8 < 0.003 * pixels && mean < 1);

  /// A change an eye finds at once: 2% of the box moved by more than 24, or
  /// the whole box by 8 on average.
  bool get drawn => !missing && (over24 >= 0.02 * pixels || mean >= 8);

  @override
  String toString() =>
      'PaintChange(${(100 * over24 / pixels).toStringAsFixed(1)}% over 24, '
      '${(100 * over8 / pixels).toStringAsFixed(1)}% over 8, '
      'mean ${mean.toStringAsFixed(2)}, most $most)';
}

/// What the stage paints in [of]'s box and [around] it: a ring, a shadow or
/// a lifted part stands outside the box.
Future<StatePaint> paintOf(
  WidgetTester tester,
  Finder of, {
  double around = 10,
}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_stage),
  );
  final box = tester
      .getRect(of)
      .inflate(around)
      .intersect(Offset.zero & boundary.size);
  final left = box.left.floor(), top = box.top.floor();
  final width = box.right.ceil() - left, height = box.bottom.ceil() - top;
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final data = await image.toByteData();
      final all = data!.buffer.asUint8List();
      final out = Uint8List(width * height * 4);
      for (var y = 0; y < height; y++) {
        final from = ((top + y) * image.width + left) * 4;
        out.setRange(y * width * 4, (y + 1) * width * 4, all, from);
      }
      return StatePaint(out, width, height);
    } finally {
      image.dispose();
    }
  }))!;
}

/// A mouse, resting where no part is.
Future<TestGesture> mouse(WidgetTester tester) async {
  final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await pointer.addPointer(location: const Offset(1, 1));
  addTearDown(pointer.removePointer);
  await tester.pump();
  return pointer;
}

/// Tab, [times] over.
Future<void> tab(WidgetTester tester, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
  }
}

/// Moves the keyboard's focus to [of] as a screen reader's does: the way
/// onto a tab or a segment that isn't the chosen one, which Tab alone never
/// lands on.
Future<void> readerFocus(WidgetTester tester, Finder of) async {
  final node = tester.getSemantics(of);
  tester.binding.performSemanticsAction(
    SemanticsActionEvent(
      type: SemanticsAction.focus,
      nodeId: node.id,
      viewId: tester.view.viewId,
    ),
  );
  await tester.pumpAndSettle();
}
