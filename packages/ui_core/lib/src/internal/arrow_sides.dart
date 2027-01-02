/// Left and Right in a text field go the way they point, in Arabic and Hebrew
/// too. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Whether a key with Shift that means [intent] is left to the browser.
///
/// Flutter leaves it the arrow keys, but not with Shift: then it moves the end of
/// the selection and the browser moves it, too (DefaultTextEditingShortcuts, 3.47
/// to 3.50.3). In Firefox nothing was selected.
bool isTheBrowsers(DirectionalCaretMovementIntent intent) =>
    kIsWeb &&
    !intent.collapseSelection &&
    HardwareKeyboard.instance.isShiftPressed;

/// Takes the caret of the text field in [child] to the side the arrow key
/// points to, where the text runs from right to left or both ways.
///
/// An [EditableText] goes back for Left and on for Right, whichever way the
/// letters run: in Arabic the caret goes to the right for Left. Here it goes by
/// how the line is drawn, a letter at a time, to a word's far side, or to the end
/// of the paragraph on that side. Text from left to right alone is left to the
/// [EditableText]. The widgets around the field still get each key itself.
class ArrowSides extends StatefulWidget {
  /// The arrow keys of the field in [child].
  const ArrowSides({super.key, this.stopsAtEnd, required this.child});

  /// Whether a key that goes on by words or lines is to do nothing: while
  /// suggested words stand after the text.
  final ValueGetter<bool>? stopsAtEnd;

  /// The widget with the [EditableText].
  final Widget child;

  @override
  State<ArrowSides> createState() => _ArrowSidesState();
}

class _ArrowSidesState extends State<ArrowSides> {
  // A selection of more than nothing doesn't keep the side its end is drawn on
  // where two places of the text are one on the line: what was chosen last, and
  // where it starts and ends.
  TextSelection? _chosen;
  TextPosition? _start, _end;

  TextPosition _extentOf(TextSelection selection) =>
      selection.isCollapsed || selection != _chosen ? selection.extent : _end!;

  // Where the caret was before anything was chosen; null for a caret.
  TextPosition? _startOf(TextSelection selection) => selection.isCollapsed
      ? null
      : selection == _chosen
      ? _start
      : selection.base;

  void _select(
    EditableTextState field,
    TextSelection selection,
    TextPosition to, [
    TextPosition? from,
  ]) {
    _chosen = selection;
    _start = from;
    _end = to;
    field.bringIntoView(to);
    field.userUpdateTextEditingValue(
      field.textEditingValue.copyWith(selection: selection),
      SelectionChangedCause.keyboard,
    );
  }

  Action<T> _action<T extends DirectionalCaretMovementIntent>() =>
      Action<T>.overridable(defaultAction: _ToSide<T>(this), context: context);

  Action<T> _leaves<T extends DirectionalCaretMovementIntent>() =>
      Action<T>.overridable(
        defaultAction: _ToBrowser<T>(this),
        context: context,
      );

  // Whether the field takes the key that is down itself ([_onWebKey]).
  bool _takes = false;

  bool _isTheBrowsers(DirectionalCaretMovementIntent intent) =>
      !_takes && isTheBrowsers(intent);

  // A browser moves the caret itself, in a text box of its own whose lines run
  // from left to right: from the start of an Arabic text Left went nowhere. Where
  // letters run from right to left the field takes the keys, when nothing round
  // it has, as it does elsewhere.
  KeyEventResult _onWebKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final intent = _webIntent(event.logicalKey);
    final focused = FocusManager.instance.primaryFocus?.context;
    final field = focused?.findAncestorStateOfType<EditableTextState>();
    if (intent == null || field == null) return KeyEventResult.ignored;
    final value = field.textEditingValue;
    if (!value.selection.isValid ||
        value.composing.isValid && !value.composing.isCollapsed ||
        !_runsLeftAt(field, value.text, value.selection.extentOffset) ||
        !(_Text.of(field)?.runsLeftAt(value.selection.extentOffset) ?? true)) {
      return KeyEventResult.ignored;
    }
    for (final above in node.ancestors) {
      final result = above.onKeyEvent?.call(above, event);
      if (result == KeyEventResult.handled) return result!;
      if (result == KeyEventResult.skipRemainingHandlers) break;
    }
    _takes = true;
    Actions.maybeInvoke(focused!, intent);
    _takes = false;
    return KeyEventResult.handled;
  }

  static DirectionalCaretMovementIntent? _webIntent(LogicalKeyboardKey key) {
    final right = key == LogicalKeyboardKey.arrowRight;
    if (!right && key != LogicalKeyboardKey.arrowLeft) return null;
    final keys = HardwareKeyboard.instance;
    final shift = keys.isShiftPressed;
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    return switch ((
      keys.isControlPressed,
      keys.isAltPressed,
      keys.isMetaPressed,
    )) {
      (false, false, false) => ExtendSelectionByCharacterIntent(
        forward: right,
        collapseSelection: !shift,
      ),
      (true, false, false) when !apple =>
        ExtendSelectionToNextWordBoundaryIntent(
          forward: right,
          collapseSelection: !shift,
        ),
      (false, true, false) when apple =>
        shift
            ? ExtendSelectionToNextWordBoundaryOrCaretLocationIntent(
                forward: right,
              )
            : ExtendSelectionToNextWordBoundaryIntent(
                forward: right,
                collapseSelection: true,
              ),
      (false, false, true) when apple =>
        shift
            ? ExpandSelectionToLineBreakIntent(forward: right)
            : ExtendSelectionToLineBreakIntent(
                forward: right,
                collapseSelection: true,
              ),
      // Alt goes back a page in a browser on Windows.
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) => kIsWeb
      ? Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _onWebKey,
          child: _acting,
        )
      : _acting;

  Widget get _acting => Actions(
    actions: {
      ExtendSelectionByCharacterIntent:
          _action<ExtendSelectionByCharacterIntent>(),
      ExtendSelectionToNextWordBoundaryIntent:
          _action<ExtendSelectionToNextWordBoundaryIntent>(),
      ExtendSelectionToNextWordBoundaryOrCaretLocationIntent:
          _action<ExtendSelectionToNextWordBoundaryOrCaretLocationIntent>(),
      ExtendSelectionToLineBreakIntent:
          _action<ExtendSelectionToLineBreakIntent>(),
      ExpandSelectionToLineBreakIntent:
          _action<ExpandSelectionToLineBreakIntent>(),
      if (kIsWeb) ...{
        // EditableText has one action for both, of this type.
        ExtendSelectionVerticallyToAdjacentLineIntent:
            _leaves<DirectionalCaretMovementIntent>(),
        ExtendSelectionVerticallyToAdjacentPageIntent:
            _leaves<DirectionalCaretMovementIntent>(),
        ExtendSelectionToNextParagraphBoundaryIntent:
            _leaves<ExtendSelectionToNextParagraphBoundaryIntent>(),
        ExtendSelectionToNextParagraphBoundaryOrCaretLocationIntent:
            _leaves<
              ExtendSelectionToNextParagraphBoundaryOrCaretLocationIntent
            >(),
        ExtendSelectionToDocumentBoundaryIntent:
            _leaves<ExtendSelectionToDocumentBoundaryIntent>(),
        ExpandSelectionToDocumentBoundaryIntent:
            _leaves<ExpandSelectionToDocumentBoundaryIntent>(),
      },
    },
    child: widget.child,
  );
}

// Whether the arrow held points left, or null with none or both: the intent
// comes from another key then, Control B on a Mac say, and means back or on.
bool? get _pointsLeft {
  final held = HardwareKeyboard.instance.logicalKeysPressed;
  final left =
      held.contains(LogicalKeyboardKey.arrowLeft) ||
      held.contains(LogicalKeyboardKey.numpad4);
  final right =
      held.contains(LogicalKeyboardKey.arrowRight) ||
      held.contains(LogicalKeyboardKey.numpad6);
  return left == right ? null : left;
}

const _scripts =
    r'\p{Script=Arabic}\p{Script=Hebrew}\p{Script=Syriac}\p{Script=Thaana}'
    r'\p{Script=Nko}\p{Script=Adlam}\p{Script=Samaritan}\p{Script=Mandaic}'
    r'\p{Script=Hanifi_Rohingya}';
final _fromRight = RegExp('(?=\\p{L})[$_scripts]', unicode: true);
final _fromLeft = RegExp('(?![$_scripts])\\p{L}', unicode: true);

(int, int) _paragraphAt(String words, int offset) {
  final from = offset == 0 ? 0 : words.lastIndexOf('\n', offset - 1) + 1;
  final to = words.indexOf('\n', offset);
  return (from, to < 0 ? words.length : to);
}

// Whether anything in the paragraph of [words] at [offset] can run from right
// to left in [field].
bool _runsLeftAt(EditableTextState field, String words, int offset) {
  if (field.renderEditable.textDirection == TextDirection.rtl) return true;
  final (from, to) = _paragraphAt(words, offset);
  return _fromRight.hasMatch(words.substring(from, to));
}

// Asking about 250 takes 4 ms in a debug build, and it grows with their square.
const _mostLetters = 1000;

T _turned<T extends DirectionalCaretMovementIntent>(T intent) {
  final forward = !intent.forward;
  final DirectionalCaretMovementIntent turned = switch (intent) {
    ExtendSelectionByCharacterIntent() => ExtendSelectionByCharacterIntent(
      forward: forward,
      collapseSelection: intent.collapseSelection,
    ),
    ExtendSelectionToNextWordBoundaryIntent() =>
      ExtendSelectionToNextWordBoundaryIntent(
        forward: forward,
        collapseSelection: intent.collapseSelection,
      ),
    ExtendSelectionToNextWordBoundaryOrCaretLocationIntent() =>
      ExtendSelectionToNextWordBoundaryOrCaretLocationIntent(forward: forward),
    ExtendSelectionToLineBreakIntent() => ExtendSelectionToLineBreakIntent(
      forward: forward,
      collapseSelection: intent.collapseSelection,
      collapseAtReversal: intent.collapseAtReversal,
      continuesAtWrap: intent.continuesAtWrap,
    ),
    ExpandSelectionToLineBreakIntent() => ExpandSelectionToLineBreakIntent(
      forward: forward,
    ),
    _ => intent,
  };
  return turned as T;
}

// Does what the field does, but leaves the browser the keys that are its own.
class _ToBrowser<T extends DirectionalCaretMovementIntent>
    extends ContextAction<T> {
  _ToBrowser(this.state);

  final _ArrowSidesState state;

  @override
  bool get isActionEnabled => callingAction?.isActionEnabled ?? false;

  @override
  bool consumesKey(T intent) => !state._isTheBrowsers(intent);

  @override
  Object? invoke(T intent, [BuildContext? context]) =>
      state._isTheBrowsers(intent) ? null : callingAction?.invoke(intent);
}

class _ToSide<T extends DirectionalCaretMovementIntent> extends _ToBrowser<T> {
  _ToSide(super.state);

  @override
  Object? invoke(T intent, [BuildContext? context]) {
    if (state._isTheBrowsers(intent)) return null;
    final byLetter = intent is ExtendSelectionByCharacterIntent;
    final stops = !byLetter && (state.widget.stopsAtEnd?.call() ?? false);
    Object? go({required bool forward}) => forward && stops
        ? null
        : callingAction?.invoke(
            forward == intent.forward ? intent : _turned(intent),
          );

    final field = context?.findAncestorStateOfType<EditableTextState>();
    final left = _pointsLeft;
    if (field == null || left == null || left == intent.forward) {
      return go(forward: intent.forward);
    }
    final TextEditingValue(:selection, text: typed) = field.textEditingValue;
    if (!selection.isValid) return go(forward: intent.forward);
    final extent = state._extentOf(selection);
    if (!_runsLeftAt(field, typed, extent.offset)) {
      return go(forward: intent.forward);
    }
    // Words that aren't drawn yet can't be measured: the key goes the
    // paragraph's own way.
    final text = _Text.of(field);
    if (text == null) {
      final runsLeft = field.renderEditable.textDirection == TextDirection.rtl;
      return go(forward: left == runsLeft);
    }

    final render = text.render;
    final (from, to) = _paragraphAt(text.all, extent.offset);
    final words = text.all.substring(from, to);
    final rtl = text.rtl;
    if (!text.runsLeftAt(extent.offset)) return go(forward: intent.forward);

    final ways = {
      for (final box in render.getBoxesForSelection(
        TextSelection(baseOffset: from, extentOffset: to),
      ))
        box.direction,
    };
    final extend = !intent.collapseSelection && field.widget.selectionEnabled;
    if (ways.length < 2) {
      final runsLeft = ways.isEmpty ? rtl : ways.single == TextDirection.rtl;
      final forward = left == runsLeft;
      // The place after the last letter is drawn at the paragraph's end, the
      // other side of letters that run against it.
      if (forward && runsLeft != rtl && !extend && !stops) {
        final end = switch (intent) {
          ExtendSelectionByCharacterIntent() =>
            selection.isCollapsed
                ? extent.offset +
                      text.all
                          .substring(extent.offset, to)
                          .characters
                          .take(1)
                          .string
                          .length
                : selection.end,
          ExtendSelectionToNextWordBoundaryIntent() =>
            render.wordBoundaries.moveByWordBoundary.getTrailingTextBoundaryAt(
                  extent.offset,
                ) ??
                to,
          _ => text.lineAt(extent).end,
        };
        if (end == to && (extent.offset < to || to == text.all.length)) {
          final at = TextPosition(offset: to, affinity: TextAffinity.upstream);
          state._select(field, TextSelection.fromPosition(at), at);
          return null;
        }
      }
      return go(forward: forward);
    }

    // Where each letter is drawn takes too long to ask in an endless line.
    final line = render.getLineAtOffset(extent);
    if (line.end - line.start > _mostLetters) return go(forward: left == rtl);

    // With none of the paragraph's own letters in it, a phone number or a mail
    // address with a full stop, both ends of the other letters stay in reach.
    text.own = (rtl ? _fromRight : _fromLeft).hasMatch(words);
    final byLine =
        intent is ExtendSelectionToLineBreakIntent ||
        intent is ExpandSelectionToLineBreakIntent;
    if (stops || byLine && (text.own || extend)) {
      return go(forward: left == rtl);
    }

    if (!byLine && extend) {
      final start = state._startOf(selection);
      final step = text.move(
        extent,
        left: left,
        byWord: !byLetter,
        start: start,
        stopsAtStart: intent.collapseAtReversal,
      );
      if (step == null) return null;
      if (step.atStart) {
        state._select(field, TextSelection.fromPosition(start!), start);
        return null;
      }
      final at = step.passed == null
          ? step.line.placeAt(step.at)
          : step.line.placeBeside(step.passed!, left: left);
      // What is chosen are the letters passed, also from where two places of the
      // text are one on the line.
      final base = start == null
          ? step.first?.placeBeside(left: !left).offset ?? extent.offset
          : selection.baseOffset;
      state._select(
        field,
        base == at.offset
            ? TextSelection.fromPosition(at)
            : TextSelection(baseOffset: base, extentOffset: at.offset),
        at,
        start ?? extent,
      );
      return null;
    }
    final TextPosition at;
    if (byLine) {
      final line = text.lineAt(extent);
      at = line.placeAt(left ? 0 : line.seen.length);
    } else if (byLetter && !selection.isCollapsed) {
      at = text.sideOf(selection, left: left);
    } else {
      final step = text.move(extent, left: left, byWord: !byLetter);
      if (step == null) return null;
      at = step.line.placeAt(step.at, passed: step.passed, left: left);
    }
    state._select(field, TextSelection.fromPosition(at), at);
    return null;
  }
}

// The words of a field and the lines they are drawn on.
class _Text {
  _Text._(this.render, this.all);

  // Null while [field] shows other words than it holds: a key can come before
  // the next picture, right after a paste or from someone who types fast.
  static _Text? of(EditableTextState field) {
    final render = field.renderEditable;
    final drawn = render.plainText, typed = field.textEditingValue.text;
    final same =
        drawn == typed ||
        (field.widget.obscureText
            ? drawn.length == typed.length
            // Others can stand after them, such as suggested words.
            : drawn ==
                  field.buildTextSpan().toPlainText(
                    includeSemanticsLabels: false,
                  ));
    return same && render.hasSize ? _Text._(render, drawn) : null;
  }

  final RenderEditable render;
  final String all;
  late final bool rtl = render.textDirection == TextDirection.rtl;

  // Whether the paragraph has letters that run its own way.
  bool own = true;

  // Whether anything in the paragraph can run from right to left.
  bool runsLeftAt(int offset) {
    if (rtl) return true;
    final (from, to) = _paragraphAt(all, offset);
    return _fromRight.hasMatch(all.substring(from, to));
  }

  _Line lineAt(TextPosition at) {
    final (from, to) = _paragraphAt(all, at.offset);
    if (from == to) return _Line(this, from, to, wraps: false);
    // The place before a line break is asked for as the one after the letter.
    var line = render.getLineAtOffset(
      at.offset == to
          ? TextPosition(offset: to, affinity: TextAffinity.upstream)
          : at,
    );
    // On the web the start of a line that goes on from another is said to lie in
    // that one.
    if (at.affinity == TextAffinity.downstream &&
        at.offset < to &&
        line.end <= at.offset) {
      line = render.getLineAtOffset(TextPosition(offset: at.offset + 1));
    }
    final end = math.min(line.end, to);
    return _Line(this, math.max(line.start, from), end, wraps: end < to);
  }

  // The next place to a side, and the letter between the two; null at the
  // text's end there.
  (_Line, int, _Letter?)? _next(_Line line, int at, {required bool left}) {
    final next = at + (left ? -1 : 1);
    final onwards = left == rtl;
    if (next >= 0 && next <= line.seen.length) {
      final letter = line.seen[left ? next : at];
      // The end of a line that goes on in the next is that one's start.
      if (next != line.endAt || !line.wraps) return (line, next, letter);
      final below = lineAt(TextPosition(offset: line.end));
      return (below, below.startAt, letter);
    }
    if (onwards) {
      if (line.end >= all.length) return null;
      final below = lineAt(
        TextPosition(offset: line.wraps ? line.end : line.end + 1),
      );
      return line.wraps
          ? _next(below, below.startAt, left: left)
          : (below, below.startAt, null);
    }
    if (line.start == 0) return null;
    final wrapped = all[line.start - 1] != '\n';
    final above = lineAt(
      wrapped
          ? TextPosition(offset: line.start, affinity: TextAffinity.upstream)
          : TextPosition(offset: line.start - 1),
    );
    return wrapped
        ? _next(above, above.endAt, left: left)
        : (above, above.endAt, null);
  }

  // Where a letter to a side takes the caret, or a word, to that one's far side;
  // null if nowhere. It says when the caret is back where the chosen words
  // [start], and may stop there.
  _Step? move(
    TextPosition from, {
    required bool left,
    required bool byWord,
    TextPosition? start,
    bool stopsAtStart = false,
  }) {
    var line = lineAt(from);
    var at = line.atOf(from);
    final home = start == null ? null : lineAt(start);
    _Step? step;
    for (;;) {
      final next = _next(line, at, left: left);
      if (next == null) break;
      final (on, place, letter) = next;
      var ends = !byWord;
      if (byWord && letter != null) {
        final word = line.wordOf(letter);
        final beyond = line.seenAt(line.seen.indexOf(letter) + (left ? -1 : 1));
        ends = word != null && (beyond == null || line.wordOf(beyond) != word);
      }
      final atStart =
          home != null && home.start == on.start && home.atOf(start!) == place;
      step = _Step(
        on,
        place,
        first: step == null
            ? (letter == null ? null : _Passed(line, letter))
            : step.first,
        passed: identical(on, line) ? letter : null,
        atStart: atStart,
      );
      (line, at) = (on, place);
      if (ends || atStart && stopsAtStart) break;
    }
    return step;
  }

  // The chosen words' edge on a side.
  TextPosition sideOf(TextSelection chosen, {required bool left}) {
    final line = lineAt(
      left == rtl
          ? TextPosition(offset: chosen.end, affinity: TextAffinity.upstream)
          : TextPosition(offset: chosen.start),
    );
    bool held(_Letter l) => l.start >= chosen.start && l.end <= chosen.end;
    final edge = left
        ? line.seen.indexWhere(held)
        : line.seen.lastIndexWhere(held);
    if (edge < 0) {
      return TextPosition(offset: left == rtl ? chosen.end : chosen.start);
    }
    return line.placeAt(
      left ? edge : edge + 1,
      passed: line.seen[edge],
      left: left,
    );
  }
}

class _Step {
  _Step(
    this.line,
    this.at, {
    required this.first,
    required this.passed,
    required this.atStart,
  });

  final _Line line;
  final int at;
  final _Passed? first;

  // Null where the caret has come to another line.
  final _Letter? passed;
  final bool atStart;
}

class _Passed {
  _Passed(this.line, this.letter);

  final _Line line;
  final _Letter letter;

  TextPosition placeBeside({required bool left}) =>
      line.placeBeside(letter, left: left);
}

// A letter as a person counts them, and where it is drawn. Its level is 0 for
// one that runs from left to right in such a paragraph, 1 for one from right to
// left, 2 for one from left to right among these.
class _Letter {
  _Letter(this.start, this.end, this.box);

  final int start;
  int end;
  final Rect box;
  bool rtl = false;
  int level = 0;
}

class _Line {
  _Line(this.text, this.start, this.end, {required this.wraps}) {
    final runs = <List<_Letter>>[];
    var offset = start;
    final all = text.all.substring(start, end);
    // toList: dart2js 3.13 can crash on a loop over the characters themselves.
    for (final letter in all.characters.toList()) {
      final boxes = text.render.getBoxesForSelection(
        TextSelection(baseOffset: offset, extentOffset: offset + letter.length),
      );
      final from = offset;
      offset += letter.length;
      if (boxes.isEmpty) {
        // What isn't drawn belongs to the letter before it.
        if (runs.isNotEmpty) runs.last.last.end = offset;
        continue;
      }
      // In a line that goes on in the next a letter from right to left has a
      // second box, over the line's rest.
      final next = _Letter(from, offset, boxes.first.toRect())
        ..rtl = boxes.first.direction == TextDirection.rtl;
      final last = runs.isEmpty ? null : runs.last.last;
      final joins =
          last != null &&
          last.rtl == next.rtl &&
          (next.rtl
                      ? last.box.left - next.box.right
                      : next.box.left - last.box.right)
                  .abs() <
              1;
      joins ? runs.last.add(next) : runs.add([next]);
    }
    double leftOf(List<_Letter> run) =>
        math.min(run.first.box.left, run.last.box.left);
    final drawn = [...runs]..sort((a, b) => leftOf(a).compareTo(leftOf(b)));
    for (final (place, run) in drawn.indexed) {
      final order = runs.indexOf(run);
      // Among others that run from right to left it isn't drawn in turn.
      final turned =
          text.rtl ||
          drawn.indexed.any(
            (other) =>
                (other.$1 < place) != (runs.indexOf(other.$2) < order) &&
                other.$1 != place,
          );
      for (final letter in run) {
        letter.level = letter.rtl ? 1 : (turned ? 2 : 0);
      }
      seen.addAll(run.first.rtl ? run.reversed : run);
    }
    letters.addAll(runs.expand((run) => run));
  }

  final _Text text;
  final int start, end;

  // Whether the words go on in the next line without a line break.
  final bool wraps;

  // As they are written, and as they are seen from left to right.
  final List<_Letter> letters = [], seen = [];

  // The places between the letters seen, counted from the left.
  int get startAt => text.rtl ? seen.length : 0;
  int get endAt => text.rtl ? 0 : seen.length;

  _Letter? seenAt(int index) =>
      index < 0 || index >= seen.length ? null : seen[index];

  // Where a caret at [position] is drawn.
  int atOf(TextPosition position) {
    if (letters.isEmpty) return 0;
    final offset = position.offset;
    final after = position.affinity == TextAffinity.upstream && offset > start;
    if (!after && offset >= end) return endAt;
    final letter = after
        ? letters.lastWhere((l) => l.start < offset)
        : letters.firstWhere((l) => l.end > offset);
    return seen.indexOf(letter) + (after == letter.rtl ? 0 : 1);
  }

  // The text's place beside a letter, on its left or its right.
  TextPosition placeBeside(_Letter letter, {required bool left}) {
    if (left != letter.rtl) return TextPosition(offset: letter.start);
    final before = TextPosition(
      offset: letter.end,
      affinity: TextAffinity.upstream,
    );
    final after = TextPosition(offset: letter.end);
    return !(wraps && letter.end == end) && atOf(after) == atOf(before)
        ? after
        : before;
  }

  // The text's place at one between the letters. Where a run of letters meets
  // one that goes the other way two places of the text lie there: it is that of
  // the letters round both, as on a Mac, or that of the letter [passed].
  TextPosition placeAt(int at, {_Letter? passed, bool left = false}) {
    if (seen.isEmpty) return TextPosition(offset: start);
    if (!text.own && passed != null) return placeBeside(passed, left: left);
    if (text.own && at == endAt) {
      return TextPosition(
        offset: end,
        affinity: wraps ? TextAffinity.upstream : TextAffinity.downstream,
      );
    }
    final before = seenAt(at - 1), after = seenAt(at);
    return before != null && (after == null || before.level <= after.level)
        ? placeBeside(before, left: false)
        : placeBeside(after!, left: true);
  }

  late final List<TextRange> _words = () {
    final found = <TextRange>[];
    final edges = text.render.wordBoundaries.moveByWordBoundary;
    var from = start;
    while (from < end) {
      final to = edges.getTrailingTextBoundaryAt(from);
      if (to == null || to <= from) break;
      final first = edges.getLeadingTextBoundaryAt(to - 1) ?? from;
      found.add(TextRange(start: math.max(first, from), end: to));
      from = to;
    }
    return found;
  }();

  // The word a letter is part of, or null between words.
  TextRange? wordOf(_Letter letter) {
    for (final word in _words) {
      if (letter.start >= word.start && letter.end <= word.end) return word;
    }
    return null;
  }
}
