import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';
import 'support/plain_page.dart';

// An app's plain side sets the outline's width and shape in every state; a part in error keeps the look's failure ink
// on that width and shape, as Material's InputDecorator does with a plain border and no error border. Only a value the
// app gives the error state itself replaces it.

const _capture = ValueKey('capture');
const _app = Color(0xFF1E5EFF);
const _own = Color(0xFF1B8A3A);

NeumorphicStyle _plain() => const NeumorphicStyle(
  side: WidgetStatePropertyAll(BorderSide(color: _app, width: 2)),
);

Future<void> _mount(
  WidgetTester tester,
  Widget child,
  NeumorphicStyle style,
) async {
  tester.view.physicalSize = const Size(600, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final base = NeumorphicThemeData.light();
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: neumorphicPages,
      home: NeumorphicTheme(
        data: base.copyWith(textFieldStyle: style, checkboxStyle: style),
        child: Center(
          child: RepaintBoundary(
            key: _capture,
            child: SizedBox(
              width: 280,
              child: NeumorphicFlatScope(child: child),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

/// The colours along the outline's start edge, at its middle, from the box's first pixel inward.
Future<List<Color>> _edge(WidgetTester tester, Finder part) async {
  final paint = tester
      .renderObjectList<RenderCustomPaint>(
        find.descendant(of: part, matching: find.byType(CustomPaint)),
      )
      .firstWhere((r) => r.painter.runtimeType.toString() == '_CastPainter');
  final capture = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_capture),
  );
  final start = capture.globalToLocal(
    paint.localToGlobal(Offset(0, paint.size.height / 2)),
  );
  return (await tester.runAsync(() async {
    final image = await capture.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final out = <Color>[];
    for (var dx = 0; dx < 5; dx++) {
      final i = (start.dy.floor() * image.width + start.dx.floor() + dx) * 4;
      out.add(
        Color.fromARGB(
          bytes.getUint8(i + 3),
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        ),
      );
    }
    image.dispose();
    return out;
  }))!;
}

bool _near(Color a, Color b) =>
    (a.r - b.r).abs() < .04 &&
    (a.g - b.g).abs() < .04 &&
    (a.b - b.b).abs() < .04;

int _run(List<Color> edge, Color ink) =>
    edge.takeWhile((c) => _near(c, ink)).length;

void main() {
  setUpAll(loadNeumorphicFonts);
  final danger = NeumorphicThemeData.light().colors.danger;

  final parts = <String, (Widget Function(bool error), Finder)>{
    'text field': (
      (error) => NeumorphicTextField(
        labelText: 'Title',
        errorText: error ? 'Enter the title' : null,
      ),
      find.byType(NeumorphicFieldBox),
    ),
    'select': (
      (error) => NeumorphicSelect<String>(
        labelText: 'Size',
        options: const [NeumorphicMenuItem('s', label: Text('Small'))],
        errorText: error ? 'Choose a size' : null,
        onChanged: (_) {},
      ),
      find.byType(NeumorphicFieldBox),
    ),
    'checkbox': (
      (error) => NeumorphicCheckbox(
        value: false,
        semanticLabel: 'Agree',
        isError: error,
        onChanged: (_) {},
      ),
      find.byType(NeumorphicCheckbox),
    ),
  };

  for (final MapEntry(key: name, value: (build, part)) in parts.entries) {
    testWidgets(
      '$name: a plain 2 px side keeps its width in error, in the danger ink',
      (tester) async {
        await _mount(tester, build(false), _plain());
        expect(
          _run(await _edge(tester, part), _app),
          2,
          reason: 'calm: the app side, 2 px',
        );
        await _mount(tester, build(true), _plain());
        final edge = await _edge(tester, part);
        expect(
          _run(edge, danger),
          2,
          reason: 'error: the danger ink on the app side\'s 2 px ($edge)',
        );
      },
    );

    testWidgets(
      '$name: a side the app gives the error state itself stays as given',
      (tester) async {
        final own = NeumorphicStyle(
          side: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.error)
                ? const BorderSide(color: _own, width: 2)
                : const BorderSide(color: _app, width: 2),
          ),
        );
        await _mount(tester, build(true), own);
        expect(_run(await _edge(tester, part), _own), 2);
      },
    );
  }
}
