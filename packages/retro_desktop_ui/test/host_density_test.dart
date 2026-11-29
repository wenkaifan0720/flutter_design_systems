// RetroDesktopHost takes the density beside the palette, as an app's
// settings offer both: the themes it builds from the palette stand at that
// density, and a theme the app gives keeps its own.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  Future<RetroDesktopThemeData> themeUnder(
    WidgetTester tester,
    RetroDesktopHost host,
  ) async {
    late RetroDesktopThemeData seen;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => RetroDesktopHost(
          palette: host.palette,
          light: host.light,
          dark: host.dark,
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
    for (final density in RetroDesktopDensity.values) {
      testWidgets('a palette at ${density.name} by ${brightness.name}', (
        tester,
      ) async {
        final palette = RetroDesktopThemeData.palettes[2];
        final theme = await themeUnder(
          tester,
          RetroDesktopHost(
            palette: palette,
            brightness: brightness,
            density: density,
            child: const SizedBox(),
          ),
        );
        final expected = RetroDesktopThemeData.preset(palette.id, brightness);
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
    final given = RetroDesktopThemeData.preset(
      RetroDesktopThemeData.presets.first,
      Brightness.light,
    ).copyWith(density: RetroDesktopDensity.comfortable);
    final theme = await themeUnder(
      tester,
      RetroDesktopHost(
        light: given,
        brightness: Brightness.light,
        density: RetroDesktopDensity.compact,
        child: const SizedBox(),
      ),
    );
    expect(theme.density, RetroDesktopDensity.comfortable);
  });
}
