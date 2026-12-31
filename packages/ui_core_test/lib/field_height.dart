/// A test for a design system's fields of one line, such as a text field, a select or a date field: they must all have
/// the same height, also with a button, an icon or a tag in them.
///
/// What is in a field must not fill its whole height. For this, a field called `text field with a button` is compared
/// with the one called `text field`, so give both.
///
/// A button with a background or a border, with an icon or a text, must have the same space after it as above and below
/// it, in both text directions, and the text must end before it. Give an icon button a child that draws nothing, such as
/// a `SizedBox`: only its surface is measured.
///
/// A screen reader must find a text field as high as it is drawn, except for its border.
///
/// ```dart
/// testFieldHeight(
///   loadFonts: () => loadFontManifest(package: 'planner_ui'),
///   app: (child) => PlannerApp(home: child),
///   fields: {
///     'text field': () => const PlannerTextField(),
///     'text field with a button': () => PlannerTextField(
///       trailing: PlannerIconButton(semanticLabel: 'Send', onPressed: () {}),
///     ),
///     'tag input with a tag': () => PlannerTagInput(
///       options: const ['Hall'],
///       values: const ['Hall'],
///       onChanged: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'dart:math' as math;
import 'dart:typed_data' show ByteData;
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RenderTapTargetPadding;

/// Tests that all [fields] are as high as the first one, with a finger and a mouse, and with text of 200 %.
///
/// Build each without a label, a help and an error. If the theme has different sizes for a finger and a mouse, make it
/// inside [app]. Test fields with a height of their own, such as a search bar, in a second call.
///
/// What is in a field must be 4 pixels or more from the top or from the bottom; one that touches only one of them isn't
/// found. [onEdge] names the fields in which it can touch both. [loadFonts] loads the design system's fonts.
///
/// The surface of a button is found in the picture, by its edges. Where these are soft or many, as with a shadow or a
/// bevel, name in [faces] the widgets that draw it: the largest of them at the end of the field is measured.
///
/// The texts of the fields must start on one line, unless an icon or a tag is before them. [ownStart] names the fields
/// that start elsewhere. [lists] names the fields with a list of options, whose rows must start on that line too.
///
/// [border] is how thick the border is that a screen reader may leave out, also one that is drawn with letters.
void testFieldHeight({
  required Widget Function(Widget child) app,
  required Map<String, Widget Function()> fields,
  required Future<void> Function() loadFonts,
  Set<String> onEdge = const {},
  Set<Type> faces = const {},
  double border = 2,
  Set<String> ownStart = const {},
  Set<String> lists = const {},
}) {
  assert(fields.length > 1, 'Name the fields that are as high as each other.');
  assert(
    onEdge.every(fields.containsKey),
    'Each name in onEdge is one of the fields.',
  );
  assert(
    ownStart.every(fields.containsKey),
    'Each name in ownStart is one of the fields.',
  );
  assert(
    lists.every(fields.containsKey),
    'Each name in lists is one of the fields.',
  );
  final first = fields.keys.first;
  setUpAll(loadFonts);
  for (final letters in const [1.0, 2.0]) {
    testWidgets('fields are as high as a $first'
        '${letters == 1 ? '' : ', letters twice as large'}', (tester) async {
      final high = <String, double>{}, drawn = <String, double>{};
      for (final MapEntry(key: name, value: field) in fields.entries) {
        final box = await _show(tester, app, field, letters);
        high[name] = box.size.height;
        drawn[name] = (await _picture(tester, box)).drawnHeight;
      }
      await _clear(tester);
      final line = high[first]!;
      expect(
        [
          for (final MapEntry(key: name, value: height) in high.entries)
            if ((height - line).abs() > .5)
              '$name: ${height.toStringAsFixed(1)}',
        ],
        isEmpty,
        reason: 'The $first is ${line.toStringAsFixed(1)} high',
      );
      // The room for a finger round a field may hide how high its box is drawn. A
      // field with a line under it has none.
      final edge = drawn[first]!;
      if (edge < line / 2) return;
      expect(
        [
          for (final MapEntry(key: name, value: height) in drawn.entries)
            if (!onEdge.contains(name) && (height - edge).abs() > 1)
              '$name: ${height.toStringAsFixed(1)}',
        ],
        isEmpty,
        reason: 'The $first is ${edge.toStringAsFixed(1)} high as it is drawn',
      );
    }, variant: _sizes);
  }

  testWidgets('a screen reader finds a text field as high as it is drawn', (
    tester,
  ) async {
    final low = <String>[];
    for (final MapEntry(key: name, value: field) in fields.entries) {
      final box = await _show(tester, app, field, 1);
      final found = _textFieldIn(box);
      if (found == null) continue;
      final high = math.min(
        box.size.height,
        (await _picture(tester, box)).drawnHeight,
      );
      if (found.height < high - 2 * border - .5) {
        low.add(
          '$name: ${found.height.toStringAsFixed(1)} '
          'of ${high.toStringAsFixed(1)}',
        );
      }
    }
    await _clear(tester);
    expect(low, isEmpty);
  }, variant: _sizes);

  // Each field with something in it, and the same one without.
  final pairs = {
    for (final name in fields.keys)
      if (!onEdge.contains(name))
        if (fields.keys.where((other) => name.startsWith('$other with '))
            case final plain when plain.isNotEmpty)
          name: plain.first,
  };
  for (final letters in pairs.isEmpty ? const <double>[] : const [1.0, 2.0]) {
    testWidgets(
      'what lies in a field leaves its edge free${letters == 1 ? '' : ', letters twice as large'}',
      (tester) async {
        final close = <String>[];
        for (final MapEntry(key: name, value: plain) in pairs.entries) {
          Future<_Picture> shot(String name) async => _picture(
            tester,
            await _show(tester, app, fields[name]!, letters),
          );
          final without = await shot(plain);
          final box = await _show(tester, app, fields[name]!, letters);
          final room = math.max(
            (await _picture(tester, box)).roomAgainst(without),
            _roomOfParts(box) ?? 0,
          );
          if (room < _free - .25) {
            close.add('$name: ${room.toStringAsFixed(1)}');
          }
        }
        await _clear(tester);
        expect(
          close,
          isEmpty,
          reason: 'It stands $_free or more from the edge',
        );
      },
      variant: _sizes,
    );
  }
  for (final direction in TextDirection.values) {
    testWidgets('the text of a field starts where the text of a $first does, '
        '${direction.name}', (tester) async {
      final rtl = direction == TextDirection.rtl;
      Widget turned(Widget child) =>
          app(Directionality(textDirection: direction, child: child));
      final starts = <String, double>{};
      for (final MapEntry(key: name, value: field) in fields.entries) {
        // Its first text is the tag's.
        if (name.endsWith(' with a tag')) continue;
        final box = await _show(tester, turned, field, 1);
        // An address or a number can be written from left to right in any
        // language.
        final reads = _entryIn(box)?.textDirection ?? direction;
        final text = _textIn(box, fromRight: rtl);
        if (text == null || reads != direction) continue;
        final wide = box.size.width;
        final start = rtl ? wide - text.right : text.left;
        if (name != first &&
            (await _picture(tester, box)).isMarkedBefore(text, atRight: rtl)) {
          continue;
        }
        starts[name] = start;
      }
      await _clear(tester);
      final line = starts[first];
      if (line == null) return;
      expect(
        [
          for (final MapEntry(key: name, value: start) in starts.entries)
            if (!ownStart.contains(name) && (start - line).abs() > .5)
              '$name: ${start.toStringAsFixed(1)}',
        ],
        isEmpty,
        reason: 'In a $first it starts at ${line.toStringAsFixed(1)}',
      );
    }, variant: _sizes);
  }

  for (final direction
      in lists.isEmpty ? const <TextDirection>[] : TextDirection.values) {
    testWidgets('the rows of a list start where the text of its field does, '
        '${direction.name}', (tester) async {
      final rtl = direction == TextDirection.rtl;
      // Away from the window's edge, where a list keeps a distance.
      Widget turned(Widget child) => app(
        Directionality(
          textDirection: direction,
          child: Padding(padding: const EdgeInsets.all(40), child: child),
        ),
      );
      final apart = <String>[];
      for (final name in lists) {
        final box = await _show(tester, turned, fields[name]!, 1);
        final before = _textsOutside(tester, box).keys.toSet();
        await tester.tapAt(box.localToGlobal(box.size.center(Offset.zero)));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        final rows = [
          for (final MapEntry(key: text, value: at) in _textsOutside(
            tester,
            box,
          ).entries)
            if (!before.contains(text))
              rtl ? box.size.width - at.right : at.left,
        ];
        final text = _textIn(box, fromRight: rtl);
        if (rows.isEmpty || text == null) {
          apart.add(
            '$name: ${rows.isEmpty ? 'no list opens' : 'no text in the field'}',
          );
          continue;
        }
        final row = rows.reduce(math.min);
        final line = rtl ? box.size.width - text.right : text.left;
        if ((row - line).abs() > .5) {
          apart.add(
            '$name: ${row.toStringAsFixed(1)}, '
            'its text ${line.toStringAsFixed(1)}',
          );
        }
      }
      await _clear(tester);
      expect(apart, isEmpty);
    }, variant: _sizes);
  }

  final buttons = {
    for (final name in fields.keys)
      if (name.split(' with a button') case [final plain, _]
          when fields.containsKey(plain))
        name: plain,
  };
  if (buttons.isEmpty) return;
  for (final direction in TextDirection.values) {
    testWidgets(
      'a button with a face stands as far from the end as from the top, '
      '${direction.name}',
      (tester) async {
        Widget turned(Widget child) =>
            app(Directionality(textDirection: direction, child: child));
        final apart = <String>[];
        for (final MapEntry(key: name, value: plain) in buttons.entries) {
          final empty = await _show(tester, turned, fields[plain]!, 1);
          final without = await _picture(tester, empty);
          final field = without.drawnBox;
          final box = await _show(tester, turned, fields[name]!, 1);
          final picture = await _picture(tester, box);
          final rtl = direction == TextDirection.rtl;
          if (field == null || !picture.hasEnd(field, atLeft: rtl)) continue;
          var atLeft = rtl;
          var face = faces.isEmpty
              ? _faceIn(box, picture, without, field, atLeft: rtl)
              : _boxOf(box, faces, field, atLeft: rtl);
          if (face == null && faces.isNotEmpty) {
            // An amount or an address reads from left to right in any language.
            atLeft = !rtl;
            face = _boxOf(box, faces, field, atLeft: atLeft);
          }
          if (face == null) {
            if (faces.isNotEmpty) apart.add('$name: none of $faces in it');
            continue;
          }
          final end = atLeft
              ? face.left - field.left
              : field.right - face.right;
          final top = face.top - field.top, foot = field.bottom - face.bottom;
          // Rounding to whole pixels can leave one pixel more below than above.
          // A label can be above the field.
          final over = (top - foot).abs() <= 1
              ? (top + foot) / 2
              : math.min(top, foot);
          if ((end - over).abs() > .5) {
            apart.add(
              '$name: ${end.toStringAsFixed(1)} at its end, '
              '${over.toStringAsFixed(1)} over it',
            );
          }
          final words = _wordsIn(box);
          final under = words == null
              ? 0.0
              : atLeft
              ? face.right - words.left
              : words.right - face.left;
          if (under > .5) {
            apart.add(
              '$name: its words run ${under.toStringAsFixed(1)} under it',
            );
          }
        }
        await _clear(tester);
        expect(apart, isEmpty);
      },
      variant: _sizes,
    );
  }
}

const _free = 4.0;

const _ratio = 2.0;

// A finger's sizes and a pointer's.
const _sizes = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.macOS,
});

// Puts the field on a page, as high as it likes.
Future<RenderRepaintBoundary> _show(
  WidgetTester tester,
  Widget Function(Widget child) app,
  Widget Function() field,
  double letters,
) async {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = letters;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final box = GlobalKey();
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    app(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          // As wide for its letters, so that no field's words need a second line.
          width: 360 * letters,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [RepaintBoundary(key: box, child: field())],
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return box.currentContext!.findRenderObject()! as RenderRepaintBoundary;
}

// How far the drawn boxes of the controls in the field stand from its top and its
// foot. It parts a button from its shadow, which may fall on the edge.
double? _roomOfParts(RenderBox field) {
  final rooms = <double>[];
  bool holdsWords(RenderObject part) {
    var found = part is RenderEditable;
    part.visitChildren((child) => found = found || holdsWords(child));
    return found;
  }

  void visit(RenderObject part) {
    if (part case RenderTapTargetPadding(:final child?)
        when !holdsWords(child)) {
      final box =
          child.localToGlobal(Offset.zero, ancestor: field) & child.size;
      rooms.add(math.min(box.top, field.size.height - box.bottom));
      return;
    }
    part.visitChildren(visit);
  }

  visit(field);
  return rooms.isEmpty ? null : rooms.reduce(math.min);
}

// The surface of the button in the second half of the field: the largest box
// whose edges are seen above it and at both sides. The area that can be pressed
// and the space for a shadow have no such edges.
Rect? _faceIn(
  RenderBox box,
  _Picture picture,
  _Picture without,
  Rect field, {
  required bool atLeft,
}) {
  final framed = <Rect>[];
  void visit(RenderObject part) {
    if (part is RenderBox && part.hasSize) {
      final at = part.localToGlobal(Offset.zero, ancestor: box) & part.size;
      final half = atLeft
          ? at.right < field.center.dx
          : at.left > field.center.dx;
      if (half &&
          at.shortestSide >= 20 &&
          at.height <= field.height + .5 &&
          picture.isFramed(at, without, field, atLeft: atLeft)) {
        framed.add(at);
      }
    }
    part.visitChildren(visit);
  }

  visit(box);
  if (framed.isEmpty) return null;
  double area(Rect box) => box.width * box.height;
  framed.sort((a, b) => area(a).compareTo(area(b)));
  // Take one that is as high as the field only when there is no lower one: an
  // area that ends at a line in the field looks like a surface.
  final lower = [
    for (final at in framed)
      if (at.height < field.height - .5) at,
  ];
  final faces = lower.isEmpty ? framed : lower;
  // The space after or above a surface can end at the edge of the field, which
  // is an edge too. Both start in the same place, and the surface is the
  // smaller one.
  double startOf(Rect box) => atLeft ? box.right : box.left;
  final start = startOf(faces.last);
  return faces.firstWhere((at) => (startOf(at) - start).abs() <= .5);
}

// The largest box of a widget of one of the [types] in the second half of the
// field.
Rect? _boxOf(
  RenderBox box,
  Set<Type> types,
  Rect field, {
  required bool atLeft,
}) {
  Rect? found;
  for (final element
      in find
          .byWidgetPredicate((widget) => types.contains(widget.runtimeType))
          .evaluate()) {
    final part = element.renderObject! as RenderBox;
    final at = part.localToGlobal(Offset.zero, ancestor: box) & part.size;
    final half = atLeft
        ? at.right < field.center.dx
        : at.left > field.center.dx;
    if (half && at.longestSide > (found?.longestSide ?? 0)) found = at;
  }
  return found;
}

// The first text in the field: what can be edited, or a tag or a prefix before it,
// or else the first letters or figures of its lowest line. A label is above it.
Rect? _textIn(RenderBox box, {required bool fromRight}) {
  // Flutter leaves room for the caret at the right end of a text.
  final entry = _wordsIn(box, caret: fromRight);
  final lines = <Rect>[];
  void visit(RenderObject part) {
    if (part is RenderParagraph) {
      final said = part.text.toPlainText();
      if (_letters.hasMatch(said)) {
        lines.add(part.localToGlobal(Offset.zero, ancestor: box) & part.size);
      }
    }
    part.visitChildren(visit);
  }

  visit(box);
  if (entry != null) lines.add(entry);
  if (lines.isEmpty) return null;
  final middle =
      entry?.center.dy ?? lines.map((line) => line.center.dy).reduce(math.max);
  return lines
      .where((line) => (line.center.dy - middle).abs() < 8)
      .reduce(
        (a, b) => (fromRight ? b.right > a.right : b.left < a.left) ? b : a,
      );
}

// The texts that aren't in the field, and where they are, seen from it.
Map<RenderParagraph, Rect> _textsOutside(WidgetTester tester, RenderBox box) {
  bool isInside(RenderObject? part) =>
      part != null && (part == box || isInside(part.parent));
  return {
    for (final part in tester.allRenderObjects.whereType<RenderParagraph>())
      if (part.hasSize &&
          _letters.hasMatch(part.text.toPlainText()) &&
          !isInside(part))
        part: Rect.fromPoints(
          box.globalToLocal(part.localToGlobal(Offset.zero)),
          box.globalToLocal(
            part.localToGlobal(part.size.bottomRight(Offset.zero)),
          ),
        ),
  };
}

// An icon is a letter too, but in the range for private use.
final _letters = RegExp(r'[\p{L}\p{N}–-]', unicode: true);

Rect? _wordsIn(RenderBox box, {bool caret = false}) {
  final entry = _entryIn(box);
  if (entry == null) return null;
  final at = entry.localToGlobal(Offset.zero, ancestor: box) & entry.size;
  final free = caret ? entry.cursorWidth + 1 : 0.0;
  return Rect.fromLTRB(at.left, at.top, at.right - free, at.bottom);
}

RenderEditable? _entryIn(RenderBox box) {
  RenderEditable? found;
  void visit(RenderObject part) {
    if (part is RenderEditable) {
      found = part;
    } else {
      part.visitChildren(visit);
    }
  }

  visit(box);
  return found;
}

// Where a screen reader finds the text field in [box]; null where there is none
// that can be used, and where a label stands over it or a help text under it.
Rect? _textFieldIn(RenderBox box) {
  Rect? found;
  final words = <Rect>[];
  void visit(RenderObject part) {
    if (part is RenderParagraph) {
      words.add(part.localToGlobal(Offset.zero) & part.size);
    }
    final node = part.debugSemantics;
    final flags = node?.getSemanticsData().flagsCollection;
    if (node != null &&
        flags!.isTextField &&
        flags.isEnabled != Tristate.isFalse) {
      var rect = node.rect;
      for (SemanticsNode? at = node; at != null; at = at.parent) {
        if (at.transform case final to?) {
          rect = MatrixUtils.transformRect(to, rect);
        }
      }
      if (found == null || rect.height > found!.height) found = rect;
    }
    part.visitChildren(visit);
  }

  visit(box);
  final field = found;
  if (field == null ||
      words.any((w) => w.bottom <= field.top || w.top >= field.bottom)) {
    return null;
  }
  return field;
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Future<_Picture> _picture(
  WidgetTester tester,
  RenderRepaintBoundary box,
) async => (await tester.runAsync(() async {
  final image = await box.toImage(pixelRatio: _ratio);
  final bytes = (await image.toByteData())!;
  final picture = _Picture(image.width, image.height, bytes);
  image.dispose();
  return picture;
}))!;

class _Picture {
  const _Picture(this.width, this.height, this.bytes);

  final int width;
  final int height;
  final ByteData bytes;

  // Whether a pixel looks another colour than in [other], on a white page or on a
  // black one, more than a soft shadow makes it.
  bool _apart(_Picture other, int x, int y, int otherY) {
    final here = (y * width + x) * 4;
    final there = (otherY * other.width + x) * 4;
    final clearer = other.bytes.getUint8(there + 3) - bytes.getUint8(here + 3);
    for (var c = 0; c < 3; c++) {
      final onBlack =
          bytes.getUint8(here + c) - other.bytes.getUint8(there + c);
      if (onBlack.abs() > 8 || (onBlack + clearer).abs() > 8) return true;
    }
    return false;
  }

  // Whether two pixels beside each other look alike. A shadow changes little by
  // little.
  bool _alike(int x, int y, int otherX, int otherY) {
    if (x < 0 || y < 0 || otherX >= width || otherY >= height) return false;
    if (x >= width || y >= height || otherX < 0 || otherY < 0) return false;
    final a = (y * width + x) * 4, b = (otherY * width + otherX) * 4;
    for (var c = 0; c < 4; c++) {
      if ((bytes.getUint8(a + c) - bytes.getUint8(b + c)).abs() > 8) {
        return false;
      }
    }
    return true;
  }

  bool _isNew(_Picture without, int x, int y) {
    if (x < 0 || y < 0 || x >= width || y >= height) return false;
    if (x >= without.width || y >= without.height) return true;
    return _apart(without, x, y, y);
  }

  /// Whether [box] has edges above its middle and at both sides that aren't
  /// there [without] the button, within a logical pixel. A box as high as
  /// [field] shares the field's edges.
  bool isFramed(
    Rect box,
    _Picture without,
    Rect field, {
    required bool atLeft,
  }) {
    final x = (box.center.dx * _ratio).floor();
    final y = (box.center.dy * _ratio).floor();
    bool down(double at) {
      final line = (at * _ratio).round();
      return [for (var i = line - 2; i < line + 2; i++) i].any(
        (i) =>
            !_alike(x, i, x, i + 1) &&
            (_isNew(without, x, i) || _isNew(without, x, i + 1)),
      );
    }

    bool across(double at) {
      final line = (at * _ratio).round();
      return [for (var i = line - 2; i < line + 2; i++) i].any(
        (i) =>
            !_alike(i, y, i + 1, y) &&
            (_isNew(without, i, y) || _isNew(without, i + 1, y)),
      );
    }

    final (start, end) = atLeft ? (box.right, box.left) : (box.left, box.right);
    final high = (box.height - field.height).abs() <= .5;
    final last = (end - (atLeft ? field.left : field.right)).abs() <= .5;
    return across(start) &&
        (high || down(box.top)) &&
        (high && last || across(end));
  }

  /// Whether something is drawn between the edge of the field and [text], such as
  /// an icon. The border is in the first [_free] pixels.
  bool isMarkedBefore(Rect text, {required bool atRight}) {
    final start = ((atRight ? text.right : text.left) * _ratio).round();
    final edge = (_free * _ratio).round();
    final from = atRight ? start + 2 : edge;
    final to = atRight ? width - edge : start - 2;
    for (
      var y = (text.top * _ratio).ceil();
      y < (text.bottom * _ratio).floor();
      y++
    ) {
      for (var x = from; x < to - 1; x++) {
        if (!_alike(x, y, x + 1, y)) return true;
      }
    }
    return false;
  }

  /// Whether anything is drawn in the middle of [field]'s end.
  bool hasEnd(Rect field, {required bool atLeft}) {
    final y = (field.center.dy * _ratio).floor();
    final x = atLeft
        ? (field.left * _ratio).round()
        : (field.right * _ratio).round() - 1;
    return [for (var i = 0; i < 3; i++) atLeft ? x + i : x - i]
        .any((x) => bytes.getUint8((y * width + x) * 4 + 3) > 8);
  }

  /// The box around all that is drawn, in logical pixels.
  Rect? get drawnBox {
    int? left, top, right, bottom;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (bytes.getUint8((y * width + x) * 4 + 3) <= 64) continue;
        left = math.min(left ?? x, x);
        right = math.max(right ?? x, x);
        top ??= y;
        bottom = y;
      }
    }
    if (left == null) return null;
    return Rect.fromLTRB(
      left / _ratio,
      top! / _ratio,
      (right! + 1) / _ratio,
      (bottom! + 1) / _ratio,
    );
  }

  /// The height of what is drawn, in logical pixels.
  double get drawnHeight {
    bool isDrawn(int y) {
      for (var x = 0; x < width; x++) {
        if (bytes.getUint8((y * width + x) * 4 + 3) > 64) return true;
      }
      return false;
    }

    final rows = [
      for (var y = 0; y < height; y++)
        if (isDrawn(y)) y,
    ];
    return rows.isEmpty ? 0 : (rows.last - rows.first + 1) / _ratio;
  }

  /// How far what isn't in [plain] is from the top or from the bottom, whichever is more, in logical pixels.
  double roomAgainst(_Picture plain) {
    final wide = math.min(width, plain.width);
    final deep = (_free * _ratio).ceil();
    double room(int Function(int row) at, int Function(int row) other) {
      for (var row = 0; row < deep; row++) {
        for (var x = 0; x < wide; x++) {
          if (_apart(plain, x, at(row), other(row))) return row / _ratio;
        }
      }
      return _free;
    }

    return math.max(
      room((row) => row, (row) => row),
      room((row) => height - 1 - row, (row) => plain.height - 1 - row),
    );
  }
}
