/// Mends what the web engine writes on the page for a screen reader. Not
/// exported.
///
/// - A slider: the HTML input over it shows the slider's mouse cursor and has
///   its name. Up to Flutter 3.47 the engine names only the element round it.
/// - A dialog: its title is its name. The engine makes it the description.
/// - A progress bar: its name is only its label. The engine puts the value into
///   it too, which a screen reader would say twice.
/// - An item of a menu that is checked or not: a screen reader's click presses
///   it. The engine hears one only on plain items.
library;

import 'package:flutter/foundation.dart';

import '../web_semantics_actions.dart' show debugRawWebSemanticsOverride;
import 'web_semantics_none.dart'
    if (dart.library.js_interop) 'web_semantics_page.dart'
    as page;

/// Mends the engine's sliders, dialogs and progress bars on the page.
abstract final class RawWebSemantics {
  /// Whether the app runs in a browser; a test can set it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  /// Whether the app runs in a browser.
  static bool get inBrowser => debugRawWebSemanticsOverride ?? onWeb;

  /// Mends them; a test can replace it.
  @visibleForTesting
  static void Function() add = page.mendWebSemantics;

  static bool _asked = false;

  /// Mends them the first time it is called. Does nothing outside a browser.
  static void ensure() {
    if (_asked || !onWeb) return;
    _asked = true;
    add();
  }

  /// Lets [ensure] mend them again, for a test.
  @visibleForTesting
  static void reset() => _asked = false;
}
