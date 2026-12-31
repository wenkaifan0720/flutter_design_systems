/// Turns off the browser's own context menu while one of ui_core's is used.
/// Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Keeps the browser's menu off for one context menu.
class RawBrowserMenuHold {
  bool _held = false;

  /// Turns the browser's menu off, or lets it on again.
  void hold(bool on) {
    if (on == _held) return;
    _held = on;
    on ? RawBrowserMenu._take() : RawBrowserMenu._give();
  }

  /// Lets the browser's menu on again.
  void dispose() => hold(false);
}

/// Turns the browser's menu off while at least one [RawBrowserMenuHold] needs
/// it.
abstract final class RawBrowserMenu {
  /// Whether the app runs in a browser. A test can set it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  /// Whether the app runs in a browser.
  static bool get inBrowser => onWeb;

  /// Whether a browser shows its own menu.
  static bool get isShown => onWeb && enabled();

  /// Turns the browser's menu off.
  @visibleForTesting
  static Future<void> Function() disable =
      BrowserContextMenu.disableContextMenu;

  /// Turns the browser's menu on.
  @visibleForTesting
  static Future<void> Function() enable = BrowserContextMenu.enableContextMenu;

  /// Whether the browser's menu is on.
  @visibleForTesting
  static bool Function() enabled = _enabled;

  static bool _enabled() => BrowserContextMenu.enabled;

  static int _holds = 0;

  // Whether the menu is off because of the holds (not the app).
  static bool _ours = false;

  /// How many holds there are.
  @visibleForTesting
  static int get holds => _holds;

  static void _take() {
    if (_holds++ == 0 && onWeb && enabled()) {
      _ours = true;
      disable().ignore();
    }
  }

  static void _give() {
    if (_holds == 0) return;
    if (--_holds == 0 && _ours) {
      _ours = false;
      enable().ignore();
    }
  }
}
