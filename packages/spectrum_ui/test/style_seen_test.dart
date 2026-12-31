// A value of a style that a component says it uses is seen.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

const _window = Size(800, 600);
const _ink = Color(0xFF2C5C8C);

Future<ByteData> _picture(WidgetTester tester) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & _window);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;
}

/// How many points of the window are [_ink].
Future<int> _count(WidgetTester tester) async {
  final picture = await _picture(tester);
  var count = 0;
  for (var i = 0; i < picture.lengthInBytes; i += 4) {
    if (_colour(picture, i) == _ink) count++;
  }
  return count;
}

/// The colour of the window at [place].
Future<Color> _at(WidgetTester tester, Offset place) async => _colour(
  await _picture(tester),
  (place.dy.floor() * _window.width.toInt() + place.dx.floor()) * 4,
);

Color _colour(ByteData picture, int i) => Color.fromARGB(
  picture.getUint8(i + 3),
  picture.getUint8(i),
  picture.getUint8(i + 1),
  picture.getUint8(i + 2),
);

/// The style of the text [words] as it is painted.
TextStyle _styleOf(WidgetTester tester, String words) =>
    tester.renderObject<RenderParagraph>(find.text(words)).text.style!;

void _setWindow(WidgetTester tester) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = _window;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('the background of a reorderable list is for the row that is '
      'moved, not for the handles', (tester) async {
    _setWindow(tester);
    final list = SpectrumReorderableList<String>(
      items: const ['Pier', 'Gate'],
      labelOf: (stop) => stop,
      onReorder: (from, to) {},
      style: const SpectrumStyle(
        backgroundColor: WidgetStatePropertyAll(_ink),
        side: WidgetStatePropertyAll(BorderSide(color: _ink, width: 2)),
      ),
    );
    await show(tester, list);
    expect(await _count(tester), 0);
    final finger = await tester.startGesture(
      tester.getTopLeft(find.byWidget(list)) + const Offset(20, 20),
      kind: ui.PointerDeviceKind.mouse,
    );
    await tester.pump();
    await finger.moveBy(const Offset(0, 12));
    await tester.pump();
    await finger.moveBy(const Offset(0, 12));
    await tester.pump(const Duration(milliseconds: 300));
    expect(await _count(tester), greaterThan(1000));
    await finger.up();
    await tester.pumpAndSettle();
  });

  for (final direction in TextDirection.values) {
    testWidgets('a split button has the corners of its style, '
        '${direction.name}', (tester) async {
      _setWindow(tester);
      Future<List<bool>> corners(BorderRadiusGeometry radius) async {
        await show(
          tester,
          SpectrumSplitButton(
            label: 'Export',
            onPressed: _none,
            actions: const [
              SpectrumSplitAction(label: 'As a table', onPressed: _none),
            ],
            style: SpectrumStyle(
              backgroundColor: const WidgetStatePropertyAll(_ink),
              borderRadius: WidgetStatePropertyAll(radius),
            ),
          ),
          direction: direction,
        );
        final halves = [
          for (final half in tester.renderObjectList<RenderBox>(
            find.descendant(
              of: find.byType(SpectrumSplitButton),
              matching: find.byType(SpectrumSurface),
            ),
          ))
            half.localToGlobal(Offset.zero) & half.size,
        ]..sort((a, b) => a.left.compareTo(b.left));
        expect(halves, hasLength(2));
        // Clear of an edge that falls between two pixels.
        const inside = Offset(1.5, 1.5);
        return [
          for (final half in halves) ...[
            await _at(tester, half.topLeft + inside) == _ink,
            await _at(tester, half.topRight + const Offset(-1.5, 1.5)) == _ink,
          ],
        ];
      }

      expect(await corners(BorderRadius.zero), [true, true, true, true]);
      // The halves stay square where they meet.
      expect(await corners(const BorderRadius.all(Radius.circular(8))), [
        false,
        true,
        true,
        false,
      ]);
      expect(
        await corners(
          const BorderRadiusDirectional.horizontal(start: Radius.circular(8)),
        ),
        direction == TextDirection.ltr
            ? [false, true, true, true]
            : [true, true, true, false],
      );
    });
  }

  testWidgets('a split button has the mouse cursor of its style', (
    tester,
  ) async {
    _setWindow(tester);
    Future<MouseCursor?> over(SpectrumStyle? style) async {
      await show(
        tester,
        SpectrumSplitButton(
          label: 'Export',
          onPressed: _none,
          actions: const [
            SpectrumSplitAction(label: 'As a table', onPressed: _none),
          ],
          style: style,
        ),
      );
      final mouse = await tester.createGesture(
        kind: ui.PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Export')));
      await tester.pumpAndSettle();
      final cursor = RendererBinding.instance.mouseTracker
          .debugDeviceActiveCursor(1);
      await mouse.removePointer();
      return cursor;
    }

    const help = SystemMouseCursors.help;
    expect(await over(null), isNot(help));
    expect(
      await over(
        const SpectrumStyle(mouseCursor: WidgetStatePropertyAll(help)),
      ),
      help,
    );
  });

  testWidgets('the text of a tour has the colour of its style, the title its '
      'text style too', (tester) async {
    _setWindow(tester);
    Future<void> tour(SpectrumStyle? style) => show(
      tester,
      SpectrumTour(
        steps: const [
          SpectrumTourStep(title: Text('Start here'), body: Text('One runs.')),
        ],
        step: 0,
        onStepChanged: (_) {},
        style: style,
        child: const SizedBox(height: 300),
      ),
    );
    final count = find.textContaining('1');
    await tour(null);
    final label = tester.widget<Text>(count).data!;
    for (final words in ['Start here', 'One runs.', label]) {
      expect(_styleOf(tester, words).color, isNot(_ink));
    }
    final size = _styleOf(tester, 'One runs.').fontSize;
    await tour(
      const SpectrumStyle(
        foregroundColor: WidgetStatePropertyAll(_ink),
        textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 31)),
      ),
    );
    for (final words in ['Start here', 'One runs.', label]) {
      expect(_styleOf(tester, words).color, _ink, reason: words);
    }
    expect(_styleOf(tester, 'Start here').fontSize, 31);
    expect(_styleOf(tester, 'One runs.').fontSize, size);
  });

  testWidgets('the background of a selected radio button is its ring, and its '
      'middle stays free', (tester) async {
    _setWindow(tester);
    const style = SpectrumStyle(backgroundColor: WidgetStatePropertyAll(_ink));
    for (final radio in [
      SpectrumRadio<int>(
        value: 0,
        groupValue: 0,
        onChanged: (_) {},
        style: style,
      ),
      SpectrumRadioGroup<int>(
        options: const [0],
        groupValue: 0,
        labelOf: (value) => 'Day',
        onChanged: (_) {},
        style: style,
      ),
    ]) {
      await show(tester, radio);
      final circle = tester.getRect(find.byType(SpectrumSurface));
      expect(await _at(tester, circle.center), isNot(_ink));
      expect(await _at(tester, circle.centerLeft + const Offset(3, 0)), _ink);
    }
  });
}

void _none() {}
