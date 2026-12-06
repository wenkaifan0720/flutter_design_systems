// ApplianceHost(density:) sets both brightnesses' density at every window
// width, with any palette; null keeps the theme's own, the platform's.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

Future<ApplianceThemeData> _theme(
  WidgetTester tester, {
  required double width,
  Brightness brightness = Brightness.light,
  RawNamedPalette? palette,
  RawDensity? density,
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late ApplianceThemeData theme;
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => ApplianceHost(
        palette: palette,
        brightness: brightness,
        density: density,
        child: child!,
      ),
      home: Builder(
        builder: (context) {
          theme = ApplianceTheme.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return theme;
}

void main() {
  testWidgets('density: sets both brightnesses at every width', (tester) async {
    for (final width in [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final theme = await _theme(
          tester,
          width: width,
          brightness: brightness,
          density: RawDensity.compact,
        );
        expect(theme.density, RawDensity.compact, reason: '$width');
      }
    }
  });

  testWidgets("a palette keeps it; null keeps the platform's", (tester) async {
    final other = await _theme(
      tester,
      width: 1440,
      palette: butter.named,
      density: RawDensity.comfortable,
    );
    expect(other.density, RawDensity.comfortable);
    final none = await _theme(tester, width: 1440);
    expect(none.density, RawDensity.adaptivePlatformDensity);
  });
}
