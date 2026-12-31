// A tooltip stays while the mouse is on it or on the short way to it, for whoever magnifies the screen (WCAG 1.4.13), and takes nothing from what
// lies under it.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/tooltip.dart' show TipPlate;

void main() {
  Future<void> show(WidgetTester t, Widget home) async {
    t.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => GlassScope(child: child!),
        home: home,
      ),
    );
  }

  Widget at(Rect r, Widget child) => Positioned.fromRect(rect: r, child: child);

  Finder plates() => find.byType(TipPlate);
  Finder plate(String words) =>
      find.ancestor(of: find.text(words), matching: plates());

  // How much of the tag that says [words] shows; 0 where there is none.
  double shows(WidgetTester t, String words) {
    final fade = find.ancestor(
      of: plate(words),
      matching: find.byType(FadeTransition),
    );
    return fade.evaluate().isEmpty
        ? 0
        : t.widget<FadeTransition>(fade.first).opacity.value;
  }

  // Longer than a tag takes to go.
  Future<void> aWhile(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  Future<TestGesture> rest(WidgetTester t, Offset at) async {
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(790, 590));
    await mouse.moveTo(at);
    await t.pump(GlassTooltip.wait);
    await t.pumpAndSettle();
    return mouse;
  }

  const key = Rect.fromLTWH(100, 100, 80, 28);
  Widget tipped(String words, {Widget? child}) => GlassTooltip(
    message: words,
    child: child ?? const ColoredBox(color: Color(0xFF8E8E93)),
  );

  testWidgets('it stays on the way from the control to it and while the mouse '
      'is on it, in its place, and goes beside both', (t) async {
    await show(t, Stack(children: [at(key, tipped('Share it'))]));
    final mouse = await rest(t, const Offset(120, 110));
    final there = t.getRect(plate('Share it'));
    expect(there.topLeft, const Offset(120, 136));

    // Straight down, along its leading edge, and back; then through its middle.
    for (final x in [120.0, there.center.dx]) {
      for (final step in [1, -1]) {
        for (var i = 0; i <= 38; i++) {
          final y = step > 0 ? 110.0 + i : 148.0 - i;
          await mouse.moveTo(Offset(x, y));
          await t.pump(const Duration(milliseconds: 16));
          expect(shows(t, 'Share it'), 1, reason: 'at $x, $y');
          expect(t.getRect(plate('Share it')), there, reason: 'at $x, $y');
        }
      }
    }
    await mouse.moveTo(there.center);
    await t.pump(const Duration(seconds: 30));
    expect(shows(t, 'Share it'), 1, reason: 'it goes with time');

    await mouse.moveTo(there.bottomRight + const Offset(40, 40));
    await t.pumpAndSettle();
    expect(plates(), findsNothing);
  });

  testWidgets('it goes at once where the mouse leaves the control another '
      'way', (t) async {
    await show(t, Stack(children: [at(key, tipped('Share it'))]));
    final mouse = await rest(t, const Offset(120, 110));
    await mouse.moveTo(const Offset(90, 108));
    await t.pump();
    await t.pump(const Duration(milliseconds: 110));
    await t.pump();
    expect(plates(), findsNothing);
  });

  testWidgets('it goes as the mouse leaves the window from it', (t) async {
    await show(t, Stack(children: [at(key, tipped('Share it'))]));
    final mouse = await rest(t, const Offset(120, 110));
    await mouse.moveTo(t.getCenter(plate('Share it')));
    await aWhile(t);
    expect(shows(t, 'Share it'), 1);
    await mouse.removePointer();
    await t.pumpAndSettle();
    expect(plates(), findsNothing);
  });

  testWidgets('a control under it takes the hover, the hand and the first '
      'click, which closes it', (t) async {
    var over = 0, pressed = 0;
    await show(
      t,
      Stack(
        children: [
          at(key, tipped('Share it')),
          at(
            const Rect.fromLTWH(100, 132, 80, 28),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => over++,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => pressed++,
              ),
            ),
          ),
        ],
      ),
    );
    final mouse = await rest(t, const Offset(120, 110));
    await mouse.moveTo(const Offset(135, 146));
    await aWhile(t);
    expect(shows(t, 'Share it'), 1);
    expect(over, 1);
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.click,
    );
    await mouse.down(const Offset(135, 146));
    await t.pump();
    await mouse.up();
    expect(pressed, 1);
    await t.pumpAndSettle();
    expect(plates(), findsNothing);
    await mouse.removePointer();
  });

  testWidgets('a wheel turned over it scrolls the page under it, and it goes', (
    t,
  ) async {
    final page = ScrollController();
    addTearDown(page.dispose);
    await show(
      t,
      SingleChildScrollView(
        controller: page,
        child: SizedBox(
          height: 2000,
          child: Stack(children: [at(key, tipped('Share it'))]),
        ),
      ),
    );
    final mouse = await rest(t, const Offset(120, 110));
    final on = t.getCenter(plate('Share it'));
    await mouse.moveTo(on);
    await aWhile(t);
    expect(shows(t, 'Share it'), 1);
    await t.sendEventToBinding(
      PointerScrollEvent(position: on, scrollDelta: const Offset(0, 60)),
    );
    await t.pumpAndSettle();
    expect(page.offset, 60);
    expect(plates(), findsNothing);
    await mouse.removePointer();
  });

  testWidgets('of two rows one under the other the one under the mouse shows '
      'its own at once, and the other goes for good', (t) async {
    await show(
      t,
      Stack(
        children: [
          at(const Rect.fromLTWH(0, 100, 400, 28), tipped('The first row')),
          at(const Rect.fromLTWH(0, 128, 400, 28), tipped('The second row')),
        ],
      ),
    );
    final mouse = await rest(t, const Offset(120, 110));
    expect(shows(t, 'The first row'), 1);
    var was = 1.0, came = 0.0;
    for (var i = 1; i <= 34; i++) {
      final y = 110.0 + i;
      await mouse.moveTo(Offset(120, y));
      await t.pump(const Duration(milliseconds: 16));
      final first = shows(t, 'The first row'),
          second = shows(t, 'The second row');
      if (y < 128) {
        expect((first, second), (1, 0), reason: 'at $y');
        continue;
      }
      expect(first, lessThanOrEqualTo(was), reason: 'it comes back at $y');
      expect(second, greaterThanOrEqualTo(came), reason: 'it blinks at $y');
      was = first;
      came = second;
    }
    expect((was, came), (0, 1));
    await mouse.removePointer();
  });

  testWidgets('shown by the keys it stays in its place as a mouse comes and '
      'goes over the control', (t) async {
    await show(
      t,
      Stack(
        children: [
          at(
            key,
            tipped(
              'Share it',
              child: const Focus(child: ColoredBox(color: Color(0xFF8E8E93))),
            ),
          ),
        ],
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    final there = t.getRect(plate('Share it'));
    expect(there.topLeft, const Offset(100, 134));
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(170, 90));
    for (final p in [const Offset(170, 110), const Offset(140, 140)]) {
      await mouse.moveTo(p);
      await aWhile(t);
      expect(shows(t, 'Share it'), 1, reason: 'at $p');
      expect(t.getRect(plate('Share it')), there, reason: 'at $p');
    }
    await mouse.removePointer();
  });
}
