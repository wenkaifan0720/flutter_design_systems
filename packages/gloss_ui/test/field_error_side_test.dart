import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  for (final mode in Brightness.values) {
    testWidgets(
      'a plain app side keeps its width and colour in error in ${mode.name}',
      (tester) async {
        final base = GlossThemeData.jade(mode);
        final theme = base.copyWith(
          textFieldStyle: GlossTextField.styleFrom(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xff555555), width: 2),
          ),
        );
        await tester.pumpWidget(
          GlossApp(
            theme: theme,
            darkTheme: theme,
            brightness: mode,
            home: const Center(
              child: GlossTextField(error: Text('Enter a name')),
            ),
          ),
        );
        final face = tester
            .widgetList<GlossSurface>(find.byType(GlossSurface))
            .firstWhere((surface) => surface.decoration.lift < 0)
            .decoration;
        // The error is the ruby gel under the well's glaze, not a recoloured
        // side.
        expect(face.side!.width, 2);
        expect(face.side!.color, const Color(0xff555555));
        expect(
          face.middle.r - face.middle.g,
          greaterThan(base.colors.well.r - base.colors.well.g + 0.02),
        );
        expect(face.corners!.topLeft, const Radius.circular(12));
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      },
    );
  }
  testWidgets('a stateful app side supplies its own error colour and width', (
    tester,
  ) async {
    const invalid = BorderSide(color: Color(0xffbd4088), width: 3);
    final theme = GlossThemeData.jade(Brightness.light).copyWith(
      textFieldStyle: GlossStyle(
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.error)
              ? invalid
              : const BorderSide(color: Color(0xff555555), width: 2),
        ),
      ),
    );
    await tester.pumpWidget(
      GlossApp(
        theme: theme,
        home: const Center(child: GlossTextField(error: Text('Enter a name'))),
      ),
    );
    final face = tester
        .widgetList<GlossSurface>(find.byType(GlossSurface))
        .firstWhere((surface) => surface.decoration.lift < 0)
        .decoration;
    expect(face.side, invalid);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
