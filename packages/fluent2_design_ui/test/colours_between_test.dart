// A change of colour goes straight from the one to the other: the black of a
// transparent colour doesn't show on the way.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/styled.dart'
    show fluent2EasedColors;
import 'package:flutter_test/flutter_test.dart';

void main() {
  const blue = Color(0xFF0F6CBD);
  // Whether [color] has the hue of [blue], however much one sees of it.
  Matcher isBlue() => isA<Color>().having(
    (color) => [
      for (final (now, full) in [
        (color.r, blue.r),
        (color.g, blue.g),
        (color.b, blue.b),
      ])
        (now - full).abs() < .02,
    ],
    'the hue of $blue',
    everyElement(isTrue),
  );

  testWidgets('colours that ease together', (tester) async {
    Color? seen;
    Widget eased(Color color) => Fluent2App(
      home: fluent2EasedColors([color], (context, colors) {
        seen = colors.single;
        return const SizedBox();
      }),
    );
    for (final (from, to) in [
      (const Color(0x00000000), blue),
      (blue, const Color(0x00000000)),
    ]) {
      await tester.pumpWidget(eased(from));
      await tester.pumpAndSettle();
      expect(seen, from);
      await tester.pumpWidget(eased(to));
      await tester.pump(const Duration(milliseconds: 40));
      expect(seen!.a, inExclusiveRange(0, 1));
      expect(seen, isBlue());
      await tester.pumpAndSettle();
      expect(seen, to);
    }
  });

  testWidgets('the track of a switch', (tester) async {
    Widget app({required bool value}) => Fluent2App(
      home: Center(
        child: Fluent2Switch(
          value: value,
          semanticLabel: 'Reminders',
          onChanged: (_) {},
        ),
      ),
    );
    Color? track() => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(Fluent2Switch),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .firstWhere(
          (box) => box.shape == BoxShape.rectangle && box.border != null,
        )
        .color;

    await tester.pumpWidget(app(value: false));
    await tester.pumpAndSettle();
    for (final value in [true, false]) {
      await tester.pumpWidget(app(value: value));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(track()!.a, inExclusiveRange(0, 1));
      expect(track(), isBlue(), reason: 'on: $value');
      await tester.pumpAndSettle();
    }
  });
}
