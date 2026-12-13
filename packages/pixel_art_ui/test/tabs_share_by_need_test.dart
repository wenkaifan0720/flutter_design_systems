// Tabs that share their row's width share it by need: no name is cut short,
// and names too long for the row together scroll along it.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _rows = {
  TextDirection.ltr: [
    ['Details', 'Comments (3)'],
    ['Order history', 'Order settings'],
    ['Overview', 'Supplier reconciliation', 'Activity', 'Closing notes'],
  ],
  TextDirection.rtl: [
    ['التفاصيل', 'التعليقات (٣)'],
    ['سجل الطلبات', 'سجل الإعدادات'],
    ['نظرة عامة', 'تسوية حسابات الموردين', 'النشاط', 'ملاحظات ختامية'],
  ],
};

void main() {
  setUpAll(pixelLoadFonts);

  Future<void> show(
    WidgetTester tester,
    List<String> tabs,
    ValueNotifier<int> selected, {
    required double width,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 844);
    addTearDown(tester.view.reset);
    // Pixel reads the device's own text size.
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      PixelApp(
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: Center(
          child: ValueListenableBuilder<int>(
            valueListenable: selected,
            builder: (context, index, _) => PixelTabBar(
              tabs: [for (final tab in tabs) PixelTab(label: Text(tab))],
              selectedIndex: index,
              expand: true,
              onChanged: (value) => selected.value = value,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final direction in TextDirection.values) {
    for (final width in const [390.0, 820.0, 1440.0]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('every name is whole, $width wide at $scale, '
            '${direction.name}', (tester) async {
          for (final tabs in _rows[direction]!) {
            final selected = ValueNotifier(0);
            addTearDown(selected.dispose);
            await show(
              tester,
              tabs,
              selected,
              width: width,
              scale: scale,
              direction: direction,
            );
            for (final (index, name) in tabs.indexed) {
              selected.value = index;
              await tester.pumpAndSettle();
              for (final tab in tabs) {
                final words = tester.renderObject<RenderParagraph>(
                  find.descendant(
                    of: find.text(tab),
                    matching: find.byType(RichText),
                  ),
                );
                expect(words.didExceedMaxLines, isFalse, reason: tab);
                expect(
                  words.size.width,
                  greaterThanOrEqualTo(
                    words.getMaxIntrinsicWidth(double.infinity) - .5,
                  ),
                  reason: '$tab, with $name chosen',
                );
              }
              final chosen = tester.getRect(find.text(name));
              if (chosen.width > width - 40) continue;
              expect(chosen.left, greaterThanOrEqualTo(-.5), reason: name);
              expect(chosen.right, lessThanOrEqualTo(width + .5), reason: name);
            }
          }
        });
      }
    }
  }

  Rect tabOf(WidgetTester tester, String name) => tester.getRect(
    find.ancestor(of: find.text(name), matching: find.byType(PixelTabSurface)),
  );

  testWidgets('names that fit an even share have one each', (tester) async {
    final selected = ValueNotifier(0);
    addTearDown(selected.dispose);
    await show(tester, const ['Day', 'Week', 'Month'], selected, width: 820);
    final unit = PixelGrid.of(tester.element(find.byType(PixelTabBar))).unit;
    final (day, week, month) = (
      tabOf(tester, 'Day'),
      tabOf(tester, 'Week'),
      tabOf(tester, 'Month'),
    );
    // 404 art pixels for three: 135, 134, 135.
    expect(week.center.dx, 410);
    expect(day.width, month.width);
    expect((day.width - week.width).abs(), lessThanOrEqualTo(unit));
    expect(week.width, greaterThan(820 / 3 - 24));
    // A word stands on whole art pixels: in its tab's middle, or half an art
    // pixel to its start where the room either side is odd. Linux measures a
    // run of a pixel face a hair under its whole pixels (46 as 45.99994).
    for (final (name, tab) in [
      ('Day', day),
      ('Week', week),
      ('Month', month),
    ]) {
      expect(
        tester.getCenter(find.text(name)).dx,
        moreOrLessEquals(tab.center.dx, epsilon: unit / 2 + 1e-3),
        reason: name,
      );
    }
  });

  for (final direction in TextDirection.values) {
    for (final width in const [390.0, 391.0, 820.0, 821.0, 1440.0]) {
      testWidgets('tabs stand on whole art pixels, one apart, $width wide, '
          '${direction.name}', (tester) async {
        for (final tabs in _rows[TextDirection.ltr]!) {
          final selected = ValueNotifier(0);
          addTearDown(selected.dispose);
          await show(
            tester,
            tabs,
            selected,
            width: width,
            direction: direction,
          );
          final grid = PixelGrid.of(tester.element(find.byType(PixelTabBar)));
          final rects = [for (final tab in tabs) tabOf(tester, tab)]
            ..sort((a, b) => a.left.compareTo(b.left));
          final origin = rects.first.left;
          for (final (i, rect) in rects.indexed) {
            expect(
              grid.art(grid.round(rect.width)),
              rect.width,
              reason: '${tabs.join(', ')}: ${rect.width} wide',
            );
            if (i == 0) continue;
            expect(
              rect.left - rects[i - 1].right,
              grid.unit,
              reason: '${tabs.join(', ')}: gap before $i',
            );
            expect(
              grid.art(grid.round(rect.left - origin)),
              rect.left - origin,
              reason: tabs.join(', '),
            );
          }
        }
      });
    }
  }
}
