part of '../checks.dart';

/// The contrast each run of text and each icon a screen draws reads against
/// what is drawn under it, and each checkbox, radio and switch at rest against
/// the background round it, measured: a report lists every reading as an
/// advisory, and fails only under the levels a test passes as [failUnder]. It
/// holds no levels of its own, and no design system's tests run it: it is for
/// an app that must meet a level (WCAG's, a public service's), which it names.
///
/// Each reading names the text (or an icon, a run of separators alone, a text
/// entry's hint), its size, its colour and its background's, and the ratio, to
/// two places and never rounded up:
/// `words "Due soon" (14.0 px): #959595 on #ffffff reads 2.99:1`. A reading
/// under its level is a problem too, with the level: `..., under 3:1`.
///
/// A disabled control's text and icon are left out, as WCAG leaves them: its
/// semantics say it is not enabled, or it is a control whose own focus can't be
/// taken (a disabled `CupertinoButton`, or `DropdownButton` arrow and all). A
/// button with no focus of its own (`CupertinoDialogAction`) is read, as is
/// text beside live controls under a focus that holds theirs. Also left out:
/// text no one sees (in a transparent colour or opacity, off stage, clipped
/// away, painted over, covered by an overlay drawn after it in the pixels read:
/// an open popover, menu or dialog over the page, which never counts as the
/// test's own font), text drawn over a background of more than one colour (a
/// picture, a gradient), whose background no one colour names, and text over a
/// background the boundary it reads holds translucent. It reads the outermost
/// repaint boundary drawing the text, which in an app is the route's own: a
/// dialog's surface there has no page behind it, so a test that wraps its app
/// in a `RepaintBoundary` reads a dialog's text over the page it covers. Text
/// in the very colour of its background reads 1:1. A text field's typed text is
/// not read. A run of separators alone (a "·" between two dates, a breadcrumb's
/// "/", a rule's "│") says no words and is held as an icon is. Each run of text
/// is read in its own colour (its style's, through any opacity on the way)
/// against the commonest colour drawn under it, as the screen shows it: a list
/// row's own layer holds the text, not the page under it. It reads the drawn
/// pixels, so text in the test's own font (no ratio can be read) is a problem
/// whatever the levels.
///
/// A checkbox, a radio or a switch at rest (unchecked, not chosen, at off,
/// and enabled; its semantics say which) shows no mark of its state, so only
/// its own drawing tells it is there, which WCAG holds to 3:1 (1.4.11). Each
/// is read as the colour of its drawing that stands out most from the
/// background round it (over at least a line a pixel wide and four long,
/// outside its words), against that background, the commonest colour in a
/// ring two pixels wide round its box, and held to
/// [DesignContrastLevels.controls]:
/// `a checkbox "Remember me" at rest: #767676 on #ffffff reads 4.54:1`. One
/// that draws nothing of its own at rest reads 1:1; one round which no one
/// colour lies is left out, as is one that wears its words or its icon at its
/// middle (a segment, a chip, a toggle button), which they tell. A test passes its tester's `runAsync`, and the
/// levels its app must meet:
///
/// ```dart
/// final report = await const DesignContrastCheck(
///   label: 'Mine',
///   // WCAG 2's AA levels, for an app that must meet them.
///   failUnder: DesignContrastLevels(words: 4.5, largeWords: 3, icons: 3),
/// ).check(tester.element(find.byType(SettingsScreen)), runAsync: tester.runAsync);
/// report.verify();
/// ```
@immutable
class DesignContrastCheck implements DesignCheck {
  /// A check for [label], failing under [failUnder]'s levels.
  const DesignContrastCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
    this.failUnder = const DesignContrastLevels(),
    this.pixelRatio = 3,
  }) : label = label ?? look ?? '';

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// [label]'s former name.
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) =>
      check(_testedContext(tester, at), runAsync: tester.runAsync);

  /// The levels under which a reading is a problem, which [DesignReport.verify]
  /// fails on. None by default: the report only measures.
  final DesignContrastLevels failUnder;

  /// The scale the screen is drawn at to read its pixels.
  final double pixelRatio;

  /// Reads every run of text and every icon drawn under [context] (on screen,
  /// under a repaint boundary as every route is). A test passes its tester's
  /// `runAsync` (reading pixels takes real time); null reads them directly.
  Future<DesignReport> check(
    BuildContext context, {
    Future<T?> Function<T>(Future<T> Function() work)? runAsync,
  }) async {
    final root = context.findRenderObject();
    if (root == null) return DesignReport(label, const []);
    final shown = _shownIn(root);
    final off = _offWords(context);
    final controls = _restingControls(context);
    final entries = [
      for (final b in shown)
        if (b is RenderEditable) _global(b),
    ];
    final pixels = <RenderRepaintBoundary, DrawnPixels>{};
    final problems = <String>[];
    final readings = <String>[];
    final fallback = <String>[];
    for (final p in shown.whereType<RenderParagraph>()) {
      if (off.contains(p) || _disabledAbove(p)) continue;
      final boundary = _seenIn(p);
      if (boundary == null) continue;
      final drawn = pixels[boundary] ??= await DrawnPixels.read(
        boundary,
        pixelRatio,
        runAsync,
      );
      final global = _global(p);
      final viewId = _viewIdOf(p);
      final hint = entries.any((e) {
        final both = e.intersect(global);
        return both.width > 0 &&
            both.height > 0 &&
            both.width * both.height >= global.width * global.height * 0.5;
      });
      for (final run in _ContrastRun.of(p, boundary, drawn)) {
        // Words an overlay drawn later covers in the pixels read (an open
        // popover, menu or dialog over the page) show nothing of their own:
        // neither their contrast nor their font can be read.
        if (viewId != null && _covered(p, boundary, run.rect, viewId)) {
          continue;
        }
        if (run.testFont) {
          fallback.add('"${run.text}"');
          continue;
        }
        final glyph = run.icon || run.separator;
        final what = run.icon
            ? 'an icon'
            : run.separator
            ? 'a separator'
            : hint
            ? 'a hint'
            : run.large
            ? 'large words'
            : 'words';
        final said =
            '$what ${run.icon ? '' : '"${run.text}" '}'
            '(${run.size.toStringAsFixed(1)} px): '
            '${_hex(run.ink)} on ${_hex(run.ground)} reads '
            '${_under(run.ratio)}:1';
        readings.add(said);
        final level = glyph
            ? failUnder.icons
            : failUnder._words(large: run.large, hint: hint);
        if (level != null && run.ratio < level) {
          problems.add('$said, under ${_ratio(level)}');
        }
      }
    }
    for (final (:box, :name) in controls) {
      if (_disabledAbove(box)) continue;
      final boundary = _seenIn(box);
      if (boundary == null) continue;
      final rect = MatrixUtils.transformRect(
        box.getTransformTo(boundary),
        Offset.zero & box.size,
      ).intersect(Offset.zero & boundary.size);
      final viewId = _viewIdOf(box);
      if (viewId != null && _covered(box, boundary, rect, viewId)) continue;
      final words = [
        for (final w in _shownIn(box))
          MatrixUtils.transformRect(
            w.getTransformTo(boundary),
            Offset.zero & w.size,
          ),
      ];
      if (rect.isEmpty || _wornOnFace(rect, words)) continue;
      // Read round it at three times its size at least, so a thin line
      // covers whole pixels.
      final (pixels: part, :origin) = await DrawnPixels.readPart(
        boundary,
        rect.inflate(4).intersect(Offset.zero & boundary.size),
        math.max(pixelRatio, 3),
        runAsync,
      );
      final edge = _restingEdge(part, rect.shift(-origin), [
        for (final w in words) w.shift(-origin),
      ]);
      if (edge == null) continue;
      final said =
          '$name at rest: ${_hex(edge.ink)} on ${_hex(edge.ground)} reads '
          '${_under(edge.ratio)}:1';
      readings.add(said);
      final level = failUnder.controls;
      if (level != null && edge.ratio < level) {
        problems.add('$said, under ${_ratio(level)}');
      }
    }
    if (fallback.isNotEmpty) {
      return DesignReport(label, [_testFontProblem(fallback)]);
    }
    return DesignReport(label, problems, advisories: readings);
  }

  // Each checkbox, radio and switch shown under [context] at rest
  // (unchecked, not chosen, at off; a checkbox partly checked is not) that
  // can be used, with its role and words: the outermost box whose semantics
  // say so. One whose own focus can't be taken (a disabled RawRadio's
  // FocusableActionDetector) is off, as WCAG leaves it.
  static List<({RenderBox box, String name})> _restingControls(
    BuildContext context,
  ) {
    final found = <({RenderBox box, String name})>[];
    void visit(Element e) {
      if (e.widget case Semantics(:final properties)) {
        final state = properties.toggled ?? properties.checked;
        if (state != null) {
          final box = e.findRenderObject();
          if (!state &&
              properties.mixed != true &&
              box is RenderBox &&
              box.hasSize &&
              _isShown(box) &&
              !_focusOffIn(e)) {
            final role = properties.toggled != null
                ? 'a switch'
                : properties.inMutuallyExclusiveGroup ?? false
                ? 'a radio'
                : 'a checkbox';
            final words = (properties.label ?? '').replaceAll('\n', ' ').trim();
            found.add((
              box: box,
              name: words.isEmpty
                  ? role
                  : '$role "${words.length > 32 ? '${words.substring(0, 31)}…' : words}"',
            ));
          }
          return;
        }
      }
      e.visitChildren(visit);
    }

    visit(context as Element);
    return found;
  }

  // Whether the first focus under [control] can't be taken.
  static bool _focusOffIn(Element control) {
    bool? can;
    void visit(Element e) {
      if (can != null) return;
      if (e.widget case final Focus focus when focus is! FocusScope) {
        can = focus.canRequestFocus;
        return;
      }
      e.visitChildren(visit);
    }

    control.visitChildren(visit);
    return can == false;
  }

  // Whether a control in [rect] wears its [words] (or its icon) at its
  // middle, as a segment, a chip or a toggle button does: they tell what it
  // is, and are read as words. A checkbox, a radio or a switch has its words
  // beside its mark.
  static bool _wornOnFace(Rect rect, List<Rect> words) {
    if (words.isEmpty) return false;
    final all = words.reduce((a, b) => a.expandToInclude(b));
    final off = all.center - rect.center;
    return off.dx.abs() <= math.max(2, rect.width * 0.1) &&
        off.dy.abs() <= math.max(2, rect.height * 0.1);
  }

  // A control at rest as [drawn] shows it in [rect] (in the boundary read):
  // the colour of its drawing that stands out most from the ground round it,
  // over at least a line a pixel wide and four long (a speck of smoothing is
  // no edge), outside its [words]; that ground, the commonest colour in a
  // ring two pixels wide round it; and the ratio between. Null when the ring
  // is no one colour (a picture, a gradient), or there is nothing to read.
  static ({int ink, int ground, double ratio})? _restingEdge(
    DrawnPixels drawn,
    Rect rect,
    List<Rect> words,
  ) {
    if (rect.width < 1 || rect.height < 1) return null;
    final px = _Px(drawn, rect);
    final round = px.ringCommonest((2 * drawn.ratio).ceil());
    if (round == null || round.share < 0.6) return null;
    final holes = [for (final w in words) _Px(drawn, w)];
    final read = <(double, int)>[];
    for (var y = px.top; y < px.bottom; y++) {
      for (var x = px.left; x < px.right; x++) {
        if (holes.any(
          (h) => x >= h.left && x < h.right && y >= h.top && y < h.bottom,
        )) {
          continue;
        }
        final c = px._at(x, y);
        read.add((_ContrastRun._contrast(c, round.colour), c));
      }
    }
    if (read.isEmpty) return null;
    read.sort((a, b) => b.$1.compareTo(a.$1));
    final least = math.max(1, (4 * drawn.ratio * drawn.ratio).ceil());
    final (ratio, ink) = read[math.min(least, read.length) - 1];
    return (ink: ink, ground: round.colour, ratio: ratio);
  }

  /// Checks the screen `screen` gives in each of [palettes], by day and by
  /// night: [show] puts the design system in a palette (null: its own palette)
  /// and a brightness and pumps it. One report, each line headed with its
  /// palette and brightness. (For variants other than palettes, see
  /// [DesignSweep].)
  ///
  /// ```dart
  /// final report = await const DesignContrastCheck(label: 'Mine').sweep(
  ///   show: (palette, brightness) async {
  ///     // The look's own colour API takes the palette.
  ///     final theme = palette == null
  ///         ? MyThemeData(brightness: brightness)
  ///         : MyThemeData.from(
  ///             accent: palette.accent,
  ///             paper: palette.neutral,
  ///             brightness: brightness,
  ///           );
  ///     await tester.pumpWidget(
  ///       MyApp(theme: theme, home: const SettingsScreen()),
  ///     );
  ///     await tester.pumpAndSettle();
  ///   },
  ///   screen: () => tester.element(find.byType(SettingsScreen)),
  ///   runAsync: tester.runAsync,
  /// );
  /// // Every reading, headed with its palette and brightness.
  /// report.advisories.forEach(debugPrint);
  /// ```
  Future<DesignReport> sweep({
    required Future<void> Function(
      DesignPalette? palette,
      Brightness brightness,
    )
    show,
    required BuildContext Function() screen,
    Iterable<DesignPalette?> palettes = const [null, ...DesignPalette.common],
    Future<T?> Function<T>(Future<T> Function() work)? runAsync,
  }) async {
    final problems = <String>[];
    final readings = <String>[];
    for (final palette in palettes) {
      for (final brightness in Brightness.values) {
        await show(palette, brightness);
        final report = await check(screen(), runAsync: runAsync);
        final head =
            '${palette?.name ?? 'its own palette'}, '
            '${brightness == Brightness.dark ? 'night' : 'day'}: ';
        problems.addAll(report.problems.map((p) => '$head$p'));
        readings.addAll(report.advisories.map((a) => '$head$a'));
      }
    }
    return DesignReport(label, problems, advisories: readings);
  }

  // Whether something an overlay draws after [p] stands over its run at
  // [rect] (in [boundary]) in the pixels read: the first box a pointer hits
  // at the run's start, middle or end is in [boundary], is neither [p] nor
  // round it, and is drawn by a later child of an Overlay than [p]'s own (a
  // popover over its field, a menu or a dialog's surface over the page). A
  // route's barrier is not: the page shows through it, and is read as it
  // shows. Nor is a box stacked over the words inside one page (a row's
  // ink): that is the page's own drawing.
  // The view [o] is drawn in, from its pipeline's root (a RenderView), so a
  // check run from above every View (a tester's root element) finds it too.
  static int? _viewIdOf(RenderObject o) {
    RenderObject? up = o;
    while (up != null && up is! RenderView) {
      up = up.parent;
    }
    return up is RenderView ? up.flutterView.viewId : null;
  }

  static bool _covered(
    RenderBox p,
    RenderRepaintBoundary boundary,
    Rect rect,
    int viewId,
  ) {
    final toScreen = boundary.getTransformTo(null);
    final inset = math.min(rect.width / 4, 4.0);
    for (final x in [rect.left + inset, rect.center.dx, rect.right - inset]) {
      final at = MatrixUtils.transformPoint(
        toScreen,
        Offset(x, rect.center.dy),
      );
      RenderObject? top;
      for (final entry in _pathAt(at, viewId)) {
        if (entry.target case final RenderObject target) {
          top = target;
          break;
        }
      }
      if (top == null || top is! RenderBox) continue;
      if (_isWithin(top, p) || _isWithin(p, top)) continue;
      if (!_isWithin(top, boundary) || _isBarrier(top)) continue;
      if (_overlayDrawsAfter(top, p)) return true;
    }
    return false;
  }

  // Whether [over] is drawn by a later child of an Overlay than [under]: the
  // nearest box round both is an Overlay's, which visits its children in the
  // order it paints them (each entry, then its portals' overlay children).
  static bool _overlayDrawsAfter(RenderObject over, RenderObject under) {
    final chain = <RenderObject>[];
    for (RenderObject? up = under; up != null; up = up.parent) {
      chain.add(up);
    }
    RenderObject? overChild;
    for (RenderObject? up = over; up != null; up = up.parent) {
      final at = chain.indexOf(up);
      if (at > 0) {
        if (up.runtimeType.toString() != '_RenderTheater') return false;
        final underChild = chain[at - 1];
        var order = 0;
        var overAt = -1;
        var underAt = -1;
        up.visitChildren((c) {
          if (identical(c, overChild)) overAt = order;
          if (identical(c, underChild)) underAt = order;
          order++;
        });
        return overAt > underAt && underAt >= 0;
      }
      overChild = up;
    }
    return false;
  }

  // A level as set: 3:1, 4.5:1, 2.65:1.
  static String _ratio(double r) =>
      '${r.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')}:1';

  static String _hex(int rgb) =>
      '#${(rgb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  // Whether a control round [p] says it is not enabled.
  static bool _disabledAbove(RenderObject p) {
    for (RenderObject? up = p; up != null; up = up.parent) {
      if (up is RenderSemanticsAnnotations && up.properties.enabled == false) {
        return true;
      }
    }
    return false;
  }

  // The words of each control whose own focus can't be taken, read from
  // the widgets round them. The nearest focus round the words (but a
  // scope's) says, and it is a control's when a button's semantics stand
  // round it (a disabled CupertinoButton's FocusableActionDetector) or
  // round the words inside it (a disabled DropdownButton's InkWell, round
  // its selected item), no semantics boundary between, or else when it
  // holds a button's semantics and no other focus (the same InkWell, round
  // its arrow). A button with no focus of its own (a CupertinoDialogAction)
  // is live, as are words under a focus round a page's live controls.
  static Set<RenderObject> _offWords(BuildContext context) {
    final words = <(RenderObject, List<_Round>)>[];
    final round = <_Round>[];
    ({bool button, bool focus}) visit(Element e) {
      final w = e.widget;
      final said = switch (w) {
        Semantics() => _Round(
          button: w.properties.button ?? false,
          boundary: w.container || w.explicitChildNodes,
          focus: w.properties.focused == null ? null : true,
        ),
        FocusScope() => null,
        Focus(includeSemantics: true) => _Round(focus: w.canRequestFocus),
        _ => null,
      };
      if (said != null) round.add(said);
      if (e is RenderObjectElement && e.renderObject is RenderParagraph) {
        words.add((e.renderObject, [...round]));
      }
      var button = false, focus = false;
      e.visitChildren((child) {
        final inside = visit(child);
        button = button || inside.button;
        focus = focus || inside.focus;
      });
      if (said == null) return (button: button, focus: focus);
      round.removeLast();
      said
        ..holdsButton = button
        ..holdsFocus = focus;
      return (
        button: said.button || (button && !said.boundary),
        focus: focus || said.focus != null,
      );
    }

    visit(context as Element);
    return {
      for (final (p, path) in words)
        if (_offIn(path)) p,
    };
  }

  // Whether the nearest focus in [round] (the innermost last) can't be
  // taken and is a control's.
  static bool _offIn(List<_Round> round) {
    var inButton = false;
    for (var i = round.length - 1; i >= 0; i--) {
      final r = round[i];
      if (inButton && r.boundary) return false;
      if (r.button) inButton = true;
      final focus = r.focus;
      if (focus == null) continue;
      if (focus) return false;
      if (inButton) return true;
      for (var j = i - 1; j >= 0; j--) {
        if (round[j].button) return true;
        if (round[j].boundary) break;
      }
      return r.holdsButton && !r.holdsFocus;
    }
    return false;
  }

  // [ratio] to two places, never rounded up to a level it is under.
  static String _under(double ratio) =>
      ((ratio * 100).floor() / 100).toStringAsFixed(2);
}

/// The contrast levels a test holds a screen's text, icons and controls at
/// rest to, as [DesignContrastCheck.failUnder]: a reading under its level is a
/// problem. None is set by default, and a kind left unset is held to nothing
/// but as each says. They are the app's own levels (WCAG 2's AA is text 4.5:1,
/// large text, icons and controls at rest 3:1), never a design system's.
@immutable
class DesignContrastLevels {
  /// Levels for text, large text, icons, hints and controls at rest.
  const DesignContrastLevels({
    this.words,
    this.largeWords,
    this.icons,
    this.hints,
    this.controls,
  });

  /// The least ratio for text, and for large text and hints left unset.
  final double? words;

  /// The least ratio for large text (24 px, or 18.66 px bold, at the text scale
  /// shown); unset, it is held to [words].
  final double? largeWords;

  /// The least ratio for an icon, and for a run of separators alone (a "·"
  /// between two dates); unset, they are held to nothing.
  final double? icons;

  /// The least ratio for a text entry's hint or placeholder (text drawn where
  /// its typed text goes); unset, a hint is held as other text of its size.
  final double? hints;

  /// The least ratio for a checkbox, a radio or a switch at rest (unchecked,
  /// not chosen, at off) against the background round it: what tells it is there
  /// when no mark of its state does. WCAG 2's level for it is 3:1 (1.4.11);
  /// unset, it is held to nothing.
  final double? controls;

  // The level for words, large or not, a hint or not.
  double? _words({required bool large, required bool hint}) {
    final asWords = large ? largeWords ?? words : words;
    return hint ? hints ?? asWords : asWords;
  }

  @override
  bool operator ==(Object other) =>
      other is DesignContrastLevels &&
      other.words == words &&
      other.largeWords == largeWords &&
      other.icons == icons &&
      other.hints == hints &&
      other.controls == controls;

  @override
  int get hashCode => Object.hash(words, largeWords, icons, hints, controls);

  @override
  String toString() =>
      'DesignContrastLevels(words: $words, largeWords: $largeWords, '
      'icons: $icons, hints: $hints, controls: $controls)';
}

/// A palette people ask an app for: an [accent] and, when they name one,
/// the [neutral] background it stands on. [common] are the five named most,
/// which [DesignContrastCheck.sweep] tries by default.
@immutable
class DesignPalette {
  /// A palette called [name].
  const DesignPalette(this.name, {required this.accent, this.neutral});

  /// Navy on white.
  static const navy = DesignPalette(
    'navy + white',
    accent: Color(0xFF1F3A68),
    neutral: Color(0xFFFFFFFF),
  );

  /// Green on white.
  static const green = DesignPalette(
    'green + white',
    accent: Color(0xFF2E7D32),
    neutral: Color(0xFFFFFFFF),
  );

  /// Gold on black.
  static const blackAndGold = DesignPalette(
    'black + gold',
    accent: Color(0xFFC9A227),
    neutral: Color(0xFF111111),
  );

  /// Purple, with no background named.
  static const purple = DesignPalette('purple', accent: Color(0xFF6D28D9));

  /// A pastel blush on cream.
  static const pastel = DesignPalette(
    'pastel + cream',
    accent: Color(0xFFF4A7B9),
    neutral: Color(0xFFFFF4EC),
  );

  /// The five palettes people ask for most: blue or navy with white, green
  /// with white, black with gold, purple, and a pastel.
  static const common = [navy, green, blackAndGold, purple, pastel];

  /// [common]'s former name.
  @Deprecated('Use common. This was renamed in ui_core_test 2.2.0.')
  static const briefs = common;

  /// The palette's name, for messages.
  final String name;

  /// Its accent.
  final Color accent;

  /// Its neutral background, or null when none is named.
  final Color? neutral;

  @override
  bool operator ==(Object other) =>
      other is DesignPalette &&
      other.name == name &&
      other.accent == accent &&
      other.neutral == neutral;

  @override
  int get hashCode => Object.hash(name, accent, neutral);

  @override
  String toString() => 'DesignPalette($name)';
}

// The marks that part words and say none themselves: dots, bullets, bars,
// slashes, dashes and the box rules a terminal draws, and spaces.
final Set<int> _separators = {for (final c in ' \u{a0}·•∙‧|│┃/\\—–-'.runes) c};

// One run of words (one style) of a paragraph, as drawn: its ink, the
// ground under it and the contrast between.
class _ContrastRun {
  _ContrastRun._({
    required this.text,
    required this.icon,
    required this.separator,
    required this.large,
    required this.size,
    required this.ink,
    required this.ground,
    required this.ratio,
    required this.rect,
    this.testFont = false,
  });

  final String text;
  final bool icon;

  // Separators alone (a "·", a "/", a "│"), which say no words.
  final bool separator;
  final bool large;
  final double size;
  final int ink;
  final int ground;
  final double ratio;

  // Where it is drawn in the boundary read.
  final Rect rect;
  final bool testFont;

  // The runs of [p] drawn in [boundary] ([drawn]) that can be read: shown,
  // in one colour, over a ground of one colour.
  static List<_ContrastRun> of(
    RenderParagraph p,
    RenderRepaintBoundary boundary,
    DrawnPixels drawn,
  ) {
    // What paints it: the opacity on the way (up to the boundary, whose
    // pixels are the screen as seen) and the clips round it.
    var alpha = 1.0;
    Rect? clip;
    RenderObject child = p;
    for (var up = p.parent; up != null; up = up.parent) {
      if (identical(child, boundary)) break;
      switch (up) {
        case RenderOpacity(:final opacity):
          alpha *= opacity;
        case RenderAnimatedOpacity(:final opacity):
          alpha *= opacity.value;
      }
      if (up.describeApproximatePaintClip(child) case final r?) {
        final inBoundary = MatrixUtils.transformRect(
          up.getTransformTo(boundary),
          r,
        );
        clip = clip == null ? inBoundary : clip.intersect(inBoundary);
      }
      child = up;
    }
    if (alpha <= 0.01) return const [];
    final toBoundary = p.getTransformTo(boundary);
    final screen = Offset.zero & boundary.size;
    final runs = <_ContrastRun>[];
    var offset = 0;
    void walk(InlineSpan span, TextStyle? inherited) {
      final style = inherited == null
          ? span.style
          : inherited.merge(span.style);
      if (span is PlaceholderSpan) {
        offset += 1;
        return;
      }
      if (span is! TextSpan) return;
      final text = span.text;
      if (text != null && text.isNotEmpty) {
        final start = offset;
        offset += text.length;
        final run = _read(
          p,
          drawn,
          text,
          style,
          alpha,
          start,
          offset,
          toBoundary,
          clip == null ? screen : clip.intersect(screen),
        );
        if (run != null) runs.add(run);
      }
      for (final c in span.children ?? const <InlineSpan>[]) {
        walk(c, style);
      }
    }

    walk(p.text, null);
    return runs;
  }

  static _ContrastRun? _read(
    RenderParagraph p,
    DrawnPixels drawn,
    String text,
    TextStyle? style,
    double alpha,
    int start,
    int end,
    Matrix4 toBoundary,
    Rect clip,
  ) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _emoji(trimmed)) return null;
    if (style?.foreground?.shader != null) return null;
    final colour =
        style?.foreground?.color ?? style?.color ?? const Color(0xFF000000);
    // Words in a transparent colour (room kept for them) no one sees.
    if (colour.a * alpha <= 0.01) return null;
    final boxes = p.getBoxesForSelection(
      TextSelection(baseOffset: start, extentOffset: end),
    );
    if (boxes.isEmpty) return null;
    var rect = boxes.first.toRect();
    for (final b in boxes.skip(1)) {
      rect = rect.expandToInclude(b.toRect());
    }
    rect = MatrixUtils.transformRect(toBoundary, rect).intersect(clip);
    if (rect.width < 1 || rect.height < 1) return null;
    final px = _Px(drawn, rect);
    final first = px.commonest();
    if (first == null) return null;
    var ink = _blend(first.colour, colour, alpha);
    // Words whose box is all their own colour: in the very colour of the
    // ground going on round them they read 1:1; in the test's own font,
    // which fills each letter's box, the ground round them is another.
    final filled = first.share >= 0.95 && _Px._apart(ink, first.colour) <= 6;
    final boxed =
        filled && px.ringShare(first.colour, (3 * drawn.ratio).round()) < 0.5;
    final same = filled && !boxed;
    final ground = filled ? first : (px.commonest(away: ink) ?? first);
    // A ground the boundary holds translucent (a dialog's surface, read
    // without the page behind it) is no one colour anyone sees.
    if (ground.alpha < 250) return null;
    ink = _blend(ground.colour, colour, alpha);
    // Its own colour, apart from the ground's, where it stands: none when
    // something is painted over it.
    final seen = filled ? first.share : px.share(ink, apartFrom: ground.colour);
    if (!filled && seen < 0.004) return null;
    final ratio = _contrast(ink, ground.colour);
    final icon = isIconGlyph(trimmed) || _iconFont(style?.fontFamily);
    // The test's own font draws each letter as a solid box.
    final testFont =
        !icon && trimmed.length >= 3 && (boxed || (!same && seen >= 0.5));
    if (boxed && !testFont) return null;
    // A ground of more than one colour: a picture, a gradient.
    if (!testFont && ground.share < 0.6) return null;
    final size = p.textScaler.scale(style?.fontSize ?? 14);
    final bold = (style?.fontWeight ?? FontWeight.normal).value >= 700;
    return _ContrastRun._(
      text: trimmed.length > 40 ? '${trimmed.substring(0, 40)}…' : trimmed,
      icon: icon,
      separator: !icon && trimmed.runes.every(_separators.contains),
      large: size >= 24 || (size >= 18.66 && bold),
      size: size,
      ink: ink,
      ground: ground.colour,
      ratio: ratio,
      rect: rect,
      testFont: testFont,
    );
  }

  static bool _iconFont(String? family) {
    final f = (family ?? '').toLowerCase();
    return f.contains('icon') ||
        f.contains('lucide') ||
        f.contains('symbols') ||
        f.contains('phosphor');
  }

  static bool _emoji(String text) => text.runes.any(
    (r) => (r >= 0x1F000 && r <= 0x1FAFF) || (r >= 0x2600 && r <= 0x27BF),
  );

  // [colour] at [alpha] over [ground] (0xRRGGBB).
  static int _blend(int ground, Color colour, double alpha) {
    final a = (colour.a * alpha).clamp(0.0, 1.0);
    int mix(int g, double c) => (g + ((c * 255).round() - g) * a).round();
    return mix(ground >> 16 & 0xFF, colour.r) << 16 |
        mix(ground >> 8 & 0xFF, colour.g) << 8 |
        mix(ground & 0xFF, colour.b);
  }

  static double _contrast(int a, int b) {
    double lum(int c) {
      double lin(int v) {
        final s = v / 255;
        return s <= 0.04045
            ? s / 12.92
            : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
      }

      return 0.2126 * lin(c >> 16 & 0xFF) +
          0.7152 * lin(c >> 8 & 0xFF) +
          0.0722 * lin(c & 0xFF);
    }

    final x = lum(a), y = lum(b);
    return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
  }
}

// The outermost repaint boundary drawn in the last frame that draws [node]:
// the screen as seen, with what lies under [node]'s own layer (a list draws
// each row in a layer of its own, which holds its words but not the page
// under them).
RenderRepaintBoundary? _seenIn(RenderObject node) {
  RenderRepaintBoundary? seen;
  for (RenderObject? up = node; up != null; up = up.parent) {
    if (up is RenderRepaintBoundary && DrawnPixels.inFrame(up)) seen = up;
  }
  return seen;
}

// The drawn pixels inside a rect (logical, in the boundary), as 0xRRGGBB.
class _Px {
  _Px(this.drawn, Rect rect)
    : left = (rect.left * drawn.ratio).floor().clamp(0, drawn.width),
      top = (rect.top * drawn.ratio).floor().clamp(0, drawn.height),
      right = (rect.right * drawn.ratio).ceil().clamp(0, drawn.width),
      bottom = (rect.bottom * drawn.ratio).ceil().clamp(0, drawn.height);

  final DrawnPixels drawn;
  final int left, top, right, bottom;

  int _at(int x, int y) =>
      drawn.bytes.getUint32((y * drawn.width + x) * 4) >> 8;

  int _alphaAt(int x, int y) =>
      drawn.bytes.getUint8((y * drawn.width + x) * 4 + 3);

  static int _apart(int a, int b) => math.max(
    ((a >> 16 & 0xFF) - (b >> 16 & 0xFF)).abs(),
    math.max(
      ((a >> 8 & 0xFF) - (b >> 8 & 0xFF)).abs(),
      ((a & 0xFF) - (b & 0xFF)).abs(),
    ),
  );

  // The commonest colour (in buckets of 8 levels a channel): the commonest
  // exact colour in the commonest bucket, with the share of the pixels read
  // the bucket holds and its mean alpha; pixels within 6 levels of [away]
  // are not read.
  ({int colour, double share, int alpha})? commonest({int? away}) {
    final counts = <int, List<int>>{};
    final colours = <int, Map<int, int>>{};
    var all = 0;
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        final c = _at(x, y);
        if (away != null && _apart(c, away) <= 6) continue;
        all++;
        final k =
            (c >> 19 & 0x1F) << 10 | (c >> 11 & 0x1F) << 5 | (c >> 3 & 0x1F);
        final e = counts.putIfAbsent(k, () => [0, 0]);
        e[0]++;
        e[1] += _alphaAt(x, y);
        final exact = colours[k] ??= <int, int>{};
        exact[c] = (exact[c] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    final key = counts.keys.reduce(
      (a, b) => counts[a]![0] >= counts[b]![0] ? a : b,
    );
    final n = counts[key]![0];
    final exact = colours[key]!.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    );
    return (colour: exact.key, share: n / all, alpha: counts[key]![1] ~/ n);
  }

  // The commonest colour in a ring [by] pixels wide round these, and the
  // share of the ring's pixels within 6 levels of it; null with no ring.
  ({int colour, double share})? ringCommonest(int by) {
    final counts = <int, int>{};
    final l = math.max(0, left - by), t = math.max(0, top - by);
    final r = math.min(drawn.width, right + by);
    final b = math.min(drawn.height, bottom + by);
    for (var y = t; y < b; y++) {
      for (var x = l; x < r; x++) {
        if (x >= left && x < right && y >= top && y < bottom) continue;
        final c = _at(x, y);
        counts[c] = (counts[c] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    final most = counts.entries.reduce((a, b) => b.value >= a.value ? b : a);
    return (colour: most.key, share: ringShare(most.key, by));
  }

  // The share of the pixels in a ring [by] pixels wide round these within
  // 6 levels of [colour] (1 with no ring, at the drawn pixels' edge).
  double ringShare(int colour, int by) {
    var near = 0, all = 0;
    final l = math.max(0, left - by), t = math.max(0, top - by);
    final r = math.min(drawn.width, right + by);
    final b = math.min(drawn.height, bottom + by);
    for (var y = t; y < b; y++) {
      for (var x = l; x < r; x++) {
        if (x >= left && x < right && y >= top && y < bottom) continue;
        all++;
        if (_apart(_at(x, y), colour) <= 6) near++;
      }
    }
    return all == 0 ? 1 : near / all;
  }

  // The share of the pixels within 6 levels of [colour] and more than 6
  // from [apartFrom].
  double share(int colour, {required int apartFrom}) {
    var near = 0, all = 0;
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        all++;
        final c = _at(x, y);
        if (_apart(c, colour) <= 6 && _apart(c, apartFrom) > 6) near++;
      }
    }
    return all == 0 ? 0 : near / all;
  }
}

// A widget round some words, as the check reads it for a control's focus:
// a button's semantics, a semantics boundary, or a focus and whether it can
// be taken, with what it holds.
class _Round {
  _Round({this.button = false, this.boundary = false, this.focus});

  final bool button;
  final bool boundary;
  // Null where the widget says nothing of focus.
  final bool? focus;
  // A button's semantics inside, no boundary between; another focus inside.
  bool holdsButton = false;
  bool holdsFocus = false;
}
