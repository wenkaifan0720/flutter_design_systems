// In a column of fields, a labelled checkbox's box and each radio's circle
// stand where Carbon puts them from the fields' edge (the box's
// margin-inline-start 3px, the circle's 2px: _checkbox.scss,
// _radio-button.scss), measured at native size (1 px a point), left to
// right and right to left; the row is the target, at Carbon's own height.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';
import 'support/pixels.dart';

final _shot = GlobalKey();

Widget _form(ValueChanged<bool?> tick, ValueChanged<String> choose) =>
    RepaintBoundary(
      key: _shot,
      child: Builder(
        builder: (context) => ColoredBox(
          color: CarbonTheme.of(context).colors.background,
          child: _fields(tick, choose),
        ),
      ),
    );

Widget _fields(ValueChanged<bool?> tick, ValueChanged<String> choose) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    const CarbonTextField(labelText: 'Title'),
    const SizedBox(height: CarbonSpacing.spacing06),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: CarbonCheckbox(
        value: false,
        onChanged: tick,
        label: const Text('Favourite'),
      ),
    ),
    const SizedBox(height: CarbonSpacing.spacing06),
    CarbonRadioGroup<String>(
      options: const ['Paper', 'Ebook'],
      groupValue: 'Paper',
      labelOf: (v) => v,
      onChanged: choose,
    ),
  ],
);

Rect _frame(WidgetTester tester, Finder of) => tester.getRect(
  find.descendant(of: of, matching: find.byType(CarbonFrame)).first,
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
      await pumpCarbon(
        tester,
        _form((v) => ticked = v, (_) {}),
        direction: direction,
      );
      final rtl = direction == TextDirection.rtl;
      double start(Rect r) => rtl ? r.right : r.left;
      final field = _frame(tester, find.byType(CarbonTextField));
      final label = tester.getRect(find.text('Title'));
      final box = _frame(tester, find.byType(CarbonCheckbox));
      final circle = _frame(tester, find.byType(CarbonRadioGroup<String>));
      expect(start(label), moreOrLessEquals(start(field), epsilon: 0.5));
      double inset(Rect r) => (start(r) - start(field)).abs();
      expect(
        inset(box),
        moreOrLessEquals(3, epsilon: 0.5),
        reason: 'the box stands ${(start(box) - start(field)).abs()} in',
      );
      expect(
        inset(circle),
        moreOrLessEquals(2, epsilon: 0.5),
        reason: 'the circle stands ${(start(circle) - start(field)).abs()} in',
      );

      // At native size, the first ink of the box's row stands 3 px in from
      // the first ink of the field's box, the radio's 2 px.
      final shot = await Shot.of(tester, _shot);
      final origin = tester.getTopLeft(find.byKey(_shot));
      final paper = CarbonTheme.of(tester.element(find.text('Title')))
          .colors
          .background;
      Rect local(Rect r) => r.shift(-origin);
      // Carbon's field-01 is near the paper: its box's own edge is the ink.
      final fieldInk =
          (rtl ? shot.width - local(field).right : local(field).left).round();
      final boxInk = _firstInk(shot, local(box), paper, rtl);
      final circleInk = _firstInk(shot, local(circle), paper, rtl);
      expect(
        (boxInk - fieldInk - 3).abs(),
        lessThanOrEqualTo(1),
        reason: 'box ink at $boxInk, field ink at $fieldInk',
      );
      expect(
        (circleInk - fieldInk - 2).abs(),
        lessThanOrEqualTo(1),
        reason: 'circle ink at $circleInk, field ink at $fieldInk',
      );

      // The row is the target, at Carbon's own size (no forced floor),
      // from the edge.
      final row = tester.getRect(find.byType(CarbonCheckbox));
      final words = tester.getRect(find.text('Favourite'));
      expect(
        row.height,
        moreOrLessEquals(math.max(20, words.height), epsilon: 0.5),
      );
      expect(start(row), moreOrLessEquals(start(field), epsilon: 0.5));
      await tester.tapAt(box.center);
      expect(ticked, isTrue);
      await tester.tap(find.text('Favourite'));
      expect(ticked, isTrue);
    });
  }

  // The label's text starts 30 in (padding-inline-start 20px + 10px), so 11
  // from the box's far edge (3 + 16).
  testWidgets("words stand 11 from the box's edge, as in Carbon", (
    tester,
  ) async {
    await pumpCarbon(tester, _form((_) {}, (_) {}));
    final box = _frame(tester, find.byType(CarbonCheckbox));
    final words = tester.getRect(find.text('Favourite'));
    expect(words.left - box.right, moreOrLessEquals(11, epsilon: 0.5));
  });
}
