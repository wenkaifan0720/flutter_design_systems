// Notes' book chips stand in a 40 px hit and semantics box
// under a pointer as under a finger (their face stays 32).
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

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

void main() {
  setUpAll(loadLacquerFonts);

  for (final platform in const [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('Notes chips are 40 px boxes on ${platform.name}', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      window(tester, 390);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_folio(place: FolioPlace.notes));
      await settle(tester);
      final chips = find.byType(LacquerChip);
      expect(chips, findsWidgets);
      for (final chip in chips.evaluate()) {
        final f = find.byWidget(chip.widget);
        final size = tester.getSize(f);
        expect(size.height, greaterThanOrEqualTo(40), reason: 'hit box');
        final node = tester.getSemantics(f);
        expect(
          node.rect.height,
          greaterThanOrEqualTo(40),
          reason: 'semantics box',
        );
      }
      debugDefaultTargetPlatformOverride = null;
      handle.dispose();
    });
  }
}
