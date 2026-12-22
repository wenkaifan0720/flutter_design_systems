import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A list on a sheet, and what a sheet does for keys and screen readers; sheet_test looks at its motion.
void main() {
  late bool open;
  late List<bool> asked;
  setUp(() {
    open = true;
    asked = [];
  });
  final list = find.byKey(const Key('list'));

  Widget page({bool buttons = false}) => Overlay.wrap(
    child: StatefulBuilder(
      builder: (context, set) => GlassSheet(
        open: open,
        semanticLabel: 'Photographs',
        onOpenChanged: (on) {
          asked.add(on);
          set(() => open = on);
        },
        content: (context) => SizedBox(
          height: 360,
          child: ListView(
            key: const Key('list'),
            children: [
              if (buttons)
                for (final name in ['Share', 'Save'])
                  GlassButton(onPressed: () {}, child: Text(name)),
              for (var i = 0; i < 40; i++)
                SizedBox(height: 44, child: Text('Row $i')),
            ],
          ),
        ),
        child: GlassButton(
          key: const Key('page'),
          onPressed: () => set(() => open = true),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  double sheetTop(WidgetTester t) => t.getRect(list).top;
  double scrolled(WidgetTester t) => t
      .state<ScrollableState>(
        find.descendant(of: list, matching: find.byType(Scrollable)),
      )
      .position
      .pixels;

  testWidgets(
    'at the top of its list a finger pulling down pulls the sheet, and far enough closes it',
    (t) async {
      await t.pumpWidget(stage(page()));
      await t.pumpAndSettle();
      final rest = sheetTop(t),
          finger = await t.startGesture(t.getCenter(list));
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(const Offset(0, 12));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(scrolled(t), 0);
      expect(
        sheetTop(t) - rest,
        greaterThan(80),
        reason: 'the sheet came along',
      );
      await finger.moveBy(const Offset(0, 160));
      await t.pump(const Duration(milliseconds: 16));
      await finger.up();
      await t.pumpAndSettle();
      expect(asked, [false]);
    },
  );

  testWidgets(
    'scrolled, a finger takes the list back to its top and no further: the sheet stays, as on iPhone',
    (t) async {
      await t.pumpWidget(stage(page()));
      await t.pumpAndSettle();
      final rest = sheetTop(t);
      await t.drag(list, const Offset(0, -200));
      await t.pumpAndSettle();
      expect(scrolled(t), greaterThan(150));
      // Slowly and far past the top (sheet8c), then let go fast (sheet8b): the list bounces there, the sheet doesn't come down.
      final finger = await t.startGesture(t.getCenter(list));
      for (var i = 0; i < 30; i++) {
        await finger.moveBy(const Offset(0, 12));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(scrolled(t), lessThanOrEqualTo(0));
      // Under a finger the glass gives a little.
      expect(sheetTop(t), closeTo(rest, 2));
      await finger.up();
      await t.pumpAndSettle();
      expect(scrolled(t), 0);
      expect(sheetTop(t), closeTo(rest, .5));
      expect(asked, isEmpty);
      // The next finger, with the list at its top, takes the sheet.
      final next = await t.startGesture(t.getCenter(list));
      for (var i = 0; i < 10; i++) {
        await next.moveBy(const Offset(0, 12));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(sheetTop(t) - rest, greaterThan(80));
      await next.up();
      await t.pumpAndSettle();
    },
  );

  testWidgets(
    'let go after a short pull, it goes back and the list stays at its top',
    (t) async {
      await t.pumpWidget(stage(page()));
      await t.pumpAndSettle();
      final rest = sheetTop(t),
          finger = await t.startGesture(t.getCenter(list));
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(const Offset(0, 8));
        await t.pump(const Duration(milliseconds: 60));
      }
      await finger.up();
      await t.pumpAndSettle();
      expect(asked, isEmpty);
      expect(sheetTop(t), closeTo(rest, .5));
      expect(scrolled(t), 0);
    },
  );

  testWidgets(
    'Escape closes it, the keyboard stays in it while open and is back on the page after',
    (t) async {
      open = false;
      await t.pumpWidget(stage(page(buttons: true)));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      bool on(String name) {
        final node = FocusManager.instance.primaryFocus;
        return node?.context != null &&
            find
                .ancestor(
                  of: find.byWidget(node!.context!.widget),
                  matching: find.widgetWithText(GlassButton, name),
                )
                .evaluate()
                .isNotEmpty;
      }

      expect(on('Share'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(on('Save'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pump();
      await t.pump();
      expect(on('Open'), isTrue);
      await t.pumpAndSettle();
      expect(asked, [false]);
    },
  );

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets(
      'opened and closed with a ${kind.name}, the keyboard goes back to what opened it, and Tab goes on from there',
      (t) async {
        var shown = false;
        await t.pumpWidget(
          stage(
            Overlay.wrap(
              child: StatefulBuilder(
                builder: (context, set) => GlassSheet(
                  open: shown,
                  onOpenChanged: (on) => set(() => shown = on),
                  content: (context) => GlassButton(
                    onPressed: () => set(() => shown = false),
                    child: const Text('Done'),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GlassButton(
                        onPressed: () {},
                        child: const Text('Before'),
                      ),
                      GlassButton(
                        onPressed: () => set(() => shown = true),
                        child: const Text('Open'),
                      ),
                      GlassButton(onPressed: () {}, child: const Text('After')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        bool on(String name) {
          final node = FocusManager.instance.primaryFocus;
          return node?.context != null &&
              find
                  .ancestor(
                    of: find.byWidget(node!.context!.widget),
                    matching: find.widgetWithText(GlassButton, name),
                  )
                  .evaluate()
                  .isNotEmpty;
        }

        await t.tap(find.text('Open'), kind: kind);
        await t.pumpAndSettle();
        expect(on('Open'), isFalse);
        await t.tap(find.text('Done'), kind: kind);
        await t.pumpAndSettle();
        expect(on('Open'), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        expect(on('After'), isTrue);
      },
    );
  }

  testWidgets(
    'with two heights it opens at the lower one, a list takes it up before it scrolls, and a pull chooses the nearest',
    (t) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(440, 600);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(440, 600)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: Overlay.wrap(
                child: StatefulBuilder(
                  builder: (context, set) => GlassSheet(
                    open: open,
                    heights: const [.5, 1],
                    onOpenChanged: (on) {
                      asked.add(on);
                      set(() => open = on);
                    },
                    content: (context) => ListView(
                      key: const Key('list'),
                      children: [
                        for (var i = 0; i < 40; i++)
                          SizedBox(height: 44, child: Text('Row $i')),
                      ],
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      // The room is 600 less 8 above and below.
      expect(t.getRect(list), const Rect.fromLTWH(8, 600 - 8 - 292, 424, 292));
      final finger = await t.startGesture(t.getCenter(list));
      for (var i = 0; i < 40; i++) {
        await finger.moveBy(const Offset(0, -10));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(
        t.getRect(list).top,
        lessThan(20),
        reason: 'up to the higher place',
      );
      expect(scrolled(t), greaterThan(50), reason: 'then the list');
      await finger.up();
      await t.pumpAndSettle();
      // At the full height of the room the sheet comes out of its margin all round, up to where a navigation bar's buttons start in a
      // window with no status bar.
      expect(
        t.getRect(list).height,
        closeTo(600 - GlassNavigationBar.bareTop, .5),
      );
      // A short pull down from the top goes back there; a longer one to the lower place; a long one closes it.
      Future<void> pull(double way) async {
        final g = await t.startGesture(
          t.getRect(list).topCenter + const Offset(0, 4),
        );
        for (var i = 0; i < 10; i++) {
          await g.moveBy(Offset(0, way / 10));
          await t.pump(const Duration(milliseconds: 60));
        }
        await g.up();
        await t.pumpAndSettle();
      }

      // The list back at its top, so that a pull moves the sheet at once.
      t
          .state<ScrollableState>(
            find.descendant(of: list, matching: find.byType(Scrollable)),
          )
          .position
          .jumpTo(0);
      await pull(80);
      expect(
        t.getRect(list).height,
        closeTo(600 - GlassNavigationBar.bareTop, .5),
      );
      await pull(250);
      expect(t.getRect(list).height, closeTo(292, .5));
      expect(asked, isEmpty);
      await pull(200);
      expect(asked, [false]);
    },
  );

  testWidgets(
    'open from the start, no button on it holds the keyboard until a key is pressed',
    (t) async {
      await t.pumpWidget(stage(page(buttons: true)));
      await t.pumpAndSettle();
      bool on(String name) {
        final node = FocusManager.instance.primaryFocus;
        return node?.context != null &&
            find
                .ancestor(
                  of: find.byWidget(node!.context!.widget),
                  matching: find.widgetWithText(GlassButton, name),
                )
                .evaluate()
                .isNotEmpty;
      }

      expect(on('Share'), isFalse);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(on('Share'), isTrue);
    },
  );

  testWidgets(
    'a screen reader hears it by its name and nothing of the page behind',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(page()));
      await t.pumpAndSettle();
      expect(find.semantics.byLabel('Photographs'), findsOne);
      expect(find.semantics.byLabel('Open'), findsNothing);
      heard.dispose();
    },
  );

  testWidgets(
    'a list that runs past its foot ends in its round corners, not in a straight line',
    (t) async {
      await t.pumpWidget(stage(page()));
      await t.pumpAndSettle();
      final clip = find
          .ancestor(of: list, matching: find.byType(ClipPath))
          .first;
      final size = t.getSize(clip),
          outline = t.widget<ClipPath>(clip).clipper!.getClip(size);
      expect(outline.contains(Offset(size.width / 2, size.height - 1)), isTrue);
      expect(
        outline.contains(Offset(1, size.height - 1)),
        isFalse,
        reason: 'a lower corner is cut',
      );
      expect(
        outline.contains(Offset(size.width - 1, size.height - 1)),
        isFalse,
      );
    },
  );

  for (final kind in ['ListView', 'SingleChildScrollView']) {
    testWidgets(
      'at its largest height a finger pushing up a $kind on it scrolls it, and the sheet stays, as on iPhone',
      (t) async {
        await ready(t, size: const Size(440, 900));
        final rows = [
          for (var i = 0; i < 40; i++)
            SizedBox(height: 44, child: Text('Row $i')),
        ];
        await t.pumpWidget(
          stage(
            Overlay.wrap(
              child: GlassSheet(
                open: true,
                heights: const [.532, .94],
                onOpenChanged: (_) {},
                content: (context) => kind == 'ListView'
                    ? ListView(key: const Key('list'), children: rows)
                    : SingleChildScrollView(
                        key: const Key('list'),
                        child: Column(children: rows),
                      ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        // Up to the largest height by the list at its top.
        var finger = await t.startGesture(Offset(220, sheetTop(t) + 200));
        for (var i = 0; i < 20; i++) {
          await finger.moveBy(const Offset(0, -20));
          await t.pump(const Duration(milliseconds: 16));
        }
        await finger.up();
        await t.pumpAndSettle();
        final rest = sheetTop(t), from = scrolled(t);
        finger = await t.startGesture(Offset(220, rest + 300));
        for (var i = 0; i < 20; i++) {
          await finger.moveBy(const Offset(0, -15));
          await t.pump(const Duration(milliseconds: 16));
          // Under a finger the glass gives a little.
          expect(rest - sheetTop(t), lessThan(3));
        }
        await finger.up();
        await t.pumpAndSettle();
        expect(scrolled(t) - from, greaterThan(250));
        expect(sheetTop(t), closeTo(rest, .5));
      },
    );
  }
}
