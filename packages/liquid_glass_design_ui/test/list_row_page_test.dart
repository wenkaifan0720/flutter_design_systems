import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'scene.dart';

// A row that opens a page belongs to that page's movement, as an iPhone's does. The numbers are read off films of iOS.
void main() {
  final nav = GlobalKey<NavigatorState>(), oak = GlobalKey(), row = GlobalKey();
  const source = ValueKey('source');

  Widget next() => ColoredBox(key: oak, color: const Color(0xFFFFFFFF));

  Future<void> open(
    WidgetTester t, {
    required VoidCallback tap,
    bool calm = false,
    Widget Function(Widget list)? around,
    TargetPlatform platform = TargetPlatform.iOS,
  }) async {
    await ready(t, size: const Size(440, 480));
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(reduceMotion: calm);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final list = GlassList(
      children: [
        GlassListSection(
          children: [
            GlassSource(
              key: source,
              shape: const GlassShape.rounded(20),
              child: GlassListRow(
                key: row,
                title: const Text('Oak'),
                onTap: tap,
              ),
            ),
            for (var i = 0; i < 20; i++)
              GlassListRow(title: Text('Tree $i'), onTap: () {}),
          ],
        ),
      ],
    );
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: GlassApp(
          navigatorKey: nav,
          debugShowCheckedModeBanner: false,
          home: around?.call(list) ?? list,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // How grey the row is: 0 at rest, 1 held down.
  double grey(WidgetTester t) {
    final paint = t.widget<CustomPaint>(
      find
          .descendant(
            of: find.byKey(row, skipOffstage: false),
            matching: find.byWidgetPredicate(
              (w) =>
                  '${w is CustomPaint ? w.painter.runtimeType : 0}' ==
                  '_HeldPainter',
              skipOffstage: false,
            ),
            skipOffstage: false,
          )
          .first,
    );
    return ((paint.painter! as dynamic).held as Animation<double>).value;
  }

  // How much of its way back the page has gone.
  double gone(WidgetTester t) => t.getTopLeft(find.byKey(oak)).dx / 440;

  // Apple's row by how much of its way back the page has gone, whether a tap, a flick or a slow finger moves it.
  const apple = [
    (0, 1),
    (.09, .83),
    (.114, .78),
    (.167, .665),
    (.22, .52),
    (.28, .42),
    (.34, .26),
    (.4, .2),
    (.46, .13),
    (.51, .1),
    (.57, .09),
    (.62, .05), //
    (.66, .02), (.7, 0), (1, 0),
  ];
  double applesAt(double gone) {
    final i = apple.indexWhere((p) => p.$1 >= gone), b = apple[i];
    if (i == 0) return b.$2.toDouble();
    final a = apple[i - 1];
    return lerpDouble(a.$2, b.$2, (gone - a.$1) / (b.$1 - a.$1))!;
  }

  void push() =>
      nav.currentState!.push(GlassPageRoute<void>(builder: (_) => next()));

  testWidgets('it turns grey as its page comes and pales as the page goes', (
    t,
  ) async {
    await open(t, tap: push);
    await t.tap(find.text('Oak'));
    expect(grey(t), 0, reason: 'before the page sets off');
    await t.pump();
    var now = 0;
    for (final (at, there) in [
      (35, .09),
      (49, .14),
      (67, .33),
      (90, .47),
      (110, .62),
      (135, .72),
      (158, .83),
      (222, .98), //
    ]) {
      await t.pump(Duration(milliseconds: at - now));
      now = at;
      expect(grey(t), closeTo(there, .1), reason: 'after $at ms');
    }
    await t.pumpAndSettle();
    expect(grey(t), 1, reason: 'under the page');
    nav.currentState!.pop();
    await t.pump();
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (find.byKey(oak).evaluate().isEmpty) break;
      expect(grey(t), closeTo(applesAt(gone(t)), .06), reason: '${gone(t)}');
    }
    await t.pumpAndSettle();
    expect(grey(t), closeTo(0, .001));
    // And so again.
    await t.tap(find.text('Oak'));
    await t.pumpAndSettle();
    expect(grey(t), 1);
  });

  testWidgets(
    'under a finger it goes with the page, and comes again as the page stays',
    (t) async {
      await open(t, tap: push);
      await t.tap(find.text('Oak'));
      await t.pumpAndSettle();
      final finger = await t.startGesture(const Offset(4, 300));
      for (final to in [40.0, 90.0, 170.0, 260.0, 120.0]) {
        await finger.moveTo(Offset(4 + to, 300));
        await t.pump(const Duration(milliseconds: 200));
        expect(grey(t), closeTo(applesAt(gone(t)), .06), reason: '${gone(t)}');
      }
      await finger.moveTo(const Offset(24, 300));
      await t.pump(const Duration(milliseconds: 400));
      await finger.up();
      await t.pumpAndSettle();
      expect(gone(t), 0);
      expect(grey(t), 1);
      await t.flingFrom(const Offset(4, 300), const Offset(300, 0), 1500);
      await t.pumpAndSettle();
      expect(find.byKey(oak), findsNothing);
      expect(grey(t), 0);
    },
  );

  testWidgets('turned round half way it goes on from as grey as it is', (
    t,
  ) async {
    await open(t, tap: push);
    await t.tap(find.text('Oak'));
    await t.pump();
    // Gone in its first picture, it leaves nothing.
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(grey(t), closeTo(0, .001));
    await t.tap(find.text('Oak'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    var was = grey(t);
    expect(was, inExclusiveRange(.3, .7));
    nav.currentState!.pop();
    await t.pump();
    expect(grey(t), closeTo(was, .02));
    while (find.byKey(oak).evaluate().isNotEmpty) {
      await t.pump(const Duration(milliseconds: 16));
      expect(grey(t), lessThanOrEqualTo(was + .001));
      was = grey(t);
    }
    expect(grey(t), 0);
  });

  testWidgets(
    'a finger that rests greys it after .15 s, and one that moves away at once no longer',
    (t) async {
      await open(t, tap: push);
      var finger = await t.startGesture(t.getCenter(find.text('Oak')));
      await t.pump(const Duration(milliseconds: 140));
      expect(grey(t), 0);
      await t.pump(const Duration(milliseconds: 20));
      expect(grey(t), 1);
      // Let go, it stays so under its page.
      await finger.up();
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 50));
        expect(grey(t), 1);
      }
      nav.currentState!.pop();
      await t.pumpAndSettle();
      finger = await t.startGesture(t.getCenter(find.text('Oak')));
      await t.pump(const Duration(milliseconds: 200));
      expect(grey(t), 1);
      await finger.moveBy(const Offset(0, -30));
      await t.pump();
      expect(grey(t), 0);
      await finger.up();
      await t.pumpAndSettle();
      expect(find.byKey(oak), findsNothing);
    },
  );

  testWidgets('a mouse greys it at once', (t) async {
    await open(t, tap: () {});
    final mouse = await t.startGesture(
      t.getCenter(find.text('Oak')),
      kind: PointerDeviceKind.mouse,
    );
    await t.pump();
    expect(grey(t), 1);
    await mouse.up();
    await t.pumpAndSettle();
    expect(grey(t), closeTo(0, .001));
  });

  testWidgets('a tap that opens no page greys it for a moment', (t) async {
    late BuildContext home;
    for (final tap in [
      () {},
      () => unawaited(
        showGlassAlert(
          home,
          title: 'Sure?',
          actions: [GlassAlertAction(label: 'OK', onPressed: () {})],
        ),
      ),
    ]) {
      await open(
        t,
        tap: tap,
        around: (list) => Builder(
          builder: (context) {
            home = context;
            return list;
          },
        ),
      );
      await t.tap(find.text('Oak'));
      await t.pump();
      expect(grey(t), 1);
      await t.pumpAndSettle();
      expect(grey(t), closeTo(0, .001));
    }
    // A page that comes long after has nothing to do with it.
    push();
    await t.pumpAndSettle();
    expect(grey(t), closeTo(0, .001));
  });

  testWidgets('a page that opens a little later takes it along too', (t) async {
    await open(t, tap: () => Timer(const Duration(milliseconds: 150), push));
    await t.tap(find.text('Oak'));
    await t.pump(const Duration(milliseconds: 140));
    expect(grey(t), greaterThan(.5));
    await t.pump(const Duration(milliseconds: 20));
    await t.pumpAndSettle();
    expect(grey(t), 1);
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(grey(t), closeTo(0, .001));
  });

  testWidgets('so does one over the navigator its list is in', (t) async {
    await open(
      t,
      tap: push,
      around: (list) => Navigator(
        onGenerateRoute: (_) => GlassPageRoute<void>(builder: (_) => list),
      ),
    );
    await t.tap(find.text('Oak'));
    await t.pumpAndSettle();
    expect(grey(t), 1);
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(grey(t), closeTo(0, .001));
  });

  testWidgets('under a page that grows out of it it stays as it is', (t) async {
    await open(
      t,
      tap: () => unawaited(
        nav.currentState!.push(
          GlassPageRoute<void>(from: source, builder: (_) => next()),
        ),
      ),
    );
    await t.tap(find.text('Oak'));
    for (var i = 0; i < 12; i++) {
      expect(grey(t), 0, reason: 'picture $i');
      await t.pump(const Duration(milliseconds: 40));
    }
    await t.pumpAndSettle();
    expect(find.byKey(oak), findsOne);
    nav.currentState!.pop();
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    expect(grey(t), 0);
    await t.pumpAndSettle();
  });

  testWidgets('with Reduce Motion it is plain as soon as the page goes back', (
    t,
  ) async {
    await open(t, tap: push, calm: true);
    await t.tap(find.text('Oak'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(grey(t), closeTo(.52, .1));
    await t.pumpAndSettle();
    expect(grey(t), 1);
    nav.currentState!.pop();
    await t.pump();
    await t.pump(const Duration(milliseconds: 16));
    expect(find.byKey(oak), findsOne);
    expect(grey(t), 0);
    await t.pumpAndSettle();
    expect(grey(t), 0);
  });
}
