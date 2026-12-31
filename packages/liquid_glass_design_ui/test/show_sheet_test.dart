// The shade over the page is a painter of the sheet's own.
// ignore_for_file: avoid_dynamic_calls
import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

void main() {
  const body = Key('body');

  // Until nothing moves; one that never came to rest is told within ten seconds.
  Future<int> rest(WidgetTester t) => t.pumpAndSettle(
    const Duration(milliseconds: 50),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 10),
  );

  // Opens one from a page and tells what it was closed with, once it is.
  Future<List<Object?>> open(
    WidgetTester t, {
    bool dismissible = true,
    bool still = false,
  }) async {
    await ready(t, size: const Size(440, 600));
    final told = <Object?>[];
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(440, 600),
          disableAnimations: still,
        ),
        child: GlassApp(
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => Center(
              child: GlassButton(
                onPressed: () async => told.add(
                  await showGlassSheet<String>(
                    context,
                    dismissible: dismissible,
                    semanticLabel: 'Colour',
                    builder: (context) => SizedBox(
                      key: body,
                      height: 300,
                      child: Center(
                        child: GlassButton(
                          onPressed: () => Navigator.pop(context, 'Red'),
                          child: const Text('Red'),
                        ),
                      ),
                    ),
                  ),
                ),
                child: const Text('Choose'),
              ),
            ),
          ),
        ),
      ),
    );
    await rest(t);
    await t.tap(find.text('Choose'));
    await rest(t);
    expect(find.byKey(body), findsOneWidget);
    expect(told, isEmpty);
    return told;
  }

  testWidgets('hands back what it was closed with', (t) async {
    final told = await open(t);
    await t.tap(find.text('Red'));
    await t.pump();
    expect(told, ['Red'], reason: 'as it starts to go');
    await rest(t);
    expect(find.byKey(body), findsNothing);
    expect(find.text('Choose'), findsOneWidget);
  });

  for (final (name, close) in <(String, Future<void> Function(WidgetTester))>[
    ('a tap beside it', (t) => t.tapAt(const Offset(220, 60))),
    ('Escape', (t) => t.sendKeyEvent(LogicalKeyboardKey.escape)),
    ("the system's back", (t) => t.binding.handlePopRoute()),
    ('a pull', (t) => t.fling(find.byKey(body), const Offset(0, 300), 1500)),
  ]) {
    testWidgets('$name closes it with null, and only it', (t) async {
      final told = await open(t);
      await close(t);
      await rest(t);
      expect(told, [null]);
      expect(find.byKey(body), findsNothing);
      expect(find.text('Choose'), findsOneWidget);
    });

    testWidgets('$name leaves one that is not dismissible', (t) async {
      final told = await open(t, dismissible: false);
      await close(t);
      await rest(t);
      expect(told, isEmpty);
      expect(find.byKey(body), findsOneWidget);
    });
  }

  testWidgets(
    'Command-Period closes a sheet and cancels an alert as Escape does',
    (t) async {
      Future<void> cancel() async {
        await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await t.sendKeyEvent(LogicalKeyboardKey.period);
        await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await rest(t);
      }

      final told = await open(t);
      await cancel();
      expect(told, [null]);
      expect(find.byKey(body), findsNothing);
      final pressed = <String>[];
      showGlassAlert(
        t.element(find.text('Choose')),
        title: 'Clear it?',
        actions: [
          for (final label in ['Cancel', 'Clear'])
            GlassAlertAction(
              label: label,
              cancel: label == 'Cancel',
              onPressed: () => pressed.add(label),
            ),
        ],
      ).ignore();
      await rest(t);
      expect(find.text('Clear it?'), findsOneWidget);
      await cancel();
      expect(find.text('Clear it?'), findsNothing);
      expect(pressed, ['Cancel']);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  for (final (name, nested) in [('a page', false), ('a page of a tab', true)]) {
    testWidgets('it grows out of what it names on $name, and goes back', (
      t,
    ) async {
      await ready(t, size: const Size(402, 800));
      const card = ValueKey('card');
      late BuildContext page;
      Widget made(BuildContext context) {
        page = context;
        return const Stack(
          children: [
            Positioned(
              left: 40,
              top: 200,
              width: 160,
              height: 100,
              child: GlassSource(key: card, child: Text('Card')),
            ),
          ],
        );
      }

      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.iOS,
          child: GlassApp(
            debugShowCheckedModeBanner: false,
            home: nested
                ? Navigator(
                    onGenerateRoute: (_) => GlassPageRoute<void>(builder: made),
                  )
                : Builder(builder: made),
          ),
        ),
      );
      final from = t.getRect(find.byKey(card));
      showGlassSheet<void>(
        page,
        from: card,
        heights: const [1],
        builder: (_) => const SizedBox.expand(key: body),
      ).ignore();
      for (var i = 0; i < 3; i++) {
        await t.pump();
      }
      expect(t.getRect(find.byKey(body)).topLeft, from.topLeft);
      expect(t.getRect(find.byKey(body)).width, from.width);
      await rest(t);
      expect(t.getRect(find.byKey(body)).width, 402);
      Navigator.of(t.element(find.byKey(body))).pop();
      late Rect last;
      while (find.byKey(body).evaluate().isNotEmpty) {
        last = t.getRect(find.byKey(body));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect((last.topLeft - from.topLeft).distance, lessThan(3));
      expect(last.width, moreOrLessEquals(from.width, epsilon: 3));
      await rest(t);
    });
  }

  for (final (name, height) in [('low', .5), ('high', 1.0)]) {
    testWidgets('a $name one comes out of what stands over a tab bar', (
      t,
    ) async {
      await ready(t, size: const Size(402, 800));
      const playing = ValueKey('playing');
      late BuildContext page;
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.iOS,
          child: GlassApp(
            debugShowCheckedModeBanner: false,
            home: Builder(
              builder: (context) {
                page = context;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: GlassTabBar(
                    index: 0,
                    onChanged: (_) {},
                    tabs: const [
                      GlassTab(icon: Text('a'), label: 'One'),
                      GlassTab(icon: Text('b'), label: 'Two'),
                    ],
                    accessory: const Center(
                      key: playing,
                      child: Text('Coast path'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await rest(t);
      final from = t.getRect(find.byKey(playing));
      expect(from.width, greaterThan(300));
      showGlassSheet<void>(
        page,
        from: playing,
        heights: [height],
        builder: (_) => const SizedBox.expand(key: body),
      ).ignore();
      final drawn = <Rect>[];
      Future<void> step() async {
        await t.pump(const Duration(milliseconds: 16));
        if (find.byKey(body).evaluate().isEmpty) return;
        final at = t.getRect(find.byKey(body));
        if (at.width > 2) drawn.add(at);
      }

      for (var i = 0; i < 12; i++) {
        await step();
      }
      final out = drawn.map((at) => at.width).reduce(math.min);
      // A low one is a round drop first, out of the middle of that glass; a high one is that glass, drawn together a little.
      expect(
        out,
        height < 1
            ? lessThan(2 * from.height)
            : inExclusiveRange(200, .9 * from.width),
      );
      await rest(t);
      expect(t.getRect(find.byKey(body)).width, height < 1 ? 386 : 402);
      drawn.clear();
      Navigator.of(t.element(find.byKey(body))).pop();
      for (var i = 0; i < 30; i++) {
        await step();
      }
      // Its glass goes along with what lies on it from the first moment.
      for (final at in drawn) {
        expect(at.center.dx, moreOrLessEquals(201, epsilon: .5));
      }
      expect(
        drawn.map((at) => at.width).reduce(math.min),
        height < 1
            ? lessThan(2 * from.height)
            : inExclusiveRange(200, .95 * from.width),
      );
      await rest(t);
      expect(find.byKey(body), findsNothing);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets(
    'closed as it opens it goes all the way back, and the shade with it',
    (t) async {
      await ready(t, size: const Size(402, 800));
      const plus = ValueKey('plus');
      late BuildContext page;
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.iOS,
          child: GlassApp(
            debugShowCheckedModeBanner: false,
            home: Builder(
              builder: (context) {
                page = context;
                return const Align(
                  alignment: Alignment.topRight,
                  child: GlassSource(
                    key: plus,
                    child: SizedBox(width: 160, height: 100),
                  ),
                );
              },
            ),
          ),
        ),
      );
      final from = t.getRect(find.byKey(plus));
      showGlassSheet<void>(
        page,
        from: plus,
        heights: const [.5],
        builder: (_) => const SizedBox.expand(key: body),
      ).ignore();
      double shade() =>
          (t
                          .widget<CustomPaint>(
                            find.byWidgetPredicate(
                              (part) =>
                                  part is CustomPaint &&
                                  '${part.painter.runtimeType}' == '_Shade',
                            ),
                          )
                          .painter!
                      as dynamic)
                  .motion
                  .shaded
              as double;
      for (var i = 0; i < 9; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      final dark = shade();
      expect(dark, inExclusiveRange(.1, .9));
      Navigator.of(t.element(find.byKey(body))).pop();
      var last = Rect.zero, before = dark;
      while (true) {
        await t.pump(const Duration(milliseconds: 16));
        if (find.byKey(body).evaluate().isEmpty) break;
        last = t.getRect(find.byKey(body));
        expect((shade() - before).abs(), lessThan(.2));
        before = shade();
      }
      expect(before, lessThan(.05));
      expect(last.width, moreOrLessEquals(from.width, epsilon: 4));
      expect((last.topLeft - from.topLeft).distance, lessThan(4));
      await rest(t);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('it has left the page when its route goes', (t) async {
    final told = await open(t);
    await t.tap(find.text('Red'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 495));
    final low = find.byKey(body).evaluate().isEmpty
        ? 600.0
        : t.getRect(find.byKey(body)).top;
    expect(low, greaterThan(595));
    await rest(t);
    expect(told, ['Red']);
  });
}
