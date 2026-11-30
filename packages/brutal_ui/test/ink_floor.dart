// The family's floor for words, as a reader meets it: the colour a run of
// words is drawn in against the pixel under it, by WCAG's contrast. The
// pixels come from a boundary round the whole app, so a menu or a select's
// list in the app's overlay is read the same way.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The boundary [inkFramed] puts round the app. The tests that read it run
/// at a device pixel ratio of 1, so a logical pixel is a pixel.
final GlobalKey inkFrame = GlobalKey();

/// [app] inside the boundary the floor reads its pixels from.
Widget inkFramed(Widget app) => RepaintBoundary(key: inkFrame, child: app);

/// WCAG's contrast between two opaque colours.
double inkContrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

bool _isGlyph(String text) {
  final runes = text.runes.toList();
  return runes.length == 1 &&
      (runes.first >= 0xE000 && runes.first <= 0xF8FF ||
          runes.first >= 0xF0000);
}

/// The colour the words of [paragraph] are drawn in: their first span's.
Color? inkOfParagraph(RenderParagraph paragraph) {
  Color? found;
  paragraph.text.visitChildren((span) {
    final color = span.style?.color;
    if (color != null) {
      found = color;
      return false;
    }
    return true;
  });
  return found;
}

/// Every run of words (no icon glyph, nothing empty) under [of], as their
/// paragraphs.
List<RenderParagraph> wordsUnder(WidgetTester tester, Finder of) => [
  for (final element
      in find.descendant(of: of, matching: find.byType(RichText)).evaluate())
    if (element.renderObject case final RenderParagraph p
        when p.hasSize &&
            p.size.width > 0 &&
            p.text.toPlainText().trim().isNotEmpty &&
            !_isGlyph(p.text.toPlainText().trim()))
      p,
];

/// The frame's pixels, read once per state.
class InkShot {
  InkShot._(this._bytes, this._width, this._height, this._origin);

  final ByteData _bytes;
  final int _width;
  final int _height;
  final Offset _origin;

  /// The frame as it stands now.
  static Future<InkShot> take(WidgetTester tester) async {
    final element = tester.element(find.byKey(inkFrame));
    final origin = tester.getTopLeft(find.byKey(inkFrame));
    final shot = (await tester.runAsync(() async {
      final image = await captureImage(element);
      final bytes = await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      final result = InkShot._(bytes!, image.width, image.height, origin);
      image.dispose();
      return result;
    }))!;
    return shot;
  }

  /// The pixel at [global], or null outside the frame.
  Color? at(Offset global) {
    final p = global - _origin;
    final x = p.dx.floor();
    final y = p.dy.floor();
    if (x < 0 || y < 0 || x >= _width || y >= _height) return null;
    final i = (y * _width + x) * 4;
    return Color.fromARGB(
      _bytes.getUint8(i + 3),
      _bytes.getUint8(i),
      _bytes.getUint8(i + 1),
      _bytes.getUint8(i + 2),
    );
  }

  /// What [paragraph]'s words stand on: the pixels [gap] before their
  /// start, after their end, above their first line and below their last,
  /// each read against the words; the lower middle of those readings is
  /// the ground (an edge's light or a focus rim beside the words, caught
  /// by one of them, does not stand in for the fill under them).
  List<Color> groundsOf(RenderParagraph paragraph, {double gap = 3}) {
    // The words' own extent, not their paragraph's box, which can fill
    // the screen.
    final length = paragraph.text.toPlainText().length;
    final lines = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: length),
    );
    final origin = paragraph.localToGlobal(Offset.zero);
    final first = lines.first.toRect().shift(origin);
    final last = lines.last.toRect().shift(origin);
    final words = lines
        .map((line) => line.toRect())
        .reduce((a, b) => a.expandToInclude(b))
        .shift(origin);
    final rtl = paragraph.textDirection == TextDirection.rtl;
    return [
      ?at(Offset(rtl ? first.right + gap : first.left - gap, first.center.dy)),
      ?at(Offset(rtl ? last.left - gap : last.right + gap, last.center.dy)),
      ?at(Offset(first.center.dx, words.top - gap)),
      ?at(Offset(last.center.dx, words.bottom + gap)),
    ];
  }

  /// The contrast [paragraph]'s words stand at on what is under them, with
  /// [what] saying which words and on what, for a failure's message.
  ({double ratio, String what, Color ground}) standOf(
    RenderParagraph paragraph,
  ) {
    final ink = inkOfParagraph(paragraph) ?? const Color(0xFF000000);
    final readings = [
      for (final ground in groundsOf(paragraph))
        (
          ratio: inkContrast(
            Color.alphaBlend(ink, ground.withValues(alpha: 1)),
            ground.withValues(alpha: 1),
          ),
          ground: ground,
        ),
    ]..sort((a, b) => a.ratio.compareTo(b.ratio));
    if (readings.isEmpty) {
      return (ratio: 0, what: 'no ground', ground: const Color(0x00000000));
    }
    final middle = readings[(readings.length - 1) ~/ 2];
    return (
      ratio: middle.ratio,
      what:
          '"${paragraph.text.toPlainText()}" in ${_hex(ink)} on ${_hex(middle.ground)}',
      ground: middle.ground,
    );
  }
}

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

/// Expects every run of words under [of] to stand at [floor] or more on
/// what is under it, and the ground under each to be opaque (the app's,
/// never the window's).
Future<void> expectWordsStand(
  WidgetTester tester,
  Finder of, {
  required String state,
  double floor = 4.5,
}) async {
  final shot = await InkShot.take(tester);
  final paragraphs = wordsUnder(tester, of);
  expect(paragraphs, isNotEmpty, reason: '$state: no words found');
  ({double ratio, String what, Color ground})? least;
  for (final p in paragraphs) {
    final stand = shot.standOf(p);
    expect(
      stand.ground.a,
      1.0,
      reason: '$state: ${p.text.toPlainText()} stands on no ground',
    );
    if (least == null || stand.ratio < least.ratio) least = stand;
    expect(
      stand.ratio,
      greaterThanOrEqualTo(floor),
      reason:
          '$state: ${stand.what} stands at ${stand.ratio.toStringAsFixed(2)}:1',
    );
  }
  // The least of them, for the proof.
  debugPrint(
    'ink floor | $state | ${least!.ratio.toStringAsFixed(2)}:1 | ${least.what}',
  );
}
