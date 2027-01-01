import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show SemanticsRole, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart'
    show RawBoard, RawDateField, RawDateTimeField, RawTagInput, RawTimeField;

import 'screen.dart';
import 'walk.dart' show pageFaults;

/// Words on a page in one size, as they are drawn.
class DrawnWords {
  const DrawnWords(
    this.words,
    this.size,
    this.weight,
    this.line,
    this.box,
    this.part, {
    required this.floats,
    required this.layer,
    required this.pane,
    required this.card,
  });

  final String words;

  /// The letters' size and the height of a line, in the window's points.
  final double size, line;
  final int weight;
  final Rect box;

  /// The parts they lie in, the innermost first.
  final List<String> part;

  /// Whether they are on something that floats over what scrolls.
  final bool floats;

  /// What they are drawn on: the page, or what is open over it.
  final Element? layer;

  /// The pane of the page they are in; null in the side list and the bars.
  final Element? pane;

  /// The question, the message or the task they are a part of.
  final Element? card;
}

/// What is pressed or written in, and is no row of a list.
class DrawnKey {
  const DrawnKey(
    this.label,
    this.kind,
    this.box,
    this.face,
    this.words, {
    required this.choice,
    required this.grows,
    required this.floats,
    this.isField = false,
  });

  final String label;

  /// The look's own part that draws it.
  final String kind;
  final Rect box;

  /// From where to where it is drawn, down its middle; null where nothing but
  /// its words or its sign is.
  final (double, double)? face;
  final DrawnWords? words;

  /// Whether it is one of several to choose from, a tab or a segment: what is
  /// drawn round it says which is chosen.
  final bool choice;

  /// Whether it is a field that grows with what is written in it.
  final bool grows;

  /// Whether it is on something that floats over what scrolls.
  final bool floats;

  /// Whether one writes in it. With nothing written it has no words, and yet is
  /// no key with a sign: such a key may stand inside it, the cross of a tag.
  final bool isField;

  double? get height => face == null ? null : face!.$2 - face!.$1;
}

/// A row of a list: where it lies, where its words begin, from where to where
/// the mark before them is drawn, and where a card it is on may begin and end:
/// its own ground may do so too, or what lies under an open panel.
class DrawnRow {
  const DrawnRow(
    this.label,
    this.box,
    this.words,
    this.mark,
    this.card, {
    this.opens = false,
  });

  final String label;
  final Rect box;
  final double words;
  final (double, double)? mark;
  final (List<double>, List<double>) card;

  /// Whether a press opens what is under it. An arrow before its words is drawn
  /// well inside its own room.
  final bool opens;

  bool get hasArrow => opens && mark != null && mark!.$2 - mark!.$1 < 16;
}

/// The picture of the window.
class _Picture {
  const _Picture(this.pixels, this.width, this.height);

  final Uint8List pixels;
  final int width, height;

  static Future<_Picture> of(WidgetTester tester) async {
    final view = tester.binding.renderViews.first, size = view.size;
    final data = await tester.runAsync(() async {
      // The layer the frame just painted, as a golden file's matcher takes it.
      // ignore: invalid_use_of_protected_member
      final layer = view.debugLayer! as OffsetLayer;
      final image = await layer.toImage(Offset.zero & size);
      final bytes = await image.toByteData();
      image.dispose();
      return bytes!;
    });
    return _Picture(
      Uint8List.sublistView(data!),
      size.width.toInt(),
      size.height.toInt(),
    );
  }

  /// Whether the picture changes from the pixel at [x], [y] to the next one
  /// down, or [across]. A shadow changes little by little, and doesn't count.
  bool changes(int x, int y, {bool across = false}) {
    final (x1, y1) = across ? (x + 1, y) : (x, y + 1);
    if (x < 0 || y < 0 || x1 >= width || y1 >= height) return false;
    final a = (y * width + x) * 4, b = (y1 * width + x1) * 4;
    for (var i = 0; i < 3; i++) {
      if ((pixels[a + i] - pixels[b + i]).abs() >= 6) return true;
    }
    return false;
  }

  /// Whether the pixels at [a] and [b] on the line [y] have one colour, or two
  /// that are [within] so much of each other.
  bool alike(int a, int b, double y, {int within = 6}) {
    if (a < 0 || b < 0 || a >= width || b >= width) return false;
    final line = y.round() * width;
    return [
      for (var i = 0; i < 3; i++)
        (pixels[(line + a) * 4 + i] - pixels[(line + b) * 4 + i]).abs(),
    ].every((step) => step < within);
  }

  /// The changes on the way from [from] to [to], across the line [y].
  List<double> edges(double y, double from, double to) {
    final step = from < to ? 1 : -1;
    return [
      for (var x = from.round(); x != to.round(); x += step)
        if (changes(x, y.round(), across: true)) x + 1,
    ];
  }

  /// How high the face of a key in [box] is drawn: its first and its last edge. A
  /// line that goes on beside the key, clear of the row's [others], is its row's,
  /// unless it looks another there: the key's own edge may lie on a line of the
  /// page's ground. Where a [sign] is all that is its own, it has no face and only
  /// fills its bar.
  (double, double)? faceOf(
    Rect box, {
    bool sign = false,
    List<Rect> others = const [],
  }) {
    final at = box.center.dx.clamp(0, width - 2).round();
    var beside = box.left.round() - 6;
    for (final other
        in others.toList()..sort((a, b) => b.left.compareTo(a.left))) {
      if (!other.overlaps(box) &&
          other.contains(Offset(beside.toDouble(), box.center.dy))) {
        beside = other.left.round() - 6;
      }
    }
    int? first, end, ownFirst, ownEnd;
    for (var y = box.top.round() - 1; y < box.bottom.round() + 1; y++) {
      if (!changes(at, y)) continue;
      first ??= y + 1;
      end = y + 1;
      if (changes(beside, y) &&
          alike(at, beside, y.toDouble()) &&
          alike(at, beside, y + 1)) {
        continue;
      }
      ownFirst ??= y + 1;
      ownEnd = y + 1;
    }
    // Buttons beside each other begin and end on one line, too.
    if (ownFirst != null && (sign || ownEnd! - ownFirst >= 20)) {
      (first, end) = (ownFirst, ownEnd);
    }
    return first == null || end == first
        ? null
        : (first.toDouble(), end!.toDouble());
  }

  /// The first and the last change between [from] and [to], down the line [at]
  /// or [across] on it.
  (double, double)? drawn(
    double at,
    double from,
    double to, {
    bool across = false,
  }) {
    final line = at.round(), last = to.round();
    int? first, end;
    for (var i = from.round(); i < last; i++) {
      if (across ? changes(i, line, across: true) : changes(line, i)) {
        first ??= i + 1;
        end = i + 1;
      }
    }
    return first == null || end == first
        ? null
        : (first.toDouble(), end!.toDouble());
  }
}

/// What is drawn on the page.
class DrawnPage {
  const DrawnPage(this.words, this.keys, this.rows, this.middles);

  final List<DrawnWords> words;
  final List<DrawnKey> keys;
  final List<DrawnRow> rows;

  /// The words in the middle of a wide button.
  final List<DrawnWords> middles;

  /// With [soft] faces nothing is drawn where they end: a key is as high as its
  /// place. On [film] the ground of a row changes its colour.
  static Future<DrawnPage> of(
    WidgetTester tester, {
    bool soft = false,
    bool film = false,
  }) async {
    final view = tester.binding.renderViews.first;
    final window = Offset.zero & view.size;
    // A file's own picture is its row's sign: it is there before the page is
    // read, also where no page before it asked for it.
    await tester.runAsync(
      () => Future.wait([
        for (final element in find.byType(Image).evaluate())
          precacheImage((element.widget as Image).image, element),
      ]),
    );
    await tester.pump();
    final picture = await _Picture.of(tester);
    final signs = <Rect>[], words = wordsOn(tester, signs);
    final keys = <DrawnKey>[], rows = <DrawnRow>[], middles = <DrawnWords>[];
    final typed = <Element>{};
    final pressed = [
      for (final node in heard(tester))
        if (node.getSemanticsData() case final data
            when data.hasAction(SemanticsAction.tap) ||
                data.flagsCollection.isTextField)
          placeOf(node),
    ];
    final scrolls = <SemanticsNode, bool>{};
    // Whether the edge at [x], [y] is of something beside the row [box].
    bool others(Rect box, double x, double y) => [
      ...pressed,
      for (final said in words) said.box,
    ].any((other) => !other.overlaps(box) && other.contains(Offset(x, y)));
    for (final node in heard(tester)) {
      final data = node.getSemanticsData();
      var box = placeOf(node);
      var field = data.flagsCollection.isTextField;
      if (!data.hasAction(SemanticsAction.tap) && !field) continue;
      if (box.isEmpty || !window.overlaps(box)) continue;
      final under = _under(tester, box.center);
      if (under.isEmpty) continue;
      // The hour and the minute of a time are parts of one field, which is
      // measured once.
      if (!data.flagsCollection.isButton) {
        if (_typedField(under.first) case final own?) {
          if (!typed.add(own)) continue;
          box = _placed(own.renderObject! as RenderBox);
          field = true;
        }
      }
      // The entry of a tag input has the room that the tags leave. Without tags
      // it is measured by its field, which is as high as any other.
      if (data.flagsCollection.isTextField) {
        if (_tagInput(under.first) case (final input, final tags)?) {
          if (tags) continue;
          box = _placed(input.renderObject! as RenderBox);
        }
      }
      // What scrolls is not at rest under a bar that floats, and may get fainter
      // there.
      if (_scrolls(node, scrolls) &&
          box.bottom > window.bottom - _roomAtFoot(under.first)) {
        continue;
      }
      // Wider words over it are a notice's.
      final covered = words.any(
        (said) =>
            said.box.contains(box.center) && said.box.width > box.width + 2,
      );
      final inside = [
        for (final said in words)
          if (box.inflate(1).contains(said.box.center) &&
              said.box.width <= box.width + 2)
            said,
      ];
      final label = (data.label.isEmpty ? data.tooltip : data.label)
          .split('\n')
          .first;
      final names = [
        for (final said in inside)
          if (!_initials.hasMatch(said.words) && !_figure.hasMatch(said.words))
            said,
      ];
      final hugs =
          names.length <= 1 &&
          (names.isEmpty || box.width - names.first.box.width <= 96);
      if (names case [final own]
          when !hugs && (own.box.center.dx - box.center.dx).abs() < 4) {
        middles.add(own);
      }
      // A wide key that says one can search looks like a field, and is as high as
      // the page's own.
      final searches = box.width >= 120 && _searches.hasMatch(label);
      final key = box.height <= 64 && (field || hugs);
      if (key || box.height <= 64 && searches) {
        final own = names.firstOrNull;
        var face = picture.faceOf(
          box,
          sign: own == null && !searches,
          others: pressed,
        );
        // Its own letters are no face, and neither is its sign. A face ends under
        // the words, too: an edge over them alone is that of the row before. One
        // end that is the sign's is a face too faint to read there, as white on
        // white glass is.
        if (face case final drawn?) {
          final alone = own == null
              ? drawn.$2 - drawn.$1 <= 22 ||
                    // The hour of a time, over its field's line.
                    inside.any(
                      (said) =>
                          _figure.hasMatch(said.words) &&
                          drawn.$1 > said.box.top - 2,
                    ) ||
                    signs.any(
                      (sign) =>
                          sign.inflate(1).contains(box.center) &&
                          (drawn.$1 >= sign.top - 1 ||
                              drawn.$2 <= sign.bottom + 1),
                    )
              : drawn.$1 > own.box.top - 2 || drawn.$2 < own.box.bottom + 2;
          if (alone || covered) face = null;
          if (soft && face != null) face = (box.top, box.bottom);
        }
        keys.add(
          DrawnKey(
            label,
            searches
                ? 'Search'
                : under
                      .map(_kindOf)
                      .firstWhere((k) => k.isNotEmpty, orElse: () => ''),
            box,
            face,
            own,
            // So is a row of a menu, whose ground says where one is.
            choice:
                data.flagsCollection.isSelected != Tristate.none ||
                data.flagsCollection.isInMutuallyExclusiveGroup ||
                const {
                  SemanticsRole.menuItem,
                  SemanticsRole.menuItemCheckbox,
                  SemanticsRole.menuItemRadio,
                }.contains(data.role),
            grows: data.flagsCollection.isMultiline,
            floats: !_scrolls(node, scrolls),
            isField: field,
          ),
        );
      }
      if (!key &&
          !field &&
          names.isNotEmpty &&
          box.width >= 200 &&
          box.height <= 160 &&
          // A row that a dock cuts off has no edge to read there.
          names.every(
            (said) =>
                said.box.top >= box.top - 1 &&
                said.box.bottom <= box.bottom + 1,
          ) &&
          // What floats over the page is no part of its columns, and neither
          // are the cards of a board, whose columns are cards themselves.
          !names.first.floats &&
          !_onBoard(under.first)) {
        // Words in the middle of a button have no edge, and neither have lines
        // of several lengths under each other there, as where files are added.
        final middle = names.every(
          (said) => (said.box.center.dx - box.center.dx).abs() < 4,
        );
        final starts = {for (final said in names) said.box.left.round()};
        if (middle && starts.length == names.length) continue;
        final start = names
            .map((said) => said.box.left)
            .reduce((a, b) => a < b ? a : b);
        // A chosen row has all the film's colours at once. It is measured on the
        // pages where it isn't chosen.
        if (film && data.flagsCollection.isSelected == Tristate.isTrue) {
          continue;
        }
        final y = box.center.dy;
        rows.add(
          DrawnRow(
            label,
            box,
            start,
            film
                ? _markOnFilm(picture, box, start)
                : _mark(picture, box, start, aside: names.first.pane == null),
            // A card may reach a little further than its row, though not to what
            // stands beside it.
            (
              [
                // The window's own edge is no card's.
                for (final x in picture.edges(
                  y,
                  math.max(2, box.left - 14),
                  box.left + 2,
                ))
                  if (!others(box, x, y)) x,
              ],
              [
                for (final x in picture.edges(y, box.right + 14, box.right - 2))
                  if (!others(box, x, y)) x,
              ],
            ),
            opens: data.flagsCollection.isExpanded != Tristate.none,
          ),
        );
      }
    }
    return DrawnPage(words, keys, rows, middles);
  }
}

// The field of a typed day or time that [element] is a part of; the outer one,
// where a day and a time are one field.
Element? _typedField(Element element) {
  Element? field;
  element.visitAncestorElements((up) {
    if (up.widget is RawDateField ||
        up.widget is RawTimeField ||
        up.widget is RawDateTimeField) {
      field = up;
    }
    return true;
  });
  return field;
}

// The tag input that [element] is a part of, and whether it has tags.
(Element, bool)? _tagInput(Element element) {
  (Element, bool)? input;
  element.visitAncestorElements((up) {
    if (up.widget case RawTagInput(:final values)) {
      input = (up, values.isNotEmpty);
    }
    return input == null;
  });
  return input;
}

bool _onBoard(Element element) {
  var board = false;
  element.visitAncestorElements((up) => !(board = up.widget is RawBoard));
  return board;
}

// The mark before the words of the row [box], over all its height: two faces
// may stand one lower than the other.
(double, double)? _mark(
  _Picture picture,
  Rect box,
  double words, {
  required bool aside,
}) {
  // A chosen row has a ground of its own, which may begin with a round end.
  int groundAt(double y) {
    var start = box.left.round() - 1;
    while (start < words - 3 && !picture.alike(start, words.round() - 3, y)) {
      start++;
    }
    return start;
  }

  final side = aside ? _side(picture, box, words, groundAt) : 0;
  double? from, to;
  for (var y = box.center.dy - 12; y <= box.center.dy + 12; y += 3) {
    if (y < box.top + 2 || y > box.bottom - 2) continue;
    final start = math.max(groundAt(y), side);
    final drawn = picture.drawn(y, start.toDouble(), words - 2, across: true);
    if (drawn == null) continue;
    from = from == null || drawn.$1 < from ? drawn.$1 : from;
    to = to == null || drawn.$2 > to ? drawn.$2 : to;
  }
  return from == null ? null : (from, to!);
}

// In the list beside the page a line may run down the rows' side, and a chosen
// row may have an arrow: narrow, at the row's start and clear of its mark. Where
// that has ended, or the row's start.
int _side(
  _Picture picture,
  Rect box,
  double words,
  int Function(double y) groundAt,
) {
  final begin = box.left.round() - 1, last = words.round() - 3;
  final drawn = <int>{
    for (var y = box.top + 2; y <= box.bottom - 2; y++)
      for (var x = groundAt(y); x < last; x++)
        if (!picture.alike(x, last, y)) x,
  }.toList()..sort();
  if (drawn.isEmpty || drawn.first > box.left + 8) return begin;
  for (var i = 1; i < drawn.length && drawn[i - 1] - drawn.first < 4; i++) {
    if (drawn[i] - drawn[i - 1] >= 8) return drawn[i - 1] + 1;
  }
  return begin;
}

// The same on glass or film, whose colours change along the row: what changes
// little by little from the words on is the ground.
(double, double)? _markOnFilm(_Picture picture, Rect box, double words) {
  final first = box.left.round() - 1, last = words.round() - 3;
  int? from, to;
  for (var y = box.center.dy - 12; y <= box.center.dy + 12; y += 3) {
    if (y < box.top + 2 || y > box.bottom - 2) continue;
    var ground = last;
    // What is no ground, from the words to the start of the row.
    final parts = <(int, int)>[];
    for (var x = last; x >= first; x--) {
      if (picture.alike(x, ground, y, within: 12) ||
          picture.alike(x, last, y)) {
        ground = x;
      } else if (parts.lastOrNull case (final start, final end)
          when start == x + 1) {
        parts.last = (x, end);
      } else {
        parts.add((x, x));
      }
    }
    // What the row stands on, and the line round its card.
    parts.removeWhere((part) => part.$1 == first || part.$2 <= first + 2);
    if (parts.isEmpty) continue;
    // The parts of one mark stand close together, and it begins with a clear step:
    // the ground may be of another colour there than where it ends.
    var start = parts.first.$1;
    for (final part in parts) {
      if (start - part.$2 > 24) break;
      start = part.$1;
    }
    final end = parts.first.$2 + 1;
    while (start < end && picture.alike(start, start - 1, y, within: 12)) {
      start++;
    }
    if (start == end) continue;
    from = from == null ? start : math.min(from, start);
    to = to == null ? end : math.max(to, end);
  }
  return from == null ? null : (from.toDouble(), to!.toDouble());
}

// A teammate's initials in their picture, which a look may letter as [MR] or Qu,
// a file's kind in its mark, and a count or a time.
final _initials = RegExp(
  r'^(\p{Lu}{1,2}|\[\p{Lu}{1,2}\]|\p{Lu}\p{Ll}|[A-Z]{3,4})$',
  unicode: true,
);
final _figure = RegExp(r'^[\d\s.,:/+%hm–-]+$');
final _searches = RegExp(r'^(Search\b|Find a task)');
// What a look's parts to press are called.
final _parts = RegExp(
  r'(Button|Chip|Field|SegmentedControl|Switch|Checkbox|Picker|Select|'
  r'Dropdown|Link|Toggle|Stepper|Composer|Slider|Radio|Tag|Tabs?)$',
);

// Every word asks for the names of all that is over it: a type is asked once.
final _namesOf = <Type, String>{};
String _nameOf(Widget widget) =>
    _namesOf[widget.runtimeType] ??= '${widget.runtimeType}'.split('<').first;

final _isPart = <String, bool>{};
bool _partOf(String name) => _isPart[name] ??= _parts.hasMatch(name);

final _isGroup = <String, bool>{};
bool _groupOf(String name) => _isGroup[name] ??=
    _partOf(name) ||
    name.contains(RegExp('Row|Card|Section|Toast|Bar|Bubble|Head'));

String _kindOf(Element element) {
  var kind = '';
  element.visitAncestorElements((up) {
    final name = _nameOf(up.widget);
    if (name.startsWith('_') ||
        name.startsWith('Raw') ||
        name.startsWith('Stint') ||
        name.startsWith('Focus') ||
        name.contains('Semantics') ||
        !_partOf(name)) {
      return true;
    }
    kind = name;
    return false;
  });
  return kind;
}

// The nearest of [names] over [element]. A route is an _OverlayEntryWidget, what
// an overlay portal shows a _DeferredLayout.
Element? _above(Element element, Set<String> names) {
  Element? found;
  element.visitAncestorElements((up) {
    if (names.contains(_nameOf(up.widget))) found = up;
    return found == null;
  });
  return found;
}

Rect _placed(RenderBox box) =>
    MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);

// Whether [node] is in something that scrolls, asked once of each node of a page.
bool _scrolls(SemanticsNode node, Map<SemanticsNode, bool> asked) {
  final up = node.parent;
  if (up == null) return false;
  return asked[node] ??=
      up.getSemanticsData().scrollPosition != null || _scrolls(up, asked);
}

// How much of a page's foot the look keeps for a bar that floats over it.
double _roomAtFoot(Element element) {
  var room = 0.0;
  element.visitAncestorElements((up) {
    if (up.widget case MediaQuery(:final data)) {
      room = math.max(room, data.padding.bottom);
    }
    return true;
  });
  return room;
}

// What is drawn at [place], the uppermost first.
List<Element> _under(WidgetTester tester, Offset place) => [
  for (final entry in tester.hitTestOnBinding(place).path)
    if (entry.target case final RenderObject target)
      if (target.debugCreator case final DebugCreator creator) creator.element,
];

/// The words on the page; where its signs are drawn goes to [signs].
List<DrawnWords> wordsOn(WidgetTester tester, List<Rect> signs) {
  final all = <DrawnWords>[];
  void add(
    Element element,
    String said,
    TextStyle style,
    TextScaler scaler,
    Rect box,
  ) {
    final text = said.trim();
    if (text.isEmpty) return;
    // Signs are letters of a typeface of their own.
    if ((style.fontFamily ?? '').contains('Icon') ||
        text.runes.every((r) => r >= 0xE000 && r <= 0xF8FF || r >= 0xF0000)) {
      signs.add(box);
      return;
    }
    final size = scaler.scale(style.fontSize ?? 14);
    final part = <String>[];
    element.visitAncestorElements((up) {
      final name = _nameOf(up.widget);
      if (_groupOf(name) && !part.contains(name)) part.add(name);
      return part.length < 6;
    });
    all.add(
      DrawnWords(
        text,
        double.parse(size.toStringAsFixed(2)),
        (style.fontWeight ?? FontWeight.w400).value,
        double.parse(((style.height ?? 0) * size).toStringAsFixed(2)),
        box,
        part,
        floats: Scrollable.maybeOf(element) == null,
        layer: _above(element, const {
          '_OverlayEntryWidget',
          '_DeferredLayout',
        }),
        pane: _above(element, const {'StintPane'}),
        card: _above(element, const {'_NeedRow', 'MessageLine', 'TaskCard'}),
      ),
    );
  }

  for (final element in find.byType(RichText).hitTestable().evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final box = _placed(paragraph);
    final runs = <(String, TextStyle)>[];
    void walk(InlineSpan span, TextStyle over) {
      if (span is! TextSpan) return;
      final style = over.merge(span.style);
      if (span.text case final text? when text.trim().isNotEmpty) {
        runs.add((text, style));
      }
      for (final child in span.children ?? const <InlineSpan>[]) {
        walk(child, style);
      }
    }

    walk(paragraph.text, const TextStyle());
    for (final (text, style) in runs) {
      add(element, text, style, paragraph.textScaler, box);
    }
  }
  for (final element in find.byType(EditableText).hitTestable().evaluate()) {
    final field = element.widget as EditableText;
    add(
      element,
      field.controller.text,
      field.style,
      field.textScaler ?? MediaQuery.textScalerOf(element),
      _placed(element.renderObject! as RenderBox),
    );
  }
  return all;
}

/// Each page of Stint and each state of it that one can reach: its name, what
/// opens it, and what is pressed on it then. What isn't there at a width, or
/// stands open already, is passed over.
List<(String name, String query, List<Pattern> presses)> statesOf(
  StintWords w,
) {
  Pattern tab(String name) => RegExp('^${RegExp.escape(name)}(\$|[,،]|\n)');
  return [
    ('Today', 'today', []),
    ('Today, a question answered', 'today', [w.keep]),
    ('Today, New', 'today', [w.startNew]),
    ('Tasks', 'tasks', []),
    ('Tasks as a list', 'tasks&layout=list', []),
    ('Tasks, the filters', 'tasks', [starting(w.filters)]),
    ('a new task', 'tasks', [w.newTask]),
    ('a task', 'detail', []),
    ('a task\'s comments', 'comments', []),
    ('Projects', 'projects', []),
    ('the team', 'team', []),
    ('a project', 'project&id=guide', []),
    ('a project, a question answered', 'project&id=guide', [w.keep]),
    ('a project\'s tasks', 'project&id=guide', [tab(w.tasks)]),
    ('a project\'s files', 'project&id=guide', [starting(w.files)]),
    ('a project changed', 'project&id=guide', [w.editProject]),
    ('the chats', 'chats', []),
    ('a chat', 'chat&id=quill', []),
    ('a chat with a question', 'chat&id=tally', []),
    ('a chat, a question answered', 'chat&id=tally', [w.saveBoth]),
    ('a chat, speaking', 'chat&id=quill', [w.speak]),
    ('a chat with a teammate', 'chat&id=noor', []),
    ('a new chat', 'chat&id=new', []),
    ('Time', 'time', []),
    ('a new entry', 'time', [w.addEntry]),
    ('the report', 'report', []),
    ('Settings', 'settings', []),
    ('Search', 'today', [starting(w.searchOrAsk)]),
  ];
}

/// The rules every look keeps on every page, in every state:
///
/// - a key in a line of words has the size of the words;
/// - in one row all keys have one height, and so have all keys of one kind on
///   a page;
/// - the lists of one column share their edges, their marks a line and their
///   words another;
/// - words under each other begin on one line, or clearly on two;
/// - a notice is no wider than its words need, stands in the middle of the
///   page, and lies over no key.
///
/// [unless] holds what a look does otherwise on purpose: a piece of the line
/// that says it, and the reason.
///
/// [soft] is for a look whose keys are shaded without an edge, as clay is, and
/// [film] for one on glass or film whose colours change along a row.
///
/// With [roles], a look's own table of sizes at a width, every word on a page
/// has the size and the weight of one of them.
///
/// With `--dart-define=SHEET=<folder>` it writes down what it read there, a
/// file for each width: every word with its size, weight and line and the parts
/// it is in, every key with its height, and every row with its edges.
void checkSizes(
  StudioTester studio, {
  bool soft = false,
  bool film = false,
  Map<String, String> unless = const {},
  Map<String, (double size, Set<int> weights)> Function(double width)? roles,
}) {
  const w = StintWords();
  const sheet = String.fromEnvironment('SHEET');
  final used = <String>{};

  for (final (width, height) in [
    (402.0, 1800.0),
    (834.0, 1800.0),
    (1440.0, 1400.0),
  ]) {
    testWidgets('sizes and edges agree at ${width.round()}', (tester) async {
      await mouseOn(tester, width);
      // Each fault once, with the states it is in.
      final faults = <String, List<String>>{};
      final written = <Map<String, Object?>>[];
      for (final (name, query, presses) in statesOf(w)) {
        for (final empty in [false, if (presses.isEmpty) true]) {
          if (empty &&
              !const {
                'today',
                'tasks',
                'projects',
                'chats',
                'time',
              }.contains(query)) {
            continue;
          }
          await studio.open(
            tester,
            'page=$query',
            width: width,
            height: height,
            step: 300,
            repository: empty
                ? StintRepository(clock: () => studyMorning, empty: true)
                : null,
          );
          var there = true;
          for (final label in presses) {
            if (query == 'today' && label == w.keep) {
              await ask(tester, w.questionOn(CardKind.names));
            }
            if (control(label).evaluate().isEmpty) {
              there = false;
              break;
            }
            await press(tester, label, step: 300);
          }
          if (!there) continue;
          // A task's page turns once it has its words.
          await settle(tester, 300, 100);
          final page = await DrawnPage.of(tester, soft: soft, film: film);
          final at = '$name${empty ? ', with nothing in it' : ''}';
          for (final fault in [
            ..._lines(page),
            ...heightFaults(page),
            ..._starts(page),
            ..._edges(page),
            ..._notice(tester, page, w),
            ...pageFaults(
              tester,
              language: StintLanguage.en,
              width: width,
              counts: const {'today', 'time', 'report'}.contains(query),
              place:
                  presses.isEmpty &&
                  const {
                    'today',
                    'tasks',
                    'projects',
                    'chats',
                    'time',
                    'settings',
                  }.contains(query),
            ),
            if (roles != null) ..._strays(page, roles(width)),
          ]) {
            final why = unless.keys.where(fault.contains);
            used.addAll(why);
            if (why.isEmpty) (faults[fault] ??= []).add(at);
          }
          if (sheet.isNotEmpty) written.add(_written(at, page));
        }
      }
      if (sheet.isNotEmpty) {
        File('$sheet/sizes_${width.round()}.json')
          ..createSync(recursive: true)
          ..writeAsStringSync(jsonEncode(written));
      }
      if (faults.isEmpty) return;
      fail(
        [
          for (final MapEntry(key: fault, value: states) in faults.entries)
            '$fault (${states.take(3).join('; ')}'
                '${states.length > 3 ? ' and ${states.length - 3} more' : ''})',
        ].join('\n'),
      );
    }, variant: deviceAt(width));
  }

  tearDownAll(() {
    // An exception that nothing needs any more goes.
    for (final (said, why) in unless.entries.map((e) => (e.key, e.value))) {
      if (!used.contains(said)) debugPrint('unless "$said" ($why): not needed');
    }
  });
}

String _n(double v) => v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1);

bool _onOneLine(Rect a, Rect b) => (a.center.dy - b.center.dy).abs() <= 3;

double _between(Rect a, Rect b) =>
    a.left > b.left ? a.left - b.right : b.left - a.right;

// Words that have no role of the look's.
Iterable<String> _strays(
  DrawnPage page,
  Map<String, (double size, Set<int> weights)> roles,
) sync* {
  final said = <String>{};
  for (final word in page.words) {
    if (_initials.hasMatch(word.words) ||
        roles.values.any(
          (role) =>
              (role.$1 - word.size).abs() < .1 && role.$2.contains(word.weight),
        )) {
      continue;
    }
    final size = '${_n(word.size)} in weight ${word.weight}';
    if (said.add(size)) yield 'role: none has $size, as "${word.words}" does';
  }
}

// A key in a line of words.
Iterable<String> _lines(DrawnPage page) sync* {
  for (final key in page.keys) {
    final own = key.words;
    if (own == null) continue;
    for (final said in page.words) {
      if (page.keys.any((k) => k.box.inflate(1).contains(said.box.center)) ||
          _initials.hasMatch(said.words) ||
          _figure.hasMatch(said.words) ||
          !_onOneLine(own.box, said.box) ||
          // What is open over the page is in no line with it, nor is the list
          // beside it.
          own.layer != said.layer ||
          own.pane != said.pane) {
        continue;
      }
      final gap = _between(own.box, said.box);
      if (gap < -1 || gap > 40) continue;
      if ((own.size - said.size).abs() > .1) {
        yield 'line: "${own.words}" is ${_n(own.size)} beside '
            '"${said.words}" of ${_n(said.size)}';
      }
    }
  }
}

/// What is wrong with the heights of the keys on [page]: in one row all have
/// one, and so have all of one kind.
Iterable<String> heightFaults(DrawnPage page) sync* {
  final faced = [
    for (final key in page.keys)
      if (key.height case final height? when !key.choice && !key.grows)
        // A round button over the page may lie on it.
        if (!page.keys.any(
          (over) =>
              over.floats && !key.floats && over.box.contains(key.box.center),
        ))
          // An edge found in the picture is a pixel to either side of its own.
          (key, (height - key.box.height).abs() <= 1 ? key.box.height : height),
  ];
  for (final (i, (a, high)) in faced.indexed) {
    for (final (b, other) in faced.skip(i + 1)) {
      if (!_onOneLine(a.box, b.box) || _oneHeight((a, high), (b, other))) {
        continue;
      }
      final gap = _between(a.box, b.box);
      if (gap < -1 || gap > 24) continue;
      yield 'row: "${a.label}" is ${_n(high)} high beside "${b.label}" of '
          '${_n(other)}';
    }
  }
  final kinds = <String, List<(DrawnKey, double)>>{};
  for (final (key, height) in faced) {
    if (key.kind.isEmpty) continue;
    final signed = key.words == null && key.kind != 'Search';
    final sort = [
      key.kind,
      if (signed) key.isField ? 'with nothing in it' : 'with a sign',
    ].join(' ');
    (kinds[sort] ??= []).add((key, height.roundToDouble()));
  }
  for (final MapEntry(key: kind, value: keys) in kinds.entries) {
    if (keys.every((a) => keys.every((b) => _oneHeight(a, b)))) continue;
    final heights = <int, DrawnKey>{};
    for (final (key, height) in keys) {
      heights.putIfAbsent(height.toInt(), () => key);
    }
    final sorted = heights.keys.toList()..sort();
    yield 'kind: $kind is '
        '${sorted.map((h) => '$h ("${heights[h]!.label}")').join(' and ')} high';
  }
}

/// Whether two keys have one height, to a pixel: the one taken for theirs, or
/// that of their places and of what is drawn in them. Of a pale edge between two
/// pixels the picture shows one more here than there.
bool _oneHeight((DrawnKey, double) a, (DrawnKey, double) b) {
  final (one, high) = a;
  final (other, next) = b;
  return (high - next).abs() <= 1 ||
      (one.box.height - other.box.height).abs() < .5 &&
          (one.height! - other.height!).abs() <= 1;
}

// Words of one card under each other that miss each other by a hair.
Iterable<String> _starts(DrawnPage page) sync* {
  bool first(DrawnWords word) => !page.words.any(
    (other) =>
        other != word &&
        _onOneLine(other.box, word.box) &&
        other.box.left < word.box.left &&
        _between(other.box, word.box) < 24,
  );
  final said = [
    for (final word in page.words)
      if (word.card != null &&
          first(word) &&
          !page.middles.contains(word) &&
          !_initials.hasMatch(word.words) &&
          !page.keys.any(
            (key) =>
                key.face != null &&
                key.box.inflate(1).contains(word.box.center),
          ))
        word,
  ];
  for (final over in said) {
    DrawnWords? under;
    for (final word in said) {
      final gap = word.box.top - over.box.bottom;
      if (word.card != over.card || gap < -2 || gap > 40) continue;
      if (word.box.left > over.box.right || word.box.right < over.box.left) {
        continue;
      }
      if (under == null || word.box.top < under.box.top) under = word;
    }
    if (under == null) continue;
    final off = (under.box.left - over.box.left).abs();
    // Words in the middle and words at the end have no start to share.
    if (off <= .5 ||
        off > 6 ||
        (under.box.center.dx - over.box.center.dx).abs() <= 1 ||
        (under.box.right - over.box.right).abs() <= .5) {
      continue;
    }
    yield 'words: "${under.words}" begins at ${_n(under.box.left)} under '
        '"${over.words}" at ${_n(over.box.left)}';
  }
}

// Whether two places are neither the same nor clearly two.
bool _almost(double a, double b) => (a - b).abs() > 1 && (a - b).abs() < 14;

// The places that miss each other by a little, with the first row at each.
String? _missing(Iterable<(double?, String)> places) {
  final at = <double, String>{};
  for (final (place, label) in places) {
    if (place != null) at.putIfAbsent(place, () => label);
  }
  final sorted = at.keys.toList()..sort();
  final missed = <double>{
    for (var i = 1; i < sorted.length; i++)
      if (_almost(sorted[i - 1], sorted[i])) ...[sorted[i - 1], sorted[i]],
  };
  return missed.isEmpty
      ? null
      : [for (final place in missed) '${_n(place)} ("${at[place]}")']
            .join(', ');
}

// The same for cards: they agree where one of their edges is common to all.
String? _apart(List<(List<double>, String)> cards) {
  cards = [
    for (final card in cards)
      if (card.$1.isNotEmpty) card,
  ];
  if (cards.isEmpty) return null;
  final shared = cards.first.$1.any(
    (edge) => cards.every(
      (card) => card.$1.any((other) => (other - edge).abs() <= 1),
    ),
  );
  return shared
      ? null
      : _missing([for (final (edges, label) in cards) (edges.first, label)]);
}

// Lists under each other.
Iterable<String> _edges(DrawnPage page) sync* {
  final columns = <List<DrawnRow>>[];
  for (final row in page.rows) {
    bool over(DrawnRow other) {
      final (a, b) = (row.box, other.box);
      final shared =
          (a.right < b.right ? a.right : b.right) -
          (a.left > b.left ? a.left : b.left);
      return shared >= .6 * a.width && shared >= .6 * b.width;
    }

    final column = columns.where((rows) => over(rows.first)).firstOrNull;
    column == null ? columns.add([row]) : column.add(row);
  }
  for (final rows in columns) {
    final marked = rows.where((row) => row.mark != null);
    // Marks of two sizes share their middle or their start, and so do arrows.
    String? missed(Iterable<DrawnRow> rows) =>
        _missing([for (final row in rows) (row.mark!.$1, row.label)]) == null
        ? null
        : _missing([
            for (final row in rows)
              ((row.mark!.$1 + row.mark!.$2) / 2, row.label),
          ]);
    for (final (edge, apart) in [
      (
        'cards begin',
        _apart([for (final row in rows) (row.card.$1, row.label)]),
      ),
      ('cards end', _apart([for (final row in rows) (row.card.$2, row.label)])),
      (
        'words after a mark begin',
        _missing([for (final row in marked) (row.words, row.label)]),
      ),
      (
        'words without a mark begin',
        _missing([
          for (final row in rows)
            if (row.mark == null) (row.words, row.label),
        ]),
      ),
      ('marks have their middle', missed(marked.where((row) => !row.hasArrow))),
      ('arrows have their middle', missed(marked.where((row) => row.hasArrow))),
    ]) {
      if (apart != null) yield 'edge: $edge at $apart';
    }
  }
}

// What was done, said in passing, with its way back.
Iterable<String> _notice(
  WidgetTester tester,
  DrawnPage page,
  StintWords w,
) sync* {
  final undo = page.words.where((said) => said.words == w.undo);
  for (final act in undo) {
    final words = [
      for (final said in page.words)
        if (said != act &&
            said.floats &&
            act.floats &&
            _onOneLine(said.box, act.box) &&
            // Another key of its own says nothing of what was done.
            !page.keys.any((key) => key.words == said))
          said,
    ];
    if (words.isEmpty) continue;
    final said = words.reduce(
      (a, b) => _between(a.box, act.box) < _between(b.box, act.box) ? a : b,
    );
    final hole = _between(said.box, act.box);
    if (hole > 40) {
      yield 'notice: ${_n(hole)} between "${said.words}" and "${act.words}"';
    }
    final panes = [
      for (final pane in tester.widgetList<StintPane>(find.byType(StintPane)))
        if (pane.kind == StintPaneKind.body)
          tester.getRect(find.byWidget(pane)),
    ];
    final middle = panes.isEmpty
        ? tester.binding.renderViews.first.size.width / 2
        : panes.first.center.dx;
    var from = said.box.left < act.box.left ? said.box.left : act.box.left;
    var to = said.box.right > act.box.right ? said.box.right : act.box.right;
    // Its other keys, which close it, go on from there.
    final own = <DrawnKey>{};
    for (final key in page.keys) {
      final beside = Rect.fromLTRB(from, act.box.top, to, act.box.bottom);
      if (!key.floats ||
          key.box.contains(act.box.center) ||
          !_onOneLine(key.box, act.box) ||
          key.box.overlaps(beside) ||
          _between(key.box, beside) > 40) {
        continue;
      }
      own.add(key);
      // A sign that closes it stands over against the one at its start.
      final words = key.words?.box;
      if (words == null) continue;
      if (words.left < from) from = words.left;
      if (words.right > to) to = words.right;
    }
    // What floats at the page's foot stays free.
    final place = Rect.fromLTRB(from, act.box.top - 6, to, act.box.bottom + 6);
    for (final key in page.keys) {
      if (key.floats &&
          key.label != act.words &&
          !own.contains(key) &&
          key.box.overlaps(place)) {
        yield 'notice: "${said.words}" lies over "${key.label}"';
      }
    }
    final off = (from + to) / 2 - middle;
    if (off.abs() > 12) {
      yield 'notice: "${said.words}" stands ${_n(off)} beside the middle of '
          'the page';
    }
  }
}

Map<String, Object?> _written(String at, DrawnPage page) {
  List<double> box(Rect r) => [
    for (final v in [r.left, r.top, r.width, r.height])
      double.parse(v.toStringAsFixed(1)),
  ];
  return {
    'page': at,
    'words': [
      for (final said in page.words)
        {
          'words': said.words,
          'size': said.size,
          'weight': said.weight,
          'line': said.line,
          'box': box(said.box),
          'part': said.part,
        },
    ],
    'keys': [
      for (final key in page.keys)
        {
          'label': key.label,
          'kind': key.kind,
          'box': box(key.box),
          'height': key.height,
          'size': key.words?.size,
        },
    ],
    'rows': [
      for (final row in page.rows)
        {
          'label': row.label,
          'box': box(row.box),
          'words': row.words,
          'mark': row.mark == null ? null : [row.mark!.$1, row.mark!.$2],
          'card': [row.card.$1.firstOrNull, row.card.$2.firstOrNull],
        },
    ],
  };
}
