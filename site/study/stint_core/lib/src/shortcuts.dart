import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawShortcutLabel;

import 'crew_words.dart';
import 'words.dart';

/// Whether Stint's shortcuts take Command, as on macOS and iOS, and not Ctrl. There
/// Control with a letter belongs to the text fields: Control-K deletes to the end
/// of the line.
bool get stintCommandKey => switch (defaultTargetPlatform) {
  TargetPlatform.macOS || TargetPlatform.iOS => true,
  _ => false,
};

/// [key] held with the platform's shortcut key.
SingleActivator stintKey(LogicalKeyboardKey key) =>
    SingleActivator(key, meta: stintCommandKey, control: !stintCommandKey);

/// [stintKey] as Material's menus write it: "⌘ S" on macOS and iOS, "Ctrl+S"
/// elsewhere.
String stintShortcut(BuildContext context, LogicalKeyboardKey key) =>
    rawShortcutLabel(context, stintKey(key));

/// What the way to search says in a tip: its name and [keys], by default the
/// platform's for it. In Arabic the keys go from left to right still, "⌘ K" and
/// not "K ⌘".
String stintSearchTip(
  BuildContext context,
  StintWords words, {
  String? keys,
  String? between,
}) => [
  words.searchOrAsk,
  between ?? words.dot,
  if (words.arabic) '\u200e',
  keys ?? stintShortcut(context, LogicalKeyboardKey.keyK),
].join();
