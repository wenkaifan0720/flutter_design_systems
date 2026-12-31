// A change of colour goes straight from the one to the other: nothing darkens or
// goes out of sight on the way.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const white = Color(0xFFFFFFFF);
  double light(Color color) =>
      Color.alphaBlend(color, white).computeLuminance();

  test('between a grey one sees through and a colour it gets no darker', () {
    // A row under the mouse and a chosen one, a switch, and a button that is
    // enabled.
    for (final (a, b) in const [
      (Color(0x0A000000), Color(0xFFE6F4FF)),
      (Color(0x40000000), Color(0xFF1677FF)),
      (Color(0x0A000000), white),
      (Color(0x00000000), Color(0xFF1677FF)),
    ]) {
      final darker = light(a) < light(b) ? light(a) : light(b);
      for (var t = 0.0; t <= 1; t += .1) {
        for (final face in [
          AntFace.lerp(AntFace(fill: a), AntFace(fill: b), t),
          AntFace.lerp(AntFace(fill: b), AntFace(fill: a), t),
        ]) {
          expect(
            light(face.fill),
            greaterThan(darker - .01),
            reason: '$a to $b at ${t.toStringAsFixed(1)}: ${face.fill}',
          );
        }
      }
      expect(AntFace.lerp(AntFace(fill: a), AntFace(fill: b), 0).fill, a);
      expect(AntFace.lerp(AntFace(fill: a), AntFace(fill: b), 1).fill, b);
    }
  });

  testWidgets('the icon of a button changes with its text', (tester) async {
    Widget button(AntButtonType type) => AntApp(
      home: Center(
        child: AntButton(
          type: type,
          onPressed: () {},
          icon: const AntIcon(AntIcons.italicOutlined),
          child: const Text('Italic'),
        ),
      ),
    );
    Color? icon() => IconTheme.of(tester.element(find.byType(AntIcon))).color;
    Color? text() =>
        DefaultTextStyle.of(tester.element(find.text('Italic'))).style.color;

    await tester.pumpWidget(button(AntButtonType.text));
    final from = icon();
    expect(from, text());
    await tester.pumpWidget(button(AntButtonType.primary));
    await tester.pump(const Duration(milliseconds: 60));
    expect(icon(), text());
    expect(icon(), isNot(from));
    expect(icon(), isNot(white));
    await tester.pumpAndSettle();
    expect(icon(), white);
  });
}
