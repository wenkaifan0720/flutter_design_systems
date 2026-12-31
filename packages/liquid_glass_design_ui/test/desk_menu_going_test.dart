// A Mac's menu as it closes: a chosen row loses its mark for a moment, then the menu fades where it is, as NSMenu's does (macOS 27.3). The page
// is in use again at once.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const size = Size(500, 400);
  late List<String> done;
  setUp(() => done = []);

  Widget menu() => GlassMenu(
    items: [
      for (final name in ['Copy', 'Share', 'Delete'])
        GlassMenuItem(label: name, onPressed: () => done.add(name)),
    ],
    child: const SizedBox(width: 90, height: 24, child: Text('Open')),
  );

  Future<TestGesture> show(
    WidgetTester t, {
    Widget? page,
    bool still = false,
    bool mac = true,
    GlassAccent? around,
  }) async {
    await ready(t, size: size);
    Widget home = (mac ? GlassSizes.desktop : GlassSizes.touch)(
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 60,
              width: 300,
              height: 340,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => done.add('page'),
              ),
            ),
            Positioned(left: 20, top: 20, child: page ?? menu()),
          ],
        ),
      ),
    );
    if (around != null) home = GlassHost(accent: around, child: home);
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: child!,
        ),
        home: home,
      ),
    );
    await t.pump(const Duration(milliseconds: 600));
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(480, 380));
    addTearDown(mouse.removePointer);
    return mouse;
  }

  Future<void> click(WidgetTester t, TestGesture mouse, Offset at) async {
    await mouse.moveTo(at);
    await t.pump();
    await mouse.down(at);
    await mouse.up();
  }

  Future<void> open(WidgetTester t, TestGesture mouse) async {
    await click(t, mouse, t.getCenter(find.text('Open')));
    await t.pump(const Duration(milliseconds: 500));
  }

  // Just inside the leading end of the capsule under Share, clear of its words, and beside it on the panel.
  Offset on(WidgetTester t) =>
      t.getRect(find.text('Share')).centerLeft - const Offset(6, 0);

  bool blue(Seen s, Offset at) {
    final [r, _, b] = s.colour(at);
    return b - r > 60;
  }

  testWidgets('a row chosen loses its mark, has it again, and all fades where '
      'it is', (t) async {
    final mouse = await show(t);
    final page = await see(t);
    await open(t, mouse);
    final at = on(t);
    await mouse.moveTo(t.getCenter(find.text('Share')));
    final open_ = await see(t);
    expect(blue(open_, at), isTrue);
    final box = t.getRect(find.byType(Glass).last);

    await mouse.down(t.getCenter(find.text('Share')));
    await mouse.up();
    expect(done, ['Share'], reason: 'it runs at once');
    final film = <Seen>[];
    for (var i = 0; i < 20; i++) {
      film.add(await see(t));
      if (i < 15) expect(t.getRect(find.byType(Glass).last), box);
    }
    expect(
      [for (final s in film.take(7)) blue(s, at)],
      [false, false, false, false, true, true, true],
    );
    // The panel in its whole strength until then, gone by .3 s, never back.
    final strength = [for (final s in film) (s.at(at) - page.at(at)).abs()];
    for (var i = 5; i < film.length; i++) {
      expect(strength[i], lessThanOrEqualTo(strength[i - 1] + .5));
    }
    expect(film[18].changed(page, by: 1), Rect.zero);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final (how, leave) in [
    (
      'Escape',
      (WidgetTester t, TestGesture mouse) =>
          t.sendKeyEvent(LogicalKeyboardKey.escape),
    ),
    (
      'a click beside it',
      (WidgetTester t, TestGesture mouse) =>
          click(t, mouse, const Offset(450, 300)),
    ),
  ]) {
    testWidgets('$how fades it at once, its mark with it', (t) async {
      final mouse = await show(t);
      final page = await see(t);
      await open(t, mouse);
      final at = on(t);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      final whole = (await see(t)).at(at) - page.at(at);
      await leave(t, mouse);
      final film = <Seen>[for (var i = 0; i < 14; i++) await see(t)];
      final shares = [for (final s in film) (s.at(at) - page.at(at)) / whole];
      expect(shares[1], greaterThan(.8));
      expect(shares[5], inExclusiveRange(.2, .7));
      expect(shares[13], closeTo(0, .01));
      expect(done, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('while it fades the page is in use and a screen reader hears no '
      'menu', (t) async {
    final reader = t.ensureSemantics();
    final mouse = await show(t);
    await open(t, mouse);
    final there = t.getCenter(find.text('Delete'));
    await click(t, mouse, t.getCenter(find.text('Copy')));
    await t.pump(const Duration(milliseconds: 40));
    expect(find.text('Delete'), findsOne, reason: 'it is still seen');
    expect(find.semantics.byLabel('Delete'), findsNothing);
    await click(t, mouse, there);
    await t.pumpAndSettle();
    expect(done, ['Copy', 'page']);
    expect(find.text('Delete'), findsNothing);
    reader.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final mac in [true, false]) {
    testWidgets(
      mac ? "so with a Mac's sizes" : "with an iPad's it folds into its button",
      (t) async {
        final mouse = await show(t, mac: mac);
        await open(t, mouse);
        await t.pump(const Duration(milliseconds: 500));
        await click(t, mouse, t.getCenter(find.text('Share')));
        await t.pump();
        expect(done, ['Share']);
        expect(
          find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Going'),
          mac ? findsOne : findsNothing,
        );
        await t.pumpAndSettle();
      },
    );
  }

  testWidgets('it keeps the accent it had', (t) async {
    final mouse = await show(
      t,
      around: GlassAccent.from(const Color(0xFFB03A2E)),
    );
    await open(t, mouse);
    await mouse.moveTo(t.getCenter(find.text('Share')));
    final at = on(t), was = (await see(t)).colour(at);
    await mouse.down(t.getCenter(find.text('Share')));
    await mouse.up();
    final now = (await seeLast(t, 5)).colour(at);
    for (var c = 0; c < 3; c++) {
      expect(now[c], closeTo(was[c], 12));
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a frame longer than all of it ends it', (t) async {
    final mouse = await show(t);
    await open(t, mouse);
    await click(t, mouse, t.getCenter(find.text('Share')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
    await t.pump();
    expect(find.text('Share'), findsNothing);
    expect(done, ['Share']);
  });

  testWidgets('without animations it is gone at once', (t) async {
    final mouse = await show(t, still: true);
    await open(t, mouse);
    await click(t, mouse, t.getCenter(find.text('Copy')));
    await t.pump();
    expect(find.text('Copy'), findsNothing);
    expect(done, ['Copy']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
