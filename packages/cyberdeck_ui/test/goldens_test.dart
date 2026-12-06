@Tags(['goldens'])
// Goldens at CyberdeckEffects.full across Shelf's core screens and StateSheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show RawWidgetsLocalizations, cyberdeckRegisteredFamily;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/demos/states.dart';
import '../example/lib/kit_gallery/shelf/shelf.dart';

/// Compare reference images when they are available in the test bundle.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/')
          ? family
          : cyberdeckRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  final cases = <({String name, Size size, Widget Function() build})>[
    (
      name: 'overview_390_night',
      size: const Size(390, 844),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.overview,
        initialBrightness: Brightness.dark,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'overview_1440_night',
      size: const Size(1440, 900),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.overview,
        initialBrightness: Brightness.dark,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'overview_390_day',
      size: const Size(390, 844),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.overview,
        initialBrightness: Brightness.light,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'books_390_night',
      size: const Size(390, 844),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.books,
        initialBrightness: Brightness.dark,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'books_1440_night',
      size: const Size(1440, 900),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.books,
        initialBrightness: Brightness.dark,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'books_390_day',
      size: const Size(390, 844),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.books,
        initialBrightness: Brightness.light,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'sort_390_night',
      size: const Size(390, 844),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.books,
        initialScene: ShelfScene.sort,
        initialBrightness: Brightness.dark,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'sort_1440_night',
      size: const Size(1440, 900),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.books,
        initialScene: ShelfScene.sort,
        initialBrightness: Brightness.dark,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'add_390_night',
      size: const Size(390, 844),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.add,
        initialBrightness: Brightness.dark,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'settings_390_night',
      size: const Size(390, 844),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.settings,
        initialBrightness: Brightness.dark,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'settings_1440_night',
      size: const Size(1440, 900),
      build: () => const ShelfApp(
        initialPlace: ShelfPlace.settings,
        initialBrightness: Brightness.dark,
        initialEffects: CyberdeckEffects.full,
      ),
    ),
    (
      name: 'states_1440_night',
      size: const Size(1440, 900),
      build: () => MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        home: CyberdeckHost(
          brightness: Brightness.dark,
          effects: CyberdeckEffects.full,
          child: kitStatesDemo(Brightness.dark),
        ),
      ),
    ),
  ];

  for (final c in cases) {
    testWidgets('golden: ${c.name}', (tester) async {
      tester.view.physicalSize = c.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: c.build()));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/${c.name}.png'),
      );
    }, skip: !_recorded);
  }
}
