/// Text that is set apart while it is typed, such as an amount or a card number.
/// Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// What counts in a text, and how it is written in the field.
abstract class TypedText {
  /// For subclasses.
  const TypedText();

  /// What counts in [text], a text that [show] wrote, and the place in [text] of
  /// each of its characters.
  (String kept, List<int> places) take(String text);

  /// Puts [typed] in the place of the characters from [start] to [end] of [kept].
  /// Returns what counts then and how much of it is before the caret, or null if
  /// [typed] can't be taken.
  (String kept, int caret)? put(String kept, int start, int end, String typed);

  /// Writes [kept] as the field shows it.
  String show(String kept);

  /// Whether [text], which [show] wrote, could be read in another way.
  bool isOpen(String text) => false;
}

/// Writes the text as [format] says at every key. The caret stays behind the
/// character it was behind, and a deleted mark takes the character beside it with
/// it.
class TypedTextFormatter extends TextInputFormatter {
  /// Writes as [format], and calls [onRefused] when a text that was pasted or
  /// filled in can't be read.
  TypedTextFormatter(this.format, {this.onRefused});

  /// How the text is written.
  TypedText format;

  /// Called when a text of more than a character wasn't taken.
  VoidCallback? onRefused;

  // The text before an input method began to compose: until it is done nothing
  // is written anew.
  TextEditingValue? _before;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Undo and redo give back a text from here, and it has to stay as it is.
    // No keyboard sends a caret with a direction.
    if (newValue.selection.isDirectional && newValue.selection.isCollapsed) {
      _before = null;
      return newValue;
    }
    if (!newValue.composing.isCollapsed) {
      _before ??= oldValue;
      return newValue;
    }
    final before = _before ?? oldValue;
    _before = null;
    if (before.text == newValue.text) return newValue;
    final (:start, :end, :typed) = _difference(before, newValue);
    final (kept, places) = format.take(before.text);
    int count(int at) => places.where((place) => place < at).length;
    var from = count(start), to = count(end);
    if (typed.isEmpty && from == to) {
      if (before.selection.isValid && !before.selection.isCollapsed) {
        return _at(before.text, places, from);
      }
      // A mark alone: Backspace was meant for the character before it, Delete
      // for the one after.
      if (newValue.selection.extentOffset < before.selection.extentOffset) {
        from = math.max(from - 1, 0);
      } else {
        to = math.min(to + 1, kept.length);
      }
    }
    final result = format.put(kept, from, to, typed);
    if (result == null) {
      if (typed.characters.length > 1) onRefused?.call();
      return before;
    }
    final text = format.show(result.$1);
    if (text == newValue.text && !format.isOpen(text)) return newValue;
    return _at(text, format.take(text).$2, result.$2);
  }

  // [text] with the caret behind the first [caret] characters that count.
  TextEditingValue _at(String text, List<int> places, int caret) {
    final at = caret == 0
        ? 0
        : caret > places.length
        ? text.length
        : places[caret - 1] + 1;
    return TextEditingValue(
      text: text,
      selection: TextSelection(
        baseOffset: at,
        extentOffset: at,
        isDirectional: true,
      ),
    );
  }

  // What was typed in the place of what, going by where the caret is now.
  ({int start, int end, String typed}) _difference(
    TextEditingValue before,
    TextEditingValue now,
  ) {
    final was = before.text, text = now.text;
    final caret = now.selection.isValid
        ? now.selection.extentOffset.clamp(0, text.length)
        : text.length;
    // What is behind the caret is as it was.
    var behind = 0;
    while (behind < text.length - caret &&
        behind < was.length &&
        text[text.length - 1 - behind] == was[was.length - 1 - behind]) {
      behind++;
    }
    var ahead = 0;
    final most = math.min(was.length, text.length) - behind;
    while (ahead < most && ahead < caret && text[ahead] == was[ahead]) {
      ahead++;
    }
    return (
      start: ahead,
      end: was.length - behind,
      typed: text.substring(ahead, text.length - behind),
    );
  }
}
