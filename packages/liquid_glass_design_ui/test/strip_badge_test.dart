import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

// A strip shows its tabs' names without their signs. What marks a sign, a number or a dot, stands at the end of the name there, as on an iPad.
void main() {
  const sign = SizedBox.square(dimension: 24);
  Widget strip(
    Widget places, {
    int index = 0,
    GlassDevice device = GlassDevice.mobile,
    TextDirection way = TextDirection.ltr,
  }) => GlassApp(
    device: device,
    home: Directionality(
      textDirection: way,
      child: Align(
        alignment: Alignment.topCenter,
        child: GlassTabBar.strip(
          tabs: [
            const GlassTab(label: 'Today', icon: sign),
            GlassTab(label: 'Places', icon: places),
            const GlassTab(label: 'Notes', icon: sign),
          ],
          index: index,
          onChanged: (_) {},
        ),
      ),
    ),
  );

  Future<void> show(WidgetTester t, Widget app) async {
    await t.runAsync(GlassPrograms.load);
    t.view
      ..physicalSize = const Size(834, 1210)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app);
    await t.pump(const Duration(seconds: 1));
  }

  Rect disc(WidgetTester t) => t.getRect(
    find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is ShapeDecoration &&
          (w.decoration as ShapeDecoration).color == const Color(0xFFFF383C),
    ),
  );
  Rect name(WidgetTester t, String label) => t.getRect(find.text(label).first);

  testWidgets('a number stands at the end of the name, two under the glass', (
    t,
  ) async {
    for (final index in [0, 1]) {
      await show(
        t,
        strip(const GlassBadge(count: 3, child: sign), index: index),
      );
      expect(find.text('3'), findsOneWidget);
      final glass = t.getRect(find.byType(GlassTabBar)), at = disc(t);
      expect(at.height, moreOrLessEquals(18.33, epsilon: .01));
      expect(at.left, moreOrLessEquals(name(t, 'Places').right + .5));
      expect(at.top, moreOrLessEquals(glass.top + 2));
    }
  });

  testWidgets('right to left it stands at the other end', (t) async {
    await show(
      t,
      strip(const GlassBadge(count: 3, child: sign), way: TextDirection.rtl),
    );
    expect(disc(t).right, moreOrLessEquals(name(t, 'Places').left - .5));
  });

  testWidgets(
    'a tab is as wide with a number as without, and its sign stays out',
    (t) async {
      await show(t, strip(sign));
      final wide = t.getSize(find.byType(GlassTabBar)),
          notes = name(t, 'Notes').left;
      for (final badge in const [
        GlassBadge(count: 0, child: sign),
        GlassBadge(count: 128, child: sign),
        GlassBadge.dot(child: sign),
      ]) {
        await show(t, strip(badge));
        expect(t.getSize(find.byType(GlassTabBar)), wide);
        expect(name(t, 'Notes').left, notes);
        expect(find.byWidget(sign), findsNothing);
      }
      expect(
        disc(t).size,
        within(distance: .01, from: const Size.square(18.33)),
      );
    },
  );

  testWidgets('a number on another page of tabs is not there before it', (
    t,
  ) async {
    final shown = find.text('7');
    await show(
      t,
      GlassApp(
        device: GlassDevice.mobile,
        home: Align(
          alignment: Alignment.topCenter,
          child: GlassTabBar.strip(
            tabs: [
              for (var i = 0; i < 12; i++)
                GlassTab(
                  label: 'Tab $i',
                  icon: i == 11
                      ? const GlassBadge(count: 7, child: sign)
                      : sign,
                ),
            ],
            index: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(shown, findsNothing);
    for (var i = 0; i < 8 && shown.evaluate().isEmpty; i++) {
      await t.tap(find.bySemanticsLabel('Next page'));
      await t.pumpAndSettle();
    }
    expect(shown, findsOneWidget);
    expect(disc(t).left, greaterThan(name(t, 'Tab 11').right));
  });

  testWidgets("with a Mac's sizes it is as small as its bar's", (t) async {
    await show(
      t,
      strip(
        const GlassBadge(count: 3, child: sign),
        device: GlassDevice.desktop,
      ),
    );
    final glass = t.getRect(find.byType(GlassTabBar)), at = disc(t);
    expect(at.height, moreOrLessEquals(15, epsilon: .01));
    expect(at.top, greaterThanOrEqualTo(glass.top));
    expect(at.bottom, lessThan(glass.bottom));
  });
}
