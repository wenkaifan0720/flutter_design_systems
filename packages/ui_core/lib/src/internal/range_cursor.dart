/// The cursor over a part that says increase and decrease, on the web with
/// semantics on. The engine lays an `<input type="range">` over each such
/// part (a slider's thumb, a wheel, a split view's divider) for assistive
/// technology; a browser draws its own arrow over an input, and the engine's
/// style sheet names no cursor for it, so the cursor the part asked for, which
/// the engine sets on the page under the input, never shows. One rule, added
/// to the page once, has those inputs take the cursor of what is under them.
/// Elsewhere there is no page and nothing to add. Inside ui_core; not
/// exported.
library;

import 'package:flutter/foundation.dart';

import 'range_cursor_none.dart'
    if (dart.library.js_interop) 'range_cursor_page.dart'
    as page;

/// The rule, asked for by each part that says increase and decrease.
abstract final class RawRangeCursor {
  /// Whether the app runs in a browser; a test sets it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  /// Adds the rule to the page; a test swaps it.
  @visibleForTesting
  static void Function() add = page.addRangeCursorRule;

  static bool _asked = false;

  /// Adds the rule the first time a part asks; nothing after that, and
  /// nothing off the web.
  static void ensure() {
    if (_asked || !onWeb) return;
    _asked = true;
    add();
  }

  /// Forgets that a part asked, for a test.
  @visibleForTesting
  static void reset() => _asked = false;
}
