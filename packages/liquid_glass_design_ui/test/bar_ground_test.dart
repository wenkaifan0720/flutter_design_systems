import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What lies under a bar at the top is out of reach there: a tap beside its title and its buttons is the bar's, as on an iPhone and an iPad, where
// it takes the page to its top (iOS 27.2), and on a Mac, where neither a click nor a wheel reaches the list (macOS 27.3).
void main() {
  late List<String> did;
  late ScrollController scroll;

  Future<void> show(
    WidgetTester t, {
    Size size = const Size(402, 874),
    EdgeInsets safe = const EdgeInsets.only(top: 62, bottom: 34),
    bool mac = false,
    bool hides = false,
    bool known = true,
    double offset = 400,
    double before = 0,
  }) async {
    did = [];
    scroll = ScrollController(initialScrollOffset: offset);
    addTearDown(scroll.dispose);
    await ready(t, size: size);
    final page = MediaQuery(
      data: MediaQueryData(size: size, padding: safe),
      child: Stack(
        children: [
          ListView.builder(
            controller: scroll,
            padding: EdgeInsets.only(top: before),
            itemExtent: 44,
            itemCount: 100,
            itemBuilder: (context, i) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => did.add('row $i'),
              onSecondaryTap: () => did.add('menu of row $i'),
              child: Text('$i'),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(
              title: const Text('Title'),
              controller: known ? scroll : null,
              hidesOnScroll: hides,
              trailing: [
                GlassButtonGroup(
                  items: [
                    GlassBarItem(
                      icon: const SizedBox(width: 18, height: 18),
                      semanticLabel: 'Add',
                      onPressed: () => did.add('add'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: mac ? GlassSizes.desktop(child: page) : page,
      ),
    );
    await t.pump(const Duration(milliseconds: 600));
  }

  for (final (name, size, safe, foot) in [
    (
      'a phone',
      const Size(402, 874),
      const EdgeInsets.only(top: 62, bottom: 34),
      116.0,
    ),
    (
      'an iPad',
      const Size(820, 1180),
      const EdgeInsets.only(top: 32, bottom: 20),
      86.0,
    ),
  ]) {
    testWidgets('a tap beside its title on $name goes to the top', (t) async {
      await show(t, size: size, safe: safe);
      await t.tapAt(Offset(size.width * .25, foot - 30));
      await t.pumpAndSettle();
      expect(did, isEmpty);
      expect(scroll.offset, 0);
      // So does one on its words.
      scroll.jumpTo(400);
      await t.pump();
      await t.tap(find.text('Title'));
      await t.pumpAndSettle();
      expect(scroll.offset, 0);
      // Right under it the page has it, and the button its own.
      await t.tapAt(Offset(size.width * .25, foot + 2));
      await t.pumpAndSettle();
      expect(did, hasLength(1));
      await t.tap(find.bySemanticsLabel('Add'));
      await t.pumpAndSettle();
      expect(did.last, 'add');
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a drag from it on $name leaves the page where it is', (
      t,
    ) async {
      await show(t, size: size, safe: safe);
      await t.dragFrom(
        Offset(size.width * .25, foot - 30),
        const Offset(0, 160),
      );
      await t.pumpAndSettle();
      expect(scroll.offset, 400);
      expect(did, isEmpty);
      await t.dragFrom(
        Offset(size.width * .25, foot + 60),
        const Offset(0, 160),
      );
      await t.pumpAndSettle();
      expect(scroll.offset, lessThan(300));
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets(
    "one that isn't told of its list takes the page's own to its top, "
    "and not another column's",
    (t) async {
      await ready(t, size: const Size(820, 1180));
      final page = ScrollController(initialScrollOffset: 400);
      addTearDown(page.dispose);
      Widget column(String name) => ListView.builder(
        key: ValueKey(name),
        primary: true,
        itemExtent: 44,
        itemCount: 100,
        itemBuilder: (context, i) => Text('$name $i'),
      );
      await t.pumpWidget(
        GlassApp(
          debugShowCheckedModeBanner: false,
          home: PrimaryScrollController(
            controller: page,
            child: Row(
              children: [
                SizedBox(width: 300, child: column('Side')),
                Expanded(
                  child: Stack(
                    children: [
                      column('Page'),
                      const Align(
                        alignment: Alignment.topCenter,
                        child: GlassNavigationBar(title: Text('Title')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 600));
      final [side, list] = [
        for (final name in ['Side', 'Page'])
          t
              .state<ScrollableState>(
                find.descendant(
                  of: find.byKey(ValueKey(name)),
                  matching: find.byType(Scrollable),
                ),
              )
              .position,
      ];
      await t.tapAt(const Offset(400, 20));
      await t.pumpAndSettle();
      expect(list.pixels, 0);
      expect(side.pixels, 400);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final (name, size, safe, mac) in [
    (
      'a phone',
      const Size(402, 874),
      const EdgeInsets.only(top: 62, bottom: 34),
      false,
    ),
    (
      'an iPad',
      const Size(820, 1180),
      const EdgeInsets.only(top: 32, bottom: 20),
      false,
    ),
    ('a Mac', const Size(900, 600), EdgeInsets.zero, true),
  ]) {
    for (final known in [true, false]) {
      testWidgets(
        'at rest the first row under it is free to its top on $name'
        '${known ? '' : ', without a controller too'}',
        (t) async {
          final top = safe.top + GlassBarPlace.top.height + 8;
          await show(
            t,
            size: size,
            safe: safe,
            mac: mac,
            known: known,
            offset: 0,
            before: top,
          );
          final kind = mac ? PointerDeviceKind.mouse : PointerDeviceKind.touch;
          await t.tapAt(Offset(size.width * .25, top + .5), kind: kind);
          await t.pumpAndSettle();
          expect(did, ['row 0']);
          // Over it is the bar's glass.
          await t.tapAt(Offset(size.width * .25, top - 12), kind: kind);
          await t.pumpAndSettle();
          expect(did, ['row 0']);
          if (!known) return;
          // Once it has gone under the bar, it is out of reach to the foot of the bar's edge.
          scroll.jumpTo(20);
          await t.pumpAndSettle();
          await t.tapAt(Offset(size.width * .25, top + .5), kind: kind);
          await t.pumpAndSettle();
          expect(did, ['row 0']);
        },
        variant: TargetPlatformVariant.only(
          mac ? TargetPlatform.macOS : TargetPlatform.iOS,
        ),
      );
    }
  }

  testWidgets('on a Mac neither a click nor a wheel goes through it', (
    t,
  ) async {
    await show(t, size: const Size(900, 600), safe: EdgeInsets.zero, mac: true);
    const beside = Offset(250, 26), under = Offset(250, 62);
    for (final (at, buttons) in [
      (beside, kPrimaryButton),
      (beside, kSecondaryButton),
    ]) {
      await t.tapAt(at, kind: PointerDeviceKind.mouse, buttons: buttons);
      await t.pumpAndSettle();
    }
    expect(did, isEmpty);
    expect(scroll.offset, 400);
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    for (final (at, to) in [(beside, 400.0), (under, 460.0)]) {
      mouse.hover(at);
      await t.sendEventToBinding(mouse.scroll(const Offset(0, 60)));
      await t.pumpAndSettle();
      expect(scroll.offset, to);
    }
    await t.tapAt(under, kind: PointerDeviceKind.mouse);
    expect(did, hasLength(1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('once it has gone with the page, the page has its place', (
    t,
  ) async {
    await show(t, hides: true);
    await t.dragFrom(const Offset(200, 700), const Offset(0, -300));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(100, 90));
    await t.pumpAndSettle();
    expect(did, hasLength(1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
