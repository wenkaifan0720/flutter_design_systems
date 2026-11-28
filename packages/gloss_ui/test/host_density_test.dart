// GlossHost takes density: beside palette: and brightness:, and it stands
// over the palette's themes and over themes of the app's own, by day and by
// night.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final own in [false, true]) {
      testWidgets('GlossHost(density:) sets the density, ${brightness.name}, '
          '${own ? 'over the app\'s themes' : 'over a palette'}', (
        tester,
      ) async {
        GlossDensity? seen;
        Widget host(GlossDensity? density) => WidgetsApp(
          color: const Color(0xFF0E7652),
          builder: (context, _) => GlossHost(
            palette: GlossThemeData.palettes[1],
            theme: own ? GlossThemeData.light() : null,
            darkTheme: own ? GlossThemeData.dark() : null,
            brightness: brightness,
            density: density,
            child: Builder(
              builder: (context) {
                seen = GlossTheme.of(context).density;
                return const SizedBox();
              },
            ),
          ),
        );
        await tester.pumpWidget(host(null));
        await tester.pumpAndSettle();
        final theirs = seen;
        expect(theirs, isNot(GlossDensity.comfortable));
        await tester.pumpWidget(host(GlossDensity.comfortable));
        await tester.pumpAndSettle();
        expect(seen, GlossDensity.comfortable);
        await tester.pumpWidget(host(null));
        await tester.pumpAndSettle();
        expect(seen, theirs, reason: 'null keeps the theme\'s own');
      });
    }
  }
}
