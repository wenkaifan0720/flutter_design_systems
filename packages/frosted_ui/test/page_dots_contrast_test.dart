// The dots not shown read at 3:1 at least on the page and on a surface, in
// light and dark: the text colour at half strength, not the hairline.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

void main() {
  for (final b in Brightness.values) {
    testWidgets('the dots not shown stand out on the page, ${b.name}', (
      tester,
    ) async {
      final theme = FrostedThemeData.opal(b);
      await tester.pumpWidget(
        FrostedApp(
          theme: theme,
          home: Center(
            child: FrostedPageDots(
              pageCount: 5,
              selectedIndex: 1,
              semanticLabel: 'Files',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final fills = [
        for (final box in tester.widgetList<AnimatedContainer>(
          find.byType(AnimatedContainer),
        ))
          if (box.decoration case ShapeDecoration(:final color?)) color,
      ];
      expect(fills, hasLength(5));
      final rest = fills.where((c) => c != fills[1]).toSet();
      expect(rest, hasLength(1));
      final s = theme.colorScheme;
      for (final ground in [s.background, s.surface]) {
        expect(
          RawPalette.contrastRatio(rest.single, ground),
          greaterThanOrEqualTo(3),
        );
      }
    });
  }
}
