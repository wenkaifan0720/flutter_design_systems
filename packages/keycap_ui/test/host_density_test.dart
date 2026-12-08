// KeycapHost takes the density, as an app's settings offer it: the themes it
// builds stand at that density, and a theme the app gives keeps its own.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palette_fixtures.dart';
import 'support/plain_page.dart';

void main() {
  Future<KeycapThemeData> themeUnder(
    WidgetTester tester,
    KeycapHost host,
  ) async {
    late KeycapThemeData seen;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: keycapPages,
        builder: (context, child) => KeycapHost(
          theme: host.theme,
          darkTheme: host.darkTheme,
          brightness: host.brightness,
          density: host.density,
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            seen = KeycapTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return seen;
  }

  for (final brightness in Brightness.values) {
    for (final density in [
      RawDensity.compact,
      RawDensity.comfortable,
      RawDensity.standard,
    ]) {
      testWidgets('the host\'s own theme at $density by ${brightness.name}', (
        tester,
      ) async {
        final theme = await themeUnder(
          tester,
          KeycapHost(
            brightness: brightness,
            density: density,
            child: const SizedBox(),
          ),
        );
        final expected = KeycapThemeData.of(brightness, density: density);
        expect(theme.density, density);
        expect(theme.colors.accent.top, expected.colors.accent.top);
        expect(theme.controlHeight, expected.controlHeight);
      });
    }
  }

  testWidgets('a given theme keeps its own density', (tester) async {
    final given = testTheme('sage', Brightness.light, RawDensity.standard);
    final theme = await themeUnder(
      tester,
      KeycapHost(
        theme: given,
        brightness: Brightness.light,
        density: RawDensity.compact,
        child: const SizedBox(),
      ),
    );
    expect(theme.density, RawDensity.standard);
  });
}
