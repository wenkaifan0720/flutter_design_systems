// Fluent's neutralBackground3 well on its own light page (#F5F5F5 on
// #F5F5F5) takes Fluent's neutralStroke1, so a segmented control's track and
// a filled tag read as parts, not loose words. Where the well stands clear
// of the page (dark mode, a tinted page) it keeps no stroke, as Fluent draws.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/tag/tag.dart'
    show Fluent2TagColors;
import 'package:fluent2_design_ui/src/fluent2_design/parts/well.dart';

Widget _page(Fluent2ThemeData theme, Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  builder: (context, _) => Fluent2Theme(
    data: theme,
    child: Center(child: child),
  ),
);

Iterable<Color> _borders(WidgetTester tester) => [
  for (final box in tester.widgetList<DecoratedBox>(find.byType(DecoratedBox)))
    if (box.decoration case BoxDecoration(border: Border(:final top)))
      top.color,
];

void main() {
  final light = Fluent2ThemeData.lapis();
  final dark = Fluent2ThemeData.lapis(Brightness.dark);
  final tinted = light.copyWith(tintedBackground: true);

  test('the well takes the neutral stroke on its own page alone', () {
    expect(light.background, light.colors.neutralBackground3);
    expect(fluent2WellRim(light), light.colors.neutralStroke1);
    expect(
      fluent2WellRim(light, Fluent2Press.hover),
      light.colors.neutralStroke1Hover,
    );
    expect(fluent2WellRim(dark), isNull);
    expect(fluent2WellRim(tinted), isNull);
  });

  test("a filled tag takes it, as Fluent's outline tag does", () {
    final rest = Fluent2TagColors.of(
      light,
      Fluent2TagAppearance.filled,
      Fluent2Press.rest,
    );
    expect(rest.stroke, light.colors.neutralStroke1);
    final night = Fluent2TagColors.of(
      dark,
      Fluent2TagAppearance.filled,
      Fluent2Press.rest,
    );
    expect(night.stroke, dark.colors.transparentStroke);
  });

  for (final (name, theme, rimmed) in [
    ('light', light, true),
    ('dark', dark, false),
  ]) {
    testWidgets('a segmented track on the $name page', (tester) async {
      await tester.pumpWidget(
        _page(
          theme,
          Fluent2SegmentedButton<int>(
            semanticLabel: 'Priority',
            segments: const [
              Fluent2ButtonSegment(0, 'Low'),
              Fluent2ButtonSegment(1, 'High'),
            ],
            value: 1,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_borders(tester).contains(theme.colors.neutralStroke1), rimmed);
    });
  }
}
