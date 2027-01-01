/// Typing in a menu or a list to go to a row.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pressable.dart' show RawButton;

/// Lets the user type in a menu or a list of your own to go to a row.
///
/// A letter gives the focus to the next row in [child] that starts with it, and
/// letters typed quickly spell the start of a row. A row starts with the
/// `semanticLabel` of its [RawButton], or with the first text in it. The
/// letters of a text field in [child] stay in the field.
///
/// A `RawPopover` with `arrowKeyNavigation` and a `RawSelect` do this by
/// themselves.
///
/// ```dart
/// RawTypeToFind(
///   child: Column(
///     children: [
///       for (final city in ['Lima', 'Lisbon', 'Oslo'])
///         RawButton(
///           onPressed: () {},
///           semanticLabel: city,
///           builder: (context, states, _) => Text(city),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawTypeToFind extends StatefulWidget {
  /// Finds the rows of [child] by their first letters.
  const RawTypeToFind({
    super.key,
    this.enabled = true,
    this.inMenu = false,
    this.labelOf,
    required this.child,
  });

  /// Whether a letter goes to a row.
  final bool enabled;

  /// {@macro ui_core.RawTypedLetters.inMenu}
  final bool inMenu;

  /// The text by which the row with this focus node is found, null for a row
  /// that isn't. When this is null, the row's own text is used.
  final String? Function(FocusNode row)? labelOf;

  /// The menu or the list.
  final Widget child;

  @override
  State<RawTypeToFind> createState() => _RawTypeToFindState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('inMenu', value: inMenu, ifTrue: 'in a menu'))
      ..add(
        ObjectFlagProperty<String? Function(FocusNode row)?>.has(
          'labelOf',
          labelOf,
        ),
      );
  }
}

class _RawTypeToFindState extends State<RawTypeToFind> {
  late RawTypedLetters _letters = RawTypedLetters(inMenu: widget.inMenu);

  @override
  void didUpdateWidget(RawTypeToFind old) {
    super.didUpdateWidget(old);
    if (widget.inMenu == old.inMenu) return;
    _letters.dispose();
    _letters = RawTypedLetters(inMenu: widget.inMenu);
  }

  @override
  void dispose() {
    _letters.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final letter = widget.enabled ? RawTypedLetters.letterOf(event) : null;
    if (letter == null) return KeyEventResult.ignored;
    final focused = FocusManager.instance.primaryFocus;
    if (focused?.context?.findAncestorStateOfType<EditableTextState>() !=
        null) {
      return KeyEventResult.ignored;
    }
    final rows = ReadingOrderTraversalPolicy()
        .sortDescendants(node.traversalDescendants, node)
        .toList();
    final to = _letters.next(letter, [
      for (final row in rows)
        widget.labelOf == null ? _textOf(row, node) : widget.labelOf!(row),
    ], focused == null ? -1 : rows.indexOf(focused));
    if (to != null) _go(rows[to]);
    return KeyEventResult.handled;
  }

  // The button's label, or the first text in it that a screen reader reads.
  static String? _textOf(FocusNode row, FocusNode within) {
    final context = row.context;
    if (context == null) return null;
    String? text;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is RawButton) text = widget.semanticLabel;
      return widget is! RawButton && element != within.context;
    });
    if (text != null) return text;
    void find(Element element) {
      if (text != null) return;
      switch (element.widget) {
        case Icon() || ExcludeSemantics(excluding: true):
          return;
        case Semantics(:final properties) when properties.label != null:
          text = properties.label;
          return;
      }
      if (element.widget case RichText(text: final span)) {
        final found = span.toPlainText(includePlaceholders: false).trim();
        if (found.isNotEmpty) text = found;
        return;
      }
      element.visitChildren(find);
    }

    context.visitChildElements(find);
    return text;
  }

  // The focus goes to [row], which comes wholly into view.
  static void _go(FocusNode row) {
    row.requestFocus();
    final context = row.context;
    if (context == null) return;
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(context, alignmentPolicy: policy).ignore();
    }
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: _key,
    child: widget.child,
  );
}

/// Finds the row that a user types the first letters of.
///
/// A letter goes to the next row that starts with it, round past the end, so
/// the same letter again goes on to the one after. Letters typed quickly, one
/// after the other, spell the start of a row.
///
/// [RawTypeToFind] does this for the rows in a widget; use this class where the
/// rows are only a list of labels.
///
/// {@category Overlays & routes}
class RawTypedLetters {
  /// Finds rows by what is typed from now on.
  RawTypedLetters({this.inMenu = false});

  /// {@template ui_core.RawTypedLetters.inMenu}
  /// Whether the rows are a menu's.
  ///
  /// On a Mac a letter goes to the first row of a menu that starts with it,
  /// each time; in a list, and elsewhere, the same letter again goes on to the
  /// next.
  /// {@endtemplate}
  final bool inMenu;

  static const Duration _run = Duration(milliseconds: 700);

  static bool get _onMac => defaultTargetPlatform == TargetPlatform.macOS;

  String _typed = '';
  Timer? _pause;

  /// The letter that a key types, in lower case. Null for a key that types
  /// none, for the space, which presses a row, and while Ctrl, Alt or Cmd is
  /// held.
  static String? letterOf(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return null;
    final letter = event.character;
    if (letter == null ||
        letter.trim().isEmpty ||
        letter.codeUnitAt(0) < 0x20 ||
        letter.codeUnitAt(0) == 0x7F) {
      return null;
    }
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) {
      return null;
    }
    return letter.toLowerCase();
  }

  /// The row that [letter] goes to; null when no row starts with what was
  /// typed.
  ///
  /// [labels] are the texts of the rows, with null for a row that can't be
  /// chosen. [from] is the row that has the focus, or -1.
  int? next(String letter, List<String?> labels, int from) {
    _typed += letter;
    _pause?.cancel();
    _pause = Timer(_run, () => _typed = '');
    var to = _find(_typed, labels, from);
    // Letters that spell nothing start over from this one. On a Mac the same one
    // typed quickly stays where it is, in its lists (AppKit's, macOS 27.3) as in
    // its menus.
    if (to == null && _typed != letter && !(_onMac && _same(_typed))) {
      _typed = letter;
      to = _find(letter, labels, from);
    }
    return to;
  }

  int? _find(String typed, List<String?> labels, int from) {
    final first = typed.characters.first;
    final query = !_onMac && _same(typed) ? first : typed;
    final start = switch (query == first) {
      _ when from < 0 => 0,
      true => _onMac && inMenu ? 0 : from + 1,
      false => from,
    };
    for (var k = 0; k < labels.length; k++) {
      final i = (start + k) % labels.length;
      if (labels[i]?.toLowerCase().startsWith(query) ?? false) return i;
    }
    return null;
  }

  static bool _same(String typed) =>
      typed.characters.every((c) => c == typed.characters.first);

  /// Forgets what was typed, and stops waiting for more.
  void dispose() => _pause?.cancel();
}
