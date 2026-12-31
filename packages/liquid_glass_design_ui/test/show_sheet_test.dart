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
