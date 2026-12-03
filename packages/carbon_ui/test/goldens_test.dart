// Carbon's pixels at full effects, the look as drawn: the ten everyday
// screens at a phone's and a desktop's width, every gallery page whole at a
// phone's, and every part of the inventory group by group, each by day and by
// night. Recorded on macOS with `flutter test --update-goldens --tags goldens`;
// the images are kept beside the catalog and laid at test/goldens by the
// package build, so a copy without them compares nothing.
@Tags(['goldens'])
library;

// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart';

import '../example/lib/everyday_screens.dart';
import '../example/lib/kit_gallery/demos/actions.dart';
import '../example/lib/kit_gallery/demos/app.dart';
import '../example/lib/kit_gallery/demos/buttons.dart';
import '../example/lib/kit_gallery/demos/charts.dart';
import '../example/lib/kit_gallery/demos/choices.dart';
import '../example/lib/kit_gallery/demos/collections.dart';
import '../example/lib/kit_gallery/demos/display.dart';
import '../example/lib/kit_gallery/demos/entry.dart';
import '../example/lib/kit_gallery/demos/feedback.dart';
import '../example/lib/kit_gallery/demos/fields.dart';
import '../example/lib/kit_gallery/demos/foundations.dart';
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
  'app': kitAppDemo,
  'buttons': kitButtonsDemo,
  'charts': kitChartsDemo,
  'choices': kitChoicesDemo,
  'collections': kitCollectionsDemo,
  'display': kitDisplayDemo,
  'entry': kitEntryDemo,
  'feedback': kitFeedbackDemo,
  'fields': kitFieldsDemo,
  'foundations': kitFoundationsDemo,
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
      family.startsWith('packages/') ? family : carbonRegisteredFamily(family),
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

/// One group of the inventory, each part under its name, on Carbon's paper.
Widget _group(String group, Brightness brightness) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: CarbonHost(
    brightness: brightness,
    child: Builder(
      builder: (context) {
        final theme = CarbonTheme.of(context);
        return ColoredBox(
          color: theme.colors.background,
          child: ListView(
            padding: const EdgeInsets.all(CarbonSpacing.spacing05),
            children: [
              for (final row in RawInventoryRow.all)
                if (row.group == group)
                  if (CarbonInventory.registry.entryFor(row.id)!
                      case final entry when entry.isPresent) ...[
                    Text(row.name, style: theme.textTheme.bodyCompact01),
                    const SizedBox(height: CarbonSpacing.spacing02),
                    // At its own width, as it stands in a screen: a
                    // list's tight width would stretch a tag or a button.
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Builder(builder: entry.builder!),
                    ),
                    const SizedBox(height: CarbonSpacing.spacing06),
                  ],
            ],
          ),
        );
      },
    ),
  ),
);

Future<void> _whole(WidgetTester tester) async {
  // A spinner moves for ever: a fixed moment, never a settle.
  await tester.pump(const Duration(milliseconds: 600));
  final more = _overflow(tester);
  if (more > 0) {
    tester.view.physicalSize = Size(390, 844 + more > 8000 ? 8000 : 844 + more);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }
  await _decodeImages(tester);
}

/// A picture decodes off the test's clock: each one in view is finished
/// before the shot, so every shot shows it, and the cache is emptied after.
Future<void> _decodeImages(WidgetTester tester) async {
  final images = find.byType(Image).evaluate().toList();
  if (images.isEmpty) return;
  addTearDown(tester.binding.imageCache.clear);
  for (final element in images) {
    await tester.runAsync(
      () => precacheImage((element.widget as Image).image, element),
    );
  }
  await tester.pump();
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
        await _whole(tester);
        await expectLater(
          find.byType(View).first,
          matchesGoldenFile('goldens/pages/${page.key}_${b.name}.png'),
        );
      });
    }
  }

  final groups = {for (final row in RawInventoryRow.all) row.group};
  for (final group in groups) {
    for (final b in Brightness.values) {
      testWidgets('parts: $group whole at 390 by ${b.name}', (tester) async {
        if (!_recorded) return;
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_group(group, b));
        await _whole(tester);
        await expectLater(
          find.byType(View).first,
          matchesGoldenFile(
            'goldens/parts/${group.toLowerCase()}_${b.name}.png',
          ),
        );
      });
    }
  }
}
