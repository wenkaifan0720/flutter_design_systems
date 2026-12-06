// Cyberdeck made another brand's with the public API and Flutter's own
// types alone: rounded buttons and stadium chips (RoundedRectangleBorder,
// StadiumBorder), cards cut on one diagonal only (RawCorners), a 2 px field
// edge (BorderSide), a monospace button face (TextStyle), roomier padding
// (EdgeInsets), an app's own icons (Widget), words as written and a teal
// fill. Shelf's places build with nothing thrown and match their goldens
// (goldens/rebrand), the rebrand sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show RawCorner, RawCornerStyle, RawCorners, cyberdeckRegisteredFamily;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/shelf/shelf.dart';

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

/// Soft deck: the brand.
CyberdeckThemeData softDeck(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final base = CyberdeckThemeData.from(
    brightness: brightness,
    fill: night ? const Color(0xFF5FE0C8) : const Color(0xFF00796B),
  );
  final rounded = CyberdeckStyle(
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
    textStyle: WidgetStatePropertyAll(
      TextStyle(
        fontFamily: base.textTheme.mono.fontFamily,
        package: null,
        fontSize: 14,
        letterSpacing: 0.4,
      ),
    ),
  );
  return base.copyWith(
    textTheme: CyberdeckTextTheme.from(
      base.colors,
      lettering: const CyberdeckLettering(capitals: false),
    ),
    buttonStyle: rounded,
    primaryButtonStyle: rounded,
    chipStyle: const CyberdeckStyle(
      shape: WidgetStatePropertyAll(StadiumBorder()),
    ),
    cardStyle: const CyberdeckStyle(
      corners: WidgetStatePropertyAll(
        RawCorners.only(topStart: RawCorner.large, bottomEnd: RawCorner.large),
      ),
    ),
    textFieldStyle: CyberdeckStyle(
      side: WidgetStatePropertyAll(
        BorderSide(color: base.colors.line, width: 2),
      ),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = softDeck(b);
      expect(
        theme.buttonStyle?.shape?.resolve(const {}),
        isA<RoundedRectangleBorder>(),
      );
      expect(theme.chipStyle?.shape?.resolve(const {}), isA<StadiumBorder>());
      expect(theme.textFieldStyle?.side?.resolve(const {})?.width, 2);
      expect(theme.textTheme.lettering.capitals, isFalse);
    }
  });

  testWidgets('a rounded button draws round, a 2 px field edge 2 px', (
    tester,
  ) async {
    await tester.pumpWidget(
      CyberdeckApp(
        debugShowCheckedModeBanner: false,
        theme: softDeck(Brightness.light),
        darkTheme: softDeck(Brightness.dark),
        brightness: Brightness.dark,
        home: CyberdeckScreen(
          body: Column(
            children: [
              CyberdeckButton(
                onPressed: () {},
                icon: const Icon(IconData(0xe145, fontFamily: 'MaterialIcons')),
                child: const Text('Add'),
              ),
              const CyberdeckTextField(labelText: 'Name'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    Iterable<ShapeBorder> shapes(Finder part) => tester
        .widgetList<DecoratedBox>(
          find.descendant(of: part, matching: find.byType(DecoratedBox)),
        )
        .map((d) => d.decoration)
        .whereType<ShapeDecoration>()
        .map((d) => d.shape);
    // A rounded rectangle is drawn round, in the theme's line.
    expect(
      shapes(find.byType(CyberdeckButton)).where(
        (s) =>
            s is RoundedRectangleBorder ||
            s is CyberdeckCutBorder &&
                s.style == RawCornerStyle.round &&
                s.borderRadius == BorderRadius.circular(12),
      ),
      isNotEmpty,
    );
    expect(
      shapes(find.byType(CyberdeckTextField))
          .whereType<OutlinedBorder>()
          .where((s) => s.side.width == 2),
      isNotEmpty,
    );
    expect(find.byType(Icon), findsOneWidget);
  });

  for (final place in ShelfPlace.values) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${place.name}_${width.toInt()}_${brightness.name}';
        testWidgets('$name builds', (tester) async {
          // Shot at twice the pixels, for a sharp sheet on a Retina screen.
          tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            ShelfApp(
              initialPlace: place,
              initialBrightness: brightness,
              theme: softDeck,
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(seconds: 2));
          expect(tester.takeException(), isNull);
          if (_recorded) {
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile('goldens/rebrand/$name.png'),
            );
          }
        });
      }
    }
  }
}
