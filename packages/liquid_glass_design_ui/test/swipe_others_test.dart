import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// On iPhone (iOS 27.2 simulator, a List with .swipeActions), a tap on another row while one row's actions are open closes them
// and does nothing else: the row tapped opens on the next tap.
void main() {
  SceneBinding.instance;

  testWidgets(
    'a tap on another row while one is open closes it and does nothing else; the next tap opens that row',
    (t) async {
      final tapped = <String>[];
      t.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ListView(
              children: [
                for (final name in ['Proof', 'Confirm', 'Send'])
                  SizedBox(
                    height: 70,
                    child: GlassSwipeRow(
                      endActions: [
                        GlassSwipeAction(
                          label: 'Delete',
                          icon: const Icon(IconData(0xe000)),
                          destructive: true,
                          onPressed: () {},
                        ),
                      ],
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => tapped.add(name),
                        child: Center(child: Text(name)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      double at(String name) => t.getTopLeft(find.text(name)).dx;
      final rest = at('Proof');
      await t.timedDrag(
        find.text('Proof'),
        const Offset(-120, 0),
        const Duration(milliseconds: 400),
      );
      await t.pumpAndSettle();
      expect(at('Proof'), lessThan(rest - 40), reason: 'open');

      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      expect(at('Proof'), closeTo(rest, .5), reason: 'closed by the tap');
      expect(tapped, isEmpty, reason: 'the tap did nothing else');

      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      expect(tapped, ['Confirm']);
    },
  );

  testWidgets('an open row that is taken out leaves the others to answer', (
    t,
  ) async {
    final tapped = <String>[];
    Widget list(List<String> names) => MediaQuery(
      data: const MediaQueryData(size: Size(800, 600)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ListView(
          children: [
            for (final name in names)
              SizedBox(
                key: ValueKey(name),
                height: 70,
                child: GlassSwipeRow(
                  endActions: [
                    GlassSwipeAction(
                      label: 'Delete',
                      icon: const Icon(IconData(0xe000)),
                      onPressed: () {},
                    ),
                  ],
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => tapped.add(name),
                    child: Center(child: Text(name)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    await t.pumpWidget(list(['Proof', 'Confirm', 'Send']));
    await t.drag(find.text('Proof'), const Offset(-120, 0));
    await t.pumpAndSettle();
    await t.pumpWidget(list(['Confirm', 'Send']));
    expect(t.takeException(), isNull);
    await t.pump();
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(tapped, ['Send']);
  });

  testWidgets('a tap on another row with none open goes to the row', (t) async {
    final tapped = <String>[];
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ListView(
          children: [
            for (final name in ['Proof', 'Confirm'])
              SizedBox(
                height: 70,
                child: GlassSwipeRow(
                  endActions: [
                    GlassSwipeAction(
                      label: 'Delete',
                      icon: const Icon(IconData(0xe000)),
                      onPressed: () {},
                    ),
                  ],
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => tapped.add(name),
                    child: Center(child: Text(name)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    await t.tap(find.text('Confirm'));
    await t.tap(find.text('Proof'));
    expect(tapped, ['Confirm', 'Proof']);
  });

  testWidgets(
    'the open row\'s grey goes as the row closes, fast and then slow, gone by 0.45 s, not once its actions have gone',
    (t) async {
      const size = Size(390, 844);
      await ready(t, size: size);
      await t.pumpWidget(
        stage(
          size: size,
          color: const Color(0xFFFFFFFF),
          ListView(
            children: [
              for (final name in ['Proof', 'Confirm'])
                SizedBox(
                  height: 70,
                  child: GlassSwipeRow(
                    endActions: [
                      GlassSwipeAction(
                        label: 'Delete',
                        icon: const Icon(IconData(0xe000)),
                        destructive: true,
                        onPressed: () {},
                      ),
                    ],
                    child: Center(child: Text(name)),
                  ),
                ),
            ],
          ),
        ),
      );
      // How strong the grey card under the row's content is over the white page.
      Future<double> grey() async {
        final row = t.getRect(find.byType(GlassSwipeRow).first);
        final red = (await see(t)).colour(row.centerLeft + const Offset(4, 0));
        return (255 - red.first) / (255 - 0xE5);
      }

      await t.timedDrag(
        find.text('Proof'),
        const Offset(-120, 0),
        const Duration(milliseconds: 400),
      );
      await t.pumpAndSettle();
      expect(await grey(), 1);
      final finger = await t.startGesture(t.getCenter(find.text('Confirm')));
      await t.pump(const Duration(milliseconds: 40));
      expect(await grey(), greaterThan(.99), reason: 'not yet');
      await t.pump(const Duration(milliseconds: 120));
      final mid = await grey();
      expect(mid, lessThan(.6), reason: 'fast at first');
      await t.pump(const Duration(milliseconds: 300));
      expect(await grey(), lessThan(.01), reason: 'gone by 0.45 s');
      await finger.up();
      await t.pumpAndSettle();
    },
  );

  testWidgets(
    'each side opens as far as its own actions need, right to left as mirrored',
    (t) async {
      GlassSwipeAction action(String name) => GlassSwipeAction(
        label: name,
        icon: const Icon(IconData(0xe000)),
        onPressed: () {},
      );
      Future<double> open(TextDirection way, double by) async {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(size: Size(800, 600)),
            child: Directionality(
              textDirection: way,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  height: 70,
                  child: GlassSwipeRow(
                    startActions: [action('Pin')],
                    endActions: [action('Flag'), action('Move'), action('Bin')],
                    child: const Center(child: Text('Row')),
                  ),
                ),
              ),
            ),
          ),
        );
        final rest = t.getCenter(find.text('Row')).dx;
        await t.timedDrag(
          find.text('Row'),
          Offset(by, 0),
          const Duration(milliseconds: 400),
        );
        await t.pumpAndSettle();
        return t.getCenter(find.text('Row')).dx - rest;
      }

      final start = await open(TextDirection.ltr, 120),
          end = await open(TextDirection.ltr, -120);
      expect(start, greaterThan(40));
      expect(-end, greaterThan(start + 80), reason: 'three actions, not one');
      expect(
        await open(TextDirection.rtl, -120),
        moreOrLessEquals(-start, epsilon: .5),
      );
      expect(
        await open(TextDirection.rtl, 120),
        moreOrLessEquals(-end, epsilon: .5),
      );
    },
  );
}
