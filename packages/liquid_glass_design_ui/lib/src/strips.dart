import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'programs.dart';

/// A look at the page: [part] of it, in device pixels, blurred by [sigma] points, or as it is where that is 0. Where [within] is given, nothing
/// outside that is seen in it: its edge is carried on. One that is [mirrored] sees the page once more beyond its sides, the other way round, and
/// beyond the top and the foot of [within] too.
typedef PageLook = ({
  ui.Rect part,
  double sigma,
  ui.Rect? within,
  bool mirrored,
});

/// Where a part of the page lies in a picture that holds others too.
class Spot {
  /// [part] of the page, in device pixels, drawn [by] times smaller at [at] in [image].
  Spot(this.image, this.at, this.part, this.by);

  /// The picture.
  final ui.Image image;

  /// Where in it, in its pixels.
  final ui.Rect at;

  /// What of the page is there.
  final ui.Rect part;

  /// How many of the page's pixels one of its own stands for, each way.
  final double by;

  double get _x => (at.left - part.left / by) / image.width;
  double get _y => (at.top - part.top / by) / image.height;

  /// For a shader: the way from the page's device pixels to the picture, 0 to 1, as an origin and a scale, and the first and the last point that
  /// can be read; only of [within], where that is given. The last pixel is none of them where [part] ends inside it.
  List<double> map([ui.Rect? within]) {
    final w = image.width, h = image.height, x = _x, y = _y;
    double full(double size) => math.max(1, (size / by + 1e-6).floor()) * by;
    final whole = part.topLeft & ui.Size(full(part.width), full(part.height));
    final seen = within == null ? whole : within.intersect(whole);
    (double, double) ends(double from, double to, double origin, int size) {
      final a = origin + (from / by + .5) / size,
          b = origin + (to / by - .5) / size;
      return a < b ? (a, b) : ((a + b) / 2, (a + b) / 2);
    }

    final (left, right) = ends(seen.left, seen.right, x, w);
    final (top, bottom) = ends(seen.top, seen.bottom, y, h);
    return [x, y, 1 / (by * w), 1 / (by * h), left, top, right, bottom];
  }

  /// Where [r] of the page lies in it, in its pixels.
  ui.Rect of(ui.Rect r) => ui.Rect.fromLTRB(
    at.left + (r.left - part.left) / by,
    at.top + (r.top - part.top) / by,
    at.left + (r.right - part.left) / by,
    at.top + (r.bottom - part.top) / by,
  );

  /// Draws it on [c], whose units are the page's device pixels, all but the half of a pixel at its edges.
  void draw(ui.Canvas c, ui.Paint paint) => c.drawImageRect(
    image,
    at.deflate(.5),
    part.topLeft + ui.Offset(by, by) / 2 & at.deflate(.5).size * by,
    paint..filterQuality = ui.FilterQuality.low,
  );
}

/// Finds places in a picture, one beside another and row by row.
class Rows {
  /// No wider than [most], unless one of them is.
  Rows(this.most);

  /// See above.
  final double most;

  double _wide = 1, _high = 1, _x = 0, _y = 0, _row = 0;

  /// How large the picture has to be.
  (int, int) get size => (_wide.toInt(), _high.toInt());

  /// The place for the next, in whole pixels.
  ui.Rect add(ui.Size size) {
    final w = size.width.ceilToDouble(), h = size.height.ceilToDouble();
    if (_x > 0 && _x + w > most) {
      _y += _row;
      _x = _row = 0;
    }
    final at = ui.Rect.fromLTWH(_x, _y, w, h);
    _x += w;
    _row = math.max(_row, h);
    _wide = math.max(_wide, _x);
    _high = math.max(_high, _y + h);
    return at;
  }
}

/// A picture that several hold. It keeps the shaders it was drawn with: on the web it may be drawn later than it is made.
class Held {
  /// Held by none so far.
  Held(this._images, this._shaders);

  final List<ui.Image> _images;
  final List<ui.FragmentShader> _shaders;
  int _by = 0;

  /// One more holds it.
  void hold() => _by++;

  /// One less does. With the last it is freed; what already draws it keeps it until that is done.
  void release() {
    if (--_by > 0) return;
    for (final i in _images) {
      i.dispose();
    }
    for (final s in _shaders) {
      s.dispose();
    }
  }
}

// A strip so many times smaller, of which nothing but a part is seen where that is given, and whether it is mirrored beyond its sides.
typedef _Mean = (Spot, int, ui.Rect?, bool);

/// Strips of the page beside each other in one picture, as the glass of one frame sees them, and the same smaller for its wide blurs.
class Strips extends Held {
  /// [image], which holds [strips] of a page of [dpr] device pixels a point.
  factory Strips(ui.Image image, List<Spot> strips, double dpr) =>
      Strips._(strips, dpr, false, [image], []);

  /// All of [image], which is clear where nothing is drawn. It frees that one as well.
  factory Strips.clear(ui.Image image) {
    final all =
        ui.Offset.zero &
        ui.Size(image.width.toDouble(), image.height.toDouble());
    return Strips._([Spot(image, all, all, 1)], 1, true, [image], []);
  }

  Strips._(this._strips, this._dpr, this._clear, super._images, super._shaders);

  final List<Spot> _strips;
  final double _dpr;
  final bool _clear;

  final _means = <_Mean, Spot>{};

  // Of how wide a blur a strip can be half as large as the page, a quarter, and so on, in device pixels.
  static const _finest = 2.0;

  /// How many times smaller than the page a strip may be from which nothing finer than a blur of [sigma] device pixels is made.
  static double shrink(double sigma) => sigma >= 4 * _finest
      ? 4
      : sigma >= 2 * _finest
      ? 2
      : 1;

  // A blur counts every pixel, each as strongly as the blur is there: with gaps between its readings a fine pattern would beat with them. So
  // that few are enough, one wider than [_most] is made of a smaller strip, of means of so many pixels each way at most. Each mean falls off over
  // its neighbours', which leaves no pattern finer than itself in it.
  int _fewer(double sigma) =>
      sigma <= _most ? 1 : math.min(2 * (sigma / 2 / _own).ceil(), _reads);

  // How wide a blur of the strip itself may be; how wide one is of the smallest strip that will do for it, and of one that is there for a
  // narrower blur, at most: in pixels of what it reads.
  // What is clear is seen as it is, not through glass, and is read more finely, in pixels half as large.
  double get _most => _clear ? 4 : 1.5;
  double get _own => _clear ? 4 : 1.4;
  static const _shared = 4.5;

  // How many readings the shader can take each way. Each is of two pixels.
  static const _reads = 20;

  // How large the pixels of a blur of [sigma] pixels of a strip are, in that strip's: as large as they can be with nothing of them to be seen.
  double _pixel(double sigma) => math.max(1, sigma * (_clear ? .375 : .75));

  /// How many blurs were drawn; for tests and frame counts.
  @visibleForTesting
  static int blurs = 0;

  /// All [looks] at these strips in one picture, each with the strip it is taken from and what lies [over] that part of the page.
  Looks look(List<(PageLook, Spot, PageCover?)> looks) {
    final rows = Rows(math.max(256, _strips.first.image.width / 3)),
        places = <(ui.Rect, ui.Rect, double)>[];
    for (final (look, strip, _) in looks) {
      final by = _pixel(look.sigma * _dpr / strip.by) * strip.by,
          o = strip.part;
      // Half a pixel more on every side, as it is read between the middles of two.
      int down(double x) => (x / by - .5).floor();
      int up(double x) => (x / by + .5).ceil();
      final left = down(look.part.left - o.left),
          top = down(look.part.top - o.top),
          size = ui.Size(
            (up(look.part.right - o.left) - left).toDouble(),
            (up(look.part.bottom - o.top) - top).toDouble(),
          );
      places.add((
        rows.add(size),
        o.topLeft + ui.Offset(left * by, top * by) & size * by,
        by,
      ));
    }
    final shaders = <ui.FragmentShader>[],
        here = _mean([
          for (final (look, strip, over) in looks) ...[
            (look.sigma, strip, look.within, look.mirrored),
            if (over?.whole case (final sigma, final strip, final within))
              (sigma, strip, within, true),
          ],
        ], shaders);
    final tones = [
      for (final (i, (_, _, over)) in looks.indexed)
        over?.toneFor(places[i].$2),
    ];
    void inPlace(ui.Canvas c, int i, void Function(ui.Rect to) draw) {
      final (at, part, by) = places[i];
      c
        ..save()
        ..clipRect(at, doAntiAlias: false)
        ..translate(at.left, at.top)
        ..scale(1 / by)
        ..translate(-part.left, -part.top);
      draw(part);
      c.restore();
    }

    final (w, h) = rows.size;
    final blurred = _drawn(w, h, (c) {
      for (final (i, (look, strip, over)) in looks.indexed) {
        inPlace(c, i, (to) {
          shaders.add(
            _blur(
              c,
              to,
              look.sigma,
              strip,
              within: look.within,
              mirrored: look.mirrored,
            ),
          );
          over?.draw(c, to, (alpha) {
            final (sigma, strip, within) = over.whole!;
            shaders.add(
              _blur(
                c,
                to,
                sigma,
                strip,
                within: within,
                mirrored: true,
                alpha: alpha,
                by: places[i].$3,
              ),
            );
          });
          if (tones[i] == null) over?.veil(c, to);
        });
      }
    });
    // A shader's drawing goes through a colour filter in two passes more, a picture in none: so all looks go through theirs at once.
    final image = tones.nonNulls.isEmpty
        ? blurred
        : _drawn(w, h, (c) {
            for (final (i, (_, _, over)) in looks.indexed) {
              final at = places[i].$1, tone = tones[i];
              c.drawImageRect(blurred, at, at, ui.Paint()..colorFilter = tone);
              if (tone != null) inPlace(c, i, (to) => over!.veil(c, to));
            }
          });
    if (here != null) _means.removeWhere((_, mean) => mean.image == here);
    return Looks._(
      image,
      [if (image != blurred) blurred, ?here],
      shaders,
      [for (final (at, part, by) in places) Spot(image, at, part, by)],
    );
  }

  /// The first strip, all of it blurred by [sigma] points.
  Looks blurred(double sigma) => look([
    (
      (part: _strips.first.part, sigma: sigma, within: null, mirrored: false),
      _strips.first,
      null,
    ),
  ]);

  // Draws the page blurred by [sigma] points on [c], whose units are its device pixels, and gives back the shader that does. [by] is how large the
  // pixels are there, where they aren't those that are best for this blur.
  ui.FragmentShader _blur(
    ui.Canvas c,
    ui.Rect to,
    double sigma,
    Spot strip, {
    ui.Rect? within,
    bool mirrored = false,
    double alpha = 1,
    double? by,
  }) {
    blurs++;
    final pixels = sigma * _dpr / strip.by;
    final (from, fewer) = _source(pixels, strip, within, mirrored);
    final own = pixels / fewer,
        shown = (by ?? _pixel(pixels) * strip.by) / strip.by / fewer;
    // Some of it is done by the smaller strip, and where the result is read between its own pixels. What is clear is read so when it is sharp too,
    // a pixel for a pixel, and doesn't get sharper than that on its way there.
    final left = math.max(
      own * own -
          (fewer == 1 ? 0 : 1 / 6) -
          (shown * shown - (_clear ? 1 : 0)) / 6,
      .04,
    );
    return _read(
      c,
      to,
      from,
      from.map(fewer == 1 ? within : null),
      many: math.min((2.4 * math.sqrt(left)).ceil() + 1, _reads),
      fall: 1 / 2 / left,
      alpha: alpha,
    );
  }

  // What a blur of [sigma] pixels of [strip] is made of, the smallest there is that will do, and how many times smaller that is.
  (Spot, int) _source(
    double sigma,
    Spot strip,
    ui.Rect? within,
    bool mirrored,
  ) {
    for (var by = _fewer(sigma); by > 1; by -= 2) {
      if (_means[(strip, by, within, mirrored)] case final mean?) {
        return (mean, by);
      }
    }
    return (strip, 1);
  }

  // Makes the smaller strips that blurs of these take. Two rows of pixels around each carry its edge on: the first still has some of the strip
  // in it. Around a mirrored one there are as many as the blur reaches.
  //
  // They are kept for the next look, but for those made only for where a glass lies now: it lies elsewhere in the next frame, and one would be
  // left from every place it has been. Gives back the picture of those, which goes with the look, as do the shaders it was drawn with.
  ui.Image? _mean(
    List<(double, Spot, ui.Rect?, bool)> blurs,
    List<ui.FragmentShader> shaders,
  ) {
    final made = <_Mean, (ui.Rect, ui.Rect)>{},
        rows = Rows(math.max(256, _strips.first.image.width / 4));
    // From the narrowest on: what is made for one does for the next as well, unless that is much wider.
    for (final (points, strip, within, mirrored)
        in blurs..sort((a, b) => a.$1.compareTo(b.$1))) {
      final sigma = points * _dpr / strip.by, by = _fewer(sigma);
      var there = by;
      while (there > 1 &&
          !_means.containsKey((strip, there, within, mirrored)) &&
          !made.containsKey((strip, there, within, mirrored))) {
        there -= 2;
      }
      if (there == by || there > 1 && sigma / there <= _shared) continue;
      final all = by * strip.by,
          around = mirrored ? math.max(2, (3 * sigma / by).ceil()) : 2,
          part = (within?.intersect(strip.part) ?? strip.part).inflate(
            around * all,
          ),
          at = rows.add(part.size / all);
      made[(strip, by, within, mirrored)] = (at, part.topLeft & at.size * all);
    }
    if (made.isEmpty) return null;
    final passing = made.keys.every((m) => m.$3 != null && !m.$4),
        drawnBy = passing ? shaders : _shaders;
    final (w, h) = rows.size;
    final image = _drawn(w, h, (c) {
      for (final MapEntry(key: (strip, by, within, mirrored), value: (at, part))
          in made.entries) {
        final all = by * strip.by;
        c
          ..save()
          ..translate(at.left, at.top)
          ..scale(1 / all)
          ..translate(-part.left, -part.top);
        void read(ui.Rect to) => drawnBy.add(
          _read(c, to, strip, strip.map(within), many: by, fall: -1 / by),
        );
        if (mirrored) {
          final seen = within?.intersect(strip.part) ?? strip.part;
          // Itself, and mirrored about each end. Whole pixels only: the one that the far end lies in stays as it is.
          List<(double?, double, double)> along(
            double from,
            double to,
            double first,
            double last,
          ) => [
            (null, from, to),
            (first, from, first),
            (last, from + ((last - from) / all - 1e-6).ceil() * all, to),
          ];
          final right = part.left + at.width * all,
              foot = part.top + at.height * all,
              down = along(part.top, foot, seen.top, seen.bottom);
          for (final (y, top, bottom) in within == null ? down.take(1) : down) {
            for (final (x, left, right) in along(
              part.left,
              right,
              seen.left,
              seen.right,
            )) {
              c
                ..save()
                ..clipRect(
                  ui.Rect.fromLTRB(left, top, right, bottom),
                  doAntiAlias: false,
                )
                ..translate(2 * (x ?? 0), 2 * (y ?? 0))
                ..scale(x == null ? 1 : -1, y == null ? 1 : -1);
              read(
                ui.Rect.fromLTRB(
                  x == null ? left : 2 * x - right,
                  y == null ? top : 2 * y - bottom,
                  x == null ? right : 2 * x - left,
                  y == null ? bottom : 2 * y - top,
                ),
              );
              c.restore();
            }
          }
        } else {
          read(part);
        }
        c.restore();
      }
    });
    if (!passing) _images.add(image);
    for (final MapEntry(:key, value: (at, part)) in made.entries) {
      _means[key] = Spot(image, at, part, key.$2 * key.$1.by);
    }
    return passing ? image : null;
  }

  // [fall] is how fast the pixels it reads count for less, as the shader takes it.
  ui.FragmentShader _read(
    ui.Canvas c,
    ui.Rect to,
    Spot from,
    List<double> map, {
    required int many,
    required double fall,
    double alpha = 1,
  }) {
    final s = GlassPrograms.of(.blur)!.fragmentShader(), image = from.image;
    for (final (i, v) in [
      ...map,
      1 / image.width,
      1 / image.height,
      many.toDouble(),
      fall,
      alpha,
      _clear ? 1.0 : 0.0,
    ].indexed) {
      s.setFloat(i, v);
    }
    s.setImageSampler(0, image, filterQuality: ui.FilterQuality.low);
    c.drawRect(to, GlassPrograms.paint(s));
    return s;
  }

  static ui.Image _drawn(int w, int h, void Function(ui.Canvas c) draw) {
    final rec = ui.PictureRecorder();
    draw(ui.Canvas(rec));
    final picture = rec.endRecording(), image = picture.toImageSync(w, h);
    picture.dispose();
    return image;
  }
}

/// What lies over a part of the page that glass looks at, drawn into each of its looks.
abstract interface class PageCover {
  /// A wide blur of the page that it takes, in points, the strip that is made from, and the only part of the page that is seen in it, if not all.
  (double, Spot, ui.Rect?)? get whole;

  /// Draws what of the page itself shows in it on [c], whose units are the page's device pixels, over [to]. [blurred] draws the [whole] there, as
  /// strongly as it is told.
  void draw(ui.Canvas c, ui.Rect to, void Function(double alpha) blurred);

  /// What it does to the colours of the page in a look over [to], if anything.
  ui.ColorFilter? toneFor(ui.Rect to);

  /// Draws what lies over those colours on [c] in the same way, last.
  void veil(ui.Canvas c, ui.Rect to);
}

/// Several looks at the page in one picture.
class Looks extends Held {
  // [from] is what the picture is made of: on the web it may be drawn later than it is made.
  Looks._(
    this.image,
    List<ui.Image> from,
    List<ui.FragmentShader> shaders,
    this.at,
  ) : super([image, ...from], shaders);

  /// The picture.
  final ui.Image image;

  /// Where each is, in the order they were asked for.
  final List<Spot> at;
}
