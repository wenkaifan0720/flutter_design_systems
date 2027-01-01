import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Menus with more rows than fit. The numbers are from our captures of SwiftUI's menus of 24 rows on iOS and iPadOS 27.2: 520 points high at
// most, a picker's with its choice in the middle and any other from its top, and a finger that moves scrolls them.
void main() {
  late List<int> chosen;
  late ScrollController page;

  Future<void> show(
    WidgetTester t, {
    int rows = 24,
    int? checked,
    Size size = const Size(402, 874),
    Alignment at = Alignment.topCenter,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    chosen = [];
    page = ScrollController();
    addTearDown(page.dispose);
    await t.pumpWidget(
      GlassApp(
        home: GlassScope(
          child: ListView(
            controller: page,
            children: [
              SizedBox(
                height: size.height,
                child: Align(
                  alignment: at,
                  child: GlassMenu(
                    semanticLabel: 'More',
                    items: [
                      for (var i = 0; i < rows; i++)
                        GlassMenuItem(
                          label: 'Row $i',
                          checked: checked == null ? null : i == checked,
                          onPressed: () => chosen.add(i),
                        ),
                    ],
                    child: const SizedBox.square(dimension: 44),
                  ),
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
  }

  Finder menu() => find.byType(GlassRows);
  Finder row(int i) => find.text('Row $i');
  Rect glass(WidgetTester t) => t.getRect(
    find.ancestor(of: menu(), matching: find.byType(Scrollable)).first,
  );
  ScrollPosition list() => Scrollable.of(menu().evaluate().single).position;

  Future<void> open(WidgetTester t) async {
    await t.tap(find.byType(GlassMenu));
    await t.pumpAndSettle();
  }

  for (final (name, size, height) in [
    ('phone', const Size(402, 874), 520.0),
    ('phone on its side', const Size(874, 402), 370.0),
    ('iPad', const Size(834, 1210), 520.0),
  ]) {
    for (final at in [
      Alignment.topCenter,
      Alignment.center,
      Alignment.bottomCenter,
    ]) {
      testWidgets(
        '$name, $at: it stops at $height points and scrolls to its last row',
        (t) async {
          await show(t, size: size, at: at);
          await open(t);
          expect(t.takeException(), isNull);
          expect(list().viewportDimension, height);
          // The first row is at the button, and so is what shows first.
          final up = at == Alignment.bottomCenter;
          expect(row(0).hitTestable(), findsOneWidget);
          expect(
            t.getCenter(row(0)).dy,
            up
                ? greaterThan(glass(t).bottom - 40)
                : lessThan(glass(t).top + 40),
          );
          await t.dragFrom(glass(t).center, Offset(0, up ? 900 : -900));
          await t.pumpAndSettle();
          expect(chosen, isEmpty);
          expect(page.offset, 0);
          await t.tap(row(23));
          await t.pumpAndSettle();
          expect(chosen, [23]);
        },
      );
    }
  }

  testWidgets('with a check it opens at its top, wherever the check is', (
    t,
  ) async {
    for (final checked in [3, 8, 17]) {
      await show(t, checked: checked);
      await open(t);
      expect(list().pixels, 0);
      expect(t.getCenter(row(0)).dy, lessThan(glass(t).top + 40));
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets("a picker's opens with its choice in the middle", (t) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874);
    addTearDown(t.view.reset);
    // The 9th would be in sight at its top too.
    for (final value in [8, 12]) {
      await t.pumpWidget(
        GlassApp(
          home: Center(
            child: GlassMenuPicker<int>(
              value: value,
              options: [for (var i = 0; i < 24; i++) i],
              labelOf: (i) => 'Row $i',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await t.tap(find.byType(GlassMenuPicker<int>));
      await t.pumpAndSettle();
      final chosen = find.descendant(of: menu(), matching: row(value));
      expect(
        t.getCenter(chosen).dy,
        moreOrLessEquals(glass(t).center.dy, epsilon: 1),
      );
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'the finger that opened it chooses a row of a short one, none of a long one',
    (t) async {
      for (final (rows, picks) in [
        (5, [2]),
        (24, <int>[]),
      ]) {
        await show(t, rows: rows);
        final finger = await t.startGesture(
          t.getCenter(find.byType(GlassMenu)),
        );
        await t.pump(const Duration(milliseconds: 400));
        await t.pump(const Duration(seconds: 1));
        await finger.moveTo(t.getCenter(row(2)));
        await t.pump(const Duration(milliseconds: 100));
        await finger.up();
        await t.pumpAndSettle();
        expect(chosen, picks);
        expect(menu(), rows == 5 ? findsNothing : findsOneWidget);
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'a finger that rests on a row of a long one chooses it as it lifts',
    (t) async {
      await show(t);
      await open(t);
      final finger = await t.startGesture(t.getCenter(row(4)));
      await t.pump(const Duration(milliseconds: 600));
      await finger.up();
      await t.pumpAndSettle();
      expect(chosen, [4]);
    },
  );

  testWidgets(
    'at its end a finger that goes on chooses no row, one out of sight '
    'least of all',
    (t) async {
      await show(t);
      await open(t);
      list().jumpTo(list().maxScrollExtent);
      await t.pumpAndSettle();
      final sight = glass(t);
      // It lifts inside the menu, then over it, where the rows scrolled away would be.
      for (final way in [100.0, sight.height]) {
        await t.dragFrom(sight.center, Offset(0, -way));
        await t.pumpAndSettle();
        expect(chosen, isEmpty);
        expect(menu(), findsOneWidget);
      }
      // One that has rested on a row first, too.
      final finger = await t.startGesture(sight.center);
      await t.pump(const Duration(milliseconds: 300));
      await finger.moveTo(sight.topCenter - const Offset(0, 40));
      await t.pump();
      await finger.up();
      await t.pumpAndSettle();
      expect(chosen, isEmpty);
      expect(menu(), findsOneWidget);
    },
  );

  testWidgets('the arrows bring every row into sight; the page stays', (
    t,
  ) async {
    await show(t);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    for (var i = 0; i < 23; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pump();
    }
    await t.pumpAndSettle();
    expect(row(23).hitTestable(), findsOneWidget);
    expect(page.offset, 0);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(chosen, [23]);
  });

  testWidgets('a wheel scrolls it and not the page', (t) async {
    await show(t);
    await open(t);
    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(glass(t).center);
    await t.sendEventToBinding(mouse.scroll(const Offset(0, 120)));
    await t.pumpAndSettle();
    expect(list().pixels, 120);
    expect(page.offset, 0);
  });
}
