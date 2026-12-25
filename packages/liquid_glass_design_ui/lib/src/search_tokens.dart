import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'glass.dart';

/// Something a search looks for that isn't typed, such as a kind or a person: a small plate before the words, which the cursor and
/// Backspace take for one letter.
///
/// Two with the same [label] are equal.
///
/// ```dart
/// GlassToolbarSearch(
///   tokens: [for (final kind in kinds) GlassSearchToken(kind)],
///   onTokenRemoved: (token) => setState(() => kinds.remove(token.label)),
/// )
/// ```
@immutable
class GlassSearchToken {
  /// A token called [label].
  const GlassSearchToken(this.label, {this.icon});

  /// What it says, and what a screen reader calls it.
  final String label;

  /// Stands before the [label].
  final Widget? icon;

  @override
  bool operator ==(Object other) =>
      other is GlassSearchToken && other.label == label;

  @override
  int get hashCode => label.hashCode;

  @override
  String toString() => 'GlassSearchToken($label)';
}

/// The words of a search with its tokens before them, each token one letter of its own. Not exported.
class TokenText extends TextEditingController {
  /// Over the app's own [words].
  TokenText(this.words) {
    words.addListener(_heard);
    _heard();
  }

  /// The words alone.
  final TextEditingController words;

  /// Called for each token that is deleted.
  ValueChanged<GlassSearchToken>? onRemoved;

  // The letters that stand for the tokens, from Unicode's private ones, in the tokens' order.
  static const _first = 0xE000;

  List<GlassSearchToken> _tokens = const [];

  /// The tokens before the words.
  List<GlassSearchToken> get tokens => _tokens;
  set tokens(List<GlassSearchToken> tokens) {
    final same = listEquals(tokens, _tokens),
        more = tokens.length - _tokens.length,
        at = value.selection;
    _tokens = List.of(tokens);
    if (same) return;
    int moved(int i) => i < 0 ? i : i + more;
    _put(
      words.text,
      TextSelection(
        baseOffset: moved(at.baseOffset),
        extentOffset: moved(at.extentOffset),
      ),
    );
  }

  bool _own = false;

  void _put(String words, TextSelection selection, [TextRange? composing]) {
    final text =
        String.fromCharCodes([
          for (var i = 0; i < _tokens.length; i++) _first + i,
        ]) +
        words;
    int within(int i) => i < 0 ? -1 : i.clamp(0, text.length);
    _own = true;
    super.value = TextEditingValue(
      text: text,
      selection: selection.copyWith(
        baseOffset: within(selection.baseOffset),
        extentOffset: within(selection.extentOffset),
      ),
      composing: composing ?? TextRange.empty,
    );
    _own = false;
  }

  // The app has changed its words.
  void _heard() {
    final n = _tokens.length, at = words.selection;
    if (_own || words.text == value.text.substring(n)) return;
    _put(
      words.text,
      at.isValid
          ? at.copyWith(
              baseOffset: at.baseOffset + n,
              extentOffset: at.extentOffset + n,
            )
          : TextSelection.collapsed(offset: n + words.text.length),
    );
  }

  @override
  set value(TextEditingValue next) {
    if (_own) {
      super.value = next;
      return;
    }
    final old = value, at = old.selection;
    // As Apple's: Backspace behind a token chooses it, and only the next one deletes it.
    if (at.isCollapsed && next.text.length == old.text.length - 1) {
      for (final i in [at.baseOffset - 1, at.baseOffset]) {
        if (i >= 0 &&
            i < _tokens.length &&
            next.text == old.text.replaceRange(i, i + 1, '')) {
          _own = true;
          super.value = old.copyWith(
            selection: TextSelection(baseOffset: i, extentOffset: i + 1),
            composing: TextRange.empty,
          );
          _own = false;
          return;
        }
      }
    }
    _take(next);
  }

  // What was typed, pasted or deleted. Words put before a token go behind it.
  void _take(TextEditingValue next) {
    final n = _tokens.length, kept = <int>[], typed = StringBuffer();
    var straight = true;
    for (final letter in next.text.codeUnits) {
      final i = letter - _first;
      if (i < 0 || i >= n || kept.contains(i)) {
        typed.writeCharCode(letter);
      } else {
        straight = straight && typed.isEmpty;
        kept.add(i);
      }
    }
    kept.sort();
    final gone = [
      for (var i = 0; i < n; i++)
        if (!kept.contains(i)) _tokens[i],
    ];
    _tokens = [for (final i in kept) _tokens[i]];
    final text = typed.toString();
    _put(
      text,
      straight
          ? next.selection
          : TextSelection.collapsed(offset: next.text.length),
      straight ? next.composing : null,
    );
    if (text != words.text) {
      final at = value.selection;
      int typedAt(int i) => (i - kept.length).clamp(0, text.length);
      _own = true;
      words.value = TextEditingValue(
        text: text,
        selection: TextSelection(
          baseOffset: typedAt(at.baseOffset),
          extentOffset: typedAt(at.extentOffset),
        ),
      );
      _own = false;
    }
    for (final token in gone) {
      onRemoved?.call(token);
    }
  }

  /// Deletes [token], as a screen reader's action does.
  void remove(GlassSearchToken token) {
    final i = _tokens.indexOf(token);
    if (i < 0) return;
    int moved(int at) => at > i ? at - 1 : at;
    _take(
      TextEditingValue(
        text: value.text.replaceRange(i, i + 1, ''),
        selection: TextSelection(
          baseOffset: moved(value.selection.baseOffset),
          extentOffset: moved(value.selection.extentOffset),
        ),
      ),
    );
  }

  @override
  void clear() => _take(
    const TextEditingValue(selection: TextSelection.collapsed(offset: 0)),
  );

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final n = _tokens.length;
    if (n == 0) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final at = value.selection, line = value.composing, text = value.text;
    final marked =
        withComposing &&
        value.isComposingRangeValid &&
        !line.isCollapsed &&
        line.start >= n;
    return TextSpan(
      style: style,
      children: [
        for (final (i, token) in _tokens.indexed)
          _TokenSpan(
            token,
            chosen: at.isValid && at.start <= i && at.end > i,
            style: style,
          ),
        if (marked) ...[
          TextSpan(text: text.substring(n, line.start)),
          TextSpan(
            text: line.textInside(text),
            style: const TextStyle(decoration: TextDecoration.underline),
          ),
          TextSpan(text: text.substring(line.end)),
        ] else
          TextSpan(text: text.substring(n)),
      ],
    );
  }

  @override
  void dispose() {
    words.removeListener(_heard);
    super.dispose();
  }
}

// One letter's place that shows a token, and says it.
class _TokenSpan extends WidgetSpan {
  _TokenSpan(this.token, {required bool chosen, super.style})
    : super(
        alignment: PlaceholderAlignment.middle,
        child: _Plate(token, chosen: chosen, style: style),
      );

  final GlassSearchToken token;

  @override
  void computeSemanticsInformation(
    List<InlineSpanSemanticsInformation> collector,
  ) => collector.add(
    InlineSpanSemanticsInformation(
      '\u{FFFC}',
      semanticsLabel: '${token.label}, ',
    ),
  );
}

// Measured on Apple's: 24.3 high round words of 17 points, 4.8 past them at either end and 3.4 from what follows, its corners round by 4.
class _Plate extends StatelessWidget {
  const _Plate(this.token, {required this.chosen, this.style});

  final GlassSearchToken token;
  final bool chosen;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final k = (style?.fontSize ?? 17) / 17,
        dark =
            (style?.color ?? const Color(0xFF000000)).computeLuminance() > .5;
    // Measured on Apple's, by day and by night; with more contrast its words by night are dark.
    final ground = chosen
        ? GlassScope.accentOf(context)
        : dark
        ? const Color(0xA6EBEBF5)
        : const Color(0x993C3C43);
    final ink = !chosen && dark && GlassScope.highContrastOf(context)
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: 3.4 * k),
        child: CustomPaint(
          painter: _PlatePainter(ground, 4 * k, 2 * k),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.8 * k),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4 * k,
              children: [
                if (token.icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(color: ink, size: 15 * k),
                    child: icon,
                  ),
                Text(
                  token.label,
                  maxLines: 1,
                  style: style?.copyWith(color: ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Higher than the line it stands on, which stays as high as its words.
class _PlatePainter extends CustomPainter {
  const _PlatePainter(this.color, this.corner, this.over);

  final Color color;
  final double corner, over;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(0, -over, size.width, size.height + over),
      Radius.circular(corner),
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_PlatePainter old) =>
      old.color != color || old.corner != corner || old.over != over;
}
