/// Pictures of whatever is drawn, and the figures in them. Not exported.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'figure.dart';

/// Pixels for one unit of a shape: enough for any size on a screen, as the shape
/// at rest is shown by its own picture.
const double _sharp = 192;

/// The figure of what [draw] draws in [box], with [unit] of the box for 1.
Future<Figure> figureOf(
  void Function(Canvas canvas) draw,
  Rect box,
  double unit,
) async {
  final scale = _sharp / unit;
  final width = (box.width * scale).ceil() + 4;
  final height = (box.height * scale).ceil() + 4;
  final cover = await PictureReader.coverOf(
    (canvas) => draw(
      canvas
        ..translate(2, 2)
        ..scale(scale)
        ..translate(-box.left, -box.top),
    ),
    width,
    height,
  );
  return Turns.take(
    () => Figure.traced(
      cover,
      width,
      height,
      scale: _sharp,
      left: 2 - box.left * scale,
      top: 2 - box.top * scale,
    ),
  );
}

class _Asked {
  _Asked(this.draw, this.width, this.height);

  final void Function(Canvas canvas) draw;
  final int width, height;
  final found = Completer<Uint8List>();
  int left = 0, top = 0;
}

/// Spreads what takes long over the frames, so that none of them waits for it.
abstract final class Turns {
  static final _spent = Stopwatch();
  static Duration? _frame;

  /// Whether it goes on at once: for a test that shows no frames.
  @visibleForTesting
  static var isAlone = false;

  /// Does [work], which takes some milliseconds, when the frame has room for it.
  static Future<T> take<T>(T Function() work) async {
    await room();
    return run(work);
  }

  /// Ends when the frame has room.
  static Future<void> room() async {
    final binding = SchedulerBinding.instance;
    while (true) {
      if (_frame != binding.currentSystemFrameTimeStamp) {
        _frame = binding.currentSystemFrameTimeStamp;
        _spent.reset();
      }
      if (_spent.elapsedMilliseconds < 3) return;
      // Where nothing draws there is no next frame.
      if (isAlone || !binding.framesEnabled) return _spent.reset();
      await binding.endOfFrame;
    }
  }

  /// Does [work] now.
  static T run<T>(T Function() work) {
    _spent.start();
    final done = work();
    _spent.stop();
    return done;
  }
}

/// Reads pictures back.
///
/// Flutter's WebAssembly build reads a picture with the same surface that it draws
/// the page with. Two at a time, or one while the page is being drawn, give a frame
/// of the wrong size or a picture with something else in it. So whatever is asked
/// at the same time is read in one picture, one after the other, and looked at
/// whether all of it is there.
abstract final class PictureReader {
  static final _asked = <_Asked>[];
  static Future<void>? _reading;

  /// How much each pixel of what [draw] draws is covered, from 0 to 255.
  static Future<Uint8List> coverOf(
    void Function(Canvas canvas) draw,
    int width,
    int height,
  ) {
    final one = _Asked(draw, width, height);
    _asked.add(one);
    if (kIsWeb) {
      _reading ??= _read().whenComplete(() => _reading = null);
    } else if (_asked.length == 1) {
      // Elsewhere several can be read at once: whatever is asked now, together.
      scheduleMicrotask(() async {
        while (_asked.isNotEmpty) {
          unawaited(_readSome());
        }
      });
    }
    return one.found.future;
  }

  /// Reads [image] when nothing else is being read.
  static Future<ByteData?> bytesOf(ui.Image image) async {
    while (_reading != null) {
      await _reading;
    }
    final read = image.toByteData();
    _reading = read.then((_) => _drawn()).whenComplete(() => _reading = null);
    return read;
  }

  static Future<void> _read() async {
    do {
      // Once what is being built has asked as well, and the page has been drawn.
      await Future<void>.delayed(Duration.zero);
      await _readSome();
      await _drawn();
    } while (_asked.isNotEmpty);
  }

  // A few at a time: reading holds up the page.
  static Future<void> _readSome() async {
    var pixels = 0;
    final now = _asked.takeWhile((one) {
      final isFirst = pixels == 0;
      pixels += one.width * one.height;
      return isFirst || pixels < 160000;
    }).toList();
    _asked.removeRange(0, now.length);
    try {
      await _readAll(now);
    } on Object catch (fault, stack) {
      for (final one in now) {
        if (!one.found.isCompleted) one.found.completeError(fault, stack);
      }
    }
  }

  // Until the page has been drawn again and has its surface back.
  static Future<void> _drawn() async {
    if (!kIsWeb) return;
    for (var i = 0; i < 2; i++) {
      await SchedulerBinding.instance.endOfFrame;
    }
    await Future<void>.delayed(Duration.zero);
  }

  static Future<void> _readAll(List<_Asked> all) async {
    const most = 2048;
    var x = 0, y = 0, high = 0, wide = 0;
    for (final one in all) {
      if (x > 0 && x + one.width > most) (x, y, high) = (0, y + high, 0);
      one
        ..left = x
        ..top = y;
      x += one.width;
      wide = math.max(wide, x);
      high = math.max(high, one.height);
    }
    // A mark in the last corner tells that all of it has been read.
    const mark = 4;
    final width = wide + mark, height = y + high + mark;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final one in all) {
      canvas
        ..save()
        ..translate(one.left.toDouble(), one.top.toDouble())
        ..clipRect(
          Rect.fromLTWH(0, 0, one.width.toDouble(), one.height.toDouble()),
        );
      one.draw(canvas);
      canvas.restore();
    }
    canvas.drawRect(
      Offset(width - mark + 0.0, height - mark + 0.0) &
          const Size.square(mark + 0.0),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final drawn = recorder.endRecording();
    final image = drawn.toImageSync(width, height);
    drawn.dispose();
    late ByteData rgba;
    for (var turn = 0; turn < 4; turn++) {
      rgba = (await image.toByteData())!;
      final isWhole =
          rgba.getUint8(4 * (width * height - 1) + 3) > 200 &&
          rgba.getUint8(4 * (width * (height - mark - 1) + width - 1) + 3) == 0;
      if (isWhole || !kIsWeb) break;
      await _drawn();
    }
    image.dispose();
    for (final one in all) {
      final cover = Uint8List(one.width * one.height);
      var i = 0;
      for (var y = 0; y < one.height; y++) {
        var at = 4 * ((one.top + y) * width + one.left) + 3;
        for (var x = 0; x < one.width; x++, at += 4) {
          cover[i++] = rgba.getUint8(at);
        }
      }
      one.found.complete(cover);
    }
  }
}

// Scripts whose letters join.
final _joined = RegExp(
  r'[\p{Script=Arabic}\p{Script=Syriac}\p{Script=Nko}\p{Script=Mongolian}'
  r'\p{Script=Devanagari}\p{Script=Bengali}\p{Script=Gurmukhi}]',
  unicode: true,
);

/// The parts of [text] that are drawn each by itself: characters, or whole words
/// where letters join.
List<String> partsOf(String text) => [
  for (final word in text.split(RegExp(r'(?<=\s)|(?=\s)')))
    if (_joined.hasMatch(word)) word else ...word.characters,
];

/// Where the baseline of [words] is drawn: a paragraph puts it on a whole number,
/// and says the number before that.
double baseOf(TextPainter words) =>
    (words.computeDistanceToActualBaseline(TextBaseline.alphabetic) + .5)
        .floorToDouble();

/// The part before one in a text, and the one after it, as far as they change how
/// it is drawn: some fonts set a colon higher between two numerals.
typedef Beside = ({bool before, bool after});

final _number = RegExp(r'^\p{Nd}', unicode: true);
final _mark = RegExp(r'^[^\p{L}\p{N}\s]', unicode: true);

/// What stands beside the part with this [index] in [parts].
Beside besideOf(List<String> parts, int index) {
  bool isNumber(int i) =>
      i >= 0 && i < parts.length && _number.hasMatch(parts[i]);
  final isMark = _mark.hasMatch(parts[index]);
  return (
    before: isMark && isNumber(index - 1),
    after: isMark && isNumber(index + 1),
  );
}

typedef _Key = (String, Beside, TextStyle, TextDirection);

/// The figures of parts of texts, each traced once. The last ones used are kept.
abstract final class TextFigures {
  static final _kept = <_Key, Figure>{};

  // Those on their way. One that was asked for in another zone may never come: that
  // of a test that has ended doesn't go on.
  static final _coming = <_Key, (Zone, Future<Figure>)>{};

  /// How many are kept.
  static int get count => _kept.length;

  /// Forgets all, as a font has come.
  static void clear() {
    _kept.clear();
    _coming.clear();
  }

  /// The figure of [part], from its left end on the baseline, for a font size of 1.
  static Future<Figure> of(
    String part,
    TextStyle style,
    TextDirection direction, {
    Beside beside = (before: false, after: false),
  }) async {
    final drawn = style.copyWith(
      fontSize: _size,
      color: const Color(0xFFFFFFFF),
      height: 1,
    );
    final key = (part, beside, drawn, direction);
    var figure = _kept.remove(key);
    if (figure == null) {
      var coming = _coming[key];
      if (coming == null || coming.$1 != Zone.current) {
        coming = (Zone.current, _read(part, beside, drawn, direction));
        _coming[key] = coming;
      }
      try {
        figure = await coming.$2;
      } finally {
        if (_coming[key] == coming) _coming.remove(key);
      }
      _kept.remove(key);
    }
    _kept[key] = figure;
    while (_kept.length > 200) {
      _kept.remove(_kept.keys.first);
    }
    return figure;
  }

  static const _size = 100.0;

  static Future<Figure> _read(
    String part,
    Beside beside,
    TextStyle style,
    TextDirection direction,
  ) {
    // What stands beside it has its place and isn't seen.
    final unseen = TextStyle(color: style.color!.withValues(alpha: 0));
    final before = beside.before ? '0' : '', after = beside.after ? '0' : '';
    final words = TextPainter(
      text: TextSpan(
        style: style,
        children: [
          if (beside.before) TextSpan(text: before, style: unseen),
          TextSpan(text: part),
          if (beside.after) TextSpan(text: after, style: unseen),
        ],
      ),
      textDirection: direction,
    )..layout();
    final base = baseOf(words);
    final boxes = words.getBoxesForSelection(
      TextSelection(
        baseOffset: before.length,
        extentOffset: before.length + part.length,
      ),
    );
    final left = boxes.isEmpty
        ? 0.0
        : boxes.map((box) => box.left).reduce(math.min);
    final right = boxes.isEmpty
        ? words.width
        : boxes.map((box) => box.right).reduce(math.max);
    // Letters may reach out of their own box.
    final room = Rect.fromLTRB(
      0,
      -base,
      right - left,
      words.height - base,
    ).inflate(_size * .35);
    // Text is drawn with its baseline on a whole pixel. With the start of the
    // baseline on one it stays where it is meant to be.
    double whole(double to) =>
        (to * _sharp / _size).floorToDouble() * _size / _sharp;
    final box = Rect.fromLTRB(
      whole(room.left),
      whole(room.top),
      room.right,
      room.bottom,
    );
    return figureOf(
      (canvas) => words.paint(canvas, Offset(-left, -base)),
      box,
      _size,
    ).whenComplete(words.dispose);
  }
}
