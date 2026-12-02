// MinimalHost(density:) sets both appearances' density at every window
// width, with any palette; null keeps each theme's own, the platform's.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/palettes.dart';

Future<MinimalThemeData> _theme(
  WidgetTester tester, {
  required double width,
  Brightness brightness = Brightness.light,
  RawNamedPalette? palette,
  MinimalDensity? density,
  MinimalThemeData Function(MinimalThemeData)? customize,
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late MinimalThemeData theme;
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MinimalHost(
        light: palette == null
            ? null
            : minimalPaletteTheme(palette.id, Brightness.light),
        dark: palette == null
            ? null
            : minimalPaletteTheme(palette.id, Brightness.dark),
        brightness: brightness,
        density: density,
        customize: customize,
        child: child!,
      ),
      home: Builder(
        builder: (context) {
          theme = context.minimalTheme;
          return const SizedBox();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return theme;
}

void main() {
  testWidgets('density: sets both appearances at every width', (tester) async {
    for (final width in [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final theme = await _theme(
          tester,
          width: width,
          brightness: brightness,
          density: MinimalDensity.comfortable,
        );
        expect(theme.density, MinimalDensity.comfortable, reason: '$width');
        expect(theme.followsPlatformDensity, isFalse);
      }
    }
  });

  testWidgets("a palette keeps it; null keeps the platform's", (tester) async {
    final other = await _theme(
      tester,
      width: 1440,
      palette: minimalPalettes[2],
      density: MinimalDensity.compact,
    );
    expect(other.density, MinimalDensity.compact);
    final none = await _theme(tester, width: 1440);
    expect(none.followsPlatformDensity, isTrue);
  });

  testWidgets('customize runs after density, so it can change it', (
    tester,
  ) async {
    final theme = await _theme(
      tester,
      width: 1440,
      density: MinimalDensity.compact,
      customize: (theme) => theme.copyWith(density: MinimalDensity.standard),
    );
    expect(theme.density, MinimalDensity.standard);
  });
}
