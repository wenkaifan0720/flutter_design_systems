import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A page gives under a finger also where all of it is in sight, as on iOS.
void main() {
  Future<void> show(WidgetTester t, Widget page) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(GlassApp(home: page));
    await t.pumpAndSettle();
  }

  Future<TestGesture> pull(WidgetTester t, double way, {double y = 500}) async {
    final finger = await t.startGesture(Offset(200, y));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(Offset(0, way / 10));
      await t.pump(const Duration(milliseconds: 16));
    }
    return finger;
  }

  Widget rows(ScrollController? scroll) => SingleChildScrollView(
    controller: scroll,
    child: const Column(children: [Text('One'), Text('Two')]),
  );

  for (final large in [true, false]) {
    testWidgets('under a bar, large $large', (t) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(
        t,
        Stack(
          children: [
            Positioned.fill(child: rows(scroll)),
            GlassNavigationBar(
              title: const Text('Chats'),
              large: large,
              controller: scroll,
            ),
          ],
        ),
      );
      for (final way in [120.0, -120.0]) {
        final finger = await pull(t, way);
        expect(scroll.offset * way, isNegative);
        await finger.up();
        await t.pumpAndSettle();
        expect(scroll.offset, 0);
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets('a swiped row closes under a pull beside the list', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await show(
      t,
      Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.only(top: 200),
              child: GlassSwipeRow(
                endActions: [
                  GlassSwipeAction(
                    label: 'Delete',
                    icon: const SizedBox(),
                    onPressed: () {},
                  ),
                ],
                child: const SizedBox(
                  height: 60,
                  width: double.infinity,
                  child: Text('A row'),
                ),
              ),
            ),
          ),
          GlassNavigationBar(title: const Text('Chats'), controller: scroll),
        ],
      ),
    );
    final there = t.getTopLeft(find.text('A row'));
    await t.dragFrom(const Offset(300, 230), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('A row')).dx, lessThan(there.dx - 40));
    final finger = await pull(t, 60, y: 600);
    await finger.up();
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('A row')), there);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a talk, whose key stays away', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await show(
      t,
      GlassScope(
        child: GlassFollowEnd(controller: scroll, child: rows(scroll)),
      ),
    );
    final finger = await pull(t, 200);
    expect(scroll.offset, lessThan(-40));
    await t.pump(const Duration(milliseconds: 400));
    for (final key in t.widgetList<GlassButton>(find.byType(GlassButton))) {
      expect(key.shown, isFalse);
    }
    await finger.up();
    await t.pumpAndSettle();
    expect(scroll.offset, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a row of keys along a page, and a list of its own, stay', (
    t,
  ) async {
    final scroll = ScrollController(), own = ScrollController();
    addTearDown(scroll.dispose);
    addTearDown(own.dispose);
    await show(
      t,
      Column(
        children: [
          SingleChildScrollView(
            controller: scroll,
            scrollDirection: Axis.horizontal,
            child: const SizedBox(width: 100, height: 60),
          ),
          GlassNavigationBar(title: const Text('Chats'), controller: scroll),
          Expanded(child: rows(own)),
        ],
      ),
    );
    await t.dragFrom(const Offset(40, 30), const Offset(60, 0));
    expect(scroll.offset, 0);
    final finger = await pull(t, 120);
    expect(own.offset, 0);
    await finger.up();
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
