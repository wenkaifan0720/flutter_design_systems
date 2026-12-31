import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Two fingers on a trackpad take a page back from anywhere on it, as "Swipe between pages" does on a Mac.
void main() {
  final nav = GlobalKey<NavigatorState>();

  Future<void> open(
    WidgetTester t, {
    bool rtl = false,
    bool desk = true,
  }) async {
    Widget page(String name) => ColoredBox(
      color: const Color(0xFFEEEEEE),
      child: Center(child: Text(name)),
    );
    final app = GlassApp(
      navigatorKey: nav,
      home: page('One'),
      builder: (context, child) => Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
    );
    t.view
      ..physicalSize = const Size(900, 700)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(desk ? GlassSizes.desktop(child: app) : app);
    nav.currentState!.push(GlassPageRoute<void>(builder: (_) => page('Two')));
    await t.pumpAndSettle();
  }

  double at(WidgetTester t) => t
      .getTopLeft(
        find
            .ancestor(of: find.text('Two'), matching: find.byType(ColoredBox))
            .first,
      )
      .dx;

  // Two fingers go [by] to the side in steps, with the pointer at [from]; where the page is after each.
  Future<List<double>> swipe(
    WidgetTester t,
    Offset from,
    Offset by, {
    int steps = 10,
    bool rest = true,
  }) async {
    final g = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await g.panZoomStart(from);
    final out = <double>[];
    for (var i = 1; i <= steps; i++) {
      await g.panZoomUpdate(
        from,
        pan: by * (i / steps),
        timeStamp: Duration(milliseconds: 16 * i),
      );
      await t.pump(const Duration(milliseconds: 16));
      out.add(at(t));
    }
    if (rest) {
      for (var i = 1; i <= 10; i++) {
        await g.panZoomUpdate(
          from,
          pan: by,
          timeStamp: Duration(milliseconds: 16 * (steps + i)),
        );
        await t.pump(const Duration(milliseconds: 16));
      }
    }
    await g.panZoomEnd(timeStamp: Duration(milliseconds: 16 * (steps + 11)));
    await t.pumpAndSettle();
    return out;
  }

  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  testWidgets('the page follows the fingers from where it is', (t) async {
    await open(t);
    final way = await swipe(t, const Offset(600, 300), const Offset(100, 0));
    expect(way.first, lessThan(12));
    expect(way.last, closeTo(88, 1));
    expect(find.text('Two'), findsOne, reason: 'not far enough');
    expect(at(t), 0);
  }, variant: mac);

  testWidgets('far enough, it goes', (t) async {
    await open(t);
    await swipe(t, const Offset(600, 300), const Offset(320, 0));
    expect(find.text('Two'), findsNothing);
    expect(find.text('One'), findsOne);
  }, variant: mac);

  testWidgets('a short quick swipe takes it too', (t) async {
    await open(t);
    // 100 points at 600 a second come back, at 1,000 they take it.
    await swipe(t, const Offset(600, 300), const Offset(100, 0), rest: false);
    expect(find.text('Two'), findsOneWidget);
    await swipe(
      t,
      const Offset(600, 300),
      const Offset(100, 0),
      steps: 6,
      rest: false,
    );
    expect(find.text('Two'), findsNothing);
  }, variant: mac);

  // Apple's on an iPad (iOS 27.2) by 60 to 90 points: back at 450 a second, gone at 650.
  testWidgets('on an iPad it takes it from 550 points a second on', (t) async {
    await open(t, desk: false);
    const from = Offset(600, 300), by = Offset(100, 0);
    await swipe(t, from, by, steps: 14, rest: false);
    expect(find.text('Two'), findsOneWidget, reason: 'at 450');
    // A finger has to be faster.
    await t.timedDragFrom(from, by, const Duration(milliseconds: 160));
    await t.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget, reason: 'a finger at 625');
    await swipe(t, from, by, rest: false);
    expect(find.text('Two'), findsNothing, reason: 'at 625');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  // An iPad tells of a stroke that is over at once only that it began and ended. Apple's page stays too, however quick it was.
  testWidgets('a stroke that is over before it moves anything leaves it', (
    t,
  ) async {
    await open(t, desk: false);
    final g = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await g.panZoomStart(const Offset(600, 300));
    await g.panZoomEnd(timeStamp: const Duration(milliseconds: 36));
    await t.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
    expect(at(t), 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('right to left, to the left', (t) async {
    await open(t, rtl: true);
    final way = await swipe(t, const Offset(300, 300), const Offset(-100, 0));
    expect(way.last, closeTo(-88, 1));
    await swipe(t, const Offset(300, 300), const Offset(-320, 0));
    expect(find.text('Two'), findsNothing);
  }, variant: mac);

  testWidgets('with an iPad\'s sizes as well', (t) async {
    await open(t, desk: false);
    final way = await swipe(t, const Offset(600, 300), const Offset(100, 0));
    expect(way.first, lessThan(12));
    expect(way.last, closeTo(88, 1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the other way, up and down nothing moves', (t) async {
    await open(t);
    for (final by in const [
      Offset(-300, 0),
      Offset(0, 300),
      Offset(0, -300),
      Offset(60, 200),
    ]) {
      expect(
        await swipe(t, const Offset(600, 300), by),
        everyElement(0),
        reason: '$by',
      );
    }
    expect(find.text('Two'), findsOne);
  }, variant: mac);

  testWidgets('after a click elsewhere too', (t) async {
    await open(t);
    await t.tapAt(const Offset(850, 650), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    final way = await swipe(t, const Offset(300, 300), const Offset(100, 0));
    expect(way.last, closeTo(88, 1));
  }, variant: mac);

  testWidgets('from the page\'s edge as well', (t) async {
    await open(t);
    final way = await swipe(t, const Offset(8, 300), const Offset(100, 0));
    expect(way.last, closeTo(100, 13));
    expect(find.text('Two'), findsOne);
  }, variant: mac);

  testWidgets('a page that grew out of a card gets smaller from where it is', (
    t,
  ) async {
    const card = ValueKey('card');
    final nav = GlobalKey<NavigatorState>();
    t.view
      ..physicalSize = const Size(900, 700)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> open() async {
      nav.currentState!.push(
        GlassPageRoute<void>(
          from: card,
          builder: (_) => const ColoredBox(
            color: Color(0xFFEEEEEE),
            child: Center(child: Text('Two')),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    await t.pumpWidget(
      GlassApp(
        navigatorKey: nav,
        home: const Center(
          child: GlassSource(
            key: card,
            child: SizedBox(width: 200, height: 100, child: Text('Card')),
          ),
        ),
      ),
    );
    for (final (by, goes) in const [
      (Offset(60, 0), false),
      (Offset(0, 60), false),
      (Offset(260, 0), true),
      (Offset(0, 260), true),
    ]) {
      await open();
      final whole = t.getCenter(find.text('Two'));
      final g = await t.createGesture(kind: PointerDeviceKind.trackpad);
      const from = Offset(600, 300);
      await g.panZoomStart(from);
      for (var i = 1; i <= 20; i++) {
        await g.panZoomUpdate(
          from,
          pan: by * (i < 10 ? i / 10 : 1),
          timeStamp: Duration(milliseconds: 16 * i),
        );
        await t.pump(const Duration(milliseconds: 16));
        if (i > 1) continue;
        expect(
          (t.getCenter(find.text('Two')) - whole).distance,
          lessThan(40),
          reason: 'first step of $by',
        );
      }
      await g.panZoomEnd(timeStamp: const Duration(milliseconds: 340));
      await t.pumpAndSettle();
      expect(find.text('Two'), goes ? findsNothing : findsOne, reason: '$by');
      if (!goes) nav.currentState!.pop();
      await t.pumpAndSettle();
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
