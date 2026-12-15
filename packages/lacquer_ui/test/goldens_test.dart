// Lacquer's pixels at full ornament, the look as drawn: the ten everyday
// screens at a phone's and a desktop's width, and every gallery page whole at
// a phone's, each by day and by night. Recorded on macOS with
// `flutter test --update-goldens --tags goldens`; the images are kept beside
// the catalog and laid at test/goldens by the package build, so a copy
// without them compares nothing.
@Tags(['goldens'])
library;

// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import '../example/lib/everyday_screens.dart';
import '../example/lib/kit_gallery/demos/actions.dart';
import '../example/lib/kit_gallery/demos/buttons.dart';
import '../example/lib/kit_gallery/demos/charts.dart';
import '../example/lib/kit_gallery/demos/choices.dart';
import '../example/lib/kit_gallery/demos/collections.dart';
import '../example/lib/kit_gallery/demos/display.dart';
import '../example/lib/kit_gallery/demos/entry.dart';
import '../example/lib/kit_gallery/demos/fields.dart';
import '../example/lib/kit_gallery/demos/foundations.dart';
import '../example/lib/kit_gallery/demos/frames.dart';
import '../example/lib/kit_gallery/demos/lists.dart';
import '../example/lib/kit_gallery/demos/navigation.dart';
import '../example/lib/kit_gallery/demos/overlays.dart';
import '../example/lib/kit_gallery/demos/pickers.dart';
import '../example/lib/kit_gallery/demos/popovers.dart';
import '../example/lib/kit_gallery/demos/wayfinding.dart';

/// The goldens are laid here by the package build; a published copy goes
/// without them and compares nothing.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// Every gallery page, by its id.
final _pages = <String, Widget Function(Brightness)>{
  'actions': kitActionsDemo,
  'buttons': kitButtonsDemo,
  'charts': kitChartsDemo,
  'choices': kitChoicesDemo,
  'collections': kitCollectionsDemo,
  'display': kitDisplayDemo,
  'entry': kitEntryDemo,
  'fields': kitFieldsDemo,
  'foundations': kitFoundationsDemo,
  'frames': kitFramesDemo,
  'lists': kitListsDemo,
  'navigation': kitNavigationDemo,
  'overlays': kitOverlaysDemo,
  'pickers': kitPickersDemo,
  'popovers': kitPopoversDemo,
  'wayfinding': kitWayfindingDemo,
};

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : lacquerRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// How far the page's own vertical scroll runs past the view.
double _overflow(WidgetTester tester) {
  for (final state in tester.stateList<ScrollableState>(
    find.byType(Scrollable),
  )) {
    if (state.position.axisDirection == AxisDirection.down) {
      return state.position.maxScrollExtent;
    }
  }
  return 0;
}

void main() {
  setUpAll(_loadFonts);

  for (final screen in everydayScreens) {
    for (final width in const [390.0, 1440.0]) {
      for (final b in Brightness.values) {
        testWidgets('screen ${screen.id} at ${width.toInt()} by ${b.name}', (
          tester,
        ) async {
          if (!_recorded) return;
          tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(screen.app(b, TextDirection.ltr));
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(View).first,
            matchesGoldenFile(
              'goldens/screens/${screen.id}_${width.toInt()}_${b.name}.png',
            ),
          );
        });
      }
    }
  }

  for (final page in _pages.entries) {
    for (final b in Brightness.values) {
      testWidgets('page ${page.key} whole at 390 by ${b.name}', (tester) async {
        if (!_recorded) return;
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(page.value(b));
        // A spinner moves for ever: a fixed moment, never a settle.
        await tester.pump(const Duration(milliseconds: 600));
        final more = _overflow(tester);
        if (more > 0) {
          tester.view.physicalSize = Size(
            390,
            844 + more > 8000 ? 8000 : 844 + more,
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
        }
        await expectLater(
          find.byType(View).first,
          matchesGoldenFile('goldens/pages/${page.key}_${b.name}.png'),
        );
      });
    }
  }
}
