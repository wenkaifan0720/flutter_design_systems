import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/painted.dart';

// The state audit's findings on Minimal: no control answered the pointer,
// where shadcn/ui tints every button, toggle, tab and row; a slider's thumb
// took no ring under it; and buttons showed the hand, where shadcn/ui keeps
// the arrow.

const _frame = ValueKey('frame');
const _away = Offset(799, 599);

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) => MinimalApp(
  brightness: brightness,
  debugShowCheckedModeBanner: false,
  home: Directionality(
    textDirection: direction,
    child: Builder(
      builder: (context) => Align(
        alignment: Alignment.topCenter,
        // The page's ground inside the frame: a state is measured on it.
        child: RepaintBoundary(
          key: _frame,
          child: ColoredBox(
            color: context.minimalTheme.background,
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

void _oneToOne(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  addTearDown(mouse.removePointer);
  return mouse;
}

MouseCursor _cursor() =>
    RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;

/// How far the frame stands from rest with the pointer [at] a place, then
/// held there.
Future<({PaintedChange hover, PaintedChange held})> _point(
  WidgetTester tester,
  Offset at,
) async {
  await tester.pumpAndSettle();
  final rest = await paintedPixels(tester, find.byKey(_frame));
  final mouse = await _mouse(tester);
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
  final hover = await paintedPixels(tester, find.byKey(_frame));
  await mouse.down(at);
  await tester.pumpAndSettle();
  final held = await paintedPixels(tester, find.byKey(_frame));
  await mouse.moveTo(_away);
  await mouse.up();
  await tester.pumpAndSettle();
  expect(
    await paintedPixels(tester, find.byKey(_frame)),
    rest,
    reason: 'the part kept its tint after the pointer left',
  );
  return (hover: paintedChange(rest, hover), held: paintedChange(rest, held));
}

void main() {
  // What presses takes shadcn/ui's tint: the accent fill under a bare or a
  // bordered part, a filled one at 90%.
  final parts = <String, (Widget Function(), String)>{
    'a ghost button': (
      () => MinimalButton(
        onPressed: () {},
        variant: MinimalButtonVariant.ghost,
        child: const Text('More'),
      ),
      'More',
    ),
    'a bordered button': (
      () => MinimalButton(
        onPressed: () {},
        variant: MinimalButtonVariant.secondary,
        child: const Text('Cancel'),
      ),
      'Cancel',
    ),
    'a primary button': (
      () => MinimalButton(onPressed: () {}, child: const Text('Save')),
      'Save',
    ),
    'a chip': (() => MinimalChip(const Text('Open'), onPressed: () {}), 'Open'),
    'a list row': (
      () => MinimalListSection(
        children: [MinimalListTile(title: const Text('Email'), onTap: () {})],
      ),
      'Email',
    ),
    'a split button': (
      () => MinimalSplitButton(
        'Send',
        onPressed: () {},
        menuLabel: 'More ways to send',
        variant: MinimalButtonVariant.secondary,
        actions: [MinimalMenuItem('Send later', onPressed: () {})],
      ),
      'Send',
    ),
  };
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      for (final MapEntry(key: name, value: (part, words)) in parts.entries) {
        testWidgets('$name takes the tint under the pointer, and a press goes '
            'further, in ${brightness.name}, ${direction.name}', (
          tester,
        ) async {
          _oneToOne(tester);
          await tester.pumpWidget(
            _app(part(), brightness: brightness, direction: direction),
          );
          final change = await _point(
            tester,
            tester.getCenter(find.text(words)),
          );
          // More than eight levels over a good part of the frame: the
          // part's whole face moved, quietly.
          expect(change.hover.most, greaterThan(8), reason: '${change.hover}');
          expect(change.hover.any, greaterThan(10), reason: '${change.hover}');
          expect(
            change.held.most,
            greaterThan(change.hover.most),
            reason: 'hover ${change.hover}, held ${change.held}',
          );
        });
      }
    }
  }

  final still = <String, (Widget Function(), Finder)>{
    'a checkbox': (
      () => MinimalCheckbox(
        value: false,
        semanticLabel: 'Agree',
        onChanged: (_) {},
      ),
      find.byType(MinimalCheckbox),
    ),
    'a radio': (
      () => MinimalRadio(
        selected: false,
        semanticLabel: 'Pickup',
        onPressed: () {},
      ),
      find.byType(MinimalRadio),
    ),
    'a text field': (
      () => const MinimalTextField(labelText: 'Name'),
      find.byType(EditableText),
    ),
  };
  for (final MapEntry(key: name, value: (part, finder)) in still.entries) {
    testWidgets('$name stays as it is under the pointer, as shadcn/ui\'s', (
      tester,
    ) async {
      _oneToOne(tester);
      await tester.pumpWidget(_app(part()));
      await tester.pumpAndSettle();
      final rest = await paintedPixels(tester, find.byKey(_frame));
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(finder));
      await tester.pumpAndSettle();
      expect(await paintedPixels(tester, find.byKey(_frame)), rest);
    });
  }

  testWidgets('a button, a chip, a tab and a checkbox keep the arrow; a link '
      'shows the hand', (tester) async {
    _oneToOne(tester);
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MinimalButton(onPressed: () {}, child: const Text('Save')),
            MinimalChip(const Text('Open'), onPressed: () {}),
            MinimalTabBar(
              tabs: const [Text('Overview'), Text('Activity')],
              selectedIndex: 0,
              onChanged: (_) {},
            ),
            MinimalCheckbox(
              value: false,
              semanticLabel: 'Agree',
              onChanged: (_) {},
            ),
            MinimalLink(const Text('Docs'), onPressed: () {}),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final mouse = await _mouse(tester);
    for (final finder in [
      find.text('Save'),
      find.text('Open'),
      find.text('Activity'),
      find.byType(MinimalCheckbox),
    ]) {
      await mouse.moveTo(tester.getCenter(finder));
      await tester.pump();
      expect(_cursor(), SystemMouseCursors.basic, reason: '$finder');
    }
    await mouse.moveTo(tester.getCenter(find.text('Docs')));
    await tester.pump();
    expect(_cursor(), SystemMouseCursors.click);
  });

  for (final brightness in Brightness.values) {
    testWidgets("an idle tab's words take the text colour under the pointer; "
        'the chosen tab stays, in ${brightness.name}', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          MinimalTabBar(
            tabs: const [Text('Overview'), Text('Activity')],
            selectedIndex: 0,
            onChanged: (_) {},
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      Color ink(String words) =>
          tester.widget<Text>(find.text(words)).style!.color!;
      final theme = tester.element(find.text('Activity')).minimalTheme;
      expect(ink('Activity'), theme.mutedForeground);
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.text('Activity')));
      await tester.pumpAndSettle();
      expect(ink('Activity'), theme.foreground);
      await mouse.moveTo(tester.getCenter(find.text('Overview')));
      await tester.pumpAndSettle();
      expect(ink('Activity'), theme.mutedForeground);
      expect(ink('Overview'), theme.foreground);
    });
  }

  testWidgets("a link's underline firms under the pointer, and its ground "
      'takes no tint', (tester) async {
    _oneToOne(tester);
    await tester.pumpWidget(
      _app(MinimalLink(const Text('Reading guide'), onPressed: () {})),
    );
    await tester.pumpAndSettle();
    Color line() =>
        tester.widget<Text>(find.text('Reading guide')).style!.decorationColor!;
    final rest = line();
    final before = await paintedPixels(tester, find.byKey(_frame));
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('Reading guide')));
    await tester.pumpAndSettle();
    expect(line().a, greaterThan(rest.a));
    final change = paintedChange(
      before,
      await paintedPixels(tester, find.byKey(_frame)),
    );
    // The underline alone moved: a hair of the frame, no face.
    expect(change.most, greaterThan(8));
    expect(change.any, lessThan(5));
  });

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets("a slider's thumb wears the ring under the pointer, and "
          'only there, in ${brightness.name}, ${direction.name}', (
        tester,
      ) async {
        _oneToOne(tester);
        await tester.pumpWidget(
          _app(
            SizedBox(
              width: 240,
              child: MinimalSlider(
                label: const Text('Volume'),
                value: 0.25,
                onChanged: (_) {},
              ),
            ),
            brightness: brightness,
            direction: direction,
          ),
        );
        await tester.pumpAndSettle();
        final rest = await paintedPixels(tester, find.byKey(_frame));
        final track = tester.getRect(find.byType(CustomPaint).last);
        final rtl = direction == TextDirection.rtl;
        // The 16 px thumb's middle at a quarter of its travel.
        final along = 8 + 0.25 * (track.width - 16);
        final thumb = Offset(
          rtl ? track.right - along : track.left + along,
          track.center.dy,
        );
        final far = Offset(
          rtl ? track.left + 20 : track.right - 20,
          track.center.dy,
        );
        final mouse = await _mouse(tester);
        await mouse.moveTo(far);
        await tester.pumpAndSettle();
        expect(
          await paintedPixels(tester, find.byKey(_frame)),
          rest,
          reason: 'the track answered away from the thumb',
        );
        await mouse.moveTo(thumb);
        await tester.pumpAndSettle();
        final over = paintedChange(
          rest,
          await paintedPixels(tester, find.byKey(_frame)),
        );
        // A 4 px ring round a 16 px thumb, at half the ring colour.
        expect(over.most, greaterThan(24), reason: '$over');
        expect(over.strong, greaterThan(0.2), reason: '$over');
        expect(_cursor(), SystemMouseCursors.grab);
      });
    }
  }

  testWidgets('the page dots take the tint under the pointer, and a press '
      'goes further', (tester) async {
    _oneToOne(tester);
    await tester.pumpWidget(
      _app(MinimalPageDots(pageCount: 5, page: 1, onPageChanged: (_) {})),
    );
    final change = await _point(
      tester,
      tester.getCenter(find.byType(MinimalPageDots)),
    );
    expect(change.hover.most, greaterThan(8), reason: '${change.hover}');
    expect(change.hover.any, greaterThan(5), reason: '${change.hover}');
    expect(change.held.most, greaterThan(change.hover.most));
  });

  // An open menu's row paints the pointer's place itself, in the muted fill
  // (as it paints the keyboard's): the press's hover tint does not lie over
  // that as well, which read a shade darker than any other lit row.
  for (final brightness in Brightness.values) {
    testWidgets("an open menu's row under the pointer wears the muted fill, "
        'once, in ${brightness.name}', (tester) async {
      _oneToOne(tester);
      const screen = ValueKey('screen');
      await tester.pumpWidget(
        RepaintBoundary(
          key: screen,
          child: _app(
            MinimalMenu.button(
              const Text('Sort'),
              semanticLabel: 'Sort files',
              items: [
                MinimalMenuItem('Name', onPressed: () {}),
                MinimalMenuItem('Date', onPressed: () {}),
              ],
            ),
            brightness: brightness,
          ),
        ),
      );
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      final words = tester.getRect(find.text('Date'));
      final mouse = await _mouse(tester);
      await mouse.moveTo(words.center);
      await tester.pumpAndSettle();
      final pixels = await paintedPixels(tester, find.byKey(screen));
      // The row's fill, just before its words.
      final at = 4 * (words.center.dy.round() * 800 + (words.left - 4).round());
      final muted = tester.element(find.text('Date')).minimalTheme.muted;
      int level(double channel) => (channel * 255).round();
      expect(
        [pixels[at], pixels[at + 1], pixels[at + 2]],
        [level(muted.r), level(muted.g), level(muted.b)],
      );
    });
  }
}
