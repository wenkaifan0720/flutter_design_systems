/// Keeps the web views of a page from taking the pointer during a drag. A browser
/// gives the moves over an iframe to that, and not to the app. Not exported.
library;

import 'package:flutter/foundation.dart';

import 'web_views_none.dart'
    if (dart.library.js_interop) 'web_views_page.dart'
    as page;

/// Whether the web views and other elements that the app shows from the page hear
/// the pointer.
abstract final class WebViews {
  /// Sets it on the page. A test can replace it.
  @visibleForTesting
  static void Function({required bool hear}) setHear = page.setWebViewsHear;

  static int _drags = 0;

  /// A drag starts: they hear nothing until as many have ended.
  static void hold() {
    if (_drags++ == 0) setHear(hear: false);
  }

  /// A drag has ended.
  static void release() {
    assert(_drags > 0, 'release comes after hold');
    if (--_drags == 0) setHear(hear: true);
  }
}
