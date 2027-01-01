import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/magnifier.dart';
import 'package:ui_core/ui_core.dart' show RawChatSide, RawTextField;

// Words on a page that can be marked: by a finger with the knobs, the magnifier and the menu of a field, by a mouse across several texts. What the
// page does besides goes on: it scrolls, a list's row is swiped, a button and a link answer.
void main() {
  const first = 'Heather moor in August', second = 'Six miles in two hours';
  const touch = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });
  const mac = TargetPlatformVariant({TargetPlatform.macOS});

  late List<String> did;
  late List<String?> marked;
  // What the system was asked for.
  late List<(String, Object?)> asked;
  late ScrollController page;
  String? copied;

  setUp(() {
    did = [];
    marked = [];
    asked = [];
    page = ScrollController();
    copied = null;
  });

  Future<void> show(WidgetTester t, {FocusNode? focus}) async {
    addTearDown(page.dispose);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        if (call.method.endsWith('.invoke')) {
          asked.add((call.method, call.arguments));
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await t.pumpWidget(
      GlassApp(
        home: ListView(
          controller: page,
          children: [
            const SizedBox(key: ValueKey('over'), height: 120),
            GlassSelectionArea(
              focusNode: focus,
              onSelectionChanged: (now) => marked.add(now?.plainText),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(first),
                  const SizedBox(height: 40),
                  const Text(second),
                  const SizedBox(height: 40),
                  GlassButton(
                    onPressed: () => did.add('button'),
                    child: const Text('Save it'),
                  ),
                  GlassChip(
                    label: const Text('Dry'),
                    selected: true,
                    onSelected: (_) => did.add('chip'),
                  ),
                  SizedBox(
                    width: 200,
                    child: GlassSegmentedControl<int>(
                      value: 0,
                      onChanged: (_) => did.add('segment'),
                      children: const {0: Text('Day'), 1: Text('Week')},
                    ),
                  ),
                  GlassLink(
                    onPressed: () => did.add('link'),
                    child: const Text('The way there'),
                  ),
                  Text.rich(
                    TextSpan(
                      text: 'Before you go, ',
                      children: [
                        GlassLinkSpan(
                          text: 'see the weather',
                          onPressed: () => did.add('link in words'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 60,
                    child: ListView(
                      key: const ValueKey('sideways'),
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (var i = 0; i < 20; i++)
                          SizedBox(width: 120, child: Text('Photo $i')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // The middle of [word] in the text [of].
  Offset at(WidgetTester t, String of, String word) {
    final words = t.renderObject<RenderParagraph>(
      find.descendant(of: find.text(of), matching: find.byType(RichText)),
    );
    final start = of.indexOf(word);
    final box = words
        .getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + word.length),
        )
        .first;
    return words.localToGlobal(box.toRect().center);
  }

  String? now() => marked.lastOrNull;

  group('a finger', () {
    testWidgets('marks the word it is held on, and the menu copies it', (
      t,
    ) async {
      await show(t);
      await t.longPressAt(at(t, first, 'moor'));
      await t.pumpAndSettle();
      expect(now(), 'moor');
      expect(find.byType(GlassEditMenu), findsOneWidget);
      await t.tap(find.text('Copy'));
      await t.pumpAndSettle();
      expect(copied, 'moor');
    }, variant: touch);

    for (final (device, high, has) in [
      ('an iPhone', 402.0, ['Look Up', 'Search Web', 'Share...']),
      ('an iPad', 1032.0, ['Look Up', 'Search Web']),
    ]) {
      testWidgets("has iOS's own in its menu on $device, in Apple's order", (
        t,
      ) async {
        t.view.display
          ..devicePixelRatio = 1
          ..size = Size(high, high * 1.5);
        addTearDown(t.view.display.reset);
        await show(t);
        for (final (i, label) in has.indexed) {
          await t.longPressAt(at(t, first, 'moor'));
          await t.pumpAndSettle();
          final menu = t.widget<GlassEditMenu>(find.byType(GlassEditMenu));
          expect(
            [for (final e in menu.items) e.button!.type.name],
            [
              'copy',
              'selectAll',
              'lookUp',
              'searchWeb',
              if (has.length > 2) 'share',
            ],
          );
          menu.items[2 + i].button!.onPressed!();
          await t.pumpAndSettle();
          expect(asked.last, (
            const ['LookUp.invoke', 'SearchWeb.invoke', 'Share.invoke'][i],
            'moor',
          ), reason: label);
          expect(find.byType(GlassEditMenu), findsNothing);
          expect(now(), 'moor');
        }
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    }

    testWidgets(
      "a right click on an iPad marks the word and opens the whole menu at the pointer",
      (t) async {
        t.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(1180, 820);
        addTearDown(t.view.reset);
        await show(t);
        final there = at(t, first, 'moor');
        final right = await t.startGesture(
          there,
          kind: PointerDeviceKind.mouse,
          buttons: 2,
        );
        await right.up();
        await t.pumpAndSettle();
        expect(now(), 'moor');
        final glass = t.getRect(
          find.descendant(
            of: find.byType(GlassEditMenu),
            matching: find.byType(Glass),
          ),
        );
        expect(glass.topLeft, offsetMoreOrLessEquals(there, epsilon: .01));
        expect(glass.width, 250);
        await t.tapAt(const Offset(900, 40));
        await t.pumpAndSettle();
        expect(find.byType(GlassEditMenu), findsNothing);
        // Also where a finger has just opened the capsule.
        await t.longPressAt(at(t, first, 'moor'));
        await t.pumpAndSettle();
        expect(
          t
              .getSize(
                find.descendant(
                  of: find.byType(GlassEditMenu),
                  matching: find.byType(Glass),
                ),
              )
              .height,
          lessThan(50),
        );
        final again = at(t, first, 'August'),
            other = await t.startGesture(
              again,
              kind: PointerDeviceKind.mouse,
              buttons: 2,
            );
        await other.up();
        await t.pumpAndSettle();
        expect(now(), 'August');
        expect(
          t.getTopLeft(
            find.descendant(
              of: find.byType(GlassEditMenu),
              matching: find.byType(Glass),
            ),
          ),
          offsetMoreOrLessEquals(again, epsilon: .01),
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('has nothing in its menu that Android has no way to', (
      t,
    ) async {
      await show(t);
      await t.longPressAt(at(t, first, 'moor'));
      await t.pumpAndSettle();
      final menu = t.widget<GlassEditMenu>(find.byType(GlassEditMenu));
      expect(
        [for (final e in menu.items) e.button!.type.name],
        ['copy', 'share', 'selectAll'],
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('goes on marking as it is pulled, over several texts', (
      t,
    ) async {
      await show(t);
      final finger = await t.startGesture(at(t, first, 'moor'));
      await t.pump(const Duration(milliseconds: 600));
      await finger.moveTo(at(t, second, 'miles'));
      await t.pump();
      await finger.up();
      await t.pumpAndSettle();
      expect(now(), contains('moor in August'));
      expect(now(), endsWith('Six miles'));
    }, variant: touch);

    testWidgets('has the magnifier as it pulls on, and only then', (t) async {
      await show(t);
      final lens = find.byType(MagnifierDrop, skipOffstage: false),
          finger = await t.startGesture(at(t, first, 'moor'));
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 300));
      expect(now(), 'moor');
      expect(lens, findsNothing);
      await finger.moveBy(const Offset(40, 0));
      await t.pump();
      await finger.moveBy(const Offset(4, 0));
      await t.pump(const Duration(milliseconds: 400));
      expect(lens, findsOneWidget);
      // Over the line it shows, and over the end that goes with the finger.
      final box = t.widget<MagnifierDrop>(lens).box;
      expect(
        box.center.dy,
        moreOrLessEquals(
          at(t, first, 'moor').dy - MagnifierMotion.above,
          epsilon: 4,
        ),
      );
      expect(box.left, lessThan(at(t, first, 'moor').dx + 44));
      expect(box.right, greaterThan(at(t, first, 'moor').dx + 44));
      await finger.up();
      await t.pumpAndSettle();
      expect(lens, findsNothing);
      // A finger that scrolls, taps or taps twice has none.
      await t.drag(find.text(second), const Offset(0, -60));
      await t.pump(const Duration(milliseconds: 100));
      expect(lens, findsNothing);
      await t.pumpAndSettle();
    }, variant: touch);

    testWidgets('scrolls the page, and marks nothing', (t) async {
      await show(t);
      await t.dragFrom(at(t, second, 'miles'), const Offset(0, -80));
      await t.pumpAndSettle();
      expect(page.offset, greaterThan(40));
      expect(now(), isNull);
      expect(find.byType(GlassEditMenu), findsNothing);
    }, variant: touch);

    testWidgets('scrolls a list that goes sideways', (t) async {
      await show(t);
      final list = find.descendant(
        of: find.byKey(const ValueKey('sideways')),
        matching: find.byType(Scrollable),
      );
      await t.dragFrom(t.getCenter(list), const Offset(-160, 0));
      await t.pumpAndSettle();
      expect(t.state<ScrollableState>(list).position.pixels, greaterThan(80));
      expect(now(), isNull);
    }, variant: touch);

    testWidgets('a tap beside the words ends it, and a scroll there does not', (
      t,
    ) async {
      await show(t);
      await t.longPressAt(at(t, first, 'moor'));
      await t.pumpAndSettle();
      await t.drag(find.byKey(const ValueKey('over')), const Offset(0, -40));
      await t.pumpAndSettle();
      expect(now(), 'moor');
      await t.tapAt(t.getCenter(find.byKey(const ValueKey('over'))));
      await t.pumpAndSettle();
      expect(find.byType(GlassEditMenu), findsNothing);
      await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.keyC);
      await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      expect(copied, isNull);
    }, variant: touch);
  });

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets(
      'a button and links answer a tap of a ${kind.name}',
      (t) async {
        await show(t);
        await t.tap(find.text('Save it'), kind: kind);
        await t.pump(kDoubleTapTimeout);
        await t.tap(find.text('The way there'), kind: kind);
        await t.pump(kDoubleTapTimeout);
        await t.tapOnText(find.textRange.ofSubstring('see the weather'));
        await t.pumpAndSettle();
        expect(did, ['button', 'link', 'link in words']);
        expect(now(), isNull);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );
  }

  group('a mouse', () {
    Future<void> pull(WidgetTester t, Offset from, Offset to) async {
      final mouse = await t.startGesture(from, kind: PointerDeviceKind.mouse);
      await t.pump();
      await mouse.moveTo(Offset.lerp(from, to, .5)!);
      await t.pump();
      await mouse.moveTo(to);
      await t.pump();
      await mouse.up();
      await t.pumpAndSettle();
    }

    testWidgets('marks across several texts, and Command-C copies them', (
      t,
    ) async {
      await show(t);
      await pull(t, at(t, first, 'moor'), at(t, second, 'miles'));
      expect(now(), matches(RegExp(r'August\nSix')));
      await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.keyC);
      await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await t.pump();
      expect(copied, now());
      expect(page.offset, 0);
      expect(find.byType(GlassEditMenu), findsNothing);
    }, variant: mac);

    testWidgets('marks a word with two clicks; a right click has the menu', (
      t,
    ) async {
      await show(t);
      final there = at(t, second, 'miles');
      await t.tapAt(there, kind: PointerDeviceKind.mouse);
      await t.pump(const Duration(milliseconds: 60));
      await t.tapAt(there, kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(now(), 'miles');
      final right = await t.startGesture(
        there,
        kind: PointerDeviceKind.mouse,
        buttons: 2,
      );
      await right.up();
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
    }, variant: mac);

    testWidgets("all of it, text by text, without the controls' words", (
      t,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await show(t, focus: focus);
      await t.tapAt(at(t, first, 'moor'), kind: PointerDeviceKind.mouse);
      await t.pump(kDoubleTapTimeout);
      expect(focus.hasFocus, isTrue);
      await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.keyA);
      await t.sendKeyEvent(LogicalKeyboardKey.keyC);
      await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await t.pumpAndSettle();
      // Each text on its line, and a link in a sentence on the sentence's.
      expect(
        copied,
        startsWith(
          '$first\n$second\nThe way there\nBefore you go, see the weather\nPhoto 0 Photo 1 ',
        ),
      );
    }, variant: mac);
  });

  // A page of its own round what [child] is.
  Future<void> showIn(WidgetTester t, Widget child) => t.pumpWidget(
    GlassApp(
      home: GlassSelectionArea(
        onSelectionChanged: (now) => marked.add(now?.plainText),
        child: child,
      ),
    ),
  );

  testWidgets(
    'round a list that builds its rows as they come, each is a line',
    (t) async {
      await showIn(
        t,
        ListView.builder(
          controller: page,
          itemExtent: 60,
          itemBuilder: (_, i) => Text('Row number $i'),
        ),
      );
      final mouse = await t.startGesture(
        at(t, 'Row number 1', 'Row'),
        kind: PointerDeviceKind.mouse,
      );
      await t.pump();
      await mouse.moveTo(at(t, 'Row number 3', 'number') + const Offset(50, 0));
      await t.pump();
      await mouse.up();
      await t.pumpAndSettle();
      expect(now(), contains('number 1\nRow number 2\nRow number'));
      await t.drag(find.text('Row number 5'), const Offset(0, -200));
      await t.pumpAndSettle();
      expect(page.offset, greaterThan(100));
    },
    variant: mac,
  );

  testWidgets("a row's swipe and a tap on a row stay", (t) async {
    await showIn(
      t,
      GlassList(
        children: [
          GlassListSection(
            children: [
              GlassSwipeRow(
                endActions: [
                  GlassSwipeAction(
                    label: 'Flag',
                    icon: const SizedBox(),
                    onPressed: () => did.add('flag'),
                  ),
                ],
                child: GlassListRow(
                  title: const Text('Lower moor'),
                  onTap: () => did.add('row'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    await t.tap(find.text('Lower moor'));
    await t.pumpAndSettle();
    expect(did, ['row']);
    await t.pump(kDoubleTapTimeout);
    await t.drag(find.text('Lower moor'), const Offset(-110, 0));
    await t.pumpAndSettle();
    await t.tap(find.text('Flag'));
    await t.pumpAndSettle();
    expect(did, ['row', 'flag']);
    expect(now(), isNull);
  }, variant: touch);

  testWidgets('a sheet with words goes as it is pulled down', (t) async {
    final open = ValueNotifier(true);
    addTearDown(open.dispose);
    await t.pumpWidget(
      GlassApp(
        home: ValueListenableBuilder(
          valueListenable: open,
          builder: (_, up, _) => GlassSheet(
            open: up,
            onOpenChanged: (now) => open.value = now,
            content: (_) => const SizedBox(
              height: 300,
              child: GlassSelectionArea(
                child: Padding(padding: EdgeInsets.all(40), child: Text(first)),
              ),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.longPressAt(at(t, first, 'moor'));
    await t.pumpAndSettle();
    expect(find.byType(GlassEditMenu), findsOneWidget);
    expect(open.value, isTrue);
    await t.fling(find.text(first), const Offset(0, 260), 1500);
    await t.pumpAndSettle();
    expect(open.value, isFalse);
  }, variant: touch);

  testWidgets('the Tab key goes past the words to what is in them', (t) async {
    final button = FocusNode();
    addTearDown(button.dispose);
    await showIn(
      t,
      Column(
        children: [
          const Text(first),
          GlassButton(
            focusNode: button,
            onPressed: () {},
            child: const Text('Save it'),
          ),
        ],
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(button.hasPrimaryFocus, isTrue);
  }, variant: mac);

  testWidgets("what is marked shows in a message of one's own too", (t) async {
    Color wash(String text) => t
        .renderObject<RenderParagraph>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        )
        .selectionColor!;
    await showIn(
      t,
      const Column(
        children: [
          GlassChatBubble(side: RawChatSide.outgoing, text: first),
          GlassChatBubble(side: RawChatSide.incoming, text: second),
        ],
      ),
    );
    expect(wash(first), const Color(0xFFFFFFFF).withValues(alpha: .35));
    expect(wash(second).b, greaterThan(wash(second).r));
  });

  // As Apple's: on iOS 27 a share of the accent, on a Mac what AppKit has under marked words.
  for (final (where, light, dark) in [
    ('a phone', const Color(0x330088FF), const Color(0x590091FF)),
    ('a Mac', const Color(0x4D007AFF), const Color(0xFF3F648C)),
  ]) {
    for (final bright in Brightness.values) {
      testWidgets(
        'the wash on $where, ${bright.name}, in a field too',
        (t) async {
          t.platformDispatcher.platformBrightnessTestValue = bright;
          addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
          await t.pumpWidget(
            GlassApp(
              home: Column(
                children: const [
                  GlassSelectionArea(child: Text(first)),
                  GlassTextField(),
                ],
              ),
            ),
          );
          final words = t.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(first),
              matching: find.byType(RichText),
            ),
          );
          final field = t.widget<RawTextField>(find.byType(RawTextField));
          for (final wash in [words.selectionColor!, field.selectionColor!]) {
            expect(
              wash,
              isSameColorAs(
                bright == Brightness.light ? light : dark,
                threshold: .005,
              ),
            );
          }
        },
        variant: where == 'a Mac'
            ? mac
            : TargetPlatformVariant.only(TargetPlatform.iOS),
      );
    }
  }
}
