/// Shows the right mouse cursor over a slider on the web with semantics on,
/// where an HTML input lies over it, and gives the input the slider's name. Not
/// exported.
library;

import 'package:flutter/foundation.dart';

import 'range_cursor_none.dart'
    if (dart.library.js_interop) 'range_cursor_page.dart'
    as page;

/// Mends the engine's range inputs on the page.
abstract final class RawRangeCursor {
  /// Whether the app runs in a browser; a test can set it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  /// Mends them; a test can replace it.
  @visibleForTesting
  static void Function() add = page.mendRangeInputs;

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
