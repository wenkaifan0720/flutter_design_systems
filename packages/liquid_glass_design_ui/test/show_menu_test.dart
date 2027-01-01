import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A menu that a function opens, out of the widget that asked for it.
void main() {
  const size = Size(440, 700), asker = Key('asker');

  // Until nothing moves; one that never came to rest is told within ten seconds.
  Future<int> rest(WidgetTester t) => t.pumpAndSettle(
    const Duration(milliseconds: 50),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 10),
  );

  // A page with a plain button at [at] that asks for the menu; what happens is told in order.
  Future<List<String>> open(
    WidgetTester t, {
    TargetPlatform platform = TargetPlatform.iOS,
    Alignment at = Alignment.topRight,
    bool byKey = false,
  }) async {
    await ready(t, size: size);
    final told = <String>[];
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: MediaQuery(
          data: const MediaQueryData(size: size),
          child: GlassApp(
            debugShowCheckedModeBanner: false,
            home: Align(
              alignment: at,
              child: Padding(
                padding: const EdgeInsets.all(60),
                child: Builder(
                  key: asker,
                  builder: (context) => GlassButton.plain(
                    autofocus: byKey,
                    child: const Text('Sort'),
                    onPressed: () async {
                      await showGlassMenu(
                        context,
                        semanticLabel: 'Sort by',
                        items: [
                          for (final by in ['Name', 'Date', 'Size'])
                            GlassMenuItem(
                              label: by,
                              onPressed: () => told.add(by),
                            ),
                        ],
                      );
                      told.add('closed');
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await rest(t);
    if (byKey) {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
    } else {
      await t.tap(
        find.text('Sort'),
        kind: platform == TargetPlatform.macOS
            ? PointerDeviceKind.mouse
            : PointerDeviceKind.touch,
      );
    }
    await rest(t);
    expect(find.text('Date'), findsOneWidget);
    expect(told, isEmpty);
    return told;
  }

  Finder route() => find.byWidgetPredicate((w) => w is GlassMenu);

  testWidgets(
    'the item chosen is called, then the wait ends, and the menu goes back and leaves nothing',
    (t) async {
      final told = await open(t);
      await t.tap(find.text('Date'));
      await t.pump(const Duration(milliseconds: 100));
      await t.pump();
      expect(told, ['Date', 'closed'], reason: 'as it starts to go');
      await rest(t);
      expect(find.text('Date'), findsNothing);
      expect(route(), findsNothing);
      // And once more.
      await t.tap(find.text('Sort'));
      await rest(t);
      expect(find.text('Date'), findsOneWidget);
    },
  );

  for (final (way, close) in <(String, Future<void> Function(WidgetTester))>[
    ('a tap beside it', (t) => t.tapAt(const Offset(40, 650))),
    ('Escape', (t) => t.sendKeyEvent(LogicalKeyboardKey.escape)),
    ("the system's back", (t) => t.binding.handlePopRoute()),
  ]) {
    testWidgets('$way closes it, and only it', (t) async {
      final told = await open(t);
      await close(t);
      await rest(t);
      expect(told, ['closed']);
      expect(find.text('Date'), findsNothing);
      expect(find.text('Sort'), findsOneWidget);
    });
  }

  // How many frames of 16 ms its rows are still there after [close].
  Future<int> goes(WidgetTester t, Future<void> Function() close) async {
    await close();
    var frames = 0;
    await t.pump();
    while (find.text('Date').evaluate().isNotEmpty) {
      frames++;
      await t.pump(const Duration(milliseconds: 16));
    }
    return frames;
  }

  for (final (way, close) in <(String, Future<void> Function(WidgetTester))>[
    ('a tap beside it', (t) => t.tapAt(const Offset(40, 650))),
    ('Escape', (t) => t.sendKeyEvent(LogicalKeyboardKey.escape)),
    ("the system's back", (t) => t.binding.handlePopRoute()),
    ('the item chosen', (t) => t.tap(find.text('Date'))),
  ]) {
    testWidgets('$way: it folds back into the widget it came out of', (
      t,
    ) async {
      final told = await open(t);
      final frames = await goes(t, () => close(t));
      expect(frames, inInclusiveRange(10, 30));
      expect(told.last, 'closed');
      await rest(t);
      expect(route(), findsNothing);
      await t.tap(find.text('Sort'));
      await rest(t);
      expect(find.text('Date'), findsOneWidget);
    });
  }

  for (final at in [Alignment.topRight, Alignment.bottomLeft]) {
    testWidgets('it opens over the widget that asked for it, $at', (t) async {
      await open(t, at: at);
      final sort = t.getRect(find.byKey(asker)),
          rows = t
              .getRect(find.text('Name'))
              .expandToInclude(t.getRect(find.text('Size')));
      expect(
        rows.inflate(60).contains(sort.center),
        isTrue,
        reason: '$rows over $sort',
      );
    });
  }

  testWidgets("with a Mac's sizes it is a Mac's menu under the widget", (
    t,
  ) async {
    final told = await open(t, platform: TargetPlatform.macOS);
    expect(find.byType(DeskMenu), findsOneWidget);
    expect(
      t.getRect(find.text('Name')).top,
      greaterThan(t.getRect(find.byKey(asker)).bottom),
    );
    // Opened with a mouse it marks no row: Enter chooses none.
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await rest(t);
    expect(told, isNot(contains('Name')));
  });

  testWidgets('opened by a key it starts on the first row', (t) async {
    final told = await open(t, platform: TargetPlatform.macOS, byKey: true);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await rest(t);
    expect(told, ['Date', 'closed']);
    // The key has the focus back: Enter opens the menu again, and Escape leaves it there too.
    for (var again = 0; again < 2; again++) {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await rest(t);
      expect(find.text('Date'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await rest(t);
      expect(find.text('Date'), findsNothing);
    }
  });

  testWidgets('a widget that has gone meanwhile harms nothing', (t) async {
    await open(t);
    final context = t.element(find.byKey(asker));
    Navigator.of(context).pushReplacement(
      GlassPageRoute<void>(builder: (_) => const Text('Another page')),
    );
    await rest(t);
    expect(t.takeException(), isNull);
  });
}
