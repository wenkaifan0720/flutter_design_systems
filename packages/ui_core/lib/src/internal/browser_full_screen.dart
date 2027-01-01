/// Hears that a browser has left its own full screen. Escape does that there, and
/// the app gets no key. Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';

import 'browser_full_screen_none.dart'
    if (dart.library.js_interop) 'browser_full_screen_page.dart'
    as page;

/// The full screen of a browser, which an app asks it for.
abstract final class BrowserFullScreen {
  /// Calls the function each time the browser has left it, until what this
  /// returns is called. A test replaces it.
  static VoidCallback Function(VoidCallback onLeft) hear =
      page.hearFullScreenLeft;
}
