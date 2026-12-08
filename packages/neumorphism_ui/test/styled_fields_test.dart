import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'styled_controls_test.dart' show mount, pixel;
import 'support.dart';

typedef _Build = Widget Function(NeumorphicStyle?);

void main() {
  // Each part runs one of its 18 densities, widths and text sizes every time, in turn ([sweepInTurn]); the
  // sweep runs the rest.
  var matrixCase = 0;
  setUpAll(loadNeumorphicFonts);
  final parts = <(String, _Build, bool)>[
    (
      'text',
      (s) => NeumorphicTextField(initialValue: 'Content', style: s),
      false,
    ),
    (
      'area',
      (s) => NeumorphicTextArea(initialValue: 'Content', maxLines: 3, style: s),
      true,
    ),
    (
      'search',
      (s) => NeumorphicSearchField(hintText: 'Content', style: s),
      false,
    ),
    (
      'select',
      (s) => NeumorphicSelectField(
        value: const Text('Content'),
        style: s,
        onPressed: () {},
      ),
      false,
    ),
    ('code', (s) => NeumorphicInputOtp(length: 4, style: s), false),
  ];
  for (final (name, build, _) in parts) {
    testWidgets('$name uses field theme and local fill', (tester) async {
      final theme = NeumorphicThemeData.porcelain().copyWith(
        textFieldStyle: const NeumorphicStyle(
          backgroundColor: WidgetStatePropertyAll(Color(0xFFF44336)),
        ),
      );
      await mount(tester, build(null), theme);
      expect(await pixel(tester), const Color(0xFFF44336).toARGB32());
      await mount(
        tester,
        build(
          const NeumorphicStyle(
            backgroundColor: WidgetStatePropertyAll(Color(0xFF2196F3)),
          ),
        ),
        theme,
      );
      expect(await pixel(tester), const Color(0xFF2196F3).toARGB32());
    });
    for (final set in const ['look']) {
      for (final (densityName, density) in [
        ('standard', NeumorphicDensity.standard),
        ('comfortable', NeumorphicDensity.comfortable),
        ('compact', NeumorphicDensity.compact),
      ]) {
        for (final width in [120.0, 240.0, 390.0]) {
          for (final scale in [1.0, 1.3]) {
            testWidgets(
              '$name $set $densityName contains content at $width $scale',
              (tester) async {
                await mount(
                  tester,
                  build(null),
                  NeumorphicThemeData.porcelain().copyWith(density: density),
                  width: width,
                  scale: scale,
                );
                if (name == 'code') {
                  await tester.enterText(find.byType(EditableText), '1234');
                  await tester.pumpAndSettle();
                }
                final faces = tester
                    .renderObjectList<RenderCustomPaint>(
                      find.byType(CustomPaint),
                    )
                    .where(
                      (r) => r.painter.runtimeType.toString() == '_CastPainter',
                    )
                    .toList();
                final contents = name == 'code'
                    ? [for (var i = 1; i <= 4; i++) find.text('$i')]
                    : [
                        name == 'select' || name == 'search'
                            ? find.text('Content')
                            : find.byType(EditableText),
                      ];
                const shape = NeumorphicRoundedBorder();
                for (var i = 0; i < contents.length; i++) {
                  final paint = faces[i];
                  final path = shape.getOuterPath(Offset.zero & paint.size);
                  final child = tester.renderObject<RenderBox>(contents[i]);
                  final bounds = MatrixUtils.transformRect(
                    child.getTransformTo(paint),
                    child.paintBounds,
                  ).deflate(1);
                  for (final point in [
                    bounds.topLeft,
                    bounds.topCenter,
                    bounds.topRight,
                    bounds.centerRight,
                    bounds.bottomRight,
                    bounds.bottomCenter,
                    bounds.bottomLeft,
                    bounds.centerLeft,
                  ]) {
                    expect(
                      path.contains(point),
                      isTrue,
                      reason: '$point outside ${paint.size}',
                    );
                  }
                }
                expect(tester.takeException(), isNull);
              },
              tags: sweepInTurn(matrixCase++, 18),
            );
          }
        }
      }
    }
  }
  testWidgets('editing focus and error states resolve independently', (
    tester,
  ) async {
    final style = NeumorphicStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.error)
            ? const Color(0xFFF44336)
            : states.contains(WidgetState.focused)
            ? const Color(0xFF2196F3)
            : const Color(0xFF4CAF50),
      ),
    );
    await mount(
      tester,
      NeumorphicTextField(style: style),
      NeumorphicThemeData.porcelain(),
    );
    expect(await pixel(tester), const Color(0xFF4CAF50).toARGB32());
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(await pixel(tester), const Color(0xFF2196F3).toARGB32());
    await mount(
      tester,
      NeumorphicTextField(style: style, errorText: 'Required'),
      NeumorphicThemeData.porcelain(),
    );
    expect(await pixel(tester), const Color(0xFFF44336).toARGB32());
  });
  testWidgets('select uses the same focused state as its pressable', (
    tester,
  ) async {
    final style = NeumorphicStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed)
            ? const Color(0xFF2196F3)
            : const Color(0xFF4CAF50),
      ),
      overlayColor: const WidgetStatePropertyAll(Color(0x00000000)),
    );
    await mount(
      tester,
      NeumorphicSelectField(
        value: const Text('Content'),
        style: style,
        onPressed: () {},
      ),
      NeumorphicThemeData.porcelain(),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(NeumorphicTap).first),
    );
    await tester.pumpAndSettle();
    expect(await pixel(tester), const Color(0xFF2196F3).toARGB32());
    await gesture.up();
  });
}
