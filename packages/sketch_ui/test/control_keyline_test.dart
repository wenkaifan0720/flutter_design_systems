// In a column of fields, a labelled checkbox's box and each radio's circle
// stand on the fields' edge, where a field's box and its label start,
// measured at native size (1 px a point), left to right and right to left;
// the row is the target, its wash reaching past the edge outward. Their
// 40 px face had been laid out whole, so the box stood 10 px in from the
// fields.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';
import 'support/pixels.dart';

final _shot = GlobalKey();

Widget _form(ValueChanged<bool?> tick, ValueChanged<String> choose) =>
    RepaintBoundary(
      key: _shot,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SketchTextField(labelText: 'Title'),
          const SizedBox(height: SketchSpacing.large),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SketchCheckbox(
              value: false,
              onChanged: tick,
              label: const Text('Favourite'),
            ),
          ),
          const SizedBox(height: SketchSpacing.large),
          SketchRadioGroup<String>(
            options: const ['Paper', 'Ebook'],
            groupValue: 'Paper',
            labelOf: (v) => v,
            onChanged: choose,
          ),
        ],
      ),
    );

Rect _frame(WidgetTester tester, Finder of) => tester.getRect(
  find.descendant(of: of, matching: find.byType(SketchFrame)).first,
);

// The first column from the start edge, in [rows], whose pixel is not the
// paper.
int _firstInk(Shot shot, Rect rows, Color paper, bool rtl) {
  for (var i = 0; i < shot.width; i++) {
    final x = rtl ? shot.width - 1 - i : i;
    for (var y = rows.top.floor(); y < rows.bottom.ceil(); y++) {
      if (apart(shot.at(x, y), paper) > 60) return i;
    }
  }
  return -1;
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets("${direction.name}: a labelled checkbox's box and a radio's "
        "circle stand on the fields' edge", (tester) async {
      bool? ticked;
      await pumpSketch(
        tester,
        _form((v) => ticked = v, (_) {}),
        direction: direction,
      );
      final rtl = direction == TextDirection.rtl;
      double start(Rect r) => rtl ? r.right : r.left;
      final field = _frame(tester, find.byType(SketchTextField));
      final label = tester.getRect(find.text('Title'));
      final box = _frame(tester, find.byType(SketchCheckbox));
      final circle = _frame(tester, find.byType(SketchRadioGroup<String>));
      expect(start(label), moreOrLessEquals(start(field), epsilon: 0.5));
      expect(
        start(box),
        moreOrLessEquals(start(field), epsilon: 0.5),
        reason: 'the box stands ${(start(box) - start(field)).abs()} in',
      );
      expect(
        start(circle),
        moreOrLessEquals(start(field), epsilon: 0.5),
        reason: 'the circle stands ${(start(circle) - start(field)).abs()} in',
      );

      // At native size, the first ink of the box's row and of the radio's
      // is the first ink of the field's box.
      final shot = await Shot.of(tester, _shot);
      final origin = tester.getTopLeft(find.byKey(_shot));
      final paper = SketchTheme.of(tester.element(find.text('Title')))
          .colors
          .paper;
      Rect local(Rect r) => r.shift(-origin);
      final fieldInk = _firstInk(shot, local(field).deflate(8), paper, rtl);
      final boxInk = _firstInk(shot, local(box), paper, rtl);
      final circleInk = _firstInk(shot, local(circle), paper, rtl);
      expect(
        (boxInk - fieldInk).abs(),
        lessThanOrEqualTo(1),
        reason: 'box ink at $boxInk, field ink at $fieldInk',
      );
      expect(
        (circleInk - fieldInk).abs(),
        lessThanOrEqualTo(1),
        reason: 'circle ink at $circleInk, field ink at $fieldInk',
      );

      // The row is the target: as tall as a finger's reach, from the edge.
      final row = tester.getRect(find.byType(SketchCheckbox));
      expect(row.height, greaterThanOrEqualTo(44));
      expect(start(row), moreOrLessEquals(start(field), epsilon: 0.5));
      await tester.tapAt(box.center);
      expect(ticked, isTrue);
      await tester.tap(find.text('Favourite'));
      expect(ticked, isTrue);
    });
  }

  testWidgets("words stand 14 from the box's edge, where they stood", (
    tester,
  ) async {
    await pumpSketch(tester, _form((_) {}, (_) {}));
    final box = _frame(tester, find.byType(SketchCheckbox));
    final words = tester.getRect(find.text('Favourite'));
    expect(words.left - box.right, moreOrLessEquals(14, epsilon: 0.5));
  });
}
