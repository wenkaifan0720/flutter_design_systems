// An app's plain side gives a part's line its width and shape in every state,
// and a state keeps its own signal on it. Retro Desktop has no red and no
// line of its own for either state: a field in error is ringed 2 px over its
// face in the words' ink, a checkbox ringed outside it as a default button is,
// a select says so in the note below, and a part turned off stands at half
// strength. No style slot reads either, so a plain 2 px grey side and a plain
// 2 px blue side leave the same error ink and the same half strength.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

final GlobalKey _shot = GlobalKey();

typedef _Case = ({
  String name,
  Widget Function(bool error) part,
  Color Function(RetroDesktopColors c) ink,
  RetroDesktopThemeData Function(RetroDesktopThemeData t, RetroDesktopStyle s)
  themed,
});

final List<_Case> _cases = [
  (
    name: 'a text field',
    ink: (c) => c.text,
    part: (error) => SizedBox(
      width: 260,
      child: RetroDesktopTextField(
        labelText: 'Name',
        errorText: error ? 'Taken' : null,
      ),
    ),
    themed: (t, s) => t.copyWith(textFieldTheme: s),
  ),
  (
    name: 'a checkbox',
    ink: (c) => c.outline,
    part: (error) => RetroDesktopCheckbox(
      value: false,
      onChanged: (_) {},
      semanticLabel: 'Agree',
      isError: error,
    ),
    themed: (t, s) => t.copyWith(checkboxTheme: s),
  ),
  (
    name: 'a select',
    ink: (c) => c.text,
    part: (error) => SizedBox(
      width: 260,
      child: RetroDesktopSelect<int>(
        labelText: 'Size',
        value: 1,
        options: const [RetroDesktopOption(1, 'Small')],
        onChanged: (_) {},
        errorText: error ? 'Pick another' : null,
      ),
    ),
    themed: (t, s) => t.copyWith(optionTheme: s),
  ),
];

Future<Uint8List> _pixels(
  WidgetTester tester,
  Widget part,
  RetroDesktopThemeData data,
) async {
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: retroDesktopPages,
      debugShowCheckedModeBanner: false,
      builder: (context, app) =>
          RawPlatformScope(platform: TargetPlatform.macOS, child: app!),
      home: RetroDesktopTheme(
        data: data,
        child: ColoredBox(
          color: const Color(0xFFFF00FF),
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: RepaintBoundary(key: _shot, child: part),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 600));
  expect(tester.takeException(), isNull);
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    image.dispose();
    return bytes.buffer.asUint8List();
  }))!;
}

RetroDesktopStyle _plain(Color color) =>
    RetroDesktopStyle.from(side: BorderSide(color: color, width: 2));

/// The pixels drawn in exactly [ink].
int _inked(Uint8List rgba, Color ink) {
  final r = (ink.r * 255).round(), g = (ink.g * 255).round();
  final b = (ink.b * 255).round();
  var n = 0;
  for (var i = 0; i < rgba.length; i += 4) {
    if (rgba[i] == r &&
        rgba[i + 1] == g &&
        rgba[i + 2] == b &&
        rgba[i + 3] == 255) {
      n++;
    }
  }
  return n;
}

void main() {
  for (final c in _cases) {
    testWidgets('${c.name} in error keeps the error ink under a plain side', (
      tester,
    ) async {
      final base = RetroDesktopThemeData.classic();
      final ink = c.ink(base.colors);
      final added = <int>[];
      for (final color in const [Color(0xFF808080), Color(0xFF3060FF)]) {
        final data = c.themed(base, _plain(color));
        final rest = _inked(await _pixels(tester, c.part(false), data), ink);
        final error = _inked(await _pixels(tester, c.part(true), data), ink);
        added.add(error - rest);
      }
      // The error adds its ink, the same under either colour of side.
      expect(added.first, greaterThan(0));
      expect(added.last, added.first);
    });
  }

  testWidgets('a part turned off stands at half strength under a plain side', (
    tester,
  ) async {
    final base = RetroDesktopThemeData.classic();
    for (final color in const [Color(0xFF808080), Color(0xFF3060FF)]) {
      await _pixels(
        tester,
        const RetroDesktopCheckbox(value: true, semanticLabel: 'Agree'),
        base.copyWith(checkboxTheme: _plain(color)),
      );
      final half = tester
          .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .where((o) => o.opacity == .5);
      expect(half, isNotEmpty);
    }
  });
}
