/// Where Retro Desktop's faces come from. The `retro_desktop_ui` package bundles Jersey and Atkinson and names them
/// by its own package, so an app needs no font setup of its own.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

// The package that bundles Retro Desktop's faces, or null when the app does.
// The typeface resolves bundled families to Flutter's package-qualified font names; app fonts remain unqualified.
// ignore: unnecessary_nullable_for_final_variable_declarations — nullable by design: null where an app bundles the faces itself.
const String? _retroDesktopFontPackage = 'retro_desktop_ui';

/// [family] under the name Flutter registers it by: `AtkinsonNext` when the app bundles it,
/// `packages/retro_desktop_ui/AtkinsonNext` from the package.
///
/// ```dart
/// final loader = FontLoader(retroDesktopFontFamily('AtkinsonNext'))..addFont(bytes); await loader.load();
/// ```
String retroDesktopFontFamily(String family) =>
    _retroDesktopFontPackage == null || !_faces.containsKey(family)
    ? family
    : 'packages/$_retroDesktopFontPackage/$family';

/// The faces Retro Desktop bundles, by family, each file's name under `assets/fonts/`.
const Map<String, List<String>> _faces = {
  'Jersey15': ['Jersey15-OneFace'],
  'AtkinsonNext': [
    'AtkinsonNext-400',
    'AtkinsonNext-400Italic',
    'AtkinsonNext-600',
    'AtkinsonNext-700',
  ],
  'AtkinsonMono': ['AtkinsonMono-400', 'AtkinsonMono-600', 'AtkinsonMono-700'],
};

/// Loads the faces Retro Desktop bundles, and its icon face, so the first frame is set in them. Await it before
/// `runApp`: on the web a bundled face otherwise arrives after the first frames, which flash in a fallback face. Each
/// file is fetched up to three times and a face that still fails is skipped, never thrown: the engine itself never
/// retries a face, so one dropped request on a slow or busy server would otherwise leave every icon an empty box until
/// the page reloads. An app that names its own faces (`RetroDesktopTypeface`) loads those itself, the same way, with a
/// `FontLoader`.
///
/// ```dart
/// void main() async { WidgetsFlutterBinding.ensureInitialized(); await retroDesktopLoadFonts(); runApp(const MyApp());
/// }
/// ```
Future<void> retroDesktopLoadFonts() async {
  await Future.wait([
    for (final MapEntry(key: family, value: files) in _faces.entries)
      _load(retroDesktopFontFamily(family), [
        for (final file in files)
          _retroDesktopFontPackage == null
              ? 'assets/fonts/$file.ttf'
              : 'packages/$_retroDesktopFontPackage/assets/fonts/$file.ttf',
      ]),
    _load(_iconFamily, const [_iconAsset]),
  ]);
}

/// The glyphs' face, as Flutter registers it from its package.
const String _iconFamily = 'packages/lucide_icons_flutter/Lucide';
const String _iconAsset = 'packages/lucide_icons_flutter/assets/lucide.ttf';

Future<void> _load(String family, List<String> assets) async {
  final loader = FontLoader(family);
  for (final asset in assets) {
    loader.addFont(_fetch(asset));
  }
  try {
    await loader.load();
  } on Object {
    // A face that can't be fetched keeps the engine's own attempt.
  }
}

Future<ByteData> _fetch(String asset) async {
  for (var attempt = 1; ; attempt++) {
    try {
      return await rootBundle.load(asset);
    } on Object {
      if (attempt == 3) rethrow;
      await Future<void>.delayed(Duration(milliseconds: 250 * attempt));
    }
  }
}

/// The look's faces, each a [RawTypeface] with its cap height: Jersey 15 for its chrome and display words, Atkinson
/// Hyperlegible Next for reading, Atkinson Hyperlegible Mono for figures that line up. A brand's fonts, or a script
/// these lack, replace them here. The theme puts the three in a [RawTypefaceScope], so a label in any of them centres
/// its capitals by that face's own; a face given without a cap height centres by ui_core's table
/// (`RawCapCenter.knownCapHeights`) or, for one it lacks, by the reading face's.
///
/// ```dart
/// RetroDesktopTypeface(body: RawTypeface(family: 'Inter', capHeight: .728))
/// ```
@immutable
class RetroDesktopTypeface with Diagnosticable {
  /// The faces, the look's own where none is given.
  const RetroDesktopTypeface({
    this.chrome = jersey15,
    this.body = atkinsonNext,
    this.mono = atkinsonMono,
    this.fallback = const [],
  });

  /// Jersey 15, the pixel face of the chrome and the display words, bundled with the look.
  static const RawTypeface jersey15 = RawTypeface(
    family: 'Jersey15',
    package: _retroDesktopFontPackage,
    capHeight: 750 / 1350,
  );

  /// Atkinson Hyperlegible Next, the reading face, bundled with the look.
  static const RawTypeface atkinsonNext = RawTypeface(
    family: 'AtkinsonNext',
    package: _retroDesktopFontPackage,
    capHeight: .668,
  );

  /// Atkinson Hyperlegible Mono, the face of figures that line up, bundled with the look.
  static const RawTypeface atkinsonMono = RawTypeface(
    family: 'AtkinsonMono',
    package: _retroDesktopFontPackage,
    capHeight: .668,
  );

  /// The face of the chrome and display words: title bars, buttons, tabs, menus, heads.
  final RawTypeface chrome;

  /// The face to read.
  final RawTypeface body;

  /// The face of figures that must line up.
  final RawTypeface mono;

  /// Faces every face falls back on, after its own ([RawTypeface.fallback]), for a glyph the faces lack. Every text
  /// style the theme builds names them (`TextStyle.fontFamilyFallback`), and so does the Material theme under the
  /// look's parts, as Material's `ThemeData.fontFamilyFallback` does: on the web a face the app loads at run time (a
  /// Noto Sans JP subset, say) draws only where a style names it.
  final List<String> fallback;

  /// The three faces, for a [RawTypefaceScope].
  List<RawTypeface> get faces => [chrome, body, mono];

  /// Returns a copy with the supplied values replaced.
  RetroDesktopTypeface copyWith({
    RawTypeface? chrome,
    RawTypeface? body,
    RawTypeface? mono,
    List<String>? fallback,
  }) => RetroDesktopTypeface(
    chrome: chrome ?? this.chrome,
    body: body ?? this.body,
    mono: mono ?? this.mono,
    fallback: fallback ?? this.fallback,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopTypeface &&
      chrome == other.chrome &&
      body == other.body &&
      mono == other.mono &&
      listEquals(fallback, other.fallback);

  @override
  int get hashCode => Object.hash(chrome, body, mono, Object.hashAll(fallback));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'chrome',
          chrome,
          defaultValue: jersey15,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'body',
          body,
          defaultValue: atkinsonNext,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'mono',
          mono,
          defaultValue: atkinsonMono,
        ),
      )
      ..add(
        IterableProperty<String>(
          'fallback',
          fallback,
          defaultValue: const <String>[],
        ),
      );
  }
}
