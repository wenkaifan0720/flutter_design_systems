// RetroDesktopHost takes the density beside the palette, as an app's
// settings offer both: the themes it builds from the palette stand at that
// density, and a theme the app gives keeps its own.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'palettes.dart';
import 'support/plain_page.dart';

void main() {
  Future<RetroDesktopThemeData> themeUnder(
    WidgetTester tester,
    RetroDesktopHost host,
  ) async {
    late RetroDesktopThemeData seen;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: retroDesktopPages,
        builder: (context, child) => RetroDesktopHost(
          palette: host.palette,
          theme: host.theme,
          darkTheme: host.darkTheme,
          brightness: host.brightness,
          density: host.density,
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            seen = RetroDesktopTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return seen;
  }

  for (final brightness in Brightness.values) {
    for (final density in const [
      RetroDesktopDensity.standard,
      RetroDesktopDensity.comfortable,
      RetroDesktopDensity.compact,
    ]) {
      testWidgets('a palette at ${density.share} by ${brightness.name}', (
        tester,
      ) async {
        final palette = namedPalettes[2];
        final theme = await themeUnder(
          tester,
          RetroDesktopHost(
            palette: palette,
            brightness: brightness,
            density: density,
            child: const SizedBox(),
          ),
        );
        final expected = RetroDesktopThemeData.fromPalette(palette, brightness);
        expect(theme.density, density);
        expect(theme.id, expected.id);
        expect(theme.colors.highlight, expected.colors.highlight);
        expect(theme.colors.desktop, expected.colors.desktop);
      });
    }
  }

  testWidgets('no density: the platform\'s', (tester) async {
    final theme = await themeUnder(
      tester,
      const RetroDesktopHost(brightness: Brightness.light, child: SizedBox()),
    );
    expect(theme.density, RetroDesktopDensity.adaptivePlatformDensity);
  });

  testWidgets('a given theme keeps its own density', (tester) async {
    final given = paletteTheme(
      paletteIds.first,
      Brightness.light,
    ).copyWith(density: RetroDesktopDensity.comfortable);
    final theme = await themeUnder(
      tester,
      RetroDesktopHost(
        theme: given,
        brightness: Brightness.light,
        density: RetroDesktopDensity.compact,
        child: const SizedBox(),
      ),
    );
    expect(theme.density, RetroDesktopDensity.comfortable);
  });
}
