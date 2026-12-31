/// Whether the caret of a text field fades as it blinks. Inside ui_core; not
/// exported.
library;

import 'package:flutter/foundation.dart';

/// On iOS the caret fades, except in a browser.
///
/// Flutter draws a frame at every tick of the fade's animation, 60 a second
/// for as long as the field has the focus, also while the caret doesn't
/// change. A browser draws the whole page again in each.
abstract final class RawCaretFade {
  /// Whether the app runs in a browser. A test can set it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  /// Whether an iPhone's caret fades here.
  static bool get iOS => !onWeb;
}
