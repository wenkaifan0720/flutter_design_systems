import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  Widget path({double width = 330}) => SizedBox(
    width: width,
    child: const GlassDescriptionList(
      margin: EdgeInsets.zero,
      header: Text('The path'),
      items: [
        GlassDescription(term: Text('Length'), detail: Text('5.8 km')),
        GlassDescription(term: Text('Climb'), detail: Text('90 m')),
        GlassDescription(term: Text('Dogs'), detail: Text('On a lead')),
      ],
    ),
  );

  testWidgets(
    'each term at the start and its detail at the end of its row, in grey; right to left the other way',
    (t) async {
      await t.pumpWidget(stage(path()));
      final list = t.getRect(find.byType(GlassDescriptionList));
      expect(t.getRect(find.text('Length')).left, lessThan(list.center.dx));
      expect(t.getRect(find.text('5.8 km')).right, greaterThan(list.center.dx));
      expect(
        t.getRect(find.text('5.8 km')).center.dy,
        closeTo(t.getRect(find.text('Length')).center.dy, 1),
      );
      final grey = t
          .widget<RichText>(
            find.descendant(
              of: find.text('5.8 km'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color;
      expect(grey, const Color(0x993C3C43));
      expect(
        t.getRect(find.text('Climb')).top,
        greaterThan(t.getRect(find.text('Length')).bottom),
      );
      await t.pumpWidget(stage(path(), way: TextDirection.rtl));
      expect(t.getRect(find.text('Length')).right, greaterThan(list.center.dx));
      expect(t.getRect(find.text('5.8 km')).left, lessThan(list.center.dx));
    },
  );

  testWidgets('at the largest text sizes a detail goes under its term', (
    t,
  ) async {
    // Taller than the screen, it lies in a scroll view as a page would hold it.
    await t.pumpWidget(stage(SingleChildScrollView(child: path()), text: 3));
    expect(
      t.getRect(find.text('5.8 km')).top,
      greaterThanOrEqualTo(t.getRect(find.text('Length')).bottom - 1),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('nothing on it answers a pointer or a tap', (t) async {
    await t.pumpWidget(stage(path()));
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(t.getCenter(find.text('Length')));
    await t.pumpAndSettle();
    expect(
      find
          .byType(MouseRegion)
          .evaluate()
          .where((e) => (e.widget as MouseRegion).cursor != MouseCursor.defer),
      isEmpty,
    );
    await mouse.removePointer();
  });

  testWidgets(
    'a screen reader hears each row as one, the term then its detail, and the header as a heading',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(path()));
      final row = t.getSemantics(find.text('Length')).getSemanticsData();
      expect(row.label, allOf(contains('Length'), contains('5.8 km')));
      expect(row.flagsCollection.isButton, isFalse);
      expect(
        t
            .getSemantics(find.text('The path'))
            .getSemanticsData()
            .flagsCollection
            .isHeader,
        isTrue,
      );
      heard.dispose();
    },
  );

  testWidgets('its words grow with the text size', (t) async {
    // The font's letters are as wide as its size, so the words' width is their size; lines keep Apple's leading, which grows less.
    await t.pumpWidget(stage(SingleChildScrollView(child: path())));
    final term = t.getSize(find.text('Length')).width,
        detail = t.getSize(find.text('5.8 km')).width;
    await t.pumpWidget(stage(SingleChildScrollView(child: path()), text: 2));
    expect(t.getSize(find.text('Length')).width, closeTo(2 * term, 1));
    expect(t.getSize(find.text('5.8 km')).width, closeTo(2 * detail, 1));
    expect(t.takeException(), isNull);
  });
}
