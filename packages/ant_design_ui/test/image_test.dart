// The image viewer: opened from a small picture, gone through, closed.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawThumbnail;

import 'support.dart';

RawViewerImage _picture(String title, Color color) => RawViewerImage.builder(
  (context) => ColoredBox(color: color),
  size: const Size(1200, 800),
  title: title,
  caption: 'Yellowstone',
);

final _pictures = [
  _picture('River at sunset', const Color(0xFFB05A3C)),
  _picture('Bison calf', const Color(0xFF7A8450)),
  _picture('Geyser', const Color(0xFF3C6EB0)),
];

void main() {
  setUpAll(loadFonts);

  for (final (name, window, form, scale) in const [
    ('a computer', Size(1280, 800), AntDevice.desktop, 1.0),
    ('a phone', Size(402, 874), AntDevice.mobile, 1.0),
    ('a small phone with large text', Size(320, 568), AntDevice.mobile, 2.0),
  ]) {
    testWidgets('on $name it shows each picture with its title and its place', (
      tester,
    ) async {
      tester.view
        ..physicalSize = window
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await show(
        tester,
        SizedBox(
          width: 150,
          height: 100,
          child: AntImage(images: _pictures, index: 0),
        ),
        theme: AntThemeData.light(device: form),
        scale: scale,
        width: 300,
      );
      final small = tester.getRect(find.byType(RawThumbnail));
      await tester.tap(find.byType(RawThumbnail));
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);
      final title = tester.getRect(find.text('River at sunset'));
      expect(title.left, greaterThanOrEqualTo(0));
      expect(title.right, lessThanOrEqualTo(window.width));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('Bison calf'), findsOneWidget);
      expect(find.text('2 / 3'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Bison calf'), findsNothing);
      expect(tester.getRect(find.byType(RawThumbnail)), small);
    });
  }

  testWidgets('its cross closes it', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      SizedBox(
        width: 150,
        height: 100,
        child: AntImage(images: _pictures, index: 0),
      ),
    );
    await tester.tap(find.byType(RawThumbnail));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsNothing);
    semantics.dispose();
  });
}
