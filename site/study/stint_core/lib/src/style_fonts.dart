import 'package:flutter/services.dart';

import 'controller.dart';

/// The typefaces that the styles of an edition set words in, beside the design
/// system's own. Each is loaded when a style that has it is chosen, and before
/// that style is drawn, so that no letters jump.
///
/// An app that copies a style lists its file under `fonts:` in its pubspec
/// instead.
class StyleFonts {
  /// [files] in [folder]: of each style the files by their family.
  StyleFonts(this.folder, this.files);

  final String folder;
  final Map<String, Map<String, String>> files;

  final _loading = <String, Future<void>>{};
  final _loaded = <String>{};

  /// Whether every typeface of [style] is loaded.
  bool has(String? style) =>
      _loaded.containsAll(files[style]?.keys ?? const <String>[]);

  /// Loads the typefaces of [style]. One that failed is asked for again the next
  /// time.
  Future<void> load(String? style) => Future.wait([
    for (final MapEntry(key: family, value: file)
        in (files[style] ?? const <String, String>{}).entries)
      _loading[family] ??= _load(family, file),
  ]);

  /// Loads those of every style.
  Future<void> loadAll() => Future.wait(files.keys.map(load));

  /// Loads those of the style that [launch] opens, or that its host has chosen
  /// by then, and has the host load a style's before it changes to it
  /// ([StintSettings.styleFonts]). One that doesn't come is no reason not to
  /// open: its words are drawn in a typeface of the device's.
  Future<void> loadFor(StintLaunch launch) async {
    final settings = launch.settings?..styleFonts = this;
    String? style() => settings == null ? launch.preset : settings.preset;
    try {
      while (!has(style())) {
        await load(style());
      }
    } catch (_) {}
  }

  Future<void> _load(String family, String file) async {
    try {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('$folder/$file'))).load();
      _loaded.add(family);
    } catch (_) {
      _loading.remove(family)?.ignore();
      rethrow;
    }
  }
}
