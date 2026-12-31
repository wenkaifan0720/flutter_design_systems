import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A bar's menu button under a finger that stays on it: the menu opens beneath the finger, which goes on to a row and chooses it as it is let go.
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);

  Future<void> pump(
    WidgetTester t, {
    required bool head,
    bool alone = true,
  }) async {
    t.view
      ..physicalSize = const Size(420, 912)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final group = GlassButtonGroup(
      items: [
        if (!alone)
          GlassBarItem(
            icon: const SizedBox.square(dimension: 20),
            semanticLabel: 'Share',
            onPressed: () => chosen.add('share'),
          ),
        GlassBarItem.menu(
          icon: const SizedBox.square(dimension: 20),
          semanticLabel: 'More',
          menu: [
            for (final name in ['Rename', 'Duplicate', 'Delete'])
              GlassMenuItem(label: name, onPressed: () => chosen.add(name)),
          ],
        ),
      ],
    );
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(420, 912),
          padding: EdgeInsets.only(top: 68, bottom: 34),
          viewPadding: EdgeInsets.only(top: 68, bottom: 34),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScope(
            child: Overlay.wrap(
              child: Align(
                alignment: head ? Alignment.topCenter : Alignment.bottomCenter,
                child: head
                    ? GlassNavigationBar(trailing: [group])
                    : GlassToolbar(children: [const GlassBarSpacer(), group]),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  for (final head in [true, false]) {
    final bar = head ? 'title bar' : 'bar at the foot';

    testWidgets(
      'in a $bar it opens under the finger, which goes on to a row and chooses it',
      (t) async {
        await pump(t, head: head);
        final finger = await t.startGesture(
          t.getCenter(find.bySemanticsLabel('More')),
        );
        // Nothing scrolls there, so it opens after 180 ms.
        await t.pump(const Duration(milliseconds: 170));
        expect(find.text('Duplicate'), findsNothing, reason: 'a tap so far');
        await t.pump(const Duration(milliseconds: 20));
        await t.pumpAndSettle();
        expect(find.text('Duplicate'), findsOneWidget);
        await finger.moveTo(t.getCenter(find.text('Duplicate')));
        await t.pumpAndSettle();
        expect(chosen, isEmpty);
        await finger.up();
        await t.pumpAndSettle();
        expect(chosen, ['Duplicate']);
        expect(find.text('Duplicate'), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets('let go where it pressed, the menu stays, and a tap chooses', (
    t,
  ) async {
    await pump(t, head: true);
    final finger = await t.startGesture(
      t.getCenter(find.bySemanticsLabel('More')),
    );
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    await finger.up();
    await t.pumpAndSettle();
    expect(find.text('Duplicate'), findsOneWidget);
    expect(chosen, isEmpty);
    await t.tap(find.text('Duplicate'));
    await t.pumpAndSettle();
    expect(chosen, ['Duplicate']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    'the button beside it on the same glass opens nothing, however long it is held',
    (t) async {
      await pump(t, head: true, alone: false);
      final finger = await t.startGesture(
        t.getCenter(find.bySemanticsLabel('Share')),
      );
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
      expect(find.text('Duplicate'), findsNothing);
      await finger.up();
      await t.pumpAndSettle();
      expect(chosen, ['share']);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
