// CyberdeckThemeData.lineGlow sets how strongly the edges drawn in CyberdeckLineStyle.glow bloom, on every part and in one.
import 'dart:typed_data';

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pixels [child] draws under [theme].
Future<(ByteData, int)> _draw(
  WidgetTester tester,
  CyberdeckThemeData theme,
  Widget child,
) async {
  tester.view.physicalSize = const Size(400, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(
    CyberdeckApp(
      home: CyberdeckTheme(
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

void main() {
  test('is 1 by default, blends and copies', () {
    final own = CyberdeckThemeData.night();
    expect(own.lineGlow, 1);
    expect(own.copyWith(lineGlow: 2), isNot(own));
    expect(
      CyberdeckThemeData.lerp(own, own.copyWith(lineGlow: 2), 0.5).lineGlow,
      1.5,
    );
  });

  testWidgets("a card's edge blooms as strongly", (tester) async {
    final glow = CyberdeckThemeData.night().copyWith(
      lineStyle: CyberdeckLineStyle.glow,
      effects: CyberdeckEffects.plain,
    );
    const card = Padding(
      padding: EdgeInsets.all(16),
      child: CyberdeckCard(child: SizedBox(width: 160, height: 80)),
    );
    // The light in the 16 px round the card and just inside its edge.
    Future<int> light(CyberdeckThemeData theme) async {
      final (data, _) = await _draw(tester, theme, card);
      var sum = 0;
      for (var i = 0; i < data.lengthInBytes; i++) {
        if (i % 4 != 3) sum += data.getUint8(i);
      }
      return sum;
    }

    final none = await light(glow.copyWith(lineGlow: 0));
    final own = await light(glow);
    final neon = await light(glow.copyWith(lineGlow: 2));
    final solid = await light(
      glow.copyWith(lineStyle: CyberdeckLineStyle.solid),
    );
    expect(none, solid);
    expect(own, greaterThan(none));
    expect(neon - none, greaterThan((own - none) * 1.5));
  });
}
