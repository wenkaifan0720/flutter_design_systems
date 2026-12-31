// What the part tests share: the real faces, an app shell, and the check that a part with odd data neither throws nor
// overflows at a phone and a desktop width, in both modes and both directions.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'palettes.dart';
import 'support/plain_page.dart';

/// The tag of a matrix's other cases (dart_test.yaml). Every day the tests run `flutter test --exclude-tags sweep`:
/// each matrix keeps its representative cases there (each size, each mode, each direction and each platform family at
/// least once), so a fault of every kind is still caught on every run. The whole matrix runs at READY and release.
const sweep = 'sweep';

/// A matrix case's tags: none when it is one of the [everyday] representatives, else [sweep].
List<String>? sweepUnless(bool everyday) => everyday ? null : const [sweep];

/// The platforms a platform matrix runs every day: a desk's and a phone's. The others run in the sweep.
const everydayPlatforms = {TargetPlatform.macOS, TargetPlatform.android};

/// The platforms a part's behaviour is checked on. Fuchsia would answer as Android does, and Linux as Windows does.
const behaviourPlatforms = {
  TargetPlatform.android,
  TargetPlatform.iOS,
  TargetPlatform.macOS,
  TargetPlatform.windows,
};

/// [testWidgets] over the platforms of [across]: [everyday] on every run (none when empty), the rest in the [sweep].
void testWidgetsAcross(
  String description,
  WidgetTesterCallback body, {
  Set<TargetPlatform> everyday = everydayPlatforms,
  Set<TargetPlatform> across = behaviourPlatforms,
}) {
  if (everyday.isNotEmpty) {
    testWidgets(description, body, variant: TargetPlatformVariant(everyday));
  }
  testWidgets(
    description,
    body,
    variant: TargetPlatformVariant(across.difference(everyday)),
    tags: const [sweep],
  );
}

const long = 'Donaudampfschifffahrtsgesellschaftskapitänsmütze';
const longLine =
    'A much longer line than the example ever had to carry, with $long in the middle of it, and then more';

/// Loads the bundled faces the pubspec names, so a long word is measured as it would be on a device.
Future<void> loadRetroDesktopFonts() async {
  final faces = <String, List<String>>{};
  String? family;
  for (final line in File('pubspec.yaml').readAsLinesSync()) {
    final found = RegExp(r'^\s*- family:\s*(.+)$').firstMatch(line);
    final asset = RegExp(r'^\s*- asset:\s*(.+)$').firstMatch(line);
    if (found != null) family = found[1]!.trim();
    if (asset != null && family != null) {
      (faces[family] ??= []).add(asset[1]!.trim());
    }
  }
  for (final MapEntry(key: name, value: files) in faces.entries) {
    final loader = FontLoader(retroDesktopFontFamily(name));
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
      );
    }
    await loader.load();
  }
  // The glyphs' face too, so a shot shows the icons an app shows rather than the test's boxes.
  await loadRetroDesktopGlyphFace();
}

/// Loads the glyphs' own face from its package, as an app bundles it: the test's stand-in face draws a box that sits
/// higher in the line, so a test that reads a glyph's ink loads this.
Future<void> loadRetroDesktopGlyphFace([
  IconData glyph = RetroDesktopGlyphs.fileText,
]) async {
  final family = glyph.fontFamily!, package = glyph.fontPackage!;
  // A pub workspace keeps one package config at its root, so look up from the package for the nearest one.
  var dir = Directory.current.absolute;
  var config = File('${dir.path}/.dart_tool/package_config.json');
  while (!config.existsSync() && dir.parent.path != dir.path) {
    dir = dir.parent;
    config = File('${dir.path}/.dart_tool/package_config.json');
  }
  final packages =
      (jsonDecode(config.readAsStringSync())
              as Map<String, dynamic>)['packages']
          as List<dynamic>;
  final entry = packages.cast<Map<String, dynamic>>().firstWhere(
    (p) => p['name'] == package,
  );
  final root = config.uri.resolve('${entry['rootUri']}/');
  final pubspec = File.fromUri(root.resolve('pubspec.yaml')).readAsLinesSync();
  final named = RegExp(r'^\s*- family:\s*' + RegExp.escape(family) + r'\s*$');
  final at = pubspec.indexWhere(named.hasMatch);
  final line = pubspec.skip(at + 1).firstWhere((l) => l.contains('asset:'));
  final asset = RegExp(r'asset:\s*(\S+)').firstMatch(line)![1]!;
  final bytes = File.fromUri(root.resolve(asset)).readAsBytesSync();
  await (FontLoader(
    'packages/$package/$family',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

/// Loads every family in the test bundle's FontManifest.json (the look's faces and each glyph package's weights) under
/// its manifest name, as an app bundles them: a family left out draws in the test's own font, whose missing glyph
/// stands on the baseline.
Future<void> loadRetroDesktopManifestFonts() async {
  final manifest = jsonDecode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font
        in (family['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// [home] in a host wearing a preset. The width is the view's.
Widget retroDesktopApp(
  Widget home, {
  String preset = 'classic',
  bool dark = false,
  TextDirection direction = TextDirection.ltr,
  double width = 390,
  double scale = 1,
}) {
  final base = paletteTheme(preset, dark ? Brightness.dark : Brightness.light);
  return WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: retroDesktopPages,
    debugShowCheckedModeBanner: false,
    builder: (context, child) => RetroDesktopTheme(
      data: base.atWidth(MediaQuery.sizeOf(context).width),
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(textDirection: direction, child: child!),
      ),
    ),
    home: plainPage(home),
  );
}

/// Pumps [child] in a page-like column at each width and direction, and fails on any overflow or exception: a light
/// phone and a dark desk, as a mode changes no layout. Every day the phone left to right and the desk right to left;
/// the other two in the [sweep].
void check(String name, Widget Function() child) {
  for (final (width, dark) in const [(320.0, false), (1440.0, true)]) {
    for (final dir in const [TextDirection.ltr, TextDirection.rtl]) {
      final everyday = dark == (dir == TextDirection.rtl);
      testWidgets(
        '$name @$width ${dark ? 'dark' : 'light'} ${dir.name}',
        tags: sweepUnless(everyday),
        (tester) async {
          tester.view.physicalSize = Size(width, 1200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            retroDesktopApp(
              SingleChildScrollView(
                child: Center(
                  child: SizedBox(width: width - 40, child: child()),
                ),
              ),
              dark: dark,
              direction: dir,
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
