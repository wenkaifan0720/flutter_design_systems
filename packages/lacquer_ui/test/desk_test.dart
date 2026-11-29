// At the desk and on the phone. "This year" is
// as tall as its words beside Now reading; the app bar's band spans the
// pane with clean ends; Add a book's actions end on the form's edge; the
// current place stands on the lacquer plaque in the bar, the rail and the
// side column alike.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../example/lib/kit_gallery/folio/folio.dart';
import 'law_support.dart';

Widget _folio({
  FolioPlace place = FolioPlace.library,
  FolioScene? scene,
  Brightness b = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  String palette = 'noire',
}) => FolioApp(
  initialPlace: place,
  initialScene: scene,
  initialAppearance: b == Brightness.dark
      ? FolioAppearance.dark
      : FolioAppearance.light,
  initialDirection: direction,
  initialPalette: palette,
);

Rect _card(WidgetTester tester, String words) => tester.getRect(
  find.ancestor(of: find.text(words), matching: find.byType(LacquerCard)).first,
);

void main() {
  setUpAll(loadLacquerFonts);

  testWidgets('This year is as tall as its words at 1440', (tester) async {
    window(tester, 1440);
    await tester.pumpWidget(_folio());
    await settle(tester);
    final now = _card(tester, 'NOW READING');
    final year = _card(tester, 'THIS YEAR');
    expect(
      year.height,
      lessThan(now.height - 24),
      reason: 'year ${year.height}, now ${now.height}',
    );
  });

  for (final direction in TextDirection.values) {
    for (final b in Brightness.values) {
      testWidgets(
        'the band spans the pane with clean ends at 1440, ${direction.name} by ${b.name}',
        (tester) async {
          window(tester, 1440);
          await tester.pumpWidget(_folio(b: b, direction: direction));
          await settle(tester);
          final band = rectOf(tester, find.byType(LacquerFrameBand));
          final ltr = direction == TextDirection.ltr;
          expect(
            ltr ? band.right : 1440 - band.left,
            greaterThanOrEqualTo(1439),
            reason: 'to the pane\'s far edge ($band)',
          );
          final shot = await shoot(tester);
          final ground = LacquerThemeData.preset('noire', b).colors.ground;
          double strength(double from, double to) {
            var most = 0.0;
            for (var x = from.floor(); x < to.ceil(); x++) {
              for (var y = band.top.floor(); y < band.bottom.ceil(); y++) {
                final d = deltaE(shot.at(x, y), ground);
                if (d > most) most = d;
              }
            }
            return most;
          }

          final middle = strength(band.center.dx - 4, band.center.dx + 4);
          final start = strength(band.left + 2, band.left + 10);
          final end = strength(band.right - 10, band.right - 2);
          expect(
            start,
            greaterThanOrEqualTo(middle * 0.8),
            reason: 'a clean start ($start of $middle)',
          );
          expect(
            end,
            greaterThanOrEqualTo(middle * 0.8),
            reason: 'a clean end ($end of $middle)',
          );
        },
      );
    }

    testWidgets(
      'Add a book\'s actions end on the form\'s edge at 1440, ${direction.name}',
      (tester) async {
        window(tester, 1440);
        await tester.pumpWidget(
          _folio(scene: FolioScene.add, direction: direction),
        );
        await settle(tester, 90);
        // The form's first field, Title; right to left, Folio is in Arabic.
        final field = tester.getRect(find.byType(LacquerTextField).first);
        final w = direction == TextDirection.rtl
            ? FolioWords.ar
            : FolioWords.en;
        final save = find
            .ancestor(
              of: find.text(w.saveBook.toUpperCase()),
              matching: find.byType(LacquerButton),
            )
            .first;
        final face = faceOf(tester, save) ?? tester.getRect(save);
        final ltr = direction == TextDirection.ltr;
        expect(
          (ltr ? face.right - field.right : field.left - face.left).abs(),
          lessThanOrEqualTo(1),
          reason: 'Save ($face) ends where the Title field ($field) does',
        );
      },
    );
  }

  for (final (width, where) in const [
    (390.0, 'bar'),
    (800.0, 'rail'),
    (1440.0, 'side column'),
  ]) {
    for (final b in Brightness.values) {
      testWidgets(
        'the current place stands on lacquer in the $where by ${b.name}',
        (tester) async {
          window(tester, width);
          await tester.pumpWidget(_folio(b: b));
          await settle(tester);
          final shot = await shoot(tester);
          final lacquer = LacquerThemeData.preset('noire', b).colors.lacquer;
          final glyph = rectOf(tester, find.byIcon(LucideIcons.libraryBig));
          final around = width >= 1024
              ? Rect.fromLTRB(
                  glyph.left - 16,
                  glyph.top - 12,
                  glyph.right + 120,
                  glyph.bottom + 12,
                )
              : glyph.inflate(16);
          final onLacquer = countNear(shot, around, lacquer, 10);
          expect(
            onLacquer,
            greaterThan(400),
            reason: '$onLacquer lacquer pixels around the current place',
          );
        },
      );
    }
  }
}
