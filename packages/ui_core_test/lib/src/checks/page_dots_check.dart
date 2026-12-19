part of '../checks.dart';

/// Whether each dot of a row of page dots (a carousel's, a paged view's)
/// stands out from the background it is drawn on, measured: the dot that isn't
/// the current page shows no mark of its state, so only its own drawing tells
/// a page is there, which WCAG holds to 3:1 (1.4.11, the graphics a control
/// needs to be understood).
///
/// Each row is a widget of the type [dots] names (the design system's page
/// dots), read in the pixels the screen draws. Its background is the
/// commonest colour in its box (the row is mostly the background between its
/// dots); each dot is a run of pixels apart from the background, joined side
/// by side, with any run it overlaps (a ring round a lens is one dot), words
/// in the row ("2 of 5") left out; and each is read as the colour of its
/// drawing that stands out most from the background, over at least a line a
/// pixel wide and four long (a speck of smoothing is no dot's edge), against
/// that background:
/// `page dot 3 of 5: #c8c8c8 on #ffffff reads 1.66:1`. A report lists every
/// reading as an advisory and a reading under [failUnder] as a problem. A row
/// on no one colour (a picture, a gradient) is left out, as is one an overlay
/// drawn after it covers.
///
/// ```dart
/// final report = await tester.runDesignCheck(
///   const DesignPageDotsCheck(label: 'Mine', dots: MyPageDots),
/// );
/// report.verify();
/// ```
@immutable
class DesignPageDotsCheck implements DesignCheck {
  /// A check of the rows of [dots] under what it reads, failing under
  /// [failUnder].
  const DesignPageDotsCheck({
    this.label = '',
    required this.dots,
    this.failUnder = 3,
    this.pixelRatio = 3,
  });

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// The widget type of a row of page dots.
  final Type dots;

  /// The ratio under which a dot's reading is a problem: 3, WCAG's for the
  /// graphics a control needs.
  final double failUnder;

  /// The scale the rows are drawn at to read their pixels, 3 at least.
  final double pixelRatio;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) =>
      check(_testedContext(tester, at), runAsync: tester.runAsync);

  /// Reads every row of [dots] shown under [context]. A test passes its
  /// tester's `runAsync` (reading pixels takes real time); null reads them
  /// directly.
  Future<DesignReport> check(
    BuildContext context, {
    Future<T?> Function<T>(Future<T> Function() work)? runAsync,
  }) async {
    final rows = <RenderBox>[];
    void visit(Element e) {
      if (e.widget.runtimeType == dots) {
        final box = e.findRenderObject();
        if (box is RenderBox && box.hasSize && box.attached) rows.add(box);
        return;
      }
      e.visitChildren(visit);
    }

    visit(context as Element);
    final problems = <String>[];
    final readings = <String>[];
    for (final row in rows) {
      final boundary = _seenIn(row);
      if (boundary == null) continue;
      final rect = MatrixUtils.transformRect(
        row.getTransformTo(boundary),
        Offset.zero & row.size,
      ).intersect(Offset.zero & boundary.size);
      if (rect.isEmpty) continue;
      final viewId = DesignContrastCheck._viewIdOf(row);
      if (viewId != null &&
          DesignContrastCheck._covered(row, boundary, rect, viewId)) {
        continue;
      }
      final (pixels: drawn, :origin) = await DrawnPixels.readPart(
        boundary,
        rect,
        math.max(pixelRatio, 3),
        runAsync,
      );
      // Words in the row (a "2 of 5" beside the marks) are no dots.
      final words = <Rect>[];
      void findWords(RenderObject o) {
        if (o is RenderParagraph && o.attached && o.hasSize) {
          words.add(
            MatrixUtils.transformRect(
              o.getTransformTo(boundary),
              Offset.zero & o.size,
            ).shift(-origin),
          );
        }
        o.visitChildren(findWords);
      }

      findWords(row);
      for (final dot in _dotsIn(drawn, rect.shift(-origin), words)) {
        final said =
            'page dot ${dot.index} of ${dot.count}: '
            '${DesignContrastCheck._hex(dot.ink)} on '
            '${DesignContrastCheck._hex(dot.ground)} reads '
            '${DesignContrastCheck._under(dot.ratio)}:1';
        readings.add(said);
        if (dot.ratio < failUnder) {
          problems.add('$said, under ${DesignContrastCheck._ratio(failUnder)}');
        }
      }
    }
    return DesignReport(label, problems, advisories: readings);
  }

  // The dots drawn in [rect] of [drawn], start to end: each run of pixels
  // apart from the row's ground (its commonest colour), joined side by side,
  // read as the colour that stands out most from the ground over at least
  // four pixels' length of a line a pixel wide. Empty when the ground is no
  // one colour.
  static List<({int index, int count, int ink, int ground, double ratio})>
  _dotsIn(DrawnPixels drawn, Rect rect, List<Rect> words) {
    final px = _Px(drawn, rect);
    final ground = px.commonest();
    // A grained or faintly shaded lid still shows one colour in a quarter of
    // its pixels at least; a picture does not.
    if (ground == null || ground.share < 0.25) return const [];
    final w = px.right - px.left, h = px.bottom - px.top;
    if (w <= 0 || h <= 0) return const [];
    final seen = List<bool>.filled(w * h, false);
    bool apart(int x, int y) =>
        _Px._apart(px._at(px.left + x, px.top + y), ground.colour) > 6;
    final least = math.max(1, (4 * drawn.ratio).ceil());
    // Each run of pixels apart from the ground, joined side by side, with
    // the box round it.
    final runs = <({Rect box, List<(double, int)> contrasts})>[];
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (seen[y * w + x] || !apart(x, y)) continue;
        final contrasts = <(double, int)>[];
        var (minX, minY, maxX, maxY) = (x, y, x, y);
        final todo = <int>[y * w + x];
        seen[y * w + x] = true;
        while (todo.isNotEmpty) {
          final at = todo.removeLast();
          final ax = at % w, ay = at ~/ w;
          minX = math.min(minX, ax);
          maxX = math.max(maxX, ax);
          minY = math.min(minY, ay);
          maxY = math.max(maxY, ay);
          final c = px._at(px.left + ax, px.top + ay);
          contrasts.add((_ContrastRun._contrast(c, ground.colour), c));
          for (final (nx, ny) in [
            (ax - 1, ay),
            (ax + 1, ay),
            (ax, ay - 1),
            (ax, ay + 1),
          ]) {
            if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
            final k = ny * w + nx;
            if (seen[k] || !apart(nx, ny)) continue;
            seen[k] = true;
            todo.add(k);
          }
        }
        runs.add((
          box: Rect.fromLTRB(
            minX.toDouble(),
            minY.toDouble(),
            maxX + 1.0,
            maxY + 1.0,
          ),
          contrasts: contrasts,
        ));
      }
    }
    // Runs whose boxes overlap are one dot: a ring printed round a lens, a
    // lens and its glint.
    final groups = <({Rect box, List<(double, int)> contrasts})>[];
    for (final run in runs) {
      var box = run.box;
      final contrasts = [...run.contrasts];
      for (var i = groups.length - 1; i >= 0; i--) {
        if (!groups[i].box.overlaps(box)) continue;
        box = box.expandToInclude(groups[i].box);
        contrasts.addAll(groups[i].contrasts);
        groups.removeAt(i);
      }
      groups.add((box: box, contrasts: contrasts));
    }
    // The words' boxes, in the pixels read.
    final wordBoxes = [
      for (final r in words)
        Rect.fromLTRB(
          r.left * drawn.ratio - px.left,
          r.top * drawn.ratio - px.top,
          r.right * drawn.ratio - px.left,
          r.bottom * drawn.ratio - px.top,
        ).inflate(1),
    ];
    final found = <({double left, int ink, double ratio})>[];
    for (final group in groups) {
      if (wordBoxes.any((w) => w.contains(group.box.center))) continue;
      final contrasts = group.contrasts;
      // A speck of smoothing, smaller than a line a pixel wide and four
      // long, is no dot.
      if (contrasts.length < least) continue;
      contrasts.sort((a, b) => b.$1.compareTo(a.$1));
      final (ratio, ink) = contrasts[least - 1];
      found.add((left: group.box.left, ink: ink, ratio: ratio));
    }
    found.sort((a, b) => a.left.compareTo(b.left));
    return [
      for (final (i, d) in found.indexed)
        (
          index: i + 1,
          count: found.length,
          ink: d.ink,
          ground: ground.colour,
          ratio: d.ratio,
        ),
    ];
  }
}
