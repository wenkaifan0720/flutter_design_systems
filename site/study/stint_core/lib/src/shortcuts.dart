import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawShortcutLabel;

/// Whether Stint's shortcuts are written with Command, as Material's menus
/// write them: on macOS and iOS. Elsewhere they are written with Ctrl. Both
/// keys work on every platform.
bool get stintCommandKey => switch (defaultTargetPlatform) {
  TargetPlatform.macOS || TargetPlatform.iOS => true,
  _ => false,
};

/// [key] held with the platform's shortcut key, as Material's menus write
/// it: "⌘ S" on macOS and iOS, "Ctrl+S" elsewhere.
String stintShortcut(BuildContext context, LogicalKeyboardKey key) =>
    rawShortcutLabel(
      context,
      SingleActivator(key, meta: stintCommandKey, control: !stintCommandKey),
    );
