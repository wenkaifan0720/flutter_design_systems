import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// What is looked for on a page.
@immutable
class FindQuery {
  /// Looks for [words].
  const FindQuery(
    this.words, {
    this.matchCase = false,
    this.wholeWords = false,
  });

  /// The words as they were typed.
  final String words;

  /// Whether capitals count.
  final bool matchCase;

  /// Whether they are found only where they are no part of a longer word.
  final bool wholeWords;

  /// Where they stand in [text], from its start on. As in Apple's, accents don't count: "cafe" finds "café", and the other way round.
  Iterable<TextRange> within(String text) {
    final (bare, _) = _bared(words);
    if (bare.isEmpty) return const [];
    final (within, places) = _bared(text);
    var pattern = RegExp.escape(bare);
    if (wholeWords) pattern = '(?<!$_letter)$pattern(?!$_letter)';
    return RegExp(pattern, caseSensitive: matchCase, unicode: true)
        .allMatches(within)
        .map(
          (m) => TextRange(
            start: places?[m.start] ?? m.start,
            end: places?[m.end] ?? m.end,
          ),
        );
  }

  static const _letter = r'[\p{L}\p{N}_]';

  @override
  bool operator ==(Object other) =>
      other is FindQuery &&
      other.words == words &&
      other.matchCase == matchCase &&
      other.wholeWords == wholeWords;

  @override
  int get hashCode => Object.hash(words, matchCase, wholeWords);
}

// [text] without its accents, and where each of its letters stood, unless nothing has moved.
(String, List<int>?) _bared(String text) {
  if (!text.contains(_accents)) return (text, null);
  final bare = StringBuffer(), places = <int>[];
  for (var i = 0; i < text.length; i++) {
    final letter = text[i];
    if (letter.startsWith(_marks)) continue;
    bare.write(_plain[letter] ?? letter);
    places.add(i);
  }
  return (bare.toString(), places..add(text.length));
}

// Marks that are written over or under the letter before them: Latin's, Greek's and Cyrillic's, Hebrew's points and Arabic's vowels.
final _marks = RegExp(
      '[\u{300}-\u{36F}\u{591}-\u{5BD}\u{5BF}\u{5C1}\u{5C2}\u{5C4}\u{5C5}\u{5C7}\u{64B}-\u{65F}\u{670}]',
    ),
    _accents = RegExp('[\u{C0}-\u{24F}\u{300}-\u{6FF}\u{1E00}-\u{1FFF}]');

final _plain = {
  for (final group in _letters.split(' '))
    for (final letter in group.substring(1).split('')) letter: group[0],
};

// Each letter with those that Unicode makes of it and an accent.
const _letters =
    'AÀÁÂÃÄÅĀĂĄǍǞǠǺȀȂȦḀẠẢẤẦẨẪẬẮẰẲẴẶ BḂḄḆ CÇĆĈĊČḈ DĎḊḌḎḐḒ EÈÉÊËĒĔĖĘĚȄȆȨḔḖḘḚḜẸẺẼẾỀỂỄỆ FḞ GĜĞĠĢǦǴḠ HĤȞḢḤḦḨḪ '
    'IÌÍÎÏĨĪĬĮİǏȈȊḬḮỈỊ JĴ KĶǨḰḲḴ LĹĻĽḶḸḺḼ MḾṀṂ NÑŃŅŇǸṄṆṈṊ OÒÓÔÕÖŌŎŐƠǑǪǬȌȎȪȬȮȰṌṎṐṒỌỎỐỒỔỖỘỚỜỞỠỢ PṔṖ '
    'RŔŖŘȐȒṘṚṜṞ SŚŜŞŠȘṠṢṤṦṨ TŢŤȚṪṬṮṰ UÙÚÛÜŨŪŬŮŰŲƯǓǕǗǙǛȔȖṲṴṶṸṺỤỦỨỪỬỮỰ VṼṾ WŴẀẂẄẆẈ XẊẌ YÝŶŸȲẎỲỴỶỸ ZŹŻŽẐẒẔ '
    'aàáâãäåāăąǎǟǡǻȁȃȧḁạảấầẩẫậắằẳẵặ bḃḅḇ cçćĉċčḉ dďḋḍḏḑḓ eèéêëēĕėęěȅȇȩḕḗḙḛḝẹẻẽếềểễệ fḟ gĝğġģǧǵḡ hĥȟḣḥḧḩḫẖ '
    'iìíîïĩīĭįǐȉȋḭḯỉị jĵǰ kķǩḱḳḵ lĺļľḷḹḻḽ mḿṁṃ nñńņňǹṅṇṉṋ oòóôõöōŏőơǒǫǭȍȏȫȭȯȱṍṏṑṓọỏốồổỗộớờởỡợ pṕṗ '
    'rŕŗřȑȓṙṛṝṟ sśŝşšșṡṣṥṧṩ tţťțṫṭṯṱẗ uùúûüũūŭůűųưǔǖǘǚǜȕȗṳṵṷṹṻụủứừửữự vṽṿ wŵẁẃẅẇẉẘ xẋẍ yýÿŷȳẏẙỳỵỷỹ '
    'zźżžẑẓẕ ÆǢǼ ØǾ æǣǽ øǿ ſẛ ƷǮ ʒǯ ΑΆἈἉἊἋἌἍἎἏᾈᾉᾊᾋᾌᾍᾎᾏᾸᾹᾺΆᾼ ΕΈἘἙἚἛἜἝῈΈ ΗΉἨἩἪἫἬἭἮἯᾘᾙᾚᾛᾜᾝᾞᾟῊΉῌ '
    'ΙΊΪἸἹἺἻἼἽἾἿῘῙῚΊ ΟΌὈὉὊὋὌὍῸΌ ΡῬ ΥΎΫὙὛὝὟῨῩῪΎ ΩΏὨὩὪὫὬὭὮὯᾨᾩᾪᾫᾬᾭᾮᾯῺΏῼ αάἀἁἂἃἄἅἆἇὰάᾀᾁᾂᾃᾄᾅᾆᾇᾰᾱᾲᾳᾴᾶᾷ '
    'εέἐἑἒἓἔἕὲέ ηήἠἡἢἣἤἥἦἧὴήᾐᾑᾒᾓᾔᾕᾖᾗῂῃῄῆῇ ιΐίϊἰἱἲἳἴἵἶἷὶίῐῑῒΐῖῗ οόὀὁὂὃὄὅὸό ρῤῥ υΰϋύὐὑὒὓὔὕὖὗὺύῠῡῢΰῦῧ '
    'ωώὠὡὢὣὤὥὦὧὼώᾠᾡᾢᾣᾤᾥᾦᾧῲῳῴῶῷ ϒϓϔ ІЇ АӐӒ ГЃ ЕЀЁӖ ЖӁӜ ЗӞ ИЍЙӢӤ КЌ ОӦ УЎӮӰӲ ЧӴ ЫӸ ЭӬ аӑӓ гѓ еѐёӗ жӂӝ зӟ '
    'ийѝӣӥ кќ оӧ уўӯӱӳ чӵ ыӹ эӭ ії ѴѶ ѵѷ ӘӚ әӛ ӨӪ өӫ';

/// A text on the page that can be searched, as it is laid out now.
sealed class FindText {
  FindText._(this.words);

  /// All of it. What stands in it that is no text counts as one letter.
  final String words;

  /// What draws it.
  RenderBox get box;

  /// Whether what is found in it can be replaced.
  bool get edits => false;

  /// Selects [range], where it can show a selection.
  void select(TextRange range) {}

  /// Puts [words] in the place of [range].
  void replace(TextRange range, String words) => replaceAll([range], words);

  /// Puts [words] in the place of each of [ranges], which stand in order, at once.
  void replaceAll(List<TextRange> ranges, String words) {}

  /// How far it can be scrolled in itself, back and on.
  (double, double) get room => (0, 0);

  /// Scrolls it in itself.
  void scroll(double by, {required Duration duration, required Curve curve}) {}

  List<TextBox> _boxes(TextSelection selection);

  TextPainter _painter(Color color);
}

/// A place where the words stand.
@immutable
class FindMatch {
  /// [range] of [text].
  const FindMatch(this.text, this.range);

  /// What it stands in.
  final FindText text;

  /// Where in that.
  final TextRange range;

  TextSelection get _selection =>
      TextSelection(baseOffset: range.start, extentOffset: range.end);

  /// Its boxes in what draws the text, one for each line it stands on: none where a line is cut off.
  List<Rect> get boxes {
    final lines = _lines(text._boxes(_selection));
    // Of a paragraph's lines past its last one there is nothing to see. A field scrolls to them.
    if (text is _Field) return lines;
    final seen = Offset.zero & text.box.size;
    return [
      for (final line in lines)
        if (seen.contains(line.center)) line,
    ];
  }

  /// Draws its words alone in [color], where they stand in [box] of [boxes].
  void paint(Canvas canvas, Rect box, Color color) {
    final painter = text._painter(color),
        // Laid out by its own, the text may stand apart from the field's, which has its cursor's room and is scrolled.
        own = _lines(
          painter.getBoxesForSelection(_selection),
        ),
        line = boxes.indexOf(box);
    if (line >= 0 && line < own.length) {
      canvas
        ..save()
        ..clipRect(box.inflate(1));
      painter.paint(canvas, box.topLeft - own[line].topLeft);
      canvas.restore();
    }
    painter.dispose();
  }

  // Letters of different styles or directions have boxes of their own.
  static List<Rect> _lines(List<TextBox> boxes) {
    final lines = <Rect>[];
    for (final box in boxes) {
      final rect = box.toRect();
      if (lines.isNotEmpty &&
          rect.center.dy > lines.last.top &&
          rect.center.dy < lines.last.bottom) {
        lines.last = lines.last.expandToInclude(rect);
      } else {
        lines.add(rect);
      }
    }
    return lines;
  }

  @override
  bool operator ==(Object other) =>
      other is FindMatch &&
      other.text.box == text.box &&
      other.text.words == text.words &&
      other.range == range;

  @override
  int get hashCode => Object.hash(text.box, range);
}

/// Every text of [page] that is built, in the order it is read: what a screen reader would be told of, so that no words count that only a part
/// draws twice, that lie behind another page, or that a password hides.
List<FindText> textsOf(RenderObject page) {
  final texts = <FindText>[];
  void visit(RenderObject object) {
    switch (object) {
      case RenderParagraph():
        texts.add(_Paragraph(object));
      case RenderEditable():
        if (!object.obscureText) texts.add(_Field(object));
        return;
      default:
    }
    final children = <RenderObject>[];
    if (object is RenderViewportBase) {
      // It tells a screen reader of them in the order it paints them.
      object.visitChildren((child) {
        if (child is! RenderSliver ||
            child.geometry!.visible ||
            child.geometry!.cacheExtent > 0) {
          children.add(child);
        }
      });
    } else {
      object.visitChildrenForSemantics(children.add);
    }
    (_upwards(object) ? children.reversed : children).forEach(visit);
  }

  visit(page);
  return texts;
}

// Whether what [object] holds goes up from its first child, as a chat's lines do.
bool _upwards(RenderObject object) =>
    switch (object) {
      RenderViewportBase() => object.axisDirection,
      RenderSliver(:final constraints) => applyGrowthDirectionToAxisDirection(
        constraints.axisDirection,
        constraints.growthDirection,
      ),
      _ => null,
    } ==
    AxisDirection.up;

/// Where the words of [query] stand in [texts].
List<FindMatch> matchesOf(List<FindText> texts, FindQuery query) => [
  for (final text in texts)
    for (final range in query.within(text.words))
      if (FindMatch(text, range) case final match when match.boxes.isNotEmpty)
        match,
];

class _Paragraph extends FindText {
  _Paragraph(this.box)
    : super._(box.text.toPlainText(includeSemanticsLabels: false));

  @override
  final RenderParagraph box;

  @override
  List<TextBox> _boxes(TextSelection selection) =>
      box.getBoxesForSelection(selection);

  @override
  TextPainter _painter(Color color) {
    final held = <PlaceholderDimensions>[];
    box.visitChildren((child) {
      final span = (child.parentData! as TextParentData).span;
      if (child is! RenderBox || span == null) return;
      held.add(
        PlaceholderDimensions(
          size: child.size,
          alignment: span.alignment,
          baseline: span.baseline,
          baselineOffset: span.alignment == PlaceholderAlignment.baseline
              ? child.getDryBaseline(
                  child.constraints,
                  span.baseline ?? TextBaseline.alphabetic,
                )
              : null,
        ),
      );
    });
    final limits = box.constraints, cut = box.overflow == TextOverflow.ellipsis;
    return TextPainter(
        text: _inked(box.text, color),
        textAlign: box.textAlign,
        textDirection: box.textDirection,
        textScaler: box.textScaler,
        maxLines: box.maxLines,
        ellipsis: cut ? '…' : null,
        locale: box.locale,
        strutStyle: box.strutStyle,
        textWidthBasis: box.textWidthBasis,
        textHeightBehavior: box.textHeightBehavior,
      )
      ..setPlaceholderDimensions(held)
      ..layout(
        minWidth: limits.minWidth,
        maxWidth: box.softWrap || cut ? limits.maxWidth : double.infinity,
      );
  }
}

class _Field extends FindText {
  _Field(this.box) : super._(box.plainText);

  @override
  final RenderEditable box;

  TextSelectionDelegate get _text => box.textSelectionDelegate;

  @override
  bool get edits => !box.readOnly;

  @override
  void select(TextRange range) => _text.userUpdateTextEditingValue(
    _text.textEditingValue.copyWith(
      selection: TextSelection(
        baseOffset: range.start,
        extentOffset: range.end,
      ),
    ),
    SelectionChangedCause.toolbar,
  );

  @override
  void replaceAll(List<TextRange> ranges, String words) {
    var value = _text.textEditingValue;
    for (final range in ranges.reversed) {
      value = value.replaced(range, words);
    }
    _text.userUpdateTextEditingValue(value, SelectionChangedCause.toolbar);
  }

  @override
  (double, double) get room =>
      (-box.offset.pixels, box.maxScrollExtent - box.offset.pixels);

  @override
  void scroll(double by, {required Duration duration, required Curve curve}) =>
      box.offset.moveTo(
        box.offset.pixels + by,
        duration: duration,
        curve: curve,
      );

  @override
  List<TextBox> _boxes(TextSelection selection) =>
      box.getBoxesForSelection(selection);

  @override
  TextPainter _painter(Color color) {
    // Its cursor's room is no room for words.
    final wide = math.max(0.0, box.constraints.maxWidth - 1 - box.cursorWidth);
    return TextPainter(
      text: _inked(box.text ?? const TextSpan(), color),
      textAlign: box.textAlign,
      textDirection: box.textDirection,
      textScaler: box.textScaler,
      locale: box.locale,
      strutStyle: box.strutStyle,
      textWidthBasis: box.textWidthBasis,
      textHeightBehavior: box.textHeightBehavior,
    )..layout(
      minWidth: wide.isFinite ? wide : 0,
      maxWidth: box.maxLines == 1 ? double.infinity : wide,
    );
  }
}

// [span] with nothing but its letters, in [color].
InlineSpan _inked(InlineSpan span, Color color) => switch (span) {
  TextSpan(:final style, :final children) => TextSpan(
    text: span.text,
    locale: span.locale,
    style: _only(style, color),
    children: [
      if (children != null)
        for (final child in children) _inked(child, color),
    ],
  ),
  _ => span,
};

// What shapes the letters: a foreground, a background or a shadow would show beside the colour.
TextStyle _only(TextStyle? style, Color color) => TextStyle(
  inherit: style?.inherit ?? true,
  color: color,
  fontSize: style?.fontSize,
  fontWeight: style?.fontWeight,
  fontStyle: style?.fontStyle,
  letterSpacing: style?.letterSpacing,
  wordSpacing: style?.wordSpacing,
  textBaseline: style?.textBaseline,
  height: style?.height,
  leadingDistribution: style?.leadingDistribution,
  locale: style?.locale,
  fontFeatures: style?.fontFeatures,
  fontVariations: style?.fontVariations,
  fontFamily: style?.fontFamily,
  fontFamilyFallback: style?.fontFamilyFallback,
);
