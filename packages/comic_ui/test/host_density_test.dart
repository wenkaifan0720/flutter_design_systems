// ComicHost takes density next to palette and brightness, and stands it over both themes it builds; a theme given
// whole (light:, dark:) keeps its own.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

Future<ComicThemeData> _theme(
  WidgetTester tester,
  ComicHost Function(Widget) host,
) async {
  late ComicThemeData seen;
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => host(child!),
      home: Builder(
        builder: (context) {
          seen = ComicTheme.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return seen;
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('density stands over the ${brightness.name} theme', (
      tester,
    ) async {
      final theme = await _theme(
        tester,
        (child) => ComicHost(
          palette: ComicThemeData.palettes[2],
          brightness: brightness,
          density: ComicDensity.compact,
          child: child,
        ),
      );
      expect(theme.density, ComicDensity.compact);
      expect(theme.brightness, brightness);
      expect(theme.id, ComicThemeData.palettes[2].id);
    });
  }

  testWidgets('no density is the look\'s own, standard', (tester) async {
    final theme = await _theme(tester, (child) => ComicHost(child: child));
    expect(theme.density, ComicDensity.standard);
  });

  testWidgets('a theme given whole keeps its own density', (tester) async {
    final theme = await _theme(
      tester,
      (child) => ComicHost(
        brightness: Brightness.light,
        density: ComicDensity.compact,
        light: ComicThemeData(density: ComicDensity.comfortable),
        child: child,
      ),
    );
    expect(theme.density, ComicDensity.comfortable);
  });
}
