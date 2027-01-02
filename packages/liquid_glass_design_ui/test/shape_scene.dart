import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/shape/picture.dart';
import 'package:liquid_glass_design_ui/src/silhouette.dart' show GlassShapeBox;

import 'scene.dart';

/// A small page with the shaders of both the page and the shape.
Future<void> readyForShapes(
  WidgetTester t, [
  Size size = const Size(320, 128),
]) async {
  Turns.isAlone = false;
  await ready(t, size: size);
  await t.runAsync(ShapePrograms.load);
  expect(ShapePrograms.has, isTrue);
}

/// The one shape on the page.
GlassShapeBox shapeOf(WidgetTester t) =>
    t.allRenderObjects.whereType<GlassShapeBox>().single;

/// Enough real time to read back a picture.
Future<void> readPicture(WidgetTester t) =>
    t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));

/// Reading a picture takes real time. Let frames go by for the tracing too,
/// with next to no time on the clock. A flow already on its way can turn to [text].
Future<void> waitForFlow(
  WidgetTester t, {
  String? text,
  void Function(Seen)? check,
}) async {
  final motion = shapeOf(t).motion;
  const step = Duration(microseconds: 1);
  for (var i = 0; i < 100; i++) {
    if (motion.flow != null &&
        (text == null || motion.now!.parts.join() == text)) {
      return;
    }
    await readPicture(t);
    if (check == null) {
      await t.pump(step);
    } else {
      check(await see(t, step));
    }
  }
  fail('The flow to ${text ?? "the next shape"} never began.');
}

/// Pixels that differ and the mean change in red, green and blue, from 0 to 255.
({int pixels, double mean}) difference(Seen a, Seen b, Rect box) {
  final l = box.left.floor(), r = box.right.ceil();
  final top = box.top.floor(), bottom = box.bottom.ceil();
  var pixels = 0, sum = 0;
  for (var y = top; y < bottom; y++) {
    for (var x = l; x < r; x++) {
      final i = (y * a.width + x) * 4;
      var by = 0;
      for (var c = 0; c < 3; c++) {
        by += (a.rgba[i + c] - b.rgba[i + c]).abs();
      }
      if (by != 0 || a.rgba[i + 3] != b.rgba[i + 3]) pixels++;
      sum += by;
    }
  }
  return (pixels: pixels, mean: sum / (3 * (r - l) * (bottom - top)));
}

/// A pattern that changes across the face of each letter.
Widget stripes(Widget child) => stage(
  Stack(
    fit: StackFit.expand,
    children: [
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment(-.8, -.7),
            colors: [Color(0xFF204879), Color(0xFFEDB586)],
            tileMode: TileMode.mirror,
          ),
        ),
      ),
      Center(child: child),
    ],
  ),
);

/// A change that [see] can catch in its very first frame.
Widget changing(ValueNotifier<String> text, Widget Function(String) build) =>
    ValueListenableBuilder(
      key: ObjectKey(text),
      valueListenable: text,
      builder: (context, value, _) => build(value),
    );

/// The largest step of two changes in turn, or of the second when it breaks
/// into the [first]. Keep the very frame where the new digit is asked for.
Future<double> largestStep(
  WidgetTester t,
  TextStyle style,
  GlassShapeChange change, {
  GlassShapeChange? first,
}) async {
  final digit = ValueNotifier('8');
  addTearDown(digit.dispose);
  await t.pumpWidget(
    stripes(
      changing(
        digit,
        (value) => GlassText(
          value,
          style: style,
          change: value == '9' ? first ?? change : change,
        ),
      ),
    ),
  );
  final motion = shapeOf(t).motion;
  final page = Offset.zero & t.view.physicalSize;
  var before = await see(t), largest = 0.0;
  void check(Seen now) {
    final step = difference(before, now, page).mean;
    largest = math.max(largest, step);
    before = now;
  }

  for (final next in ['9', '0']) {
    final cut = first != null && next == '9';
    digit.value = next;
    check(await see(t, Duration.zero));
    if (first != null && next == '0' && change == GlassShapeChange.fade) {
      // No time has gone by. All of the old picture is still there.
      expect(largest, lessThan(.01));
    }
    if ((cut ? first : change) == GlassShapeChange.flow) {
      await waitForFlow(t, text: next, check: check);
    }
    final frames = cut ? 12 : 90;
    for (var i = 0; i < frames && !motion.isAtRest; i++) {
      check(await see(t));
    }
    expect(motion.isAtRest, !cut);
    expect(motion.now!.parts, [next]);
    if (cut) largest = 0;
  }
  expect(largest, greaterThan(0));
  return largest;
}

/// The first frame that reaches the screen already has its glass.
Future<void> firstShape(WidgetTester t, Widget child) async {
  late bool loading, shown;
  t.binding.addPostFrameCallback((_) {
    loading = ShapePrograms.isComing;
    shown = t.binding.sendFramesToEngine;
  });
  await t.pumpWidget(stage(child));
  await t.pump();
  expect(ShapePrograms.has, isTrue);
  expect(t.binding.sendFramesToEngine, isTrue);
  expect(loading, isTrue);
  expect(shown, isFalse, reason: 'the first frame waits for the shape');
}

/// Two copies of the same text in the same room. If their baselines agree,
/// their top edges will be level in this row.
Widget sideBySide(Text sample, BoxConstraints room, String font) {
  Widget box(Widget child) => ConstrainedBox(constraints: room, child: child);
  return DefaultTextStyle(
    style: TextStyle(fontSize: 24, fontFamily: font),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        box(sample),
        box(
          GlassText(
            sample.data!,
            maxLines: sample.maxLines,
            overflow: sample.overflow,
            change: GlassShapeChange.none,
          ),
        ),
      ],
    ),
  );
}

/// How bright two letters are, one over white and one over black.
Future<(double, double)> pairOnHalves(
  WidgetTester t,
  Widget child, {
  bool together = false,
}) async {
  const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
  final words = find.byType(GlassText);
  final row = Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: [child, child],
  );
  await t.pumpWidget(
    stage(
      Stack(
        fit: StackFit.expand,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ColoredBox(color: white)),
              Expanded(child: ColoredBox(color: black)),
            ],
          ),
          together ? GlassGroup(child: row) : row,
        ],
      ),
    ),
  );
  final frame = await see(t);
  return (
    frame.at(t.getCenter(words.first)),
    frame.at(t.getCenter(words.last)),
  );
}

/// The size of a line and the four sizes a parent can ask for.
(Size, double, double, double, double) measures(RenderBox box, double width) =>
    (
      box.size,
      box.getMinIntrinsicWidth(double.infinity),
      box.getMaxIntrinsicWidth(double.infinity),
      box.getMinIntrinsicHeight(width),
      box.getMaxIntrinsicHeight(width),
    );

/// Each frame and how far the first letter has yet to slide.
Future<List<(Seen, Offset)>> sliding(WidgetTester t) async {
  await waitForFlow(t);
  final motion = shapeOf(t).motion;
  final frames = <(Seen, Offset)>[];
  for (var i = 0; i < 90 && !motion.isAtRest; i++) {
    final frame = await see(t);
    final by =
        motion.flow?.stills.firstWhere((s) => s.$1 == 0).$2 ?? Offset.zero;
    frames.add((frame, by));
  }
  expect(motion.isAtRest, isTrue);
  return frames;
}
