// KeycapThemeData.wellDepth sets how deep every cut in the case is: a card's, a field's, a slider's slot and the socket
// round a key on a card.
import 'dart:typed_data';

import 'package:keycap_ui/keycap_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pixels [child] draws under [theme].
Future<(ByteData, int)> _draw(
  WidgetTester tester,
  KeycapThemeData theme,
  Widget child,
) async {
  tester.view.physicalSize = const Size(400, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(
    KeycapApp(
      home: KeycapTheme(
        data: theme,
        child: Center(
          child: RepaintBoundary(key: key, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (await tester.runAsync(() async {
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage();
    final bytes = await image.toByteData();
    final width = image.width;
    image.dispose();
    return (bytes!, width);
  }))!;
}

/// How many pixels from the top of [shot]'s middle column are in the cut's shade: darker than the floor below them.
int _shade((ByteData, int) shot, {required int x, required int from}) {
  final (data, width) = shot;
  int light(int y) {
    final i = (y * width + x) * 4;
    return data.getUint8(i) + data.getUint8(i + 1) + data.getUint8(i + 2);
  }

  final floor = light(from + 24);
  var n = 0;
  while (light(from + n) < floor - 12) {
    n++;
  }
  return n;
}

void main() {
  test('is 2 by default, blends and copies', () {
    final own = KeycapThemeData.light();
    expect(own.wellDepth, 2);
    expect(own.copyWith(wellDepth: 6).wellDepth, 6);
    expect(own.copyWith(wellDepth: 6), isNot(own));
    expect(
      KeycapThemeData.lerp(own, own.copyWith(wellDepth: 6), 0.5).wellDepth,
      4,
    );
  });

  testWidgets('a well shows as much of the plate as it is deep', (
    tester,
  ) async {
    const well = KeycapWell(
      page: true,
      child: SizedBox(width: 200, height: 120),
    );
    final own = KeycapThemeData.light();
    final at2 = _shade(await _draw(tester, own, well), x: 100, from: 0);
    final at6 = _shade(
      await _draw(tester, own.copyWith(wellDepth: 6), well),
      x: 100,
      from: 0,
    );
    final at0 = _shade(
      await _draw(tester, own.copyWith(wellDepth: 0), well),
      x: 100,
      from: 0,
    );
    expect(at6, at2 + 4);
    // Its edge alone, a pixel.
    expect(at0, lessThanOrEqualTo(1));
  });

  for (final (name, part) in <(String, Widget)>[
    (
      'a slider',
      SizedBox(
        width: 200,
        child: KeycapSlider(
          value: 0.2,
          onChanged: (_) {},
          semanticLabel: 'Volume',
        ),
      ),
    ),
    (
      'a key on a card',
      KeycapCard(
        child: KeycapButton(onPressed: () {}, child: const Text('Save')),
      ),
    ),
    (
      'a field',
      const SizedBox(width: 200, child: KeycapTextField(labelText: 'Name')),
    ),
  ]) {
    testWidgets('$name is cut as deep', (tester) async {
      final own = KeycapThemeData.light();
      final (a, _) = await _draw(tester, own, part);
      final (b, _) = await _draw(tester, own.copyWith(wellDepth: 6), part);
      expect(
        a.buffer.asUint8List(),
        isNot(orderedEquals(b.buffer.asUint8List())),
      );
    });
  }
}
