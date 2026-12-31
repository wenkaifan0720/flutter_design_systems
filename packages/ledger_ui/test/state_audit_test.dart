import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/painted.dart';

// The state audit's findings on Ledger: nearly no part answered the pointer,
// and the row the keys are on in an open list showed two short rules only.

const _frame = ValueKey('frame');

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) => LedgerApp(
  currency: 'USD',
  brightness: brightness,
  debugShowCheckedModeBanner: false,
  home: Directionality(
    textDirection: direction,
    child: Builder(
      builder: (context) => Align(
        alignment: Alignment.topCenter,
        // The page's paper inside the frame: a state is measured on it.
        child: RepaintBoundary(
          key: _frame,
          child: ColoredBox(
            color: LedgerTheme.of(context).background,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [child],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(799, 599));
  addTearDown(mouse.removePointer);
  return mouse;
}

/// How far [part] stands from rest under the pointer, then held.
Future<({PaintedChange hover, PaintedChange held})> _point(
  WidgetTester tester,
  Finder part,
) async {
  await _settle(tester);
  final rest = await paintedPixels(tester, find.byKey(_frame));
  final mouse = await _mouse(tester);
  await mouse.moveTo(tester.getCenter(part));
  await _settle(tester);
  final hover = await paintedPixels(tester, find.byKey(_frame));
  await mouse.down(tester.getCenter(part));
  await _settle(tester);
  final held = await paintedPixels(tester, find.byKey(_frame));
  await mouse.moveTo(const Offset(799, 599));
  await mouse.up();
  await _settle(tester);
  return (hover: paintedChange(rest, hover), held: paintedChange(rest, held));
}

void main() {
  final parts = <String, Widget Function()>{
    'a row': () => LedgerRows(
      children: [LedgerRow(title: const Text('Email'), onTap: () {})],
    ),
    'a chip': () =>
        LedgerChip(const Text('Saved'), selected: false, onTap: () {}),
    'a checkbox': () => LedgerCheckbox(
      label: const Text('Receipt'),
      value: false,
      onChanged: (_) {},
    ),
    'a split button': () => LedgerSplitButton(
      const Text('Save'),
      onPressed: () {},
      menuLabel: 'Save options',
      actions: [LedgerSplitAction(label: 'Save a copy', onPressed: () {})],
    ),
  };
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      for (final MapEntry(key: name, value: part) in parts.entries) {
        testWidgets('$name answers the pointer, and a press goes further, in '
            '${brightness.name}, ${direction.name}', (tester) async {
          await tester.pumpWidget(
            _app(part(), brightness: brightness, direction: direction),
          );
          final words = switch (name) {
            'a row' => 'Email',
            'a chip' => 'Saved',
            'a checkbox' => 'Receipt',
            _ => 'Save',
          };
          final change = await _point(tester, find.text(words));
          expect(change.hover, showsOnThePart, reason: '${change.hover}');
          expect(change.held, showsOnThePart, reason: '${change.held}');
          expect(
            change.held.strong > change.hover.strong ||
                change.held.most > change.hover.most,
            isTrue,
            reason: 'a press goes deeper than the pointer: $change',
          );
        });
      }
    }
  }

  testWidgets("a slider's knob answers the pointer", (tester) async {
    await tester.pumpWidget(
      _app(
        LedgerSlider(
          value: 50,
          max: 100,
          label: const Text('Volume'),
          onChanged: (_) {},
        ),
      ),
    );
    await _settle(tester);
    final rest = await paintedPixels(tester, find.byKey(_frame));
    final mouse = await _mouse(tester);
    // The knob stands at the track's middle.
    final track = tester.getRect(find.byType(LedgerSlider));
    final strip = tester.getRect(
      find
          .descendant(
            of: find.byType(LedgerSlider),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    await mouse.moveTo(Offset(track.center.dx, strip.center.dy));
    await _settle(tester);
    final hover = paintedChange(
      rest,
      await paintedPixels(tester, find.byKey(_frame)),
    );
    expect(hover.most, greaterThanOrEqualTo(12), reason: '$hover');
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.grab,
    );
  });

  // The audit read the slider's cursor at the middle of its track and the
  // range slider's on its knobs, and took the two for different.
  testWidgets('a slider and a range slider show one cursor over a knob and '
      'one over the track', (tester) async {
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LedgerSlider(
              value: 50,
              max: 100,
              label: const Text('Volume'),
              onChanged: (_) {},
            ),
            LedgerRangeSlider(
              values: const LedgerRangeValues(20, 60),
              max: 100,
              label: const Text('Price'),
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    await _settle(tester);
    final mouse = await _mouse(tester);
    Future<MouseCursor?> over(Type slider, double along) async {
      final box = tester.getRect(find.byType(slider));
      await mouse.moveTo(Offset(box.left + box.width * along, box.bottom - 20));
      await tester.pump();
      return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    }

    expect(await over(LedgerSlider, .5), SystemMouseCursors.grab);
    expect(await over(LedgerRangeSlider, .2), SystemMouseCursors.grab);
    expect(await over(LedgerRangeSlider, .6), SystemMouseCursors.grab);
    expect(await over(LedgerSlider, .8), SystemMouseCursors.click);
    expect(await over(LedgerRangeSlider, .8), SystemMouseCursors.click);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'the option the keys are on reads across its row, in ${brightness.name}',
      (tester) async {
        await tester.pumpWidget(
          _app(
            LedgerSelect<String>(
              labelText: 'Paper size',
              value: 'A4',
              items: const [
                LedgerSelectItem(value: 'A4', label: 'A4'),
                LedgerSelectItem(value: 'A5', label: 'A5'),
                LedgerSelectItem(value: 'Letter', label: 'Letter'),
              ],
              onChanged: (_) {},
            ),
            brightness: brightness,
          ),
        );
        // One pixel a point, so the row's paper is read where it lies.
        tester.view.physicalSize = const Size(800, 600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _settle(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await _settle(tester);
        expect(find.text('Letter'), findsOneWidget);
        Future<List<int>> rowInk() async {
          // The row's paper at the end of the last option's line, well
          // clear of its words.
          final words = tester.getRect(find.text('Letter'));
          final view = tester.binding.renderViews.first;
          final layer = view.debugLayer! as OffsetLayer;
          return (await tester.runAsync(() async {
            final image = await layer.toImage(Offset.zero & view.size);
            final data = await image.toByteData();
            final at =
                ((words.center.dy.round()) * image.width +
                    (words.right - 20).round()) *
                4;
            final px = [
              data!.getUint8(at),
              data.getUint8(at + 1),
              data.getUint8(at + 2),
            ];
            image.dispose();
            return px;
          }))!;
        }

        final before = await rowInk();
        // The keys walk to the last option.
        for (var i = 0; i < 2; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await _settle(tester);
        }
        final after = await rowInk();
        final move = [for (var k = 0; k < 3; k++) (before[k] - after[k]).abs()]
            .reduce((a, b) => a > b ? a : b);
        expect(move, greaterThanOrEqualTo(10), reason: '$before -> $after');
      },
    );
  }

  // A button answers the pointer in its own ground: a ringed one's paper
  // takes the pointer's wash, as deep as any other surface's and no deeper (it
  // took a wash too faint to see, then that under the surface's impression
  // as well); a filled one lifts a tenth toward its words, which stay as
  // they are.
  for (final brightness in Brightness.values) {
    testWidgets("a ringed button's paper takes the pointer's wash, once, in "
        '${brightness.name}', (tester) async {
      await tester.pumpWidget(
        _app(
          LedgerButton(const Text('Export'), onPressed: () {}),
          brightness: brightness,
        ),
      );
      await _settle(tester);
      final t = LedgerTheme.of(tester.element(find.text('Export')));
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.text('Export')));
      await _settle(tester);
      final paper = await _pixel(tester, find.byType(LedgerButton));
      final wash = Color.alphaBlend(
        t.textPrimary.withValues(alpha: 0.08),
        t.background,
      );
      expect(paper, _near(wash));
    });

    testWidgets('a filled button lifts a tenth toward its words under the '
        'pointer, in ${brightness.name}', (tester) async {
      await tester.pumpWidget(
        _app(
          LedgerButton.filled(const Text('Send'), onPressed: () {}),
          brightness: brightness,
        ),
      );
      await _settle(tester);
      final fill = await _pixel(tester, find.byType(LedgerButton));
      final words = tester
          .widget<RichText>(
            find.descendant(
              of: find.byType(LedgerButton),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.text('Send')));
      await _settle(tester);
      final lifted = await _pixel(tester, find.byType(LedgerButton));
      expect(lifted, _near(Color.lerp(fill, words, 0.1)!));
    });
  }
}

/// The colour the frame shows just inside [part]'s leading end, at its middle:
/// its ground, clear of its words.
Future<Color> _pixel(WidgetTester tester, Finder part) async {
  final frame = tester.getRect(find.byKey(_frame));
  final box = tester.getRect(part);
  final pixels = await paintedPixels(tester, find.byKey(_frame));
  final x = (box.left + 12 - frame.left).round();
  final y = (box.center.dy - frame.top).round();
  final at = 4 * (y * frame.width.round() + x);
  return Color.fromARGB(255, pixels[at], pixels[at + 1], pixels[at + 2]);
}

/// Within a level of [color] in every channel.
Matcher _near(Color color) => predicate<Color>(
  (c) =>
      ((c.r - color.r) * 255).abs() <= 1.5 &&
      ((c.g - color.g) * 255).abs() <= 1.5 &&
      ((c.b - color.b) * 255).abs() <= 1.5,
  'within a level of $color',
);
