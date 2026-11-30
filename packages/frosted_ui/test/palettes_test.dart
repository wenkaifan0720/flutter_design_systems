// The palettes the tests run in (palette_fixtures.dart) through ui_core's RawNamedPalette: each one's swatches are its
// theme's act and canvas, by day and by night; the host takes a theme by day and by night, and a change of theme eases
// from the old colours to the new.

import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

import 'palette_fixtures.dart';

void main() {
  test('six palettes, opal first, each its theme in swatches', () {
    expect(testPalettes, hasLength(6));
    expect(testPalettes.map((p) => p.id).toSet(), hasLength(6));
    expect(testPalettes.first.id, 'opal');
    for (final RawNamedPalette p in testPalettes) {
      expect(p.label, isNotEmpty);
      for (final b in Brightness.values) {
        final t = testTheme(p.id, b);
        expect(t.id, p.id);
        expect(t.brightness, b);
        expect(p.swatchesFor(b), [
          t.colorScheme.accent,
          t.colorScheme.background,
        ], reason: '${p.id} ${b.name}');
      }
    }
  });

  test("the look's own theme is opal", () {
    expect(FrostedThemeData().id, 'opal');
    expect(FrostedThemeData(brightness: Brightness.dark).isDark, isTrue);
    expect(FrostedThemeData.opal(Brightness.dark).isDark, isTrue);
  });

  for (final b in Brightness.values) {
    testWidgets('${b.name}: the host takes a theme and eases a change', (
      t,
    ) async {
      late BuildContext seen;
      Widget app(String id) => Directionality(
        textDirection: TextDirection.ltr,
        child: FrostedHost(
          theme: testTheme(id),
          darkTheme: testTheme(id, Brightness.dark),
          brightness: b,
          child: Builder(
            builder: (context) {
              seen = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final opal = testPalettes.first;
      final jade = testPalettes[4];
      await t.pumpWidget(app(opal.id));
      expect(seen.frostedTheme.colorScheme.accent, opal.swatchesFor(b).first);
      await t.pumpWidget(app(jade.id));
      await t.pump(const Duration(milliseconds: 60));
      final mid = seen.frostedTheme.colorScheme.accent;
      expect(mid, isNot(opal.swatchesFor(b).first));
      expect(mid, isNot(jade.swatchesFor(b).first));
      await t.pumpAndSettle();
      expect(seen.frostedTheme.id, 'jade');
      expect(seen.frostedTheme.colorScheme.accent, jade.swatchesFor(b).first);
    });
  }
}
