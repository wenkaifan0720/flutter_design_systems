import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;

import 'scene.dart';

// A pill with two buttons that opens into a pane, while the page beside it stays in use.
void main() {
  const pane = Key('pane'), pill = Key('pill');
  late bool open;
  late int played, rows;
  late ScrollController scroll;
  setUp(() {
    open = false;
    played = rows = 0;
    scroll = ScrollController();
    addTearDown(scroll.dispose);
  });

  Widget player({
    Size size = const Size(440, 480),
    double keyboard = 0,
    bool app = false,
    Widget? first,
  }) => stage(
    size: size,
    Overlay.wrap(
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(viewInsets: EdgeInsets.only(bottom: keyboard)),
          child: StatefulBuilder(
            builder: (context, setState) => Stack(
              children: [
                ListView(
                  controller: scroll,
                  children: [
                    ?first,
                    for (var i = 0; i < 40; i++)
                      GlassButton.plain(
                        onPressed: () => rows++,
                        child: Text('Row $i'),
                      ),
                  ],
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20 + keyboard,
                  child: GlassUnfold.pane(
                    open: open,
                    onOpenChanged: app
                        ? null
                        : (value) => setState(() => open = value),
                    margin: 20,
                    semanticLabel: 'Player',
                    content: (context) => SizedBox(
                      key: pane,
                      width: 400,
                      height: 200,
                      child: Row(
                        children: [
                          GlassButton.onGlass(
                            onPressed: () => played++,
                            semanticLabel: 'Pause',
                            icon: const SizedBox(),
                          ),
                          GlassButton.onGlass(
                            onPressed: () => setState(() => open = false),
                            semanticLabel: 'Close',
                            icon: const SizedBox(),
                          ),
                        ],
                      ),
                    ),
                    child: SizedBox(
                      key: pill,
                      height: 50,
                      child: Row(
                        children: [
                          GlassButton.onGlass(
                            onPressed: () => setState(() => open = true),
                            child: const Text('Morning Walk'),
                          ),
                          GlassButton.onGlass(
                            onPressed: () => played++,
                            semanticLabel: 'Play',
                            icon: const SizedBox(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> show(WidgetTester t, {bool app = false, Widget? first}) async {
    await ready(t);
    await t.pumpWidget(player(app: app, first: first));
    await t.pumpAndSettle();
  }

  Finder named(String label) => find.byWidgetPredicate(
    (widget) => widget is GlassButton && widget.semanticLabel == label,
  );
  String? focused() {
    final context = FocusManager.instance.primaryFocus?.context;
    final button = context?.findAncestorWidgetOfExactType<GlassButton>();
    return button?.semanticLabel ?? ((button?.child as Text?)?.data);
  }

  testWidgets('each button of the pill does its own', (t) async {
    await show(t);
    await t.tap(named('Play'));
    await t.pumpAndSettle();
    expect((played, open), (1, false));
    expect(find.byKey(pane), findsNothing);
    await t.tap(find.text('Morning Walk'));
    await t.pumpAndSettle();
    expect(open, isTrue);
    expect(t.getRect(find.byKey(pane)), const Rect.fromLTWH(20, 260, 400, 200));
    await t.tap(named('Pause'));
    expect(played, 2);
    await t.tap(named('Close'));
    await t.pumpAndSettle();
    expect(open, isFalse);
    expect(find.byKey(pane), findsNothing);
  });

  testWidgets('the page beside it scrolls and answers while it stays open', (
    t,
  ) async {
    await show(t);
    await t.tap(find.text('Morning Walk'));
    await t.pumpAndSettle();
    await t.tap(find.text('Row 2'));
    await t.pumpAndSettle();
    expect((rows, open), (1, true));
    await t.drag(find.text('Row 3'), const Offset(0, -80));
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(40));
    expect(open, isTrue);
    expect(find.byKey(pane), findsOneWidget);
  });

  testWidgets('a screen reader finds the page and the pane, and no pill', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await show(t);
    expect(find.semantics.byLabel('Play'), findsOneWidget);
    await t.tap(find.text('Morning Walk'));
    await t.pumpAndSettle();
    expect(find.semantics.byLabel('Row 1'), findsOneWidget);
    expect(find.semantics.byLabel('Player'), findsOneWidget);
    expect(find.semantics.byLabel('Pause'), findsOneWidget);
    expect(find.semantics.byLabel('Play'), findsNothing);
    semantics.dispose();
  });

  testWidgets('the keyboard goes in, out to the page, and back with Escape', (
    t,
  ) async {
    await show(t);
    Focus.of(t.element(find.text('Morning Walk'))).requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect((open, focused()), (true, 'Pause'));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(focused(), 'Close');
    // On from the last one it finds the page, and never the pill behind the pane.
    final seen = <String?>{};
    for (var i = 0; i < 50; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      seen.add(focused());
    }
    expect(seen, contains('Row 1'));
    expect(seen, isNot(contains('Play')));
    expect(seen, contains('Pause'));
    Focus.of(
      t.element(
        find
            .descendant(of: named('Pause'), matching: find.byType(SizedBox))
            .first,
      ),
    ).requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect((open, focused()), (false, 'Morning Walk'));
  });

  testWidgets('Escape on the page leaves it open', (t) async {
    await show(t);
    await t.tap(find.text('Morning Walk'));
    await t.pumpAndSettle();
    Focus.of(t.element(find.text('Row 1'))).requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect((open, focused()), (true, 'Row 1'));
  });

  testWidgets('Escape in a search on the page clears it once, and the pane '
      'stays', (t) async {
    final told = <String>[];
    await show(t, first: GlassSearchField(onChanged: told.add));
    await t.tap(find.text('Morning Walk'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText), 'Lisbon');
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(told, ['Lisbon', '']);
    expect(open, isTrue);
    expect(find.byKey(pane), findsOneWidget);
  });

  testWidgets('Escape closes a menu of the page, and the pane stays', (
    t,
  ) async {
    await show(
      t,
      first: GlassMenu(
        semanticLabel: 'Sort',
        items: [GlassMenuItem(label: 'Name', onPressed: () {})],
        child: const SizedBox(height: 44, child: Text('Sort')),
      ),
    );
    await t.tap(find.text('Morning Walk'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sort'));
    await t.pumpAndSettle();
    expect(find.text('Name'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('Name'), findsNothing);
    expect(open, isTrue);
    expect(find.byKey(pane), findsOneWidget);
    // The keyboard is back in the pane, so the next one is the pane's.
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(open, isFalse);
  });

  for (final (what, by, speed, closes) in const [
    ('a swipe down', Offset(0, 60), 900.0, true),
    ('a long slow pull down', Offset(0, 120), 100.0, true),
    ('a short slow pull', Offset(0, 40), 100.0, false),
    ('a swipe up', Offset(0, -60), 900.0, false),
  ]) {
    testWidgets('$what ${closes ? 'closes it' : 'leaves it open'}', (t) async {
      await show(t);
      await t.tap(find.text('Morning Walk'));
      await t.pumpAndSettle();
      await t.timedDragFrom(
        t.getCenter(find.byKey(pane)) + const Offset(60, -30),
        by,
        Duration(milliseconds: (by.distance / speed * 1000).round()),
      );
      await t.pumpAndSettle();
      expect(open, !closes);
    });
  }

  testWidgets(
    'it goes on, in its place, as the window or the keyboard changes',
    (t) async {
      await show(t);
      await t.tap(find.text('Morning Walk'));
      await t.pumpAndSettle();
      t.view.physicalSize = const Size(480, 600);
      await t.pumpWidget(player(size: const Size(480, 600)));
      await t.pumpAndSettle();
      expect(open, isTrue);
      expect(t.getRect(find.byKey(pane)).bottom, 580);
      expect(t.getRect(find.byKey(pane)).center.dx, 240);
      await t.pumpWidget(player(size: const Size(480, 600), keyboard: 200));
      await t.pumpAndSettle();
      expect(open, isTrue);
      expect(t.getRect(find.byKey(pane)).bottom, 380);
    },
  );

  testWidgets(
    "the open pane has a popover's corners, smaller on a Mac",
    (t) async {
      await show(t);
      await t.tap(find.text('Morning Walk'));
      await t.pumpAndSettle();
      final glass = find.ancestor(
        of: find.byKey(pane),
        matching: find.byType(GlassPane),
      );
      expect(
        t.widget<GlassPane>(glass).shape.radius,
        defaultTargetPlatform == TargetPlatform.macOS ? 20 : 34,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('without onOpenChanged only the app opens and closes it', (
    t,
  ) async {
    await show(t, app: true);
    await t.tap(find.text('Morning Walk'));
    await t.pumpAndSettle();
    expect(open, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(open, isTrue);
    await t.tap(named('Close'));
    await t.pumpAndSettle();
    expect(open, isFalse);
  });
}
