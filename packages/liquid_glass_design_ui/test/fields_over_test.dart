import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A field on a sheet or a popover, and the on-screen keyboard, against SwiftUI's on an iPhone 17 Pro (iOS 27.2 simulator). A field that comes
// first there doesn't bring the keyboard up as it opens. Where the page's field has it, the keyboard goes as a sheet comes, which stands
// as high as without one, and is back in that field once the sheet has gone. A tap into the sheet's own field brings it up, and the field
// is never behind it (ours holds that at every height).
void main() {
  const screen = Size(402, 874), keyboard = 336.0;
  late FocusNode page, own;
  setUp(() {
    page = FocusNode();
    own = FocusNode();
  });
  tearDown(() {
    page.dispose();
    own.dispose();
  });

  // What opens, with the field it holds at the top or at the foot.
  Widget over(
    String kind,
    bool open,
    ValueChanged<bool> ask, {
    required bool asks,
    required bool low,
    required Widget child,
  }) {
    Widget content(BuildContext context) {
      final field = Padding(
        padding: const EdgeInsets.all(16),
        child: GlassTextField(
          key: const Key('own'),
          focusNode: own,
          autofocus: asks,
        ),
      );
      final words = Container(
        key: const Key('words'),
        height: kind == 'a popover' || kind.contains('low') ? 40 : 200,
        alignment: Alignment.center,
        child: const Text('Words'),
      );
      return SizedBox(
        width: kind == 'a popover' ? 220 : null,
        child: Column(
          mainAxisSize: kind == 'a popover' || kind.contains('its content')
              ? MainAxisSize.min
              : MainAxisSize.max,
          children: [
            if (!low) field,
            words,
            if (low && !kind.contains('its content') && kind != 'a popover')
              const Spacer(),
            if (low) field,
          ],
        ),
      );
    }

    return kind == 'a popover'
        ? GlassPopover(
            open: open,
            onOpenChanged: ask,
            content: content,
            child: child,
          )
        : GlassSheet(
            open: open,
            onOpenChanged: ask,
            heights: switch (kind) {
              'a sheet of two heights' => const [.5, .95],
              'a low sheet of two heights' => const [.25, .6],
              'a sheet of half the screen' => const [.5],
              'a sheet of all the screen' => const [.95],
              _ => null,
            },
            content: content,
            child: child,
          );
  }

  // Until all is at rest, three of a screen's frames at a time, as only where it ends is asked for: the keyboard comes while a field has the
  // focus, and goes, as on a phone. What waits longer has half a second more.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 240; i++) {
      final now = t.view.viewInsets.bottom,
          to = t.testTextInput.isVisible ? keyboard : 0.0;
      if (now == to && !t.binding.hasScheduledFrame) {
        await t.pump(const Duration(milliseconds: 500));
        if (t.testTextInput.isVisible == to > 0 &&
            !t.binding.hasScheduledFrame) {
          return;
        }
        continue;
      }
      if (now != to) {
        final next = (now - to).abs() < 1 ? to : now + (to - now) * .58;
        t.view
          ..viewInsets = FakeViewPadding(bottom: next)
          ..padding = FakeViewPadding(top: 62, bottom: math.max(34 - next, 0));
      }
      await t.pump(const Duration(milliseconds: 48));
    }
    fail('It never came to rest.');
  }

  Future<void> show(
    WidgetTester t,
    String kind, {
    bool asks = false,
    bool low = false,
    Size size = screen,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
    var open = false;
    await t.pumpWidget(
      GlassApp(
        home: StatefulBuilder(
          builder: (context, set) => Column(
            children: [
              const SizedBox(height: 80),
              SizedBox(
                width: 240,
                child: GlassTextField(key: const Key('page'), focusNode: page),
              ),
              over(
                kind,
                open,
                (on) => set(() => open = on),
                asks: asks,
                low: low,
                child: GlassButton(
                  key: const Key('open'),
                  onPressed: () => set(() => open = true),
                  child: const Text('Open'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await settle(t);
  }

  Rect field(WidgetTester t) => t.getRect(find.byKey(const Key('own')));

  Future<void> close(
    WidgetTester t, [
    PointerDeviceKind kind = PointerDeviceKind.touch,
  ]) async {
    await t.tapAt(const Offset(200, 20), kind: kind);
    await settle(t);
    expect(find.byKey(const Key('own')), findsNothing);
  }

  const sheets = [
    'a sheet as high as its content',
    'a sheet of two heights',
    'a low sheet of two heights',
    'a sheet of half the screen',
    'a sheet of all the screen',
  ];

  for (final kind in [...sheets, 'a popover']) {
    group(kind, () {
      testWidgets('leaves the keyboard down as it opens', (t) async {
        await show(t, kind);
        await t.tap(find.byKey(const Key('open')));
        await t.pump();
        for (var i = 0; i < 40; i++) {
          await t.pump(const Duration(milliseconds: 16));
          expect(own.hasFocus, isFalse);
          expect(t.testTextInput.isVisible, isFalse);
        }
        await settle(t);
        expect(own.hasFocus, isFalse);
      });

      // What closes gives the focus back to the button, which has it as it opens again.
      for (final (pointer, how) in [
        (PointerDeviceKind.touch, 'a finger'),
        (PointerDeviceKind.mouse, 'a mouse'),
      ]) {
        for (final typed in ['nowhere', 'in it', 'on the page']) {
          testWidgets('opened again with $how, typed $typed: still down', (
            t,
          ) async {
            await show(t, kind);
            Future<void> press(String key) async {
              await t.tap(find.byKey(Key(key)), kind: pointer);
              await settle(t);
            }

            await press('open');
            final at = field(t);
            if (typed == 'in it') await press('own');
            await close(t, pointer);
            if (typed == 'on the page') {
              await press('page');
              expect(t.testTextInput.isVisible, isTrue);
              // As the keyboard is put away on an iPad, or by a tap on the page.
              page.unfocus();
              await settle(t);
            }
            for (var i = 0; i < 2; i++) {
              await press('open');
              expect(own.hasFocus, isFalse, reason: '${i + 2}');
              expect(t.testTextInput.isVisible, isFalse);
              expect(field(t), at);
              await close(t, pointer);
              expect(t.testTextInput.isVisible, isFalse);
            }
          });
        }
      }

      testWidgets('brings it up for a field that asks for it', (t) async {
        await show(t, kind, asks: true);
        await t.tap(find.byKey(const Key('open')));
        await settle(t);
        expect(own.hasPrimaryFocus, isTrue);
        expect(field(t).bottom, lessThan(screen.height - keyboard));
      });

      testWidgets('gives its first field the focus where a key opened it', (
        t,
      ) async {
        await show(t, kind);
        while (Focus.of(find.text('Open').evaluate().single).hasPrimaryFocus ==
            false) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pump();
        }
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await settle(t);
        expect(own.hasPrimaryFocus, isTrue);
      });

      for (final low in [false, true]) {
        testWidgets(
          'keeps a field at its ${low ? 'foot' : 'top'} above the keyboard',
          (t) async {
            await show(t, kind, low: low);
            await t.tap(find.byKey(const Key('open')));
            await settle(t);
            await t.tap(find.byKey(const Key('own')));
            await settle(t);
            expect(own.hasPrimaryFocus, isTrue);
            expect(t.testTextInput.isVisible, isTrue);
            expect(field(t).bottom, lessThan(screen.height - keyboard));
            expect(field(t).top, greaterThan(0));
          },
        );
      }
    });
  }

  for (final kind in sheets) {
    group('over the keyboard of the page $kind', () {
      testWidgets('takes it away, and gives it back as it goes', (t) async {
        // As high as it is without one.
        await show(t, kind);
        await t.tap(find.byKey(const Key('open')));
        await settle(t);
        final at = field(t);
        await close(t);

        await t.tap(find.byKey(const Key('page')));
        await settle(t);
        expect(page.hasPrimaryFocus, isTrue);
        expect(t.view.viewInsets.bottom, greaterThan(0));
        await t.tap(find.byKey(const Key('open')));
        await settle(t);
        expect(own.hasFocus, isFalse);
        expect(t.testTextInput.isVisible, isFalse);
        expect(field(t), at);
        await close(t);
        expect(page.hasPrimaryFocus, isTrue);
        expect(t.testTextInput.isVisible, isTrue);
      });

      for (final asks in [false, true]) {
        testWidgets(
          asks
              ? 'keeps a field that asks for it above it'
              : 'keeps its own field above it, tapped on its way',
          (t) async {
            await show(t, kind, asks: asks);
            await t.tap(find.byKey(const Key('page')));
            await settle(t);
            await t.tap(find.byKey(const Key('open')));
            if (!asks) {
              // The page's keyboard has not gone yet.
              for (var i = 0; i < 40; i++) {
                await t.pump(const Duration(milliseconds: 16));
              }
              own.requestFocus();
              await t.pump();
            }
            await settle(t);
            expect(own.hasPrimaryFocus, isTrue);
            expect(t.view.viewInsets.bottom, greaterThan(0));
            expect(field(t).bottom, lessThan(screen.height - keyboard));
            await close(t);
            expect(page.hasPrimaryFocus, isTrue);
          },
        );
      }
    });
  }

  for (final kind in ['a sheet as high as its content', 'a popover']) {
    testWidgets('on a Mac $kind gives its first field the focus', (t) async {
      await show(t, kind, size: const Size(1280, 800));
      await t.tap(find.byKey(const Key('open')));
      await t.pumpAndSettle();
      expect(own.hasPrimaryFocus, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
