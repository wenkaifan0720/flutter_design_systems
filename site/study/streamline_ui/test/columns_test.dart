// Where two columns stand side by side, Tab goes down one before the other; and a
// screen reader hears each place Tab reaches.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_streamline/stint_streamline.dart';

import 'support.dart';

void main() {
  const w = StintWords();

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 1400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(StintStreamline(repository: StintRepository()));
    await tester.pumpAndSettle();
  }

  // Each place Tab reaches past the side column and under [top], until it comes
  // round.
  Future<List<Rect>> reached(WidgetTester tester, double top) async {
    final all = <Rect>[];
    FocusNode? first;
    for (var i = 0; i < 80; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final node = FocusManager.instance.primaryFocus!;
      if (node == first) break;
      first ??= node;
      if (node.rect.left > 272 && node.rect.top > top) all.add(node.rect);
    }
    return all;
  }

  // Time's views and weeks stand over both its columns.
  for (final (place, seam, top) in [
    (Place.time, 620.0, 150.0),
    (Place.settings, 850.0, 74.0),
  ]) {
    testWidgets('${place.name}: Tab goes down one column, then the other', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(say(w.place(place)).first);
      await tester.pumpAndSettle();
      final ends = [
        for (final r in await reached(tester, top)) r.center.dx > seam,
      ];
      expect(ends, containsAll([true, false]));
      expect(ends.indexOf(true), ends.lastIndexOf(false) + 1);
    });
  }

  testWidgets('Today: its figures are buttons, its chart takes the focus', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    for (final label in [w.openTasks, w.hoursThisWeek]) {
      expect(
        tester.getSemantics(find.text(label)),
        isSemantics(isButton: true, isFocusable: true, hasTapAction: true),
      );
    }
    expect(
      tester.getSemantics(find.bySemanticsLabel(w.logged)),
      isSemantics(isFocusable: true),
    );
    semantics.dispose();
  });
}
