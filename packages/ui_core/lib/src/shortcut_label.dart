/// Keyboard shortcuts as text, such as "Ctrl+Shift+N" ([rawShortcutLabel]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';

/// Each key of [shortcut] as a text, in the order and with the symbols of the
/// platform: ⌃ ⌥ ⇧ ⌘ on macOS and iOS, "Ctrl", "Shift" and so on elsewhere.
///
/// Set [appleSymbols] to false to get "Command" and so on for a font without
/// these symbols. [platform] is the current one if null. For a single text use
/// [rawShortcutLabel].
///
/// ```dart
/// rawShortcutKeys(
///   context,
///   const SingleActivator(LogicalKeyboardKey.keyN, meta: true, shift: true),
/// )
/// ```
///
/// {@category Controls}
List<String> rawShortcutKeys(
  BuildContext context,
  MenuSerializableShortcut shortcut, {
  TargetPlatform? platform,
  bool appleSymbols = true,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final on = platform ?? defaultTargetPlatform;
  final apple = on == TargetPlatform.macOS || on == TargetPlatform.iOS;
  final symbols = apple && appleSymbols;
  final keys = shortcut.serializeForMenu();
  final character = keys.character;
  final shift = character == null && (keys.shift ?? false);
  final control = keys.control ?? false;
  final alt = keys.alt ?? false;
  final meta = keys.meta ?? false;
  return [
    if (apple) ...[
      if (control) symbols ? '⌃' : words.keyboardKeyControl,
      if (alt) symbols ? '⌥' : words.keyboardKeyOption,
      if (shift) symbols ? '⇧' : words.keyboardKeyShift,
      if (meta) symbols ? '⌘' : words.keyboardKeyMetaMacOs,
    ] else if (on == TargetPlatform.linux) ...[
      // As GNOME writes them.
      if (shift) words.keyboardKeyShift,
      if (control) words.keyboardKeyControl,
      if (alt) words.keyboardKeyAlt,
      if (meta) words.keyboardKeyMeta,
    ] else ...[
      // As Microsoft does.
      if (meta)
        on == TargetPlatform.windows
            ? words.keyboardKeyMetaWindows
            : words.keyboardKeyMeta,
      if (control) words.keyboardKeyControl,
      if (alt) words.keyboardKeyAlt,
      if (shift) words.keyboardKeyShift,
    ],
    if (character != null)
      character
    else if (keys.trigger case final trigger?)
      _keyLabel(trigger, words, enterSymbol: !apple || symbols),
  ];
}

/// The [shortcut] as one text, such as "⌃ ⇧ N" on macOS and iOS or
/// "Ctrl+Shift+N" elsewhere.
///
/// ```dart
/// rawShortcutLabel(
///   context,
///   const SingleActivator(LogicalKeyboardKey.keyS, control: true),
/// )
/// ```
///
/// {@category Controls}
String rawShortcutLabel(
  BuildContext context,
  MenuSerializableShortcut shortcut, {
  TargetPlatform? platform,
  bool appleSymbols = true,
}) {
  final on = platform ?? defaultTargetPlatform;
  final symbols =
      appleSymbols && (on == TargetPlatform.macOS || on == TargetPlatform.iOS);
  return rawShortcutKeys(
    context,
    shortcut,
    platform: on,
    appleSymbols: appleSymbols,
  ).join(symbols ? ' ' : '+');
}

String _keyLabel(
  LogicalKeyboardKey key,
  RawWidgetsLocalizations words, {
  required bool enterSymbol,
}) {
  if (key == LogicalKeyboardKey.arrowLeft) return '←';
  if (key == LogicalKeyboardKey.arrowRight) return '→';
  if (key == LogicalKeyboardKey.arrowUp) return '↑';
  if (key == LogicalKeyboardKey.arrowDown) return '↓';
  if (key == LogicalKeyboardKey.enter) {
    return enterSymbol ? '↵' : words.keyboardKeyEnter;
  }
  final named = switch (key) {
    LogicalKeyboardKey.tab => words.keyboardKeyTab,
    LogicalKeyboardKey.escape => words.keyboardKeyEscape,
    LogicalKeyboardKey.space => words.keyboardKeySpace,
    LogicalKeyboardKey.delete => words.keyboardKeyDelete,
    LogicalKeyboardKey.backspace => words.keyboardKeyBackspace,
    LogicalKeyboardKey.home => words.keyboardKeyHome,
    LogicalKeyboardKey.end => words.keyboardKeyEnd,
    LogicalKeyboardKey.pageUp => words.keyboardKeyPageUp,
    LogicalKeyboardKey.pageDown => words.keyboardKeyPageDown,
    LogicalKeyboardKey.insert => words.keyboardKeyInsert,
    _ => null,
  };
  if (named != null) return named;
  // A key that types a character (a letter, a digit, a mark): the
  // character, in capitals.
  if (key.keyId & LogicalKeyboardKey.planeMask == 0) {
    return String.fromCharCode(key.keyId & LogicalKeyboardKey.valueMask)
        .toUpperCase();
  }
  return key.keyLabel;
}
