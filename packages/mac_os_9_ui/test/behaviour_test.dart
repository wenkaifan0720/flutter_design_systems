import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

import 'app.dart';

// The colour of the pixel at [x], [y] of what [finder] finds, the nearest one
// that paints by itself.
Future<Color> _colorAt(WidgetTester tester, Finder finder, int x, int y) async {
  final color = await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(finder);
    final image = await boundary.toImage();
    final data = (await image.toByteData())!;
    final at = data.getUint32((y * image.width + x) * 4);
    image.dispose();
    return Color((at >> 8) | 0xFF000000);
  });
  return color!;
}

const Color _face = Color(0xFFDDDDDD), _dark = Color(0xFF666666);
const Key _sheet = Key('sheet');

Widget _sheetOf(Widget child) => RepaintBoundary(
  key: _sheet,
  child: ColoredBox(
    color: _face,
    child: Padding(padding: const EdgeInsets.all(10), child: child),
  ),
);

void main() {
  useWholePixels();

  testWidgets('a held button is dark, and light again beside it', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      app(
        _sheetOf(
          MacOs9Button(onPressed: () => presses++, child: const Text('OK')),
        ),
      ),
    );
    Future<Color> face() => _colorAt(tester, find.byKey(_sheet), 18, 20);
    final middle = tester.getCenter(find.byType(MacOs9Button));
    expect(await face(), _face);
    final mouse = await tester.startGesture(
      middle,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(await face(), _dark);
    await mouse.moveTo(middle + const Offset(0, 60));
    await tester.pump();
    expect(await face(), _face);
    await mouse.moveTo(middle);
    await tester.pump();
    expect(await face(), _dark);
    expect(presses, 0);
    await mouse.up();
    await tester.pump();
    expect(presses, 1);
    await tester.pumpAndSettle();
    expect(await face(), _face);
  }, variant: desktop);

  Widget dialog(List<String> log) => MacOs9Defaults(
    child: _sheetOf(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MacOs9Button(
            isCancel: true,
            onPressed: () => log.add('Cancel'),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 12),
          MacOs9Button(
            isDefault: true,
            onPressed: () => log.add('OK'),
            child: const Text('OK'),
          ),
          SizedBox(
            width: 100,
            child: MacOs9TextField(
              autofocus: true,
              onSubmitted: (_) => log.add('field'),
            ),
          ),
        ],
      ),
    ),
  );

  testWidgets('Return shows the default button dark, and then presses it', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(app(dialog(log)));
    await tester.pump();
    final ok = tester.getRect(
      find.ancestor(of: find.text('OK'), matching: find.byType(MacOs9Button)),
    );
    Future<Color> face() => _colorAt(
      tester,
      find.byKey(_sheet),
      ok.left.round() + 8,
      ok.center.dy.round(),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(await face(), _dark);
    expect(log, isEmpty);
    await tester.pump(const Duration(milliseconds: 140));
    expect(log, ['OK']);
    expect(await face(), _face);
  }, variant: desktop);

  testWidgets('Escape and Command with the full stop press Cancel', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(app(dialog(log)));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 140));
    expect(log, ['Cancel']);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pump(const Duration(milliseconds: 140));
    expect(log, ['Cancel', 'Cancel']);
  }, variant: desktop);

  testWidgets('Return presses the button that has the keyboard', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(app(dialog(log)));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    final ok = tester.getRect(
      find.ancestor(of: find.text('OK'), matching: find.byType(MacOs9Button)),
    );
    // The ring of the default one is gone meanwhile.
    expect(
      await _colorAt(
        tester,
        find.byKey(_sheet),
        ok.left.round() - 3,
        ok.center.dy.round(),
      ),
      _face,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(log, ['Cancel']);
  }, variant: desktop);

  testWidgets('Return presses a link that has the keyboard', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(
      app(
        MacOs9Dialog(
          title: const Text('Save'),
          actions: [
            MacOs9Button(
              isDefault: true,
              onPressed: () => log.add('OK'),
              child: const Text('OK'),
            ),
          ],
          child: MacOs9Link(
            onPressed: () => log.add('More'),
            child: const Text('More'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(log, ['More']);
  }, variant: desktop);

  testWidgets('the word of a checkbox ticks it, and so does Space', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<bool>(
          false,
          (value, change) => MacOs9Checkbox(
            value: value,
            autofocus: true,
            onChanged: (next) => change(next!),
            label: const Text('Show names'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Show names'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(valueOf<bool>(tester), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(valueOf<bool>(tester), isFalse);
  }, variant: desktop);

  testWidgets('the arrow keys choose among radio buttons', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<String>(
          'Daily',
          (value, change) => MacOs9RadioGroup<String>(
            options: const ['Daily', 'Weekly', 'Monthly'],
            groupValue: value,
            onChanged: change,
            labelOf: (option) => option,
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), 'Weekly');
    // Rows of 16 with 4 between them.
    expect(
      tester.getTopLeft(find.text('Weekly')).dy -
          tester.getTopLeft(find.text('Daily')).dy,
      20,
    );
  }, variant: desktop);

  testWidgets('a held little arrow goes on, and the keys change a number too', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<double?>(
          3,
          (value, change) =>
              MacOs9NumberField(value: value, min: 0, onChanged: change),
        ),
      ),
    );
    final field = tester.getRect(find.byType(MacOs9NumberField));
    expect(field.height, 25);
    final mouse = await tester.startGesture(
      field.topRight + const Offset(-6, 6),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(valueOf<double?>(tester), 4);
    await tester.pump(const Duration(milliseconds: 260));
    expect(valueOf<double?>(tester), 5);
    await tester.pump(const Duration(milliseconds: 210));
    expect(valueOf<double?>(tester), 6);
    await mouse.up();
    await tester.pumpAndSettle();
    await tester.tapAt(
      field.bottomRight + const Offset(-6, -6),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(valueOf<double?>(tester), 5);
    // The mouse has brought the keyboard to the field.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(valueOf<double?>(tester), 4);
  }, variant: desktop);

  testWidgets('the accent is a colour of the app', (tester) async {
    const green = Color(0xFF66CC66);
    await tester.pumpWidget(
      app(
        theme: MacOs9ThemeData(
          colors: MacOs9Colors.light(accent: MacOs9Accent.from(green)),
        ),
        _sheetOf(
          const SizedBox(width: 100, child: MacOs9TextField(autofocus: true)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      await _colorAt(tester, find.byKey(_sheet), 9, 20),
      const Color(0xFF339933),
    );
  }, variant: desktop);

  testWidgets('the tick reaches over the right edge in both directions', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        app(
          Directionality(
            textDirection: direction,
            child: _sheetOf(
              MacOs9Checkbox(
                value: true,
                onChanged: (_) {},
                semanticLabel: 'Names',
              ),
            ),
          ),
        ),
      );
      // Beside the box of 12 pixels.
      expect(
        await _colorAt(tester, find.byKey(_sheet), 22, 11),
        const Color(0xFF000000),
        reason: direction.name,
      );
    }
  }, variant: desktop);

  final parts = <String, Widget>{
    'a button': MacOs9Button(onPressed: () {}, child: const Text('OK')),
    'a bevel button': MacOs9BevelButton(
      onPressed: () {},
      child: const Text('B'),
    ),
    'a checkbox': MacOs9Checkbox(
      value: true,
      onChanged: (_) {},
      label: const Text('Show names'),
    ),
    'a radio button': MacOs9Radio<int>(
      value: 1,
      groupValue: 1,
      onChanged: (_) {},
      label: const Text('Daily'),
    ),
    'a text field': const MacOs9TextField(),
    'a number field': MacOs9NumberField(value: 1, onChanged: (_) {}),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name has room for a finger', (tester) async {
      await tester.pumpWidget(
        app(SizedBox(key: const Key('part'), width: 160, child: part)),
      );
      final size = tester.getSize(find.byKey(const Key('part')));
      expect(size.height, greaterThanOrEqualTo(40));
    }, variant: phone);

    testWidgets('$name grows with the text', (tester) async {
      Future<double> height(double scale) async {
        await tester.pumpWidget(
          app(
            SizedBox(key: const Key('part'), width: 160, child: part),
            textScale: scale,
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.byKey(const Key('part'))).height;
      }

      final once = await height(1);
      expect(await height(2), greaterThanOrEqualTo(once + 15));
    }, variant: desktop);
  }

  testWidgets('a label stands on the line of its control', (tester) async {
    for (final field in [
      const MacOs9TextField(hintText: 'Words'),
      const MacOs9TextField(hintText: 'Words', minLines: 3, maxLines: 3),
    ]) {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 200,
            child: MacOs9Field(
              labelText: 'Label',
              labelWidth: 60,
              child: field,
            ),
          ),
        ),
      );
      double lineOf(String words) {
        final text = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(words),
            matching: find.byType(RichText),
          ),
        );
        return tester.getTopLeft(find.text(words)).dy +
            text.getDryBaseline(text.constraints, TextBaseline.alphabetic)!;
      }

      expect(lineOf('Label'), closeTo(lineOf('Words'), 0.01));
    }
  }, variant: both);

  testWidgets('the widths of labels and dialogs follow the letters', (
    tester,
  ) async {
    for (final (ratio, pixel) in const [(1.0, 1.0), (1.5, 4 / 3), (2.0, 1.0)]) {
      tester.view.devicePixelRatio = ratio;
      await tester.pumpWidget(
        app(
          const MacOs9Dialog(
            title: Text('Task'),
            width: 240,
            child: MacOs9Field(
              labelText: 'Assignee:',
              labelWidth: 76,
              child: MacOs9TextField(key: Key('control')),
            ),
          ),
        ),
      );
      final dialog = tester.getRect(find.byType(MacOs9Dialog));
      expect(dialog.width, moreOrLessEquals(240 * pixel, epsilon: 0.01));
      final control = tester.getRect(find.byKey(const Key('control')));
      final label = tester.getRect(find.text('Assignee:'));
      expect(label.height, moreOrLessEquals(16 * pixel, epsilon: 0.01));
      expect(
        control.right - control.width - (label.right + 5 * pixel),
        moreOrLessEquals(0, epsilon: 1.01 * pixel),
      );
    }
  }, variant: desktop);

  testWidgets('the line of a group box meets the middle of its label', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        _sheetOf(
          MacOs9GroupBox(
            label: MacOs9Checkbox(
              value: true,
              onChanged: (_) {},
              label: const Text('On'),
            ),
            child: const SizedBox(width: 80, height: 20),
          ),
        ),
      ),
    );
    final word = tester.getRect(find.text('On'));
    final line = word.center.dy.round() + 3;
    expect(
      await _colorAt(tester, find.byKey(_sheet), 12, line),
      const Color(0xFF888888),
    );
    expect(await _colorAt(tester, find.byKey(_sheet), 12, line - 1), _face);
  }, variant: both);

  testWidgets('letters of another typeface keep their soft edges', (
    tester,
  ) async {
    Future<bool> isSharp(String hint) async {
      await tester.pumpWidget(
        app(SizedBox(width: 90, child: MacOs9TextField(hintText: hint))),
      );
      return tester.layers.any((layer) => layer is ColorFilterLayer);
    }

    expect(await isSharp('Words'), isTrue);
    expect(await isSharp('أضف'), isFalse);
  }, variant: desktop);
}
