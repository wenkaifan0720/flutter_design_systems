// A value of a style that a component says it uses is seen.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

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

const _filled = WeStyle(backgroundColor: WidgetStatePropertyAll(_ink));

void main() {
  testWidgets('the text of a tour has the colour of its style, the title its '
      'text style too', (tester) async {
    _setWindow(tester);
    Future<void> tour(WeStyle? style) => show(
      tester,
      WeTour(
        steps: const [
          WeTourStep(title: Text('Start here'), body: Text('One runs.')),
        ],
        step: 0,
        onStepChanged: (_) {},
        style: style,
        child: const SizedBox(height: 300),
      ),
    );
    await tour(null);
    final label = tester.widget<Text>(find.textContaining('1')).data!;
    for (final words in ['Start here', 'One runs.', label]) {
      expect(_styleOf(tester, words).color, isNot(_ink));
    }
    final size = _styleOf(tester, 'One runs.').fontSize;
    await tour(
      const WeStyle(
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

  testWidgets('a command palette has the background and the corners of its '
      'style', (tester) async {
    _setWindow(tester);
    final palette = WeCommandPalette(
      commands: const [WeCommand(label: 'New task', onPressed: _none)],
      style: _filled.copyWith(
        borderRadius: const WidgetStatePropertyAll(BorderRadius.zero),
      ),
    );
    await show(tester, palette);
    final box = tester.getRect(find.byWidget(palette));
    for (final corner in [
      box.topLeft + const Offset(0.5, 0.5),
      box.bottomRight - const Offset(0.5, 0.5),
    ]) {
      expect(await _at(tester, corner), _ink);
    }
  });

  testWidgets('one that fills a phone has it up to the edges of the screen', (
    tester,
  ) async {
    _setWindow(tester);
    tester.view
      ..physicalSize = const Size(390, 600)
      ..padding = const FakeViewPadding(top: 40);
    late BuildContext page;
    await show(
      tester,
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox(height: 20);
        },
      ),
    );
    unawaited(
      showWeCommandPalette(
        page,
        commands: const [WeCommand(label: 'New task', onPressed: _none)],
        style: _filled,
      ),
    );
    await tester.pumpAndSettle();
    expect(await _at(tester, const Offset(100, 5)), _ink);
    expect(await _at(tester, const Offset(100, 500)), _ink);
  });

  testWidgets('the tags of a field have the box of their style', (
    tester,
  ) async {
    _setWindow(tester);
    Future<Size> tag(WeStyle? style) async {
      await show(
        tester,
        WeTagInput<String>(
          values: const ['Pier'],
          onChanged: (_) {},
          tagStyle: style,
        ),
      );
      return tester.getSize(
        find
            .ancestor(of: find.text('Pier'), matching: find.byType(WeSurface))
            .first,
      );
    }

    final usual = await tag(null);
    expect(await _count(tester), 0);
    final own = await tag(
      _filled.copyWith(
        padding: const WidgetStatePropertyAll(EdgeInsets.all(12)),
      ),
    );
    expect(await _count(tester), greaterThan(200));
    expect(own, usual + const Offset(16, 24));
  });

  testWidgets('a button in a field has the background and the icon size of its '
      'style', (tester) async {
    _setWindow(tester);
    Future<Size> icon(WeStyle? style) async {
      await show(
        tester,
        WeFieldButton(
          icon: const WeIcon(WeIcons.add),
          semanticLabel: 'Add',
          onPressed: _none,
          style: style,
        ),
      );
      return tester.getSize(find.byType(WeIcon));
    }

    expect(await icon(null), const Size.square(20));
    expect(await _count(tester), 0);
    expect(
      await icon(_filled.copyWith(iconSize: const WidgetStatePropertyAll(28))),
      const Size.square(28),
    );
    expect(await _count(tester), greaterThan(200));
  });

  testWidgets('the text style of a checkbox and a radio button reaches a row '
      'of a list', (tester) async {
    _setWindow(tester);
    const style = WeStyle(
      textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 3)),
      foregroundColor: WidgetStatePropertyAll(_ink),
    );
    await show(
      tester,
      WeListGroup(
        children: [
          WeCheckbox(
            value: true,
            onChanged: (_) {},
            label: const Text('Send a copy'),
            style: style,
          ),
          WeRadio<int>(
            value: 0,
            groupValue: 0,
            onChanged: (_) {},
            label: const Text('By day'),
            style: style,
          ),
        ],
      ),
    );
    for (final words in ['Send a copy', 'By day']) {
      final seen = _styleOf(tester, words);
      expect((seen.letterSpacing, seen.color), (3, _ink), reason: words);
    }
  });
}

void _none() {}
