// A value of a style that a component says it uses is seen.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_design_ui/ant_design_ui.dart';

import 'support.dart';

const _window = Size(800, 600);
const _ink = Color(0xFF2C5C8C), _other = Color(0xFFB0306A);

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
  for (final form in AntFormFactor.values) {
    final theme = AntThemeData.light(formFactor: form);

    testWidgets('the background of an action sheet is behind its actions, '
        '${form.name}', (tester) async {
      _setWindow(tester);
      const sheet = AntActionSheet(
        actions: [AntAction('Duplicate', onPressed: _none)],
        onCancel: _none,
        style: AntStyle(backgroundColor: WidgetStatePropertyAll(_ink)),
      );
      await show(tester, sheet, theme: theme);
      final left = tester.getRect(find.byWidget(sheet)).left + 4;
      for (final words in ['Duplicate', 'Cancel']) {
        final row = Offset(left, tester.getCenter(find.text(words)).dy);
        expect(await _at(tester, row), _ink, reason: words);
        // A press is still seen.
        final finger = await tester.startGesture(row);
        await tester.pumpAndSettle();
        expect(await _at(tester, row), isNot(_ink), reason: '$words, pressed');
        await finger.up();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a sideColor alone is the border of a slider to confirm, '
        '${form.name}', (tester) async {
      _setWindow(tester);
      const slider = AntSlideToConfirm(
        label: 'Slide to pay',
        onConfirm: _none,
        style: AntStyle(sideColor: WidgetStatePropertyAll(_ink)),
      );
      await show(tester, slider, theme: theme);
      final box = tester.getRect(find.byWidget(slider));
      expect(await _at(tester, box.centerRight - const Offset(0.5, 0)), _ink);
      expect(await _at(tester, box.topCenter + const Offset(0, 0.5)), _ink);
    });

    testWidgets('a sideColor alone is the border of a segmented control, '
        '${form.name}', (tester) async {
      _setWindow(tester);
      Future<int> borders(AntStyle style) async {
        final control = AntSegmented<int>(
          segments: const [
            AntSegment(value: 0, label: 'Day'),
            AntSegment(value: 1, label: 'Week'),
          ],
          value: 0,
          onChanged: (_) {},
          style: style,
        );
        await show(tester, control, theme: theme);
        final box = tester.getRect(find.byWidget(control));
        final edge = await _at(tester, box.topCenter + const Offset(0, 0.5));
        expect(edge == _ink, style.sideColor!.resolve(const {}) != null);
        return tester
            .widgetList<AntSurface>(find.byType(AntSurface))
            .where((surface) => surface.face.line == _ink)
            .length;
      }

      // Of the whole and of the selected option, or of that alone.
      expect(
        await borders(const AntStyle(sideColor: WidgetStatePropertyAll(_ink))),
        2,
      );
      expect(
        await borders(
          AntStyle(
            sideColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected) ? _ink : null,
            ),
          ),
        ),
        1,
      );
    });

    testWidgets('a spinner has the iconColor, its text the foregroundColor, '
        '${form.name}', (tester) async {
      _setWindow(tester);
      await show(
        tester,
        const AntSpin(
          size: AntSize.large,
          description: Text('Loading films'),
          style: AntStyle(
            iconColor: WidgetStatePropertyAll(_ink),
            foregroundColor: WidgetStatePropertyAll(_other),
          ),
        ),
        theme: theme,
        settle: false,
      );
      // The first of the dots is at its brightest.
      await tester.pump(const Duration(seconds: 1));
      expect(await _count(tester), greaterThan(20));
      expect(_styleOf(tester, 'Loading films').color, _other);
    });
  }
}

void _none() {}
