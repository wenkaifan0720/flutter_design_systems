/// Command-Period, which closes what is open as Escape does on Apple's systems.
/// Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _escape = SingleActivator(LogicalKeyboardKey.escape);
const _period = SingleActivator(LogicalKeyboardKey.period, meta: true);

/// Command-Period as a [DismissIntent] on macOS and iOS, and nothing
/// elsewhere. Put it beside what closes at Escape.
Map<ShortcutActivator, Intent> get commandPeriod =>
    switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.iOS => const {_period: DismissIntent()},
      _ => const {},
    };

/// Whether [event] presses Escape alone, or [commandPeriod].
bool pressesCancel(KeyEvent event) {
  final keyboard = HardwareKeyboard.instance;
  return event is KeyDownEvent &&
      [
        _escape,
        ...commandPeriod.keys,
      ].any((key) => key.accepts(event, keyboard));
}
