import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palette_fixtures.dart';

String _hex(Color c) => '#${c.toARGB32().toRadixString(16)}';

void main() {
  final ids = [for (final p in testPalettes) p.id];

  for (final b in Brightness.values) {
    testWidgets('${b.name}: the host takes a palette and eases a change', (
      t,
    ) async {
      late BuildContext seen;
      Widget app(RawNamedPalette palette) => Directionality(
        textDirection: TextDirection.ltr,
        child: GlossHost(
          theme: testTheme(palette.id),
          darkTheme: testTheme(palette.id, Brightness.dark),
          brightness: b,
          child: Builder(
            builder: (context) {
              seen = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final jade = testPalettes.first;
      final teal = testPalettes.last;
      await t.pumpWidget(app(jade));
      expect(GlossTheme.of(seen).colors.jade, jade.swatchesFor(b).first);
      await t.pumpWidget(app(teal));
      await t.pump(const Duration(milliseconds: 60));
      final mid = GlossTheme.of(seen).colors.jade;
      expect(mid, isNot(jade.swatchesFor(b).first));
      expect(mid, isNot(teal.swatchesFor(b).first));
      await t.pumpAndSettle();
      expect(GlossTheme.of(seen).colors.jade, teal.swatchesFor(b).first);
    });
  }

  for (final b in Brightness.values) {
    final jade = b == Brightness.dark
        ? const GlossColors.dark()
        : const GlossColors.light();

    test('${b.name}: jade is the look by day and by night', () {
      expect(GlossThemeData.jade(b).colors, jade);
    });

    test('${b.name}: each gel its own', () {
      final gels = {for (final name in ids) testTheme(name, b).colors.jade};
      expect(gels, hasLength(ids.length));
    });

    for (final gel in const [
      Color(0xFF1F3A68),
      Color(0xFF2E7D32),
      Color(0xFFC9A227),
      Color(0xFF6A1B9A),
      Color(0xFFF4B6C2),
    ]) {
      for (final finish in const [
        null,
        Color(0xFFFFFFFF),
        Color(0xFF000000),
        Color(0xFFFFF3D6),
      ]) {
        test('${b.name}: from(gel: ${_hex(gel)}, finish: '
            '${finish == null ? 'none' : _hex(finish)})', () {
          final c = GlossThemeData.from(
            gel: gel,
            finish: finish,
            brightness: b,
          ).colors;
          expect(c.jade, gel);
          // The porcelain keeps the look's own tones, in the finish's hue.
          for (final (part, own, made) in [
            ('page', jade.page, c.page),
            ('bar', jade.barMiddle, c.barMiddle),
            ('pearl', jade.pearlBottom, c.pearlBottom),
          ]) {
            expect(
              RawHct.fromColor(made).tone,
              closeTo(RawHct.fromColor(own).tone, 1),
              reason: part,
            );
          }
        });
      }
    }
  }
}
