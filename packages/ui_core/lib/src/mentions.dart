/// Mentions of people, files and commands in a text field: "@" or "/" opens a
/// list to select from.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'combobox.dart';
import 'internal/announce.dart';
import 'internal/mentions_scope.dart';
import 'internal/option_list.dart';
import 'motion.dart';
import 'open_request.dart';
import 'text_field.dart' show RawTextField;

/// A mention in a text, such as "@Ada Lovelace".
///
/// {@category Forms & fields}
@immutable
class RawMention {
  /// The mention [text], which begins at [start].
  const RawMention({
    required this.start,
    required this.text,
    this.value,
    this.sign,
  });

  /// Where it begins in the text.
  final int start;

  /// The text of the mention, such as "@Ada Lovelace".
  final String text;

  /// What it stands for in your app ([RawMentionOption.value]).
  final Object? value;

  /// The sign that opened its list ([RawMentionTrigger.sign]).
  final String? sign;

  /// Where it ends in the text.
  int get end => start + text.length;

  RawMention _movedBy(int by) =>
      RawMention(start: start + by, text: text, value: value, sign: sign);

  @override
  bool operator ==(Object other) =>
      other is RawMention &&
      other.start == start &&
      other.text == text &&
      other.value == value &&
      other.sign == sign;

  @override
  int get hashCode => Object.hash(start, text, value, sign);

  @override
  String toString() => 'RawMention($start–$end, $text)';
}

/// Holds the text of a field and the mentions in it.
///
/// A mention stays whole: the cursor moves past it in one step, and Backspace
/// removes all of it.
///
/// ```dart
/// final comment = RawMentionsController();
/// List<Object?> people() => [for (final m in comment.mentions) m.value];
/// ```
///
/// {@category Forms & fields}
class RawMentionsController extends TextEditingController {
  /// A controller with [text] and the [mentions] in it, such as for a comment
  /// that is edited. Each must be in the text at its [RawMention.start], letter
  /// by letter.
  RawMentionsController({super.text, Iterable<RawMention> mentions = const []})
    : _mentions = [...mentions]..sort((a, b) => a.start.compareTo(b.start)) {
    assert(
      _mentions.every(_stands),
      'Each mention stands in the text at its start, letter for letter.',
    );
  }

  List<RawMention> _mentions;

  // The pieces of the texts before this one: an undone edit has them again.
  // ignore: prefer_collection_literals, the order they came in counts
  final LinkedHashMap<String, List<RawMention>> _past = LinkedHashMap();

  _RawMentionsState? _host;

  // The piece being typed for the person: chosen from the list.
  RawMention? _chosen;

  /// The mentions in the text, in order.
  List<RawMention> get mentions => UnmodifiableListView(_mentions);

  bool _stands(RawMention mention) =>
      mention.start >= 0 && text.startsWith(mention.text, mention.start);

  /// Types [sign] at the cursor and opens its list, for a button beside the
  /// field. The field takes the focus.
  void startMention(String sign) {
    final host = _host;
    if (host == null) {
      value = _withSign(value, sign);
    } else {
      host._start(this, sign);
    }
  }

  static TextEditingValue _withSign(TextEditingValue value, String sign) {
    final at = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final before = value.text.substring(0, at.start);
    final typed = before.isEmpty || before.trimRight() != before
        ? sign
        : ' $sign';
    return TextEditingValue(
      text: before + typed + value.text.substring(at.end),
      selection: TextSelection.collapsed(offset: at.start + typed.length),
    );
  }

  @override
  set value(TextEditingValue next) {
    final old = value;
    var pieces = _mentions;
    var to = next;
    if (next.text != old.text) {
      final edit = _Edit.between(old, next);
      if (pieces.isNotEmpty) {
        _past.remove(old.text);
        _past[old.text] = pieces;
        if (_past.length > 100) _past.remove(_past.keys.first);
      }
      var (start, end) = (edit.start, edit.end);
      if (edit.inserted == 0) {
        // What takes a part of a piece takes the piece.
        for (final piece in pieces) {
          if (piece.start < edit.end && piece.end > edit.start) {
            start = math.min(start, piece.start);
            end = math.max(end, piece.end);
          }
        }
        if (start != edit.start || end != edit.end) {
          to = TextEditingValue(
            text: old.text.replaceRange(start, end, ''),
            selection: TextSelection.collapsed(offset: start),
          );
        }
      }
      final by = to.text.length - old.text.length;
      pieces = [
        for (final piece in pieces)
          if (piece.end <= start)
            piece
          else if (piece.start >= end)
            piece._movedBy(by),
      ];
      final before = _past[to.text];
      if (before != null && before.length > pieces.length) pieces = before;
      final chosen = _chosen;
      if (chosen != null && to.text.startsWith(chosen.text, chosen.start)) {
        pieces = [
          for (final piece in pieces)
            if (piece.end <= chosen.start || piece.start >= chosen.end) piece,
          chosen,
        ]..sort((a, b) => a.start.compareTo(b.start));
      }
    }
    to = to.copyWith(
      selection: _wholePieces(
        to.selection,
        pieces,
        next.text == old.text ? old.selection : null,
      ),
    );
    final only = to == old && !listEquals(pieces, _mentions);
    _mentions = pieces;
    super.value = to;
    if (only) notifyListeners();
  }

  // Puts [option]'s piece in place of the text from [start] to [end], with a
  // space after it.
  TextEditingValue _withPiece(int start, int end, String piece) {
    final after = text.substring(end);
    final gap = after.startsWith(RegExp(r'\s')) ? '' : ' ';
    return TextEditingValue(
      text: text.substring(0, start) + piece + gap + after,
      selection: TextSelection.collapsed(offset: start + piece.length + 1),
    );
  }

  // The caret beside a piece, never in it, and a selection's ends likewise.
  static TextSelection _wholePieces(
    TextSelection to,
    List<RawMention> pieces,
    TextSelection? from,
  ) {
    if (!to.isValid || pieces.isEmpty) return to;
    RawMention? round(int offset) {
      for (final piece in pieces) {
        if (piece.start < offset && offset < piece.end) return piece;
      }
      return null;
    }

    final base = round(to.baseOffset);
    final extent = round(to.extentOffset);
    if (base == null && extent == null) return to;
    var old = from != null && from.isValid ? from.extentOffset : null;
    if (to.isCollapsed) {
      final piece = base!;
      final nearer = to.extentOffset - piece.start < piece.end - to.extentOffset
          ? piece.start
          : piece.end;
      // An arrow key steps over it; a press goes to its nearer end.
      final offset = old == piece.start
          ? piece.end
          : old == piece.end
          ? piece.start
          : nearer;
      return TextSelection.collapsed(offset: offset);
    }
    final forward = to.baseOffset < to.extentOffset;
    var baseOffset = to.baseOffset;
    var extentOffset = to.extentOffset;
    if (base != null) baseOffset = forward ? base.start : base.end;
    // Another selection, not the old one with its end moved.
    if (from?.baseOffset != baseOffset) old = null;
    if (extent != null) {
      // Growing or shrinking, whichever way the end moves.
      final onwards = old == null || old == to.extentOffset || base == extent
          ? forward
          : to.extentOffset > old;
      extentOffset = onwards ? extent.end : extent.start;
    }
    return to.copyWith(baseOffset: baseOffset, extentOffset: extentOffset);
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final scope = MentionsScope.read(context);
    if (_mentions.isEmpty || scope == null) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final composing =
        withComposing &&
            value.isComposingRangeValid &&
            !value.composing.isCollapsed
        ? value.composing
        : TextRange.empty;
    final cuts = SplayTreeSet<int>.of([
      0,
      text.length,
      if (composing.isValid) ...[composing.start, composing.end],
      for (final piece in _mentions) ...[piece.start, piece.end],
    ]).toList();
    return TextSpan(
      style: style,
      children: [
        for (var i = 0; i + 1 < cuts.length; i++)
          TextSpan(
            text: text.substring(cuts[i], cuts[i + 1]),
            style: _styleAt(cuts[i], composing, scope),
          ),
      ],
    );
  }

  TextStyle? _styleAt(int offset, TextRange composing, MentionsScope scope) {
    TextStyle? style;
    for (final piece in _mentions) {
      if (piece.start <= offset && offset < piece.end) {
        style = scope.styleOf(piece);
      }
    }
    if (composing.isValid &&
        composing.start <= offset &&
        offset < composing.end) {
      style = (style ?? const TextStyle()).copyWith(
        decoration: TextDecoration.underline,
      );
    }
    return style;
  }
}

// What changed between two texts: [inserted] characters in place of those from
// [start] to [end].
class _Edit {
  const _Edit(this.start, this.end, this.inserted);

  factory _Edit.between(TextEditingValue old, TextEditingValue next) {
    final a = old.text;
    final b = next.text;
    // What was selected gave way to what was typed, though the two may share
    // letters ("@Ada" and a new "@").
    final chosen = old.selection;
    if (chosen.isValid && !chosen.isCollapsed) {
      final kept = a.length - (chosen.end - chosen.start);
      if (b.length >= kept &&
          b.startsWith(a.substring(0, chosen.start)) &&
          b.endsWith(a.substring(chosen.end))) {
        return _Edit(chosen.start, chosen.end, b.length - kept);
      }
    }
    // The text after the caret is the old one's: of equal letters in a row,
    // the one at the caret came or went.
    final caret = next.selection.isValid ? next.selection.end : b.length;
    var after = b.length - caret;
    if (after > a.length || !a.endsWith(b.substring(caret))) {
      after = 0;
      while (after < a.length &&
          after < b.length &&
          a.codeUnitAt(a.length - 1 - after) ==
              b.codeUnitAt(b.length - 1 - after)) {
        after++;
      }
    }
    final most = math.min(a.length, b.length) - after;
    var before = 0;
    while (before < most && a.codeUnitAt(before) == b.codeUnitAt(before)) {
      before++;
    }
    return _Edit(before, a.length - after, b.length - after - before);
  }

  final int start;
  final int end;
  final int inserted;
}

/// An item in the list of mentions.
///
/// ```dart
/// RawMentionOption('@Ada Lovelace', title: 'Ada Lovelace', value: 7)
/// ```
///
/// {@category Forms & fields}
@immutable
class RawMentionOption {
  /// An item that puts the mention [text] into the field. [value] is what it
  /// stands for in your app.
  const RawMentionOption(
    String this.text, {
    this._title,
    this.subtitle,
    this.leading,
    this.value,
  }) : options = const [],
       search = null,
       onSelected = null;

  /// An item with the name [title] that opens another list, of [options] or of
  /// what [search] finds.
  const RawMentionOption.list(
    String title, {
    this.options = const [],
    this.search,
    this.subtitle,
    this.leading,
  }) : _title = title,
       text = null,
       value = null,
       onSelected = null;

  /// An item with the name [title] that calls [onSelected] and removes the
  /// sign, such as "Attach a file".
  const RawMentionOption.action(
    String title, {
    required VoidCallback this.onSelected,
    this.subtitle,
    this.leading,
  }) : _title = title,
       text = null,
       value = null,
       options = const [],
       search = null;

  final String? _title;

  /// The text of the mention; null for an item that doesn't add one.
  final String? text;

  /// The name in the list, which typing searches.
  String get title => _title ?? text!;

  /// A second line below the name; null for none.
  final String? subtitle;

  /// Shown before the name, such as an avatar; null for none.
  final Widget? leading;

  /// What the mention stands for in your app ([RawMention.value]).
  final Object? value;

  /// The items of the list that it opens.
  final List<RawMentionOption> options;

  /// Finds the items of the list that it opens; null uses [options].
  final RawOptionSearch<RawMentionOption>? search;

  /// Called when it is selected; null for an item that adds a mention or opens
  /// a list.
  final VoidCallback? onSelected;

  /// Whether it opens another list, for an arrow at its end.
  bool get isList => text == null && onSelected == null;

  // The same line in a list the app made anew: the highlight stays on it.
  @override
  bool operator ==(Object other) =>
      other is RawMentionOption &&
      other.title == title &&
      other.text == text &&
      other.subtitle == subtitle &&
      other.value == value &&
      other.isList == isList;

  @override
  int get hashCode => Object.hash(title, text, subtitle, value, isList);

  @override
  String toString() => 'RawMentionOption($title)';
}

/// A sign that opens a list when it is typed at the start of a word, such as
/// "@" for people.
///
/// ```dart
/// RawMentionTrigger('@', label: 'People', search: (words) async => const [])
/// ```
///
/// {@category Forms & fields}
@immutable
class RawMentionTrigger {
  /// The [sign] that opens a list of [options], or of what [search] finds.
  const RawMentionTrigger(
    this.sign, {
    this.label,
    this.options = const [],
    this.search,
    this.debounceDuration,
  }) : assert(sign != '', 'A trigger needs a sign');

  /// The sign. The full-width one of a Japanese or Chinese keyboard works too.
  final String sign;

  /// The name of the list, such as "People"; null for none.
  final String? label;

  /// The items, when there is no [search]. Typing keeps those with a word that
  /// begins with the text.
  final List<RawMentionOption> options;

  /// Finds the items for the text after the sign; null uses [options].
  final RawOptionSearch<RawMentionOption>? search;

  /// How long the user must stop typing before the search runs; null searches
  /// at every change.
  final Duration? debounceDuration;
}

/// Builds an item for its [states]: focused when it is highlighted, hovered or
/// pressed.
///
/// {@category Forms & fields}
typedef RawMentionOptionBuilder = Widget Function(
  BuildContext context,
  RawMentionOption option,
  Set<WidgetState> states,
);

/// A text editor that isn't a [RawTextField], such as one for formatted text
/// ([RawMentions.editor]).
///
/// It draws its mentions itself and keeps each whole. To open a list from a
/// button, type the sign into the editor.
///
/// ```dart
/// RawMentionsEditor(
///   changes: note,
///   focusNode: focusNode,
///   value: () => note.value,
///   rectOf: rectOf,
///   replace: replace,
/// )
/// ```
///
/// {@category Forms & fields}
@immutable
class RawMentionsEditor {
  /// An editor with the focus node [focusNode].
  const RawMentionsEditor({
    required this.changes,
    required this.focusNode,
    required this.value,
    required this.rectOf,
    required this.replace,
  });

  /// Notifies when the text or the cursor changes.
  final Listenable changes;

  /// The focus node of the editor. While it has the focus, an open list gets the
  /// arrow keys, Enter, Tab and Escape before the editor.
  final FocusNode focusNode;

  /// The text without its formats, and the cursor. While an input method composes
  /// some of it ([TextEditingValue.composing]), Enter is the input method's first.
  final ValueGetter<TextEditingValue> value;

  /// Where a part of the text is, in global coordinates; null before it is laid
  /// out.
  final Rect? Function(TextRange range) rectOf;

  /// Puts a mention in place of a part of the text, or nothing if it is null.
  /// The cursor must be behind it afterwards.
  final void Function(TextRange range, RawMention? mention) replace;
}

/// Lets the user mention people or run commands in the text field in [child].
///
/// Typing a sign of [triggers], such as "@", opens a list at the cursor, and
/// typing on filters it. The selected item becomes one mention in the text
/// ([RawMentionsController.mentions]).
///
/// The field must be built on [RawTextField] and have a
/// [RawMentionsController]. Any other text editor is an [editor].
///
/// ```dart
/// RawMentions(
///   triggers: const [
///     RawMentionTrigger('@', options: [RawMentionOption('@Ada', value: 7)]),
///   ],
///   optionBuilder: (context, option, states) => Text(option.title),
///   child: RawTextField(controller: comment),
/// )
/// ```
///
/// {@category Forms & fields}
class RawMentions extends StatefulWidget {
  /// Mentions for [triggers] in the text field in [child].
  const RawMentions({
    super.key,
    required this.triggers,
    this.editor,
    required this.optionBuilder,
    this.surfaceBuilder,
    this.headerBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.pieceStyle,
    this.pieceDecoration,
    this.piecePadding = const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
    this.highlightFollowsPointer = false,
    this.focusedByKeysOnly = false,
    this.maxHeight = 300,
    this.optionsPadding = EdgeInsets.zero,
    this.gap = 6,
    this.motion,
    this.closeMotion,
    required this.child,
  }) : assert(maxHeight > 0);

  /// The signs with their lists.
  final List<RawMentionTrigger> triggers;

  /// The text editor in [child]; null for a [RawTextField].
  final RawMentionsEditor? editor;

  /// Builds an item of the list.
  final RawMentionOptionBuilder optionBuilder;

  /// Builds the surface of the list and gives it its width; null shows the list
  /// without one. To point at the sign, use [placeOf].
  final RawOptionsSurfaceBuilder? surfaceBuilder;

  /// Builds the heading of the list; null for none.
  final Widget Function(BuildContext context, String label)? headerBuilder;

  /// Builds what shows while a search runs; null keeps the last items until the
  /// new ones come.
  final WidgetBuilder? loadingBuilder;

  /// Builds what shows when a search fails, with a way to try again. Null
  /// closes the list and reports the error to Flutter.
  final RawSearchErrorBuilder? errorBuilder;

  /// The text style of a mention, added to the style of the field; null for
  /// none. An [editor] draws its own.
  final TextStyle Function(RawMention mention)? pieceStyle;

  /// The decoration behind a mention; null for none. An [editor] draws its own.
  final Decoration Function(RawMention mention)? pieceDecoration;

  /// The space between a mention and the edge of its [pieceDecoration]. It gets
  /// less between two mentions side by side.
  final EdgeInsets piecePadding;

  /// Whether the pointer moves the highlight.
  final bool highlightFollowsPointer;

  /// Whether only the arrow keys give an item [WidgetState.focused], as with
  /// [RawCombobox.focusedByKeysOnly].
  final bool focusedByKeysOnly;

  /// The largest height of the list, which then scrolls.
  final double maxHeight;

  /// The space round the items, which scrolls with them, such as for a focus
  /// ring. It is part of [maxHeight].
  final EdgeInsetsGeometry optionsPadding;

  /// The space between the line of text and the list.
  final double gap;

  /// How the list opens and closes; null shows and hides it at once.
  ///
  /// [surfaceBuilder] draws the movement, with [RawPopoverInfo.animation] of
  /// [placeOf]. What still shows of a list that closes takes no press and no
  /// key.
  final RawMotion? motion;

  /// How the list closes; null uses [motion].
  final RawMotion? closeMotion;

  /// Holds the text field or the [editor].
  final Widget child;

  /// Where the list round [context] is, and where the sign is
  /// ([RawPopoverInfo.anchorRect]). Null outside a list.
  static RawPopoverInfo? placeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ListPlace>()?.info;

  @override
  State<RawMentions> createState() => _RawMentionsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(ObjectFlagProperty.has('editor', editor))
      ..add(ObjectFlagProperty.has('optionBuilder', optionBuilder))
      ..add(ObjectFlagProperty.has('surfaceBuilder', surfaceBuilder))
      ..add(ObjectFlagProperty.has('headerBuilder', headerBuilder))
      ..add(ObjectFlagProperty.has('loadingBuilder', loadingBuilder))
      ..add(ObjectFlagProperty.has('errorBuilder', errorBuilder))
      ..add(ObjectFlagProperty.has('pieceStyle', pieceStyle))
      ..add(ObjectFlagProperty.has('pieceDecoration', pieceDecoration))
      ..add(DiagnosticsProperty<EdgeInsets>('piecePadding', piecePadding))
      ..add(
        FlagProperty(
          'highlightFollowsPointer',
          value: highlightFollowsPointer,
          ifTrue: 'highlightFollowsPointer',
        ),
      )
      ..add(
        FlagProperty(
          'focusedByKeysOnly',
          value: focusedByKeysOnly,
          ifTrue: 'focusedByKeysOnly',
        ),
      )
      ..add(DoubleProperty('maxHeight', maxHeight, defaultValue: 300))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'optionsPadding',
          optionsPadding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: 6))
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'closeMotion',
          closeMotion,
          defaultValue: null,
        ),
      );
  }
}

class _ListPlace extends InheritedWidget {
  const _ListPlace({required this.info, required super.child});

  final RawPopoverInfo info;

  @override
  bool updateShouldNotify(_ListPlace oldWidget) => info != oldWidget.info;
}

// The word at the caret that starts with a sign: from [start], its letters
// after the sign being [query].
typedef _Word = ({RawMentionTrigger trigger, int start, int end, String query});

class _RawMentionsState extends State<RawMentions> implements MentionsHost {
  // What each field had when it was last heard from.
  final Map<MentionsField, (TextEditingController, FocusNode, bool editable)>
  _fields = {};
  final MenuController _popover = MenuController();
  final RawListKeys _keys = RawListKeys();
  RawSearchRun<RawMentionOption>? _run;

  MentionsField? _field;
  _Word? _word;
  // The line whose own list shows, in place of the sign's.
  RawMentionOption? _opened;
  // The word that Escape, Android's back or a press beside the list closed it for.
  int? _closedFor;
  // A press on a field is being given out: it is not one beside the list.
  bool _pressing = false;
  // The list is there to be used: not while it closes.
  bool _stands = false;
  // The list as it was last built, and its name, for the time it closes in.
  Widget? _last;
  String? _name;
  // The lines that match, when there is no search.
  List<RawMentionOption> _matches = const [];
  // The sign's box, in this one's.
  Rect _at = Rect.zero;
  ViewportOffset? _scroll;
  bool _looking = false;
  bool _placing = false;
  bool _following = false;

  @override
  void initState() {
    super.initState();
    _hearEditor(null, widget.editor);
  }

  void _hearEditor(RawMentionsEditor? old, RawMentionsEditor? editor) {
    if (old == null && editor != null) {
      FocusManager.instance.addEarlyKeyEventHandler(_onEditorKey);
    } else if (old != null && editor == null) {
      FocusManager.instance.removeEarlyKeyEventHandler(_onEditorKey);
    }
    if (!identical(old?.changes, editor?.changes)) {
      old?.changes.removeListener(_changed);
      editor?.changes.addListener(_changed);
    }
    if (!identical(old?.focusNode, editor?.focusNode)) {
      old?.focusNode.removeListener(_changed);
      editor?.focusNode.addListener(_changed);
    }
  }

  // The list has the keys first: most editors leave none to what is round them.
  KeyEventResult _onEditorKey(KeyEvent event) =>
      widget.editor!.focusNode.hasFocus
      ? onKeyEvent(event)
      : KeyEventResult.ignored;

  void _onEditorPress(PointerDownEvent event) {
    final node = widget.editor!.focusNode;
    if (node.context != null && node.rect.contains(event.position)) pressed();
  }

  // The text that has the focus, or the one that had it last.
  TextEditingValue? get _value => switch (widget.editor) {
    final editor? => editor.value(),
    null => _field?.controller.value,
  };

  RawMentionsController? _mentionsOf(MentionsField field) =>
      switch (field.controller) {
        final RawMentionsController controller => controller,
        _ => null,
      };

  @override
  void attach(MentionsField field) {
    final heard = _fields[field];
    final editable = field.isEditable;
    if (heard != null) {
      final sameText = identical(heard.$1, field.controller);
      if (!sameText || !identical(heard.$2, field.focusNode)) {
        _forget(field);
      } else {
        if (editable != heard.$3) {
          _fields[field] = (heard.$1, heard.$2, editable);
          _changed();
        }
        return;
      }
      if (!sameText && identical(field, _field)) {
        // The word was the other text's.
        _field = null;
        _closedFor = null;
      }
      _changed();
    }
    _fields[field] = (field.controller, field.focusNode, editable);
    field.controller.addListener(_changed);
    field.focusNode.addListener(_changed);
    final controller = _mentionsOf(field);
    assert(() {
      if (controller != null) return true;
      throw FlutterError.fromParts([
        ErrorSummary(
          'The text field in a mentions widget has no mentions controller.',
        ),
        ErrorDescription(
          'The pieces chosen from its lists are kept in the field\'s controller.',
        ),
        ErrorHint(
          'Give the text field a RawMentionsController as its controller, made '
          'in initState and disposed with the state.',
        ),
      ]);
    }());
    controller?._host = this;
  }

  void _forget(MentionsField field) {
    final (controller, focusNode, _) = _fields.remove(field)!;
    controller.removeListener(_changed);
    focusNode.removeListener(_changed);
    if (controller is RawMentionsController &&
        identical(controller._host, this)) {
      controller._host = null;
    }
  }

  @override
  void detach(MentionsField field) {
    if (!_fields.containsKey(field)) return;
    _forget(field);
    if (identical(field, _field)) _changed();
  }

  @override
  void didUpdateWidget(RawMentions oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (old, editor) = (oldWidget.editor, widget.editor);
    _hearEditor(old, editor);
    if (!identical(old?.focusNode, editor?.focusNode) ||
        !identical(old?.changes, editor?.changes)) {
      // The word was the other text's.
      _word = null;
      _closedFor = null;
      _opened = null;
      _changed();
    }
    // The app may give the signs other lines; a search runs as one types.
    final word = _word;
    if (word == null) return;
    for (final trigger in widget.triggers) {
      if (trigger.sign != word.trigger.sign) continue;
      _word = (
        trigger: trigger,
        start: word.start,
        end: word.end,
        query: word.query,
      );
      if (_opened case final opened?) {
        final i = trigger.options.indexOf(opened);
        if (i >= 0) _opened = trigger.options[i];
      }
    }
    if (_run == null) _find();
    _changed();
  }

  @override
  void dispose() {
    for (final field in [..._fields.keys]) {
      _forget(field);
    }
    _hearEditor(widget.editor, null);
    _hearScroll(null);
    _run?.dispose();
    _keys.dispose();
    super.dispose();
  }

  // After the text field's own listeners and any build under way.
  void _changed() {
    if (_looking) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      _looking = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _looking = false;
        if (mounted) _look();
      });
    } else {
      _look();
    }
  }

  // Finds the word at the caret and shows what its sign finds.
  void _look() {
    final editor = widget.editor;
    MentionsField? field;
    for (final candidate in _fields.keys) {
      if (candidate.focusNode.hasFocus && candidate.isEditable) {
        field = candidate;
      }
    }
    final value = editor == null
        ? field?.controller.value
        : editor.focusNode.hasFocus
        ? editor.value()
        : null;
    final word = value == null ? null : _wordIn(value);
    if (word == null) {
      _closedFor = null;
      _field = null;
      _word = null;
      _opened = null;
      _matches = const [];
      _dropSearch();
      _show();
      return;
    }
    final old = _word;
    final same =
        identical(field, _field) &&
        old != null &&
        old.start == word.start &&
        old.trigger.sign == word.trigger.sign;
    if (!same) {
      _opened = null;
      _dropSearch();
    }
    if (_closedFor != word.start) _closedFor = null;
    _field = field;
    _word = word;
    if (!same || old.query != word.query) _find();
    _show();
  }

  _Word? _wordIn(TextEditingValue value) {
    final caret = value.selection;
    if (!caret.isValid || !caret.isCollapsed) return null;
    final text = _narrow(value.text.substring(0, caret.extentOffset));
    for (var i = text.length - 1; i >= 0; i--) {
      if (_space.hasMatch(text[i])) return null;
      for (final trigger in widget.triggers) {
        if (!text.startsWith(trigger.sign, i)) continue;
        // Nor in an address or a path: "me@home.com", "and/or".
        if (i > 0 && _midWord.hasMatch(text.substring(0, i))) return null;
        return (
          trigger: trigger,
          start: i,
          end: text.length,
          query: value.text.substring(i + trigger.sign.length, text.length),
        );
      }
    }
    return null;
  }

  static final RegExp _space = RegExp(r'\s');

  // Ends in a letter, a digit or a sign of an address, but not in a letter of
  // a script written without spaces.
  static final RegExp _midWord = RegExp(
    r'(?![\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Thai}])'
    r'[\p{L}\p{M}\p{N}_@/.:&=#-]$',
    unicode: true,
  );

  // Full-width signs as the plain ones, place for place.
  static String _narrow(String text) => String.fromCharCodes([
    for (final unit in text.codeUnits)
      unit >= 0xFF01 && unit <= 0xFF5E ? unit - 0xFEE0 : unit,
  ]);

  void _dropSearch() {
    _run?.dispose();
    _run = null;
  }

  void _find() {
    final word = _word!;
    final list = _opened;
    final search = list == null ? word.trigger.search : list.search;
    if (search == null) {
      final query = word.query.toLowerCase();
      _matches = [
        for (final option in list?.options ?? word.trigger.options)
          if (_fits(option.title.toLowerCase(), query)) option,
      ];
      return;
    }
    final run = _run ??= RawSearchRun<RawMentionOption>()..addListener(_show);
    unawaited(
      run.run(
        word.query,
        search,
        debounce: word.trigger.debounceDuration,
        report: widget.errorBuilder == null,
      ),
    );
  }

  static bool _fits(String title, String query) =>
      title.startsWith(query) ||
      title.split(_wordEnd).any((word) => word.startsWith(query));

  static final RegExp _wordEnd = RegExp(r'[\s\-_./()]+');

  // Whether the list shows its search running, its failure, or its lines.
  bool get _loading =>
      (_run?.loading ?? false) && widget.loadingBuilder != null;
  bool get _failed =>
      _run != null &&
      !_run!.loading &&
      _run!.error != null &&
      widget.errorBuilder != null;
  List<RawMentionOption> get _lines => switch (_run) {
    null => _matches,
    final run when run.error != null && !run.loading => const [],
    final run => run.found,
  };

  bool get _wanted =>
      _word != null &&
      _closedFor == null &&
      (_loading || _failed || _lines.isNotEmpty);

  @override
  bool get isOpen => _stands;

  // Opens the list, moves it or closes it, as there is something to show.
  void _show() {
    if (!mounted) return;
    if (!_wanted) {
      _hearScroll(null);
      if (_stands) _popover.close();
    } else {
      _place();
    }
    setState(() {});
  }

  void _hearScroll(ViewportOffset? offset) {
    if (identical(offset, _scroll)) return;
    _scroll?.removeListener(_place);
    _scroll = offset?..addListener(_place);
  }

  // Once the text is laid out: the list stands at the sign.
  void _place() {
    if (_placing) return;
    _placing = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _placing = false;
        if (!mounted || !_wanted) return;
        final at = _signRect();
        if (at == null) return;
        if (at != _at) setState(() => _at = at);
        _hearScroll(_field?.editableText?.renderEditable.offset);
        _follow();
        if (_stands) return;
        _popover.open();
        rawAnnounce(
          context,
          WidgetsLocalizations.of(context).searchResultsFound,
        );
      })
      ..ensureVisualUpdate();
  }

  // The field can also move in a frame that builds nothing here, such as when
  // something above it grows: the open list looks after each.
  void _follow() {
    if (_following) return;
    _following = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _following = false;
      if (!mounted || !_popover.isOpen) return;
      final at = _signRect();
      if (at != null && at != _at) setState(() => _at = at);
      _follow();
    });
  }

  Rect? _signRect() {
    final word = _word;
    final box = context.findRenderObject();
    if (word == null || box is! RenderBox) return null;
    if (widget.editor case final editor?) {
      final at = editor.rectOf(
        TextRange(
          start: word.start,
          end: word.start + word.trigger.sign.length,
        ),
      );
      return at == null
          ? null
          : _within(
              Offset.zero & box.size,
              Rect.fromPoints(
                box.globalToLocal(at.topLeft),
                box.globalToLocal(at.bottomRight),
              ),
            );
    }
    final editable = _field?.editableText?.renderEditable;
    if (editable == null) return null;
    final boxes = editable.getBoxesForSelection(
      TextSelection(
        baseOffset: word.start,
        extentOffset: word.start + word.trigger.sign.length,
      ),
    );
    final sign = boxes.isEmpty
        ? editable.getLocalRectForCaret(TextPosition(offset: word.start))
        : boxes.first.toRect();
    return MatrixUtils.transformRect(
      editable.getTransformTo(box),
      _within(Offset.zero & editable.size, sign),
    );
  }

  static Rect _within(Rect seen, Rect sign) => Rect.fromLTRB(
    sign.left.clamp(seen.left, seen.right),
    sign.top.clamp(seen.top, seen.bottom),
    sign.right.clamp(seen.left, seen.right),
    sign.bottom.clamp(seen.top, seen.bottom),
  );

  // Before the list hears of a press beside it, in the same event.
  @override
  void pressed() {
    _pressing = true;
    scheduleMicrotask(() => _pressing = false);
  }

  bool _allows(RawOpenChangeRequest request) {
    if (request.open) return true;
    switch (request.reason) {
      case RawOpenChangeReason.outsidePress:
        if (_pressing) return false;
        // On a phone the field keeps the focus: the word stays closed.
        _closedFor = _word?.start;
      case RawOpenChangeReason.back:
        _closedFor = _word?.start;
      case _:
    }
    return true;
  }

  void _dismiss() {
    _closedFor = _word?.start;
    _show();
  }

  void _take(RawMentionOption option) {
    final word = _word;
    if (word == null) return;
    if (option.isList) {
      _opened = option;
      _dropSearch();
      final typed = word.query.isNotEmpty;
      if (typed) {
        // The words that found the line; the sign stays.
        _replace(word.end - word.query.length, word.end);
      } else {
        _find();
        _show();
      }
      return;
    }
    final text = option.text;
    if (text == null) {
      _replace(word.start, word.end);
      option.onSelected!();
      return;
    }
    _replace(
      word.start,
      word.end,
      RawMention(
        start: word.start,
        text: text,
        value: option.value,
        sign: word.trigger.sign,
      ),
    );
  }

  // Puts [mention] in place of the text from [start] to [end], or nothing.
  void _replace(int start, int end, [RawMention? mention]) {
    if (widget.editor case final editor?) {
      editor.replace(TextRange(start: start, end: end), mention);
      return;
    }
    final field = _field;
    final controller = field == null ? null : _mentionsOf(field);
    if (controller == null) return;
    controller._chosen = mention;
    field?.editableText?.userUpdateTextEditingValue(
      mention == null
          ? _without(controller.value, start, end)
          : controller._withPiece(start, end, mention.text),
      SelectionChangedCause.keyboard,
    );
    controller._chosen = null;
  }

  static TextEditingValue _without(
    TextEditingValue value,
    int start,
    int end,
  ) => TextEditingValue(
    text: value.text.replaceRange(start, end, ''),
    selection: TextSelection.collapsed(offset: start),
  );

  // Types [sign] into the field of [controller], which takes the focus.
  void _start(RawMentionsController controller, String sign) {
    final field = _fields.keys.firstWhere(
      (field) => identical(field.controller, controller),
    );
    // Where the caret is now: a field that takes the focus may select it all.
    final to = RawMentionsController._withSign(controller.value, sign);
    void type() {
      final editable = field.editableText;
      if (editable == null) {
        controller.value = to;
      } else {
        editable.userUpdateTextEditingValue(to, SelectionChangedCause.keyboard);
      }
    }

    final node = field.focusNode;
    if (node.hasFocus) return type();
    late final VoidCallback once;
    once = () {
      if (!node.hasFocus) return;
      node.removeListener(once);
      type();
    };
    node
      ..addListener(once)
      ..requestFocus();
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event) {
    if (!isOpen || event is KeyUpEvent) return KeyEventResult.ignored;
    final value = _value;
    // An input method that composes has these keys first.
    if (value == null ||
        (value.composing.isValid &&
            !value.composing.isCollapsed &&
            _composesWithKeys)) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    final jump = keyboard.isControlPressed || keyboard.isMetaPressed;
    if (keyboard.isShiftPressed || keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      final down = key == LogicalKeyboardKey.arrowDown;
      jump ? _keys.edge(last: down) : _keys.step(down ? 1 : -1);
      return KeyEventResult.handled;
    }
    if (jump) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.pageUp) {
      _keys.page(key == LogicalKeyboardKey.pageDown ? 1 : -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      _dismiss();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.tab) {
      return _keys.submit() ? KeyEventResult.handled : KeyEventResult.ignored;
    }
    return KeyEventResult.ignored;
  }

  static bool get _composesWithKeys => switch (defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => true,
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => false,
  };

  @override
  Widget behind(MentionsField field, Widget text) {
    final controller = _mentionsOf(field);
    if (controller == null || widget.pieceDecoration == null) return text;
    return PiecesBehind(
      controller: controller,
      pieces: () => [
        for (final piece in controller.mentions)
          (TextRange(start: piece.start, end: piece.end), piece),
      ],
      decorationOf: (piece) =>
          widget.pieceDecoration?.call(piece as RawMention),
      padding: widget.piecePadding,
      child: text,
    );
  }

  // The list in its surface, under its heading.
  Widget _surface(BuildContext context, Widget list) {
    final label = _name;
    final header = widget.headerBuilder;
    final content = label == null || header == null
        ? list
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Heard as the list's name.
              ExcludeSemantics(child: header(context, label)),
              Flexible(child: list),
            ],
          );
    return widget.surfaceBuilder?.call(context, content) ?? content;
  }

  Widget _list(BuildContext context) {
    if (_wanted) return _last = _listNow(context);
    return _last ?? const SizedBox.shrink();
  }

  Widget _listNow(BuildContext context) {
    final run = _run;
    _name = _opened?.title ?? _word?.trigger.label;
    if (_loading) {
      return rawSearchLoading(context, widget.loadingBuilder!, _surface);
    }
    if (_failed) {
      return RawSearchFailure(
        keys: _keys,
        error: run!.error!,
        stackTrace: run.stackTrace,
        retry: run.retry,
        builder: widget.errorBuilder!,
        surfaceBuilder: _surface,
      );
    }
    return RawOptionList<RawMentionOption>(
      keys: _keys,
      options: _lines,
      foundFor: run == null ? (_opened, _word?.query) : run.found,
      start: 0,
      onSelected: _take,
      value: null,
      isOptionEnabled: null,
      highlightFollowsPointer: widget.highlightFollowsPointer,
      focusedByKeysOnly: widget.focusedByKeysOnly,
      typed: true,
      displayStringForOption: (option) => option.title,
      optionBuilder: widget.optionBuilder,
      surfaceBuilder: _surface,
      maxHeight: widget.maxHeight,
      padding: widget.optionsPadding,
      semanticLabel: _name,
    );
  }

  @override
  Widget build(BuildContext context) => widget.editor == null
      ? MentionsScope(
          host: this,
          styleOf: (mention) => widget.pieceStyle?.call(mention as RawMention),
          child: _withList(widget.child),
        )
      : _withList(Listener(onPointerDown: _onEditorPress, child: widget.child));

  Widget _withList(Widget child) => Stack(
    fit: StackFit.passthrough,
    children: [
      child,
      // The sign's place, which the list stands at.
      Positioned.fromRect(
        rect: _at,
        child: IgnorePointer(
          child: RawPopover(
            controller: _popover,
            focusOnOpen: false,
            blockSemantics: false,
            motion: widget.motion ?? RawMotion.none,
            closeMotion: widget.closeMotion,
            onOpenChanged: (open) => _stands = open,
            placement: RawPopoverPlacement(
              gap: widget.gap,
              matchAnchorWidth: false,
            ),
            onOpenChangeRequested: _allows,
            anchorBuilder: (context, anchor) => const SizedBox.expand(),
            // A press in the list is a press in the field.
            overlayBuilder: (context, info) => TextFieldTapRegion(
              child: ExcludeFocus(
                child: _ListPlace(
                  info: info,
                  child: Builder(builder: _list),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
