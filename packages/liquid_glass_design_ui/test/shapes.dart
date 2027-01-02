import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/src/shape/flow.dart';
import 'package:liquid_glass_design_ui/src/shape/picture.dart';

/// The fonts of these tests: with a bold weight, as large glass words have it.
const plex = 'Plex for tests', inter = 'Inter for tests';

/// An Arabic one, whose letters join.
const arabic = 'Arabic for tests';

/// Loads them. All come with the repository.
Future<void> loadFonts() async {
  Turns.isAlone = true;
  for (final (name, path) in const [
    (plex, 'example/assets/IBMPlexSans-600.ttf'),
    (inter, '../../site/study/lacquer_ui/lib/assets/Inter.ttf'),
    (arabic, '../civic_ui/assets/fonts/NotoSansArabic-400.ttf'),
  ]) {
    final bytes = File(path).readAsBytesSync();
    await (FontLoader(
      name,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

/// A text as it is drawn, and the figures of its parts in their places.
class Written {
  Written._(this.words, this.parts);

  /// Lays [text] out and traces its parts.
  static Future<Written> of(
    String text, {
    String font = plex,
    double size = 80,
    TextDirection direction = TextDirection.ltr,
  }) async {
    final style = TextStyle(
      fontFamily: font,
      fontSize: size,
      fontVariations: const [ui.FontVariation('wght', 700)],
      color: const Color(0xFFFFFFFF),
    );
    final words = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
    )..layout();
    final parts = <Placed>[], all = partsOf(text);
    var at = 0;
    for (final (i, part) in all.indexed) {
      final box = words
          .getBoxesForSelection(
            TextSelection(baseOffset: at, extentOffset: at + part.length),
          )
          .single;
      at += part.length;
      parts.add((
        figure: await TextFigures.of(
          part,
          style,
          direction,
          beside: besideOf(all, i),
        ),
        at: Offset(box.left, baseOf(words)),
        size: size,
        wide: box.right - box.left,
      ));
    }
    return Written._(words, parts);
  }

  /// The text.
  final TextPainter words;

  /// Its parts.
  final List<Placed> parts;
}

/// How much each pixel of what [draw] draws is covered, from 0 to 255, in a picture
/// that is [width] by [height] pixels large.
Future<Uint8List> coverOf(
  void Function(Canvas canvas) draw,
  int width,
  int height,
) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final drawn = recorder.endRecording();
  final image = drawn.toImageSync(width, height);
  drawn.dispose();
  final bytes = (await image.toByteData())!.buffer.asUint8List();
  image.dispose();
  final cover = Uint8List(width * height);
  for (var i = 0; i < cover.length; i++) {
    cover[i] = bytes[4 * i + 3];
  }
  return cover;
}

/// How much of a picture is covered, in whole pixels.
double inkOf(Uint8List cover) {
  var sum = 0;
  for (var i = 0; i < cover.length; i++) {
    sum += cover[i];
  }
  return sum / 255;
}

/// How much two pictures differ, in whole pixels.
double apart(Uint8List a, Uint8List b) {
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    sum += (a[i] - b[i]).abs();
  }
  return sum / 255;
}

/// How many specks of less than [least] pixels are open in the shape that [cover]
/// shows, a picture [wide] pixels wide: each is seen as a pinprick.
int pinpricksOf(Uint8List cover, int wide, int least) {
  final seen = Uint8List(cover.length), stack = Int32List(cover.length);
  final last = cover.length - wide;
  var found = 0;
  for (var start = 0; start < cover.length; start++) {
    if (seen[start] != 0 || cover[start] > 127) continue;
    var high = 0, size = 0, isOutside = false;
    // A hole that is half there as a whole is none.
    var open = 255;
    void add(int at) {
      if (seen[at] != 0 || cover[at] > 127) return;
      seen[at] = 1;
      stack[high++] = at;
    }

    add(start);
    while (high > 0) {
      final at = stack[--high], x = at % wide;
      size++;
      open = math.min(open, cover[at]);
      if (x == 0 || x == wide - 1 || at < wide || at >= last) {
        isOutside = true;
      }
      if (x > 0) add(at - 1);
      if (x < wide - 1) add(at + 1);
      if (at >= wide) add(at - wide);
      if (at < last) add(at + wide);
    }
    if (!isOutside && size < least && open < 64) found++;
  }
  return found;
}
