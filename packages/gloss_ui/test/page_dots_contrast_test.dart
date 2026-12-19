// A page not shown is a socket whose floor reads at 3:1 at least on the page
// and on a porcelain sheet (a dialog's face), day and night.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

void main() {
  for (final b in Brightness.values) {
    testWidgets('the sockets are found at a glance, ${b.name}', (tester) async {
      final theme = GlossThemeData.jade(b);
      await tester.pumpWidget(
        GlossApp(
          theme: theme,
          home: const Center(child: GlossPageDots(pageCount: 5, page: 1)),
        ),
      );
      await tester.pumpAndSettle();
      final floors = [
        for (final s in tester.widgetList<AnimatedGlossSurface>(
          find.byType(AnimatedGlossSurface),
        ))
          s.decoration.middle,
      ];
      expect(floors, hasLength(5));
      final rest = {
        for (var i = 0; i < 5; i++)
          if (i != 1) floors[i],
      };
      expect(rest, hasLength(1));
      final sheet = GlossSurfaceDecoration.porcelain(theme.colors).middle;
      for (final ground in [theme.colors.page, sheet]) {
        expect(
          RawPalette.contrastRatio(rest.single, ground),
          greaterThanOrEqualTo(3),
        );
      }
    });
  }
}
