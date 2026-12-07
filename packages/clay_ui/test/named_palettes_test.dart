// Clay's own palette as ui_core's RawNamedPalette, for an app's picker
// beside its own: its id and name, its key and ground by day and by night, a
// theme from it and from an app's own, and a host that takes one.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

void main() {
  test("the default palette is Clay's own", () {
    const palette = ClayThemeData.defaultPalette;
    expect(palette.id, 'clay');
    expect(palette.label, 'Clay');
    for (final brightness in Brightness.values) {
      final colors = ClayThemeData.clay(brightness).colors;
      expect(palette.swatchesFor(brightness), [
        colors.accent,
        colors.background,
      ], reason: brightness.name);
    }
  });

  test("fromPalette gives Clay's own, or an own palette by its key", () {
    for (final brightness in Brightness.values) {
      expect(
        ClayThemeData.fromPalette(ClayThemeData.defaultPalette, brightness),
        ClayThemeData.clay(brightness),
      );
    }
    const own = RawNamedPalette(
      id: 'harbour',
      label: 'Harbour',
      swatches: [Color(0xFF2F6A9A)],
      darkSwatches: [Color(0xFF8FC1EA)],
    );
    expect(
      ClayThemeData.fromPalette(own, Brightness.dark),
      ClayThemeData.from(
        accent: const Color(0xFF8FC1EA),
        brightness: Brightness.dark,
      ),
    );
  });

  Future<ClayColors> hosted(
    WidgetTester tester,
    ClayHost Function(Widget child) host,
  ) async {
    late ClayColors colors;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: host(
          Builder(
            builder: (context) {
              colors = ClayTheme.of(context).colors;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return colors;
  }

  testWidgets('ClayHost takes an own palette by its key', (tester) async {
    final colors = await hosted(
      tester,
      (child) => ClayHost(
        palette: mint.named,
        brightness: Brightness.dark,
        child: child,
      ),
    );
    expect(
      colors,
      ClayThemeData.from(
        accent: mint.night.accent,
        brightness: Brightness.dark,
      ).colors,
    );
  });

  testWidgets("ClayHost wears an own palette's every colour", (tester) async {
    for (final brightness in Brightness.values) {
      final colors = await hosted(
        tester,
        (child) => ClayHost(
          theme: mint.theme(Brightness.light),
          darkTheme: mint.theme(Brightness.dark),
          brightness: brightness,
          child: child,
        ),
      );
      expect(colors, brightness == Brightness.dark ? mint.night : mint.day);
    }
  });
}
