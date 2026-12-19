// A page not showing reads at 3:1 at least on the case and on a panel (a
// dialog's), day and night.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

void main() {
  for (final b in Brightness.values) {
    testWidgets('the dots are found at a glance, ${b.name}', (tester) async {
      final theme = b == Brightness.light
          ? KeycapThemeData.light()
          : KeycapThemeData.dark();
      await tester.pumpWidget(
        KeycapApp(
          theme: theme,
          home: const Center(child: KeycapPageDots(pageCount: 5, page: 1)),
        ),
      );
      await tester.pumpAndSettle();
      final fills = [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(KeycapPageDots),
            matching: find.byType(DecoratedBox),
          ),
        ))
          (box.decoration as BoxDecoration).color!,
      ];
      expect(fills, hasLength(5));
      final rest = {
        for (var i = 0; i < 5; i++)
          if (i != 1) fills[i],
      };
      expect(rest, hasLength(1));
      final c = theme.colors;
      for (final ground in [c.background, c.panel]) {
        expect(
          RawPalette.contrastRatio(rest.single, ground),
          greaterThanOrEqualTo(3),
        );
      }
    });
  }
}
