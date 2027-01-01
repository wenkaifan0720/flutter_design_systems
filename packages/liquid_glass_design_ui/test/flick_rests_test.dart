import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A finger often sends no move for a few hundredths of a second before it leaves, and a busy browser hands the lift over late. iOS throws the
// list all the same, a wheel too (iOS 27.2: 160 points at 1500 a second and .1 s without a move, 29 rows on).
void main() {
  final ios = const TargetPlatformVariant({TargetPlatform.iOS});

  Future<void> flick(WidgetTester t, Offset from, double way) async {
    final finger = await t.startGesture(from);
    for (var i = 1; i <= 8; i++) {
      await t.pump(const Duration(milliseconds: 16));
      await finger.moveTo(
        from + Offset(0, way * i / 8),
        timeStamp: Duration(milliseconds: 16 * i),
      );
    }
    await t.pump(const Duration(milliseconds: 100));
    await finger.up(timeStamp: const Duration(milliseconds: 228));
    await t.pumpAndSettle();
  }

  double goneIn(WidgetTester t, Finder list) => t
      .state<ScrollableState>(
        find.descendant(of: list, matching: find.byType(Scrollable)).first,
      )
      .position
      .pixels;

  testWidgets('a wheel runs on', (t) async {
    await ready(t);
    var at = 10;
    await t.pumpWidget(
      GlassApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, set) => GlassPicker(
              items: [for (var i = 0; i < 100; i++) '$i'],
              value: at,
              onChanged: (i) => set(() => at = i),
            ),
          ),
        ),
      ),
    );
    await flick(t, t.getCenter(find.byType(GlassPicker)), -160);
    expect(at, greaterThan(25));
  }, variant: ios);

  final rows = ListView(
    key: const Key('list'),
    children: [
      for (var i = 0; i < 200; i++) SizedBox(height: 44, child: Text('Row $i')),
    ],
  );

  testWidgets('a list on a sheet runs on', (t) async {
    await ready(t);
    await t.pumpWidget(
      GlassApp(
        home: GlassSheet(
          open: true,
          onOpenChanged: (_) {},
          content: (_) => SizedBox(height: 400, child: rows),
          child: const SizedBox.expand(),
        ),
      ),
    );
    await t.pumpAndSettle();
    final list = find.byKey(const Key('list'));
    await flick(t, t.getCenter(list), -160);
    expect(goneIn(t, list), greaterThan(400));
  }, variant: ios);

  testWidgets('a list on a page that came out of a card runs on', (t) async {
    await ready(t);
    late BuildContext page;
    await t.pumpWidget(
      GlassApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const Center(
              child: GlassSource(
                key: ValueKey('card'),
                child: SizedBox.square(dimension: 120),
              ),
            );
          },
        ),
      ),
    );
    Navigator.of(page).push(
      GlassPageRoute<void>(from: const ValueKey('card'), builder: (_) => rows),
    );
    await t.pumpAndSettle();
    final list = find.byKey(const Key('list'));
    await flick(t, t.getCenter(list), -160);
    expect(goneIn(t, list), greaterThan(400));
  }, variant: ios);
}
