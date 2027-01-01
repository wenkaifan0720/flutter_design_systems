import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'bar.dart' show GlassButtonGroup, liesInGlassBar;
import 'button.dart' show GlassButton;
import 'change.dart';
import 'concentric.dart';
import 'glass.dart';
import 'ground.dart' show PageGround;
import 'motion.dart';
import 'over_all.dart';
import 'page.dart' show OneFrame;
import 'ring.dart' show GlassFocusRing;
import 'stay_route.dart';

/// Marks a card, a picture or a row that a sheet or a page can grow out of, by its [key], and a menu that `showGlassMenu` opens from it.
///
/// Glass needs no mark: a [GlassButton] or a [GlassButtonGroup] with a key is one by itself. While what grew out of it is open, its place is
/// empty; it goes back into it as it closes. Put the ring that shows the keyboard in it too, a [GlassFocusRing], so that it goes along.
///
/// ```dart
/// GlassSource(
///   key: ValueKey(photo.id),
///   shape: const GlassShape.rounded(20),
///   child: PhotoCard(photo),
/// )
/// ```
class GlassSource extends StatelessWidget {
  /// Marks [child].
  const GlassSource({
    required Key super.key,
    this.shape = const GlassShape.rounded(0),
    required this.child,
  });

  /// The outline of [child], whose corners what grows out of it starts with.
  final GlassShape shape;

  /// What is marked.
  final Widget child;

  @override
  Widget build(BuildContext context) => placed(
    shape,
    without: const GlassShape.rounded(0),
    uniform: true,
    builder: (shape) => _Source(shape: shape, child: child),
  );
}

class _Source extends SingleChildRenderObjectWidget {
  const _Source({required this.shape, super.child});

  final GlassShape shape;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSource(shape);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderSource).shape = shape;
}

/// What has the key [of] stands on [child], which is glass, and is found as that: a page that names it grows out of the glass.
class SourceUnder extends StatelessWidget {
  /// Finds [child] by [of].
  const SourceUnder({super.key, required this.of, required this.child});

  /// The key of what stands on it.
  final Key? of;

  /// The glass.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Marks words or a sign without glass, a plain button's, that a menu can come out of. Nothing finds it by a key.
class WordsSource extends SingleChildRenderObjectWidget {
  /// Marks [child].
  const WordsSource({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSource(const GlassShape.rounded(0), words: true);
}

class _RenderSource extends RenderProxyBox implements SourceBox {
  _RenderSource(this.shape, {this.words = false});

  @override
  GlassShape shape;

  // See [WordsSource].
  final bool words;

  // Off the page for good, which what it was lent to hears only after.
  bool _over = false;

  bool _lent = false;
  @override
  bool get lent => _lent;
  @override
  set lent(bool value) {
    if (value == _lent) return;
    _lent = value;
    _layer.layer?.lent = value;
    if (_over) return;
    if (!value) _layer.layer = null;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  final _layer = LayerHandle<_SourceLayer>();
  @override
  ContainerLayer? get held => _layer.layer;

  // A list may have one in every row: at rest it has no layer of its own.
  @override
  bool get isRepaintBoundary => _lent;

  @override
  OffsetLayer updateCompositedLayer({
    required covariant OffsetLayer? oldLayer,
  }) {
    final layer = oldLayer as _SourceLayer? ?? _SourceLayer();
    _layer.layer = layer..lent = _lent;
    return layer;
  }

  @override
  void dispose() {
    _over = true;
    _layer.layer = null;
    super.dispose();
  }
}

// Its own layer while it is lent: it stays where it is in the tree and is painted there, but isn't seen.
class _SourceLayer extends OffsetLayer {
  bool _lent = false;
  set lent(bool value) {
    if (value == _lent) return;
    _lent = value;
    markNeedsAddToScene();
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    // What it drew before would be taken again in the next frame, as long as nothing on it changes.
    if (_lent) {
      engineLayer = null;
      return;
    }
    super.addToScene(builder);
  }
}

/// A piece of the page that something can grow out of. While it is [lent] it isn't drawn in its own place: what grows out of it draws it.
abstract interface class SourceBox implements RenderBox {
  /// Whether it is drawn elsewhere. It keeps its place in the layout, and answers there.
  abstract bool lent;

  /// Its outline.
  GlassShape get shape;

  /// What holds what lies on it, once it has been painted.
  ContainerLayer? get held;
}

/// Glass on the page that other glass can grow out of, which draws it, with what lies on it, in a [LentGlass].
abstract interface class GlassSourceBox implements SourceBox {
  /// What it is made of.
  GlassLook get look;

  /// How it answers a finger, and what moves it under one.
  GlassTouch? get touch;

  /// See [touch].
  GlassMotion? get motion;

  /// Its way from one look to another.
  GlassChange? get change;

  /// How much of it there is; all when null.
  GlassShare? get share;
}

/// The one piece of glass under [context], or null where there is none or more than one.
GlassSourceBox? loneGlassUnder(BuildContext? context) =>
    loneGlassIn(context?.findRenderObject());

/// The same in [box].
GlassSourceBox? loneGlassIn(RenderObject? box) => switch (_loneUnder(box)) {
  final GlassSourceBox glass => glass,
  _ => null,
};

SourceBox? _loneUnder(RenderObject? box) {
  final all = <SourceBox>[];
  // A bar's group holds the button that takes its place where there is no room, which isn't painted.
  void visit(RenderObject box) =>
      box is SourceBox && !(box is _RenderSource && box.words)
      ? all.add(box)
      : box.visitChildren(
          (child) => box.paintsChild(child) ? visit(child) : null,
        );
  if (box != null) visit(box);
  return all.length == 1 && all.single.hasSize ? all.single : null;
}

/// See [sourceOf]: the piece, whether it is a button in a bar, and whether it is the glass over a tab bar.
typedef Source = ({SourceBox box, bool bar, bool over});

/// What a menu that is asked for from a widget comes out of, by the [asker] that it lays out: the glass, the marked card or the plain button in
/// it, where nothing else is. Null for a row with a button in it, say, which isn't what was pressed.
SourceBox? sourceIsAll(RenderObject asker) {
  final all = <SourceBox>[];
  var more = false;
  void visit(RenderObject box) {
    if (box is SourceBox) return all.add(box);
    var ends = true;
    box.visitChildren((child) {
      ends = false;
      if (box.paintsChild(child)) visit(child);
    });
    more |= switch (box) {
      RenderParagraph() || RenderEditable() || RenderImage() => true,
      RenderDecoratedBox() || RenderCustomPaint() => ends,
      _ => false,
    };
  }

  visit(asker);
  return more || all.length != 1 || !all.single.hasSize ? null : all.single;
}

/// The piece of the page with this [key] on the page of [context], as far as it can be seen: null where there is none, or where it has been
/// scrolled away or lies on a tab that isn't shown. A key may be on several pages, but on one page only once.
Source? sourceOf(Key key, BuildContext context) {
  final overlay = overlayOver(context).context,
      page = switch (ModalRoute.of(context)) {
        // A part that a function brought up has a page of its own, with nothing on it.
        final StayRoute<dynamic> stay => stay.under,
        final route => route?.subtreeContext,
      };
  return sourceIn(key, page ?? overlay, overlay.findRenderObject()!);
}

/// The same on the page that [page] is of, as far as [over] shows it.
Source? sourceIn(Key key, BuildContext page, RenderObject over) {
  final found = <Source>[];
  void visit(Element element) {
    // A page under another one, of a navigator within this page.
    if (element.widget case TickerMode(enabled: false)) return;
    final its = switch (element.widget) {
      SourceUnder(:final of) => of,
      Widget(key: final its) => its,
    };
    if (its != key) return element.visitChildren(visit);
    final box = _loneUnder(element.findRenderObject());
    if (box != null && _seen(box, over)) {
      found.add((
        box: box,
        bar: liesInGlassBar(element),
        over: element.widget is SourceUnder,
      ));
    }
  }

  // Not visitChildElements, which can't be asked while widgets are built, as when a sheet is told to open.
  (page as Element).visitChildren(visit);
  // Told, not thrown: a navigator that asks for it would be left half way.
  assert(() {
    if (found.length > 1) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: FlutterError(
            'Two things on one page have the key $key, so that what comes from it doesn\'t know which one to come out of. '
            'Give each its own key.',
          ),
          library: 'liquid_glass_design_ui',
        ),
      );
    }
    return true;
  }());
  return found.firstOrNull;
}

// Whether any of [box] is painted and not cut away on the way up to [over].
bool _seen(RenderBox box, RenderObject over) {
  var rect = Offset.zero & box.size;
  RenderObject child = box;
  while (child != over) {
    final parent = child.parent;
    if (parent == null || !parent.paintsChild(child)) return false;
    final to = Matrix4.identity();
    parent.applyPaintTransform(child, to);
    rect = MatrixUtils.transformRect(to, rect);
    if (parent.describeApproximatePaintClip(child) case final clip?) {
      rect = rect.intersect(clip);
    }
    if (rect.width <= 0 || rect.height <= 0) return false;
    child = parent;
  }
  return true;
}

/// Where [box] lies in the overlay of [context].
Rect placeOf(RenderBox box, BuildContext context) =>
    boxIn(box, overlayOver(context).context.findRenderObject()!);

/// Where [source] lies on what [over] draws.
Rect placeIn(SourceBox source, RenderObject over) => boxIn(source, over);

/// Where [box] lies on what [over] draws, as large as it is drawn there: on a sheet short of its full height that is less than it is.
Rect boxIn(RenderBox box, RenderObject over) =>
    MatrixUtils.transformRect(box.getTransformTo(over), Offset.zero & box.size);

/// The colour that fills [page], where it is one: what shows round the page as it is drawn back. Null where nothing plain does.
Color? fillOf(BuildContext page) {
  final whole = page.findRenderObject();
  if (whole is! RenderBox || !whole.hasSize) return null;
  // One the page was given lies under all that is on it.
  Color? found, under;
  void visit(Element element) {
    if (found != null) return;
    final box = element.findRenderObject();
    if (box is! RenderBox || !box.hasSize || box.size != whole.size) return;
    if (element.widget case PageGround(:final own?) when own.a == 1) {
      under = own;
    }
    final colour = switch (element.widget) {
      ColoredBox(:final color) => color,
      DecoratedBox(
        decoration: BoxDecoration(:final color, image: null, gradient: null),
      ) =>
        color,
      _ => null,
    };
    if (colour != null && colour.a == 1) {
      found = colour;
    } else {
      element.visitChildren(visit);
    }
  }

  (page as Element).visitChildren(visit);
  return found ?? under;
}

/// [source] where something grows out of it, with [words] round what lies on it.
class LentGlass extends StatelessWidget {
  /// Draws it.
  const LentGlass({
    super.key,
    required this.source,
    required this.dpr,
    this.share,
    required this.words,
  });

  /// The glass on the page.
  final GlassSourceBox source;

  /// Device pixels per point.
  final double dpr;

  /// See [GlassPane.share].
  final GlassShare? share;

  /// Shows what lies on it, given as its child.
  final Widget Function(Widget child) words;

  @override
  Widget build(BuildContext context) => GlassPane(
    look: source.look,
    shape: source.shape,
    dpr: dpr,
    touch: source.touch,
    motion: source.motion,
    change: source.change,
    share: switch ((share, source.share)) {
      (final own?, final its?) => (
        glass: own.glass * its.glass,
        words: own.words * its.words,
      ),
      (final own, final its) => own ?? its,
    },
    child: words(HeldBy(source)),
  );
}

/// What lies on [source], drawn from its top left corner.
class HeldBy extends LeafRenderObjectWidget {
  /// Draws it.
  const HeldBy(this.source, {super.key});

  /// The piece of the page that holds it.
  final SourceBox source;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHeld(source);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHeld).source = source;
}

class _RenderHeld extends RenderBox {
  _RenderHeld(this._source);

  SourceBox _source;
  set source(SourceBox value) {
    if (value == _source) return;
    _source = value;
    markNeedsPaint();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.addLayer(_HeldLayer(_source, offset));
}

// What lies on a piece of the page that is lent, where that is drawn.
class _HeldLayer extends Layer with OneFrame {
  _HeldLayer(this.source, this.offset);

  final SourceBox source;
  final Offset offset;

  // What lies on it can change without this layer.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    final held = source.held;
    if (held == null || !held.attached) return;
    forOneFrame(builder, builder.pushOffset(offset.dx, offset.dy));
    held.addChildrenToScene(builder);
    builder.pop();
  }

  @override
  bool findAnnotations<S extends Object>(
    AnnotationResult<S> result,
    Offset localPosition, {
    required bool onlyFirst,
  }) => false;
}
