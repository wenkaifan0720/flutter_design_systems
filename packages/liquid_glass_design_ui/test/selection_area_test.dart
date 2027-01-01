import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
  late ScrollController page;
  String? copied;

  setUp(() {
    did = [];
    marked = [];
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
}
