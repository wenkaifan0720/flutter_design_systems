part of '../checks.dart';

/// Finds blurs that are slow to draw on a phone: a [MaskFilter.blur] with a sigma of 0.5 or less. Use 0.51; you can't
/// see a difference.
///
/// With [mostOnWeb] it also counts every blur, for a browser. The first blur of a visit can stop the page for a second,
/// and a blur of any shape but a box, a circle or a large rounded box is done again in every frame. ui_core's
/// `paintSoftShadow`, `paintInnerShadow`, `paintSoftBorder`, `RawBoxDecoration` and `RawShapeDecoration` look the same
/// without a blur. It then also finds `Vertices` that are made again whenever a widget moves.
///
/// It finds only what is on the screen, so press or focus a control that draws a blur in that state.
///
/// ```dart
/// const DesignBlurCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
///
/// For a screen that also runs in a browser:
///
/// ```dart
/// const DesignBlurCheck(label: 'Mine', mostOnWeb: 0)
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
@immutable
class DesignBlurCheck implements DesignCheck {
  /// Creates the check.
  const DesignBlurCheck({this.label = '', this.mostOnWeb});

  /// The name of what is checked, for the messages.
  final String label;

  /// How many blurs can be on the screen in a browser; null doesn't count them.
  final int? mostOnWeb;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async {
    // In a frame, as everything is painted: some paint by the frame's time.
    late DesignReport report;
    (Object, StackTrace)? thrown;
    tester.binding.addPostFrameCallback((_) {
      try {
        report = check(_testedContext(tester, at));
      } on Object catch (error, stack) {
        thrown = (error, stack);
      }
    });
    tester.binding.scheduleFrame();
    await tester.pump();
    if (thrown case (final error, final stack)) {
      Error.throwWithStackTrace(error, stack);
    }
    return report;
  }

  /// Checks what is painted under [context]. If something is painted by the time of the frame, use
  /// [DesignChecks.runDesignCheck], which checks inside a frame.
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root is! RenderBox || !root.hasSize) {
      return DesignReport(label, const []);
    }
    // Once further up, as while a page scrolls, and then where it is: some render
    // objects keep the place they were painted at last.
    final moved = mostOnWeb == null
        ? null
        : _heard(root, const Offset(0, -37.3));
    final heard = _heard(root, Offset.zero);
    return DesignReport(label, [
      for (final (box, sigma) in heard.fine)
        '${_casterName(box)} draws a blur of $sigma, which a phone blurs the '
            'long way in every frame: 0.51 looks the same and is drawn quickly',
      if (mostOnWeb case final most? when heard.onWeb.length > most)
        for (final (box, what) in heard.onWeb)
          '${_casterName(box)} blurs $what (${heard.onWeb.length} such blurs, '
              '$most allowed): paintSoftShadow of ui_core needs none',
      if (moved != null)
        for (final box in heard.madeSince(moved))
          '${_casterName(box)} makes a net of points anew when it only moves, as in '
              'every frame while a page scrolls, which costs a phone more than '
              'drawing it: keep the Vertices and move the canvas',
    ]);
  }

  // What [root] paints [by] away from its place.
  static _BlurCanvas _heard(RenderBox root, Offset by) {
    final heard = _BlurCanvas();
    final painting = _BlurContext(heard);
    // A test draws box shadows hard; an app doesn't.
    final hard = debugDisableShadows;
    debugDisableShadows = false;
    try {
      heard.painting = root;
      root.paint(painting, _offsetInLayer(root) + by);
    } finally {
      debugDisableShadows = hard;
      painting.dispose();
    }
    return heard;
  }

  // Where [box] is painted in its layer, so that painting it once more leaves
  // the layers under it where they are.
  static Offset _offsetInLayer(RenderBox box) {
    RenderObject up = box;
    while (!up.isRepaintBoundary && up.parent != null) {
      up = up.parent!;
    }
    return up == box
        ? Offset.zero
        : MatrixUtils.transformPoint(box.getTransformTo(up), Offset.zero);
  }
}

// Paints on [ear], and tells it which render object paints.
class _BlurContext extends OnceMoreContext {
  _BlurContext(this.ear) : super(ear);

  final _BlurCanvas ear;

  // Held until everything is painted, and by what keeps one after that.
  final List<LayerHandle<Layer>> _handles = [];

  L _hold<L extends Layer>(L layer) {
    _handles.add(LayerHandle<Layer>(layer));
    return layer;
  }

  @override
  void paintChild(RenderObject child, Offset offset) {
    final outer = ear.painting;
    ear.painting = child;
    final at = child.isRepaintBoundary ? Offset.zero : offset;
    child.paint(this, at);
    // The painter of a shape keeps the hard shadows a test's own frames draw: only
    // one made now draws them soft.
    if (child case RenderDecoratedBox(:final ShapeDecoration decoration)
        when decoration.shadows?.isNotEmpty ?? false) {
      decoration.createBoxPainter(() {})
        ..paint(ear, at, child.configuration.copyWith(size: child.size))
        ..dispose();
    }
    ear.painting = outer;
  }

  @override
  OpacityLayer pushOpacity(
    Offset offset,
    int alpha,
    PaintingContextCallback painter, {
    OpacityLayer? oldLayer,
  }) {
    painter(this, offset);
    // The one on the screen stays.
    return oldLayer ?? _hold(OpacityLayer());
  }

  @override
  ColorFilterLayer pushColorFilter(
    Offset offset,
    ColorFilter colorFilter,
    PaintingContextCallback painter, {
    ColorFilterLayer? oldLayer,
  }) {
    painter(this, offset);
    return oldLayer ?? _hold(ColorFilterLayer());
  }

  @override
  void dispose() {
    for (final handle in _handles) {
      handle.layer = null;
    }
    super.dispose();
  }
}

// A canvas that draws nothing and listens for blurs drawn the long way.
class _BlurCanvas implements Canvas {
  RenderObject? painting;

  /// The boxes that draw a blur that is slow on a phone, with its sigma.
  final Set<(RenderBox, String)> fine = {};

  /// Every blur in a browser, with what is blurred and what it costs.
  final List<(RenderBox, String)> onWeb = [];

  /// The `Vertices`, with what draws them.
  final Map<ui.Vertices, RenderObject?> nets = Map.identity();

  /// The boxes that draw `Vertices` which [before] doesn't have.
  Set<RenderBox> madeSince(_BlurCanvas before) => {
    for (final MapEntry(key: net, value: from) in nets.entries)
      if (!before.nets.containsKey(net)) ?_boxOf(from),
  };

  static RenderBox? _boxOf(RenderObject? from) {
    RenderObject? box = from;
    while (box != null && box is! RenderBox) {
      box = box.parent;
    }
    return box as RenderBox?;
  }

  @override
  void noSuchMethod(Invocation call) {
    if (call.positionalArguments case [final ui.Vertices net, ...]) {
      nets[net] = painting;
    }
    for (final paint in call.positionalArguments.whereType<Paint>()) {
      final sigma = switch (paint.maskFilter) {
        final filter? => _fineSigma(filter),
        null => null,
      };
      final what = switch (paint.maskFilter) {
        final filter? => _onWeb(call, paint, filter),
        null => null,
      };
      if (sigma == null && what == null) continue;
      final box = _boxOf(painting);
      if (box == null) continue;
      if (sigma != null) fine.add((box, sigma));
      if (what != null) onWeb.add((box, what));
    }
  }

  // What [call] blurs with [filter], and what that costs a browser.
  static String? _onWeb(Invocation call, Paint paint, MaskFilter filter) {
    final told = RegExp(r', (\d+\.\d)\)$').firstMatch('$filter')?[1];
    final sigma = told == null ? 0.0 : double.parse(told);
    if (sigma == 0) return null;
    final box = paint.style == PaintingStyle.stroke
        ? null
        : switch ((call.memberName, call.positionalArguments)) {
            (#drawRect || #drawCircle, _) => RRect.zero,
            (#drawOval, [final Rect rect, _]) => RRect.fromRectXY(
              rect,
              rect.width / 2,
              rect.height / 2,
            ),
            (#drawRRect, [final RRect box, _]) => box.scaleRadii(),
            _ => null,
          };
    const again = 'which a browser does in several passes in every frame';
    if (box == null) return 'an outline that is no round box, $again';
    final r = box.tlRadius;
    final even =
        r.x == r.y && {r, box.trRadius, box.brRadius, box.blRadius}.length == 1;
    final least = 2 * (r.x + 3 * sigma);
    if (even &&
        (r.x == 0 ||
            box.width > least && box.height > least ||
            box.width == box.height && r.x >= box.width / 2)) {
      return 'a shape for which a browser first has to compile programs of their '
          'own, while the page stands still';
    }
    return even
        ? 'a box of ${box.width.toStringAsFixed(0)} by '
              '${box.height.toStringAsFixed(0)}, too small for its corners, $again'
        : 'a box whose corners differ, $again';
  }

  @override
  int getSaveCount() => 1;

  @override
  Float64List getTransform() => Matrix4.identity().storage;

  @override
  Rect getLocalClipBounds() => Rect.largest;

  @override
  Rect getDestinationClipBounds() => Rect.largest;

  // [filter]'s sigma where it is over 0 and at most 0.5. A mask filter tells
  // its sigma in words alone, to one decimal place; past that, it equals the
  // filter made with the same one.
  static String? _fineSigma(MaskFilter filter) {
    final told = RegExp(r', (\d+\.\d)\)$').firstMatch('$filter')?[1];
    if (told == null || double.parse(told) > 0.5) return null;
    bool isOf(double sigma) => BlurStyle.values.any(
      (style) => filter == MaskFilter.blur(style, sigma),
    );
    if (isOf(0)) return null;
    for (var hundredths = 1; hundredths <= 50; hundredths++) {
      // A paint keeps it in single precision.
      final sigma = hundredths / 100;
      if (isOf(Float32List.fromList([sigma]).single)) return '$sigma';
    }
    return told == '0.5' ? null : 'about $told';
  }
}
