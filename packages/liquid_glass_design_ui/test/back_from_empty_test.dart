import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A page that is empty under the finger goes back as a full one does (iOS and iPadOS 27.2: a page with a few words in its middle, pulled from
// beside them).
void main() {
  const ios = TargetPlatformVariant({TargetPlatform.iOS});
  const card = ValueKey('card');

  Future<void> push(
    WidgetTester t,
    Size size, {
    Key? from,
    bool still = false,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(reduceMotion: still);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(
      GlassApp(
        home: Builder(
          builder: (context) => Center(
            child: GlassSource(
              key: card,
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  GlassPageRoute<void>(
                    from: from,
                    builder: (_) => const Center(child: Text('Nothing here')),
                  ),
                ),
                child: const SizedBox(
                  width: 200,
                  height: 120,
                  child: Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.text('Nothing here'), findsOneWidget);
  }

  Future<void> pull(WidgetTester t, Offset from, Offset by) async {
    final finger = await t.startGesture(from);
    for (var i = 1; i <= 30; i++) {
      await finger.moveTo(
        from + by * (i / 30),
        timeStamp: Duration(milliseconds: 16 * i),
      );
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 400));
    await finger.up(timeStamp: const Duration(milliseconds: 900));
    await t.pumpAndSettle();
  }

  for (final (name, size) in [
    ('an iPhone', const Size(402, 874)),
    ('an iPad', const Size(834, 1210)),
  ]) {
    testWidgets('pulled from where it is empty, on $name', (t) async {
      await push(t, size);
      await pull(t, const Offset(90, 200), const Offset(280, 0));
      expect(find.text('Nothing here'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
    }, variant: ios);

    testWidgets('grown out of a card, to the side and down, on $name', (
      t,
    ) async {
      for (final by in [const Offset(280, 0), const Offset(0, 420)]) {
        await push(t, size, from: card);
        await pull(t, const Offset(90, 200), by);
        expect(find.text('Nothing here'), findsNothing, reason: '$by');
      }
    }, variant: ios);
  }

  testWidgets(
    'one that would grow out of something that is not there, or with less motion, goes back as a plain one',
    (t) async {
      await push(t, const Size(402, 874), from: const ValueKey('nowhere'));
      await pull(t, const Offset(90, 200), const Offset(280, 0));
      expect(find.text('Nothing here'), findsNothing);
      await push(t, const Size(402, 874), from: card, still: true);
      await pull(t, const Offset(90, 200), const Offset(280, 0));
      expect(find.text('Nothing here'), findsNothing);
    },
    variant: ios,
  );

  testWidgets('it follows the finger there, 12 points behind it', (t) async {
    await push(t, const Size(402, 874));
    final at = t.getTopLeft(find.text('Nothing here')).dx,
        finger = await t.startGesture(const Offset(90, 200));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(10, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(
      t.getTopLeft(find.text('Nothing here')).dx - at,
      moreOrLessEquals(88, epsilon: .5),
    );
    await finger.up();
    await t.pumpAndSettle();
  }, variant: ios);

  testWidgets('pulled a little it comes back, and a tap there does nothing', (
    t,
  ) async {
    await push(t, const Size(402, 874));
    await pull(t, const Offset(90, 200), const Offset(80, 0));
    expect(find.text('Nothing here'), findsOneWidget);
    await t.tapAt(const Offset(200, 430));
    await t.pumpAndSettle();
    expect(find.text('Nothing here'), findsOneWidget);
  }, variant: ios);
}
