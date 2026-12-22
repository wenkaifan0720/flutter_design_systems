import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';
import 'solid.dart';

// A card out of a link: a wash under the link, then the popover's glass with its tail; it takes neither the keyboard nor a screen reader.
void main() {
  SceneBinding.instance;
  late int followed;
  setUp(() => followed = 0);
  final link = find.text('Hurricane Ridge'),
      card = find.ancestor(
        of: find.byKey(const Key('card')),
        matching: find.byType(Glass),
      );

  Widget page() => TapRegionSurface(
    child: Overlay.wrap(
      child: Padding(
        padding: const EdgeInsets.only(top: 300),
        child: Column(
          children: [
            Text.rich(
              TextSpan(
                text: 'Up on ',
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GlassHoverCard(
                      semanticLabel: 'Hurricane Ridge',
                      onPressed: () => followed++,
                      content: (context) => const SizedBox(
                        key: Key('card'),
                        width: 220,
                        height: 100,
                      ),
                      child: const Text('Hurricane Ridge'),
                    ),
                  ),
                  const TextSpan(text: ' at dawn'),
                ],
              ),
            ),
            const SizedBox(height: 40),
            GlassButton(onPressed: () {}, child: const Text('Elsewhere')),
          ],
        ),
      ),
    ),
  );

  Future<TestGesture> mouse(WidgetTester t) async {
    final m = await t.createGesture(kind: PointerDeviceKind.mouse);
    await m.addPointer(location: const Offset(5, 5));
    addTearDown(m.removePointer);
    return m;
  }

  testWidgets('a tap anywhere on the card stays in it', (t) async {
    await t.pumpWidget(stage(page()));
    final m = await mouse(t);
    await m.moveTo(t.getCenter(link));
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    expectSolid(t, card);
  });

  testWidgets(
    'a pointer resting on the link brings the card after half a second, pointing at it',
    (t) async {
      await t.pumpWidget(stage(page()));
      final m = await mouse(t);
      await m.moveTo(t.getCenter(link));
      await t.pump(const Duration(milliseconds: 400));
      expect(card, findsNothing, reason: 'not yet');
      await t.pump(const Duration(milliseconds: 150));
      await t.pumpAndSettle();
      expect(card, findsOneWidget);
      final glass = t.getRect(card), words = t.getRect(link);
      expect(
        glass.bottom,
        lessThan(words.top),
        reason: 'over the link, with room above',
      );
      expect(t.widget<Glass>(card).tail?.value?.side, AxisDirection.down);
      // Onto the card: it stays.
      await m.moveTo(glass.center);
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
      expect(card, findsOneWidget);
      // Away from both: it goes back into the link.
      await m.moveTo(const Offset(5, 5));
      await t.pump(const Duration(milliseconds: 250));
      expect(card, findsOneWidget, reason: 'it waits a little');
      await t.pump(const Duration(milliseconds: 100));
      await t.pumpAndSettle();
      expect(card, findsNothing);
    },
  );

  testWidgets('a pointer passing over the link brings nothing', (t) async {
    await t.pumpWidget(stage(page()));
    final m = await mouse(t);
    await m.moveTo(t.getCenter(link));
    await t.pump(const Duration(milliseconds: 200));
    await m.moveTo(const Offset(5, 5));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(card, findsNothing);
  });

  testWidgets(
    'on a desktop a faint wash under the link while the pointer is on it; on an iPad none',
    (t) async {
      await ready(t);
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          stage(
            RawPlatformScope(platform: platform, child: page()),
            color: const Color(0xFFFFFFFF),
          ),
        );
        await t.pumpAndSettle();
        final rest = await see(t),
            m = await t.createGesture(kind: PointerDeviceKind.mouse);
        await m.addPointer(location: const Offset(5, 5));
        await m.moveTo(t.getCenter(link) + const Offset(0, 6));
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 17));
        }
        final seen = await see(t),
            words = t.getRect(link),
            changed = seen.changed(rest, by: 2);
        if (platform == TargetPlatform.macOS) {
          expect(
            changed.width,
            greaterThan(words.width),
            reason: 'the wash reaches past the words: $changed',
          );
          expect(
            changed.width,
            lessThan(words.width + 10),
            reason: 'and keeps off the letters beside them: $changed',
          );
          final under = seen.colour(words.bottomCenter + const Offset(0, 2));
          expect(under[0], inInclusiveRange(230, 250), reason: 'faint: $under');
        } else {
          expect(
            seen.changed(rest, by: 0),
            Rect.zero,
            reason: 'nothing before the card',
          );
        }
        await m.moveTo(const Offset(5, 5));
        await t.pump(const Duration(seconds: 1));
        await t.pumpAndSettle();
        await m.removePointer();
      }
    },
  );

  testWidgets(
    'the keyboard on the link shows its ring and the card; it stays on the link, and Escape or leaving closes it',
    (t) async {
      await t.pumpWidget(stage(page()));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
      expect(card, findsOneWidget);
      final linkFocus = Focus.of(t.element(link));
      expect(
        linkFocus.hasFocus,
        isTrue,
        reason: 'the keyboard stays on the link',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(card, findsNothing);
      expect(linkFocus.hasFocus, isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(followed, 1, reason: 'Enter follows the link');
      // On to the next stop it goes at once; back again, it comes.
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
      expect(card, findsNothing);
      await t.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
      expect(card, findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(card, findsNothing);
    },
  );

  testWidgets(
    'a long press opens it, a tap beside it closes it, a tap follows the link',
    (t) async {
      await t.pumpWidget(stage(page()));
      await t.longPress(link);
      await t.pumpAndSettle();
      expect(card, findsOneWidget);
      expect(followed, 0);
      await t.tap(find.text('Elsewhere'));
      await t.pumpAndSettle();
      expect(
        card,
        findsNothing,
        reason:
            'a tap beside it puts it away, and still reaches what it lands on',
      );
      await t.tap(link);
      expect(followed, 1);
    },
  );

  testWidgets(
    'a screen reader hears a link, and the page stays in reach while the card is open',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(page()));
      final node = t.getSemantics(link).getSemanticsData();
      expect(node.flagsCollection.isLink, isTrue);
      await t.longPress(link);
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Elsewhere'), findsOneWidget);
      expect(find.bySemanticsLabel('Hurricane Ridge'), findsWidgets);
      heard.dispose();
    },
  );

  // An iPhone 17 Pro's screen and safe area, with words at twice their size.
  const safe = EdgeInsets.only(top: 62, bottom: 34);
  const phone = MediaQueryData(
    size: Size(402, 874),
    padding: safe,
    viewPadding: safe,
    textScaler: TextScaler.linear(2),
  );
  final room = const EdgeInsets.fromLTRB(
    7,
    69,
    7,
    41,
  ).deflateRect(Offset.zero & phone.size);

  Widget onPhone(double tall) => stage(
    MediaQuery(
      data: phone,
      child: TapRegionSurface(
        child: Overlay.wrap(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(36, 260, 16, 0),
            child: Align(
              alignment: Alignment.topLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Twelve miles along ',
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GlassHoverCard(
                        content: (context) => SizedBox(
                          key: const Key('card'),
                          width: 260,
                          height: tall,
                        ),
                        child: const Text(
                          'Hurricane Ridge',
                          textScaler: TextScaler.noScaling,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    text: 2,
  );

  testWidgets(
    'on a phone at twice the size the card stays in the safe area; one taller than the room is cut to it and scrolls',
    (t) async {
      await ready(t, size: phone.size);
      final m = await mouse(t);
      for (final tall in [390.0, 2000.0]) {
        await m.moveTo(const Offset(5, 5));
        await t.pumpWidget(onPhone(tall));
        await t.pump(const Duration(seconds: 1));
        await t.pumpAndSettle();
        await m.moveTo(t.getCenter(link));
        await t.pump(const Duration(milliseconds: 550));
        await t.pumpAndSettle();
        final glass = t.getRect(card), words = t.getRect(link);
        expect(
          room.contains(glass.topLeft) &&
              room.contains(glass.bottomRight - const Offset(.01, .01)),
          isTrue,
          reason: '$tall: $glass in $room',
        );
        expect(
          glass.top,
          greaterThan(words.bottom),
          reason: '$tall: under the link, where the room is, and never over it',
        );
        expect(t.takeException(), isNull);
        final list = t
            .state<ScrollableState>(
              find.descendant(of: card, matching: find.byType(Scrollable)),
            )
            .position;
        if (tall < 1000) {
          expect(list.maxScrollExtent, 0, reason: 'it fits');
          continue;
        }
        expect(list.maxScrollExtent, greaterThan(1000));
        await m.moveTo(glass.center);
        await t.sendEventToBinding(
          PointerScrollEvent(
            position: glass.center,
            scrollDelta: const Offset(0, 300),
            kind: PointerDeviceKind.mouse,
          ),
        );
        await t.pumpAndSettle();
        expect(list.pixels, 300);
        expect(
          card,
          findsOneWidget,
          reason: 'it stays while the pointer is on it',
        );
      }
    },
  );
}
