/// Reads the pixels of a drawn frame. For ui_core_test's own checks; not
/// exported.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// The pixels of a repaint boundary, drawn at [ratio] times its size.
///
/// Unless a comment says otherwise, all places and distances here are in
/// logical pixels, from the boundary's top left. A colour is a number in RGBA.
class DrawnPixels {
  DrawnPixels._(this.width, this.height, this.ratio, this.bytes)
    : ground = _commonest(bytes, 0, 0, width, height, width);

  /// Draws [boundary] at [ratio] and reads its pixels. In a widget test, call
  /// it inside the tester's `runAsync`.
  static Future<DrawnPixels> of(
    RenderRepaintBoundary boundary,
    double ratio,
  ) async {
    final image = await boundary.toImage(pixelRatio: ratio);
    try {
      final data = await image.toByteData();
      return DrawnPixels._(image.width, image.height, ratio, data!);
    } finally {
      image.dispose();
    }
  }

  /// Whether [boundary] is painted in the current frame. It isn't if it is
  /// scrolled out of view, for example. Always true outside of debug mode.
  static bool inFrame(RenderRepaintBoundary boundary) {
    var shown = true;
    assert(() {
      shown = boundary.debugLayer?.attached ?? false;
      return true;
    }());
    return shown;
  }

  // What was read of a boundary since the last frame, by its ratio.
  static final _read = Expando<Map<double, DrawnPixels>>();

  /// Reads [boundary] at [ratio] as [of] does, inside [runAsync] if it is
  /// given. Throws a [StateError] if the boundary has changed since the last
  /// frame.
  ///
  /// Until the next frame it returns the same pixels again: the checks of a
  /// page all read the same one, and drawing a large page takes seconds.
  static Future<DrawnPixels> read(
    RenderRepaintBoundary boundary,
    double ratio,
    Future<T?> Function<T>(Future<T> Function() work)? runAsync,
  ) async {
    _refuseUnpainted(boundary);
    if (_read[boundary]?[ratio] case final pixels?) return pixels;
    Future<DrawnPixels> draw() => of(boundary, ratio);
    final pixels = _drawn(
      runAsync == null ? await draw() : await runAsync(draw),
    );
    final read = _read[boundary] ??= {};
    if (read.isEmpty) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => _read[boundary] = null,
      );
    }
    return read[ratio] = pixels;
  }

  /// Reads only [rect] of [boundary], as [read] does, and returns where the
  /// pixels start. Outside of debug mode, it reads the whole boundary.
  static Future<({DrawnPixels pixels, Offset origin})> readPart(
    RenderRepaintBoundary boundary,
    Rect rect,
    double ratio,
    Future<T?> Function<T>(Future<T> Function() work)? runAsync,
  ) async {
    OffsetLayer? layer;
    assert(() {
      if (boundary.debugLayer case final OffsetLayer known) layer = known;
      return true;
    }());
    final part = layer;
    if (part == null) {
      return (
        pixels: await read(boundary, ratio, runAsync),
        origin: Offset.zero,
      );
    }
    _refuseUnpainted(boundary);
    Future<DrawnPixels> draw() async {
      final image = await part.toImage(rect, pixelRatio: ratio);
      try {
        final data = await image.toByteData();
        return DrawnPixels._(image.width, image.height, ratio, data!);
      } finally {
        image.dispose();
      }
    }

    final got = runAsync == null ? await draw() : await runAsync(draw);
    return (pixels: _drawn(got), origin: rect.topLeft);
  }

  // Refuses a boundary that repainted since the last frame, outside a
  // tester's runAsync, which would swallow the error.
  static void _refuseUnpainted(RenderRepaintBoundary boundary) {
    var unpainted = false;
    assert(() {
      unpainted = boundary.debugNeedsPaint;
      return true;
    }());
    if (unpainted) {
      throw StateError(
        'The screen changed while it was being read: something on it '
        'repainted after the last frame, most often an image that finished '
        'decoding. Decode the screen\'s images and pump before the check, '
        'as its documentation shows.',
      );
    }
  }

  // What a read drew, or the error when drawing failed (null).
  static DrawnPixels _drawn(DrawnPixels? got) {
    if (got == null) {
      throw StateError(
        'The screen could not be read: drawing it failed (the test reports '
        'why).',
      );
    }
    return got;
  }

  /// Draws [rect] of [layer], both in the layer's own units, with [scale]
  /// pixels for each unit. [ratio] is the number of pixels for a logical pixel.
  /// In a widget test, call it inside the tester's `runAsync`.
  static Future<DrawnPixels> ofLayer(
    OffsetLayer layer,
    Rect rect, {
    required double scale,
    required double ratio,
  }) async {
    final image = await layer.toImage(rect, pixelRatio: scale);
    try {
      final data = await image.toByteData();
      return DrawnPixels._(image.width, image.height, ratio, data!);
    } finally {
      image.dispose();
    }
  }

  /// The area that differs from [other], an image of the same place, in square
  /// logical pixels. A pixel counts if its contrast with the one in [other] is
  /// [contrast] or more.
  double changedFrom(DrawnPixels other, double contrast) {
    var count = 0;
    _eachChanged(other, contrast, (_, _) => count++);
    return count / (ratio * ratio);
  }

  /// How far the changes from [other] go past the top, the bottom, the left and
  /// the right side of [rect], in this order. It looks at the middle half of
  /// each side.
  ///
  /// A number is negative if the change ends inside [rect], and null if there
  /// is none. A pixel counts if its contrast with the one in [other] is
  /// [contrast] or more.
  List<double?> reachPast(Rect rect, DrawnPixels other, double contrast) {
    final out = List<double?>.filled(4, null);
    void reach(int side, double to) =>
        out[side] = math.max(out[side] ?? double.negativeInfinity, to);
    _eachChanged(other, contrast, (px, py) {
      final x = (px + 0.5) / ratio, y = (py + 0.5) / ratio;
      final from = Offset(x, y) - rect.center, half = 0.5 / ratio;
      if (from.dx.abs() < rect.width / 4) {
        from.dy < 0
            ? reach(0, rect.top - y + half)
            : reach(1, y + half - rect.bottom);
      }
      if (from.dy.abs() < rect.height / 4) {
        from.dx < 0
            ? reach(2, rect.left - x + half)
            : reach(3, x + half - rect.right);
      }
    });
    return out;
  }

  void _eachChanged(
    DrawnPixels other,
    double contrast,
    void Function(int x, int y) tell,
  ) {
    for (var y = 0; y < math.min(height, other.height); y++) {
      for (var x = 0; x < math.min(width, other.width); x++) {
        final here = _at(x, y), there = other._at(x, y);
        if (here == there) continue;
        final a = _luminance(here) + 0.05, b = _luminance(there) + 0.05;
        if (math.max(a, b) / math.min(a, b) >= contrast) tell(x, y);
      }
    }
  }

  /// The width of the image, in its own pixels.
  final int width;

  /// The height of the image, in its own pixels.
  final int height;

  /// The number of image pixels for a logical pixel.
  final double ratio;

  /// The pixels in RGBA, row by row.
  final ByteData bytes;

  /// The most frequent colour of the image, which is taken as its background.
  final int ground;

  final _solids = <(int, int, int, int), ({int colour, double share})>{};

  /// The most frequent colour in [rect], such as the background of a card.
  int groundIn(Rect rect) {
    final (left, top, right, bottom) = _span(rect);
    if (right <= left || bottom <= top) return ground;
    return _commonest(bytes, left, top, right, bottom, width);
  }

  /// The most frequent colour in [rect], and its share of the pixels from 0 to
  /// 1.
  ({int colour, double share}) solidIn(Rect rect) {
    final bounds = _span(rect);
    if (_solids[bounds] case final cached?) return cached;
    final (left, top, right, bottom) = bounds;
    final all = (right - left) * (bottom - top);
    if (all <= 0) return (colour: ground, share: 0);
    final counts = <int, int>{};
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        final c = _at(x, y);
        counts[c] = (counts[c] ?? 0) + 1;
      }
    }
    final most = counts.entries.reduce((a, b) => b.value > a.value ? b : a);
    return _solids[bounds] = (colour: most.key, share: most.value / all);
  }

  /// The most frequent colour in [rect] outside of all [except], and its share
  /// of the pixels from 0 to 1. Similar colours count together, so that a soft
  /// gradient is one colour. Null if [except] covers all.
  ({int colour, double share})? solidOutside(Rect rect, List<Rect> except) {
    final (left, top, right, bottom) = _span(rect);
    final holes = [for (final r in except) _span(r)];
    final runs = <int, int>{};
    final counts = <int, int>{};
    var all = 0;
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        if (_inAny(holes, x, y)) continue;
        final c = _at(x, y);
        runs[c & _run] = (runs[c & _run] ?? 0) + 1;
        counts[c] = (counts[c] ?? 0) + 1;
        all++;
      }
    }
    if (all == 0) return null;
    final run = runs.entries.reduce((a, b) => b.value > a.value ? b : a);
    final most = counts.entries
        .where((e) => e.key & _run == run.key)
        .reduce((a, b) => b.value > a.value ? b : a);
    return (colour: most.key, share: run.value / all);
  }

  // The channel bits colours a few steps apart share.
  static const _run = 0xE0E0E0E0;

  /// The most frequent colour of each row in [rect] if [rows] is true, or else
  /// of each column.
  ///
  /// Pixels in [except] are left out, unless they fill the whole line. Pixels
  /// for which [within] returns false are always left out.
  Iterable<int> lineGrounds(
    Rect rect, {
    required bool rows,
    List<Rect> except = const [],
    bool Function(int x, int y)? within,
  }) sync* {
    final (left, top, right, bottom) = _span(rect);
    final holes = [for (final r in except) _span(r)];
    final (lines, across) = rows
        ? ((top, bottom), (left, right))
        : ((left, right), (top, bottom));
    for (var a = lines.$1; a < lines.$2; a++) {
      final kept = <int, int>{};
      final whole = <int, int>{};
      for (var b = across.$1; b < across.$2; b++) {
        final (x, y) = rows ? (b, a) : (a, b);
        if (within != null && !within(x, y)) continue;
        final c = _at(x, y);
        whole[c] = (whole[c] ?? 0) + 1;
        if (!_inAny(holes, x, y)) kept[c] = (kept[c] ?? 0) + 1;
      }
      final counts = kept.isEmpty ? whole : kept;
      if (counts.isEmpty) continue;
      yield counts.entries.reduce((x, y) => y.value > x.value ? y : x).key;
    }
  }

  // Whether pixel [x], [y] is inside any of [holes] (in this image's
  // pixels).
  static bool _inAny(List<(int, int, int, int)> holes, int x, int y) {
    for (final (l, t, r, b) in holes) {
      if (x >= l && x < r && y >= t && y < b) return true;
    }
    return false;
  }

  /// The colour at [x] and [y], or [ground] outside of the image.
  int pixelAt(double x, double y) {
    final px = (x * ratio).floor(), py = (y * ratio).floor();
    if (px < 0 || py < 0 || px >= width || py >= height) return ground;
    return _at(px, py);
  }

  /// The most frequent colour in a band of the width [by] round [rect], which
  /// is the background of [rect]. Returns [ground] if the band is outside of
  /// the image.
  int groundAround(Rect rect, double by) {
    final (left, top, right, bottom) = _span(rect);
    final (l, t, r, b) = _span(rect.inflate(by));
    final counts = <int, int>{};
    for (var y = t; y < b; y++) {
      for (var x = l; x < r; x++) {
        if (x >= left && x < right && y >= top && y < bottom) continue;
        final c = _at(x, y);
        counts[c] = (counts[c] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return ground;
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  /// The bounds of the fill of [colour] round [rect], such as that of a button
  /// round its label. Soft gradients belong to the fill. The search stays
  /// inside [within]. Null if [colour] isn't found next to [rect].
  Rect? fillRound(Rect rect, Rect within, {required int colour}) {
    final (l, t, r, b) = _span(within);
    if (r <= l || b <= t) return null;
    final w = r - l;
    final seen = Uint8List(w * (b - t));
    final queue = <int>[];
    void seed(int x, int y) {
      if (x < l || x >= r || y < t || y >= b) return;
      final i = (y - t) * w + (x - l);
      if (seen[i] != 0 || !alike(_at(x, y), colour)) return;
      seen[i] = 1;
      queue.add(i);
    }

    final (il, it, ir, ib) = _span(rect);
    for (var x = il - 1; x <= ir; x++) {
      seed(x, it - 1);
      seed(x, ib);
    }
    for (var y = it; y < ib; y++) {
      seed(il - 1, y);
      seed(ir, y);
    }
    if (queue.isEmpty) return null;
    var minX = r, minY = b, maxX = l - 1, maxY = t - 1;
    for (var k = 0; k < queue.length; k++) {
      final i = queue[k];
      final x = l + i % w, y = t + i ~/ w;
      minX = math.min(minX, x);
      maxX = math.max(maxX, x);
      minY = math.min(minY, y);
      maxY = math.max(maxY, y);
      final here = _at(x, y);
      for (final (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]) {
        if (nx < l || nx >= r || ny < t || ny >= b) continue;
        final j = (ny - t) * w + (nx - l);
        if (seen[j] != 0) continue;
        final c = _at(nx, ny);
        if (!alike(c, here, by: 10) || !alike(c, colour, by: 64)) continue;
        seen[j] = 1;
        queue.add(j);
      }
    }
    return Rect.fromLTRB(
      minX / ratio,
      minY / ratio,
      (maxX + 1) / ratio,
      (maxY + 1) / ratio,
    );
  }

  /// Whether two colours look the same: no channel differs by more than [by].
  static bool alike(int a, int b, {int by = 8}) {
    for (var shift = 0; shift < 32; shift += 8) {
      if ((((a >> shift) & 0xFF) - ((b >> shift) & 0xFF)).abs() > by) {
        return false;
      }
    }
    return true;
  }

  /// The first and the last row in [rect] with something that isn't [over],
  /// which is [ground] by default. Null if there is none.
  ({double top, double bottom})? inkRows(Rect rect, {int? over}) {
    final face = over ?? ground;
    final (left, top, right, bottom) = _span(rect);
    int? first;
    int? last;
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        if (_differs(_at(x, y), face)) {
          first ??= y;
          last = y;
          break;
        }
      }
    }
    if (first == null) return null;
    return (top: first / ratio, bottom: (last! + 1) / ratio);
  }

  /// The bounds of what is drawn in [rect] on the background [over], which is
  /// [ground] by default. Null if nothing is drawn.
  ///
  /// A pixel counts if a channel differs from [over] by more than [by], or if
  /// its contrast with it is [floor] or more. Pixels in [except], and those for
  /// which [within] returns false, are left out.
  Rect? inkIn(
    Rect rect, {
    int? over,
    List<Rect> except = const [],
    double? floor,
    bool Function(int x, int y)? within,
    int by = 64,
  }) {
    final face = over ?? ground;
    final faceLuminance = _luminance(face);
    bool drawnOn(int c) {
      if (!alike(c, face, by: by)) return true;
      if (floor == null) return false;
      final l = _luminance(c);
      return (math.max(l, faceLuminance) + 0.05) /
              (math.min(l, faceLuminance) + 0.05) >=
          floor;
    }

    final (left, top, right, bottom) = _span(rect);
    final holes = [for (final r in except) _span(r)];
    bool out(int x, int y) {
      for (final (l, t, r, b) in holes) {
        if (x >= l && x < r && y >= t && y < b) return true;
      }
      return false;
    }

    int? first;
    int? last;
    var minX = right;
    var maxX = left - 1;
    for (var y = top; y < bottom; y++) {
      var drawn = false;
      for (var x = left; x < right; x++) {
        if (within != null && !within(x, y)) continue;
        if (drawnOn(_at(x, y)) && !out(x, y)) {
          drawn = true;
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
        }
      }
      if (drawn) {
        first ??= y;
        last = y;
      }
    }
    if (first == null) return null;
    final ink = Rect.fromLTRB(
      minX / ratio,
      first / ratio,
      (maxX + 1) / ratio,
      (last! + 1) / ratio,
    ).intersect(rect);
    return ink.isEmpty ? null : ink;
  }

  /// The top of what is drawn in [rects] on the background [over], to a
  /// fraction of a pixel, in image pixels. Null if nothing is drawn.
  ///
  /// With [label], the bounds of the text, a line that is drawn behind the text
  /// and goes past both its sides is left out.
  ///
  /// With [edge], each row is compared with its own most frequent colour and
  /// not with [over], for text on a gradient or an outline. Pixels for which
  /// [within] returns false are left out.
  double? inkTopFine(
    List<Rect> rects, {
    required int over,
    Rect? label,
    bool edge = false,
    bool Function(int x, int y)? within,
  }) {
    assert(edge || within == null, 'within reads rows from their own ground');
    final spans = [for (final r in rects) _span(r)];
    final (ink, far) = edge
        ? _rowGroundedInk(spans, within)
        : _groundedInk(spans, over, label);
    if (far < 64) return null;
    double? best;
    for (final span in spans) {
      for (var y = span.$2; y < span.$4; y++) {
        final most = ink(span, y);
        // A sixteenth of the ink is where a glyph's edge starts.
        if (most * 16 > far) {
          final edge = y + 1 - most / far;
          if (best == null || edge < best) best = edge;
          break;
        }
      }
    }
    return best;
  }

  /// The bottom of what is drawn in [rects] on the background [over], to a
  /// fraction of a pixel, in image pixels. Null if nothing is drawn. The other
  /// parameters are as in [inkTopFine].
  double? inkBottomFine(
    List<Rect> rects, {
    required int over,
    Rect? label,
    bool edge = false,
    bool Function(int x, int y)? within,
  }) {
    assert(edge || within == null, 'within reads rows from their own ground');
    final spans = [for (final r in rects) _span(r)];
    final (ink, far) = edge
        ? _rowGroundedInk(spans, within)
        : _groundedInk(spans, over, label);
    if (far < 64) return null;
    double? best;
    for (final span in spans) {
      for (var y = span.$4 - 1; y >= span.$2; y--) {
        final most = ink(span, y);
        if (most * 16 > far) {
          final edge = y + most / far;
          if (best == null || edge > best) best = edge;
          break;
        }
      }
    }
    return best;
  }

  /// The colour of the pixel at [x] and [y] in the image, in its own pixels, or
  /// [ground] outside of it.
  int colourAt(int x, int y) =>
      x < 0 || y < 0 || x >= width || y >= height ? ground : _at(x, y);

  /// Whether [c] is a mix of the colours [a] and [b]. Each channel can be
  /// outside of the two by [by].
  static bool between(int c, int a, int b, {int by = 8}) {
    for (var shift = 0; shift < 32; shift += 8) {
      final (v, x, y) = (
        (c >> shift) & 0xFF,
        (a >> shift) & 0xFF,
        (b >> shift) & 0xFF,
      );
      if (v < math.min(x, y) - by || v > math.max(x, y) + by) return false;
    }
    return true;
  }

  /// Returns which pixels in [rect] are inside a round box, by looking for its
  /// edges in each row.
  ///
  /// [face] is the colour of the box. [left] and [right] are the colours beside
  /// it; if both are null, the result is null. [inset] is a distance from the
  /// edges that isn't counted, and [outline] is the largest width of an outline
  /// round the box.
  bool Function(int x, int y)? faceRuns(
    Rect rect, {
    required int face,
    int? left,
    int? right,
    required double inset,
    double outline = 8,
  }) {
    if (left == null && right == null) return null;
    final (l, t, r, b) = _span(rect);
    final step = (inset * ratio).ceil();
    final most = (outline * ratio).ceil();
    final runs = <int, (int, int)>{};
    // How far in from [from] (stepping by [by]) the face starts in row [y].
    int? start(int y, int from, int by, int past) {
      var x = from;
      bool inside(int x) => x >= l && x < r;
      while (inside(x) && alike(_at(x, y), past, by: 16)) {
        x += by;
      }
      if ((x - from).abs() <= 1) return null;
      final edge = x;
      while (inside(x) &&
          (x - edge).abs() < most &&
          !alike(_at(x, y), face, by: 16) &&
          !alike(_at(x, y), past, by: 16)) {
        x += by;
      }
      return x + by * step;
    }

    (int, int) runOf(int y) => runs[y] ??= (
      left == null ? l : start(y, l, 1, left) ?? l,
      right == null ? r - 1 : start(y, r - 1, -1, right) ?? r - 1,
    );
    return (x, y) {
      if (y < t || y >= b) return true;
      final (lo, hi) = runOf(y);
      return x >= lo && x <= hi;
    };
  }

  // How far each row of a span is drawn from that row's commonest colour
  // across [spans] (its ground there: a face's outline, a sheen, a
  // gradient), with the furthest any row is. A pixel [within] says no to
  // is neither ground nor ink. A span's row is read against the spans near
  // it (16 logical pixels either side): a gradient across a wide face is
  // ground where it is drawn, not ink at its far end.
  (int Function((int, int, int, int) span, int y), int) _rowGroundedInk(
    List<(int, int, int, int)> spans,
    bool Function(int x, int y)? within,
  ) {
    final reach = 16 * ratio;
    final near = {
      for (final s in spans)
        s: [
          for (final o in spans)
            if (o.$1 < s.$3 + reach && o.$3 > s.$1 - reach) o,
        ],
    };
    final grounds = <((int, int, int, int), int), int>{};
    int groundOf((int, int, int, int) span, int y) =>
        grounds[(span, y)] ??= () {
          final counts = <int, int>{};
          for (final (l, t, r, b) in near[span]!) {
            if (y < t || y >= b) continue;
            for (var x = l; x < r; x++) {
              if (within != null && !within(x, y)) continue;
              final c = _at(x, y);
              counts[c] = (counts[c] ?? 0) + 1;
            }
          }
          if (counts.isEmpty) return ground;
          return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
        }();

    int ink((int, int, int, int) span, int y) {
      final g = groundOf(span, y);
      var most = 0;
      for (var x = span.$1; x < span.$3; x++) {
        if (within != null && !within(x, y)) continue;
        most = math.max(most, _distance(_at(x, y), g));
      }
      return most;
    }

    var far = 0;
    for (final span in spans) {
      for (var y = span.$2; y < span.$4; y++) {
        far = math.max(far, ink(span, y));
      }
    }
    return (ink, far);
  }

  // [_rowInk] read from the ground [spans] are drawn on: less the ink of
  // their row nearest [over] (a sheen under words, a face lit a little
  // there, is no ink) when that row is ground (within a quarter of the
  // ink), with the furthest any row is from that ground.
  (int Function((int, int, int, int) span, int y), int) _groundedInk(
    List<(int, int, int, int)> spans,
    int over,
    Rect? label,
  ) {
    final raw = _rowInk(over, label);
    var far = 0;
    var floor = 255;
    for (final span in spans) {
      for (var y = span.$2; y < span.$4; y++) {
        final most = raw(span, y);
        far = math.max(far, most);
        floor = math.min(floor, most);
      }
    }
    // No row of ground (every row inked, as in a box cut to the glyphs):
    // read from [over], as drawn.
    if (floor * 4 > far) floor = 0;
    return ((span, y) => math.max(0, raw(span, y) - floor), far - floor);
  }

  // How far from [over] a row of a span (in this image's pixels) is drawn:
  // its furthest pixel, or none when a rule behind [label] (logical) draws
  // it: every pixel just past both of [label]'s sides, from a tenth to a
  // third of its height out, at least half as far from [over]. Unread past
  // the image's edge.
  int Function((int, int, int, int) span, int y) _rowInk(
    int over,
    Rect? label,
  ) {
    int most((int, int, int, int) span, int y) {
      var most = 0;
      for (var x = span.$1; x < span.$3; x++) {
        most = math.max(most, _distance(_at(x, y), over));
      }
      return most;
    }

    if (label == null) return most;
    final (near, out) = (label.height / 10, label.height / 3);
    final (leftFrom, leftTo) = (
      ((label.left - out) * ratio).floor(),
      ((label.left - near) * ratio).floor(),
    );
    final (rightFrom, rightTo) = (
      ((label.right + near) * ratio).ceil(),
      ((label.right + out) * ratio).ceil(),
    );
    if (leftFrom < 0 ||
        rightTo > width ||
        leftTo - leftFrom < 2 ||
        rightTo - rightFrom < 2) {
      return most;
    }
    int least(int from, int to, int y) {
      var least = 255;
      for (var x = from; x < to; x++) {
        least = math.min(least, _distance(_at(x, y), over));
      }
      return least;
    }

    final behind = <int, int>{};
    return (span, y) {
      final inside = most(span, y);
      if (inside == 0) return 0;
      final rule = behind[y] ??= math.min(
        least(leftFrom, leftTo, y),
        least(rightFrom, rightTo, y),
      );
      return rule * 2 >= inside ? 0 : inside;
    };
  }

  /// The bounds of what can be seen in [rect] on the background [over], to a
  /// fraction of a pixel. A row or a column counts if a pixel in it has a
  /// contrast of [floor] or more with [over]. Null if there is none.
  ///
  /// Pixels in [except] and outside of [shape] are left out.
  Rect? outline(
    Rect rect, {
    required int over,
    required double floor,
    List<Rect> except = const [],
    Path? shape,
  }) {
    final (left, top, right, bottom) = _span(rect);
    final w = right - left;
    final h = bottom - top;
    if (w <= 0 || h <= 0) return null;
    final holes = [for (final r in except) _span(r)];
    final ground = _luminance(over);
    final rowMost = List<int>.filled(h, 0);
    final colMost = List<int>.filled(w, 0);
    final rowOff = List<bool>.filled(h, false);
    final colOff = List<bool>.filled(w, false);
    for (var y = 0; y < h; y++) {
      final py = top + y;
      final (from, to) = _inside(shape, py, left, right);
      for (var x = from - left; x < to - left; x++) {
        final px = left + x;
        var hole = false;
        for (final (l, t, r, b) in holes) {
          if (px >= l && px < r && py >= t && py < b) {
            hole = true;
            break;
          }
        }
        if (hole) continue;
        final c = _at(px, py);
        final d = _distance(c, over);
        if (d == 0) continue;
        if (d > rowMost[y]) rowMost[y] = d;
        if (d > colMost[x]) colMost[x] = d;
        final l = _luminance(c);
        final ratio =
            (math.max(l, ground) + 0.05) / (math.min(l, ground) + 0.05);
        if (ratio >= floor) {
          rowOff[y] = true;
          colOff[x] = true;
        }
      }
    }
    final first = rowOff.indexOf(true);
    if (first < 0) return null;
    final ink = Rect.fromLTRB(
      (left + _edge(colMost, colOff.indexOf(true), 1)) / ratio,
      (top + _edge(rowMost, first, 1)) / ratio,
      (left + _edge(colMost, colOff.lastIndexOf(true), -1)) / ratio,
      (top + _edge(rowMost, rowOff.lastIndexOf(true), -1)) / ratio,
    ).intersect(rect);
    return ink.isEmpty ? null : ink;
  }

  // The pixels of row [py] from [left] to [right] whose middles are inside
  // [shape]: the first, and one past the last. The whole span without a
  // shape; none when the span's middle is not inside it. A face's shape is
  // convex (a rounded rectangle, a stadium, a circle), so each end is found
  // by halving. A pixel the edge crosses counts when it is mostly the
  // face's, read for its share by the edge's reading; one mostly outside
  // (a shadow past a rounded corner) does not.
  (int, int) _inside(Path? shape, int py, int left, int right) {
    if (shape == null) return (left, right);
    final y = (py + 0.5) / ratio;
    bool at(int px) => shape.contains(Offset((px + 0.5) / ratio, y));

    final mid = (left + right) ~/ 2;
    if (!at(mid)) return (mid, mid);
    var lo = left;
    var hi = mid;
    while (lo < hi) {
      final m = (lo + hi) ~/ 2;
      if (at(m)) {
        hi = m;
      } else {
        lo = m + 1;
      }
    }
    final from = lo;
    lo = mid;
    hi = right;
    while (lo < hi) {
      final m = (lo + hi) ~/ 2;
      if (at(m)) {
        lo = m + 1;
      } else {
        hi = m;
      }
    }
    return (from, lo);
  }

  // Where an edge falls, in pixels from the start of [most] (each line's
  // furthest pixel from the ground), given [i], the outermost line that
  // stands off, read going [inward] (1: a top or a left edge; -1: a bottom
  // or a right one). [i] and the line outside it count for their share of
  // the edge's colour (the furthest of [i] and the two lines inside it); the
  // line outside only when the one beyond it is clear by comparison, so a
  // faint band is not taken for a partly covered pixel.
  static double _edge(List<int> most, int i, int inward) {
    var far = 0;
    for (var k = 0; k < 3; k++) {
      final j = i + k * inward;
      if (j >= 0 && j < most.length) far = math.max(far, most[j]);
    }
    double share(int j) =>
        j < 0 || j >= most.length ? 0 : math.min(1, most[j] / far);
    final outside = share(i - inward);
    final beyond = share(i - 2 * inward);
    final covered = share(i) + (beyond * 4 < outside ? outside : 0);
    return inward > 0 ? i + 1 - covered : i + covered;
  }

  // Each 8-bit sRGB channel value, linear.
  static final List<double> _linear = [
    for (var i = 0; i < 256; i++)
      i / 255 <= 0.04045
          ? i / 255 / 12.92
          : math.pow((i / 255 + 0.055) / 1.055, 2.4).toDouble(),
  ];

  // An RGBA pixel's relative luminance (WCAG's), 0 to 1.
  static double _luminance(int c) =>
      0.2126 * _linear[(c >> 24) & 0xFF] +
      0.7152 * _linear[(c >> 16) & 0xFF] +
      0.0722 * _linear[(c >> 8) & 0xFF];

  /// Whether [face] has the colour of its background [over], but is raised or
  /// pressed in by a light shadow on one side and a dark one on the other. The
  /// contrast between the two must be [floor] or more.
  bool hasRaisedOutline(Rect face, {required int over, required double floor}) {
    final image = Offset.zero & Size(width / ratio, height / ratio);
    if (face.shortestSide < 12 ||
        !image.contains(face.inflate(1).topLeft) ||
        !image.contains(face.inflate(1).bottomRight)) {
      return false;
    }
    final ground = _luminance(over);
    bool opposite(int a, int b) {
      if (alike(a, over, by: 2) || alike(b, over, by: 2)) return false;
      final first = _luminance(a), second = _luminance(b);
      final dark = math.min(first, second), light = math.max(first, second);
      return dark < ground &&
          light > ground &&
          (light + 0.05) / (dark + 0.05) >= floor;
    }

    for (final fraction in [0.25, 0.5, 0.75]) {
      final x = face.left + face.width * fraction;
      final y = face.top + face.height * fraction;
      if (!alike(pixelAt(x, face.top + 0.5), over, by: 2) ||
          !alike(pixelAt(x, face.bottom - 0.5), over, by: 2) ||
          !alike(pixelAt(face.left + 0.5, y), over, by: 2) ||
          !alike(pixelAt(face.right - 0.5, y), over, by: 2) ||
          !opposite(
            pixelAt(x, face.top - 0.5),
            pixelAt(x, face.bottom + 0.5),
          ) ||
          !opposite(
            pixelAt(face.left - 0.5, y),
            pixelAt(face.right + 0.5, y),
          )) {
        return false;
      }
    }
    return true;
  }

  /// Whether [face] has a light edge at its top and left and a dark one at its
  /// bottom and right, with a contrast of [floor] or more between the two.
  /// [over] is the background.
  bool hasBevel(Rect face, {required int over, required double floor}) {
    if (face.shortestSide < 12 ||
        face.left < 1 ||
        face.top < 1 ||
        face.right + 1 >= width / ratio ||
        face.bottom + 1 >= height / ratio) {
      return false;
    }
    int at(double x, double y) => _at((x * ratio).floor(), (y * ratio).floor());
    final light = at(face.center.dx, face.top + 0.5);
    final dark = at(face.center.dx, face.bottom - 0.5);
    final high = _luminance(light), low = _luminance(dark);
    if (alike(dark, over) ||
        low >= _luminance(over) ||
        (high + 0.05) / (low + 0.05) < floor) {
      return false;
    }
    for (final fraction in [0.25, 0.5, 0.75]) {
      final x = face.left + face.width * fraction;
      final y = face.top + face.height * fraction;
      // Both halves of the rim must have the same sharp edge. A flat fill
      // casting a dark shadow has no brighter rim just inside its top.
      if (!alike(at(x, face.top + 0.5), light) ||
          !alike(at(face.left + 0.5, y), light) ||
          !alike(at(x, face.bottom - 0.5), dark) ||
          !alike(at(face.right - 0.5, y), dark) ||
          !alike(at(x, face.bottom + 0.5), over) ||
          !alike(at(face.right + 0.5, y), over) ||
          high <= _luminance(at(x, face.top + 3))) {
        return false;
      }
    }
    return true;
  }

  /// Whether what is drawn in [rect] is mostly lighter than [over], as a
  /// highlight is, and not darker, as a shadow is.
  bool lit(Rect rect, {required int over}) {
    final (left, top, right, bottom) = _span(rect);
    final ground = _luminance(over);
    var lighter = 0;
    var darker = 0;
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        final c = _at(x, y);
        if (_distance(c, over) < 3) continue;
        if (_luminance(c) > ground) {
          lighter++;
        } else {
          darker++;
        }
      }
    }
    return lighter > 2 * darker;
  }

  /// Whether at least nine of ten pixels in [rect] have the [colour]. False if
  /// [colour] is the same as [over].
  bool paintedIn(Rect rect, {required int colour, required int over}) {
    if (alike(colour, over, by: 2)) return false;
    final left = math.max(0, (rect.left * ratio - 1e-6).ceil());
    final top = math.max(0, (rect.top * ratio - 1e-6).ceil());
    final right = math.min(width, (rect.right * ratio + 1e-6).floor());
    final bottom = math.min(height, (rect.bottom * ratio + 1e-6).floor());
    if (right <= left || bottom <= top) return false;
    var painted = 0;
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        if (alike(_at(x, y), colour)) painted++;
      }
    }
    return painted * 10 >= (right - left) * (bottom - top) * 9;
  }

  /// The share of [rect] in which something other than [over] is drawn, from 0
  /// to 1.
  double inkShare(Rect rect, {required int over}) {
    final (left, top, right, bottom) = _span(rect);
    final all = (right - left) * (bottom - top);
    if (all <= 0) return 0;
    var drawn = 0;
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        if (_differs(_at(x, y), over)) drawn++;
      }
    }
    return drawn / all;
  }

  // The most any channel (alpha too: the image is premultiplied) of two
  // RGBA pixels differs.
  static int _distance(int a, int b) {
    var most = 0;
    for (var shift = 0; shift < 32; shift += 8) {
      most = math.max(
        most,
        (((a >> shift) & 0xFF) - ((b >> shift) & 0xFF)).abs(),
      );
    }
    return most;
  }

  // Include every pixel the rectangle touches. A measured rectangle can use
  // only the part of an edge pixel inside the original logical bounds.
  (int, int, int, int) _span(Rect rect) => (
    (rect.left * ratio).floor().clamp(0, width),
    (rect.top * ratio).floor().clamp(0, height),
    (rect.right * ratio).ceil().clamp(0, width),
    (rect.bottom * ratio).ceil().clamp(0, height),
  );

  int _at(int x, int y) => bytes.getUint32((y * width + x) * 4);

  static int _commonest(
    ByteData bytes,
    int left,
    int top,
    int right,
    int bottom,
    int width,
  ) {
    final counts = <int, int>{};
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        final c = bytes.getUint32((y * width + x) * 4);
        counts[c] = (counts[c] ?? 0) + 1;
      }
    }
    var ground = 0;
    var most = -1;
    counts.forEach((c, n) {
      if (n > most) {
        most = n;
        ground = c;
      }
    });
    return ground;
  }

  // Whether two RGBA pixels differ by more than a quarter of a channel's
  // range: an edge pixel a glyph barely touches is not ink.
  static bool _differs(int a, int b) => !alike(a, b, by: 64);
}
