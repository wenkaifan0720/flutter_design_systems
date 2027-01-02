import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'change.dart';
import 'glass.dart' show GlassScope, debugCheckHasGlassPage;
import 'group.dart' show GlassGroup, glassGroupOf;
import 'laws.dart';
import 'page.dart';
import 'programs.dart';
import 'run.dart' show Moves;
import 'shape/content.dart';
import 'shape/figure.dart';
import 'shape/flow.dart';
import 'shape/motion.dart';
import 'shape/picture.dart' show figureOf;
import 'slab.dart';
import 'strips.dart' show PageLook;
import 'style.dart' show GlassSettings;
import 'tones.dart' show pageInk;

/// How glass in the shape of a text or a drawing goes over into another shape.
enum GlassShapeChange {
  /// It flows into it, as a liquid does. What both have stays where it is, or slides to its new place.
  flow,

  /// It fades out as the new one fades in. What both have stays.
  fade,

  /// It is there at once.
  none,
}

/// Whatever its [child] shows, made of glass: a symbol, a logo, a drawing.
///
/// Where the child paints there is glass. Its colours don't count, only how opaque it is. It bends, blurs and lights the page under it as a [Glass]
/// does, and it can be of any size, though thin strokes and small symbols are easier to recognise in a plain colour.
///
/// ```dart
/// // Play flows into pause.
/// GlassSilhouette(
///   value: isPlaying,
///   child: Icon(isPlaying ? Icons.pause : Icons.play_arrow, size: 96),
/// )
/// ```
///
/// It shows the page that was painted before it in the nearest [GlassScope]. Glass doesn't show glass: on a [Glass] it is hard to see.
///
/// With Reduce Transparency, and where a [GlassSettings] turns glass off, the shape is filled in the colour of labels, or in [tint].
///
/// See also:
///
///  * `GlassText`, for words and numbers.
class GlassSilhouette extends StatelessWidget {
  /// Makes glass of what [child] shows.
  const GlassSilhouette({
    super.key,
    this.value,
    this.kind = GlassKind.regular,
    this.brightness,
    this.tint,
    this.change,
    this.duration,
    this.curve,
    this.legibility = 1,
    this.stroke = .2,
    required this.child,
  });

  /// What the [child] stands for. With another value the old shape goes over into the new one, as [change] says.
  ///
  /// While it stays the same, null too, the glass follows the child at once as that paints something else.
  final Object? value;

  /// Regular or clear.
  final GlassKind kind;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// A colour to dye the glass in. Its opacity is the strength of the dye.
  final Color? tint;

  /// How it goes over into another shape; [GlassShapeChange.flow] when null. With Reduce Motion the new one is there at once.
  final GlassShapeChange? change;

  /// How long that takes. When null, a flow moves on springs and is done in about three quarters of a second, and a fade takes half of one.
  final Duration? duration;

  /// Along which curve it changes; [Curves.easeInOut] when null. A flow on its springs, without a [duration], has none.
  final Curve? curve;

  /// How far it keeps itself easy to read, from 0 to 1. At 1 it gets as much lighter or darker as it takes to stand out from any page; over most
  /// pages that is a little, over some none. At 0 it is glass as it is, which can be hard to see on a page of its own colour.
  ///
  /// It gets lighter on a dark page and darker on a light one. Where several shapes lie in one [GlassGroup], all of them go the same way.
  final double legibility;

  /// About how wide its strokes are, as a share of its shorter side. The wider they are, the further in its rim bends the page.
  final double stroke;

  /// What is made of glass. It is laid out as always, answers a finger and is read by a screen reader.
  final Widget child;

  @override
  Widget build(BuildContext context) => ShapeHost(
    kind: kind,
    brightness: brightness,
    tint: tint,
    legibility: legibility,
    builder: (context, glass, motion) => _Silhouette(
      glass: glass,
      motion: motion,
      value: value,
      change: shapeChange(context, change ?? GlassShapeChange.flow),
      duration: duration,
      curve: curve,
      stroke: stroke,
      child: child,
    ),
  );
}

/// [change] as the one who uses the device has it: at once where less is to move.
ShapeChange shapeChange(BuildContext context, GlassShapeChange change) =>
    Moves.of(context) == Moves.all
    ? ShapeChange.values[change.index]
    : ShapeChange.none;

/// What the glass of a shape is like.
@immutable
class ShapeGlass {
  /// Creates it.
  const ShapeGlass({
    required this.look,
    required this.change,
    required this.legibility,
    required this.fill,
    required this.dpr,
    required this.direction,
  });

  /// As of any glass.
  final GlassLook look;

  /// How it goes over into another look.
  final GlassChange change;

  /// See [GlassSilhouette.legibility].
  final double legibility;

  /// What it is filled with where it isn't glass.
  final Color? fill;

  /// Device pixels per point.
  final double dpr;

  /// The light comes from the side where lines begin.
  final TextDirection direction;

  @override
  bool operator ==(Object other) =>
      other is ShapeGlass &&
      other.look == look &&
      other.change == change &&
      other.legibility == legibility &&
      other.fill == fill &&
      other.dpr == dpr &&
      other.direction == direction;

  @override
  int get hashCode =>
      Object.hash(look, change, legibility, fill, dpr, direction);
}

/// Keeps what a shape of glass needs from one build to the next. Not exported.
class ShapeHost extends StatefulWidget {
  /// Creates it.
  const ShapeHost({
    super.key,
    required this.kind,
    required this.brightness,
    required this.tint,
    required this.legibility,
    required this.builder,
  });

  /// See [GlassSilhouette].
  final GlassKind kind;

  /// See [GlassSilhouette].
  final Brightness? brightness;

  /// See [GlassSilhouette].
  final Color? tint;

  /// See [GlassSilhouette].
  final double legibility;

  /// Builds the shape.
  final Widget Function(
    BuildContext context,
    ShapeGlass glass,
    ShapeMotion motion,
  )
  builder;

  @override
  State<ShapeHost> createState() => _ShapeHostState();
}

class _ShapeHostState extends State<ShapeHost> with TickerProviderStateMixin {
  late final _motion = ShapeMotion(this);
  late final _change = GlassChange(this);
  GlassLook? _look;

  @override
  void dispose() {
    _motion.dispose();
    _change.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = lookOf(context, widget.kind, widget.brightness, widget.tint);
    if (_look case final old? when old != look) {
      _change.go(old, look, still: Moves.of(context) == Moves.none);
    }
    _look = look;
    return RepaintBoundary(
      child: widget.builder(
        context,
        ShapeGlass(
          look: look,
          change: _change,
          legibility: look.contrast ? 1 : widget.legibility.clamp(0, 1),
          // In a browser without WebAssembly glass has no shaders.
          fill: look.dense || GlassPrograms.plain
              ? widget.tint ??
                    pageInk(context)
                        .at(look.dark ? 1 : 0, look.contrast ? 1 : 0)
              : null,
          dpr: MediaQuery.devicePixelRatioOf(context),
          direction: Directionality.of(context),
        ),
        _motion,
      ),
    );
  }
}

// A picture of how deep a shape is: covered, blurred a little, in red, and blurred more in green. Where the red is half there, its outline is. Blue
// is how loose it is, which is how much wider the finer blur is while it flows.
class _Depth {
  _Depth(this.image, this.at, this.sharp);

  final ui.Image image;

  // Where the shape's top left is in it, in points.
  final Offset at;

  // Pixels for a point.
  final double sharp;
}

// The blurs of a shape, in points.
extension on ShapeContent {
  double get near => math.max(em * .006, .3);
  double get far => math.max(em * .021, 1);
  double get looser => em * .011;

  // The room around it, for what reaches out of its box, its blurs and its shadow.
  double get pad => em * .2 + 16;
}

typedef _Places = List<(int, Offset)>;

// Makes the pictures of a shape's depth, and keeps those it is drawn with.
class _Depths {
  // For a shape, or for what fades: the pictures, and what they are of.
  final _kept = <Object, (Object, List<ui.Image>)>{};
  final _used = <Object>{};

  // The pictures of [key], kept while they are of the same.
  List<ui.Image> _keep(Object key, Object of, List<ui.Image> Function() make) {
    _used.add(key);
    if (_kept[key] case (final was, final images)?) {
      if (was == of) return images;
      _free(images);
    }
    final images = make();
    _kept[key] = (of, images);
    return images;
  }

  void _free(List<ui.Image> images) {
    for (final image in images) {
      image.dispose();
    }
  }

  /// Lets go of what hasn't been asked for since the last time.
  void sweep() {
    _kept.removeWhere((key, value) {
      if (_used.contains(key)) return false;
      _free(value.$2);
      return true;
    });
    _used.clear();
  }

  void dispose() {
    _used.clear();
    sweep();
  }

  static ui.Image _picture(Size size, void Function(Canvas canvas) draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      math.max(size.width.toInt(), 1),
      math.max(size.height.toInt(), 1),
    );
    picture.dispose();
    return image;
  }

  // A long line across a phone, at most 16 MiB for each picture.
  static const _side = 4096, _pixels = 2048 * 2048;

  static double _fit(Size size, double sharp) {
    // Going out to whole pixels at both edges can add two to either side.
    final bySide = (_side - 2) / size.longestSide;
    final byArea = math.sqrt((_pixels - 4 * _side) / size.width / size.height);
    return math.min(sharp, math.min(bySide, byArea));
  }

  static double _sharp(ShapeContent of, double dpr, [Rect? area]) =>
      _fit((area ?? Offset.zero & of.size).inflate(of.pad).size, dpr);

  // Where the shape's top left is in a picture of [area] of it. Text is drawn with its baseline on a whole pixel, so it is on one here as well: what
  // flows has no pixel to keep to, and would end beside it.
  static Offset _at(ShapeContent of, Rect area, double sharp) {
    double whole(double v) => (v * sharp).ceilToDouble() / sharp;
    return Offset(
      whole(of.pad - area.left),
      whole(of.pad - area.top + of.base) - of.base,
    );
  }

  static Size _box(ShapeContent of, Rect area, double sharp) {
    final at = _at(of, area, sharp);
    double whole(double v) => (v * sharp).ceilToDouble();
    return Size(
      whole(at.dx + area.right + of.pad),
      whole(at.dy + area.bottom + of.pad),
    );
  }

  // What [draw] draws, blurred.
  static ui.Image _blurred(
    ShapeContent of,
    Size box,
    double sharp,
    void Function(Canvas canvas) draw, {
    double loose = 0,
  }) {
    final shape = _picture(box, draw);
    final image = _picture(box, (c) {
      c.drawColor(const Color(0xFF000000), BlendMode.src);
      for (final (color, blur) in [
        (const Color(0xFFFF0000), of.near + of.looser * loose),
        (const Color(0xFF00FF00), of.far),
      ]) {
        c.drawImage(
          shape,
          Offset.zero,
          Paint()
            ..blendMode = BlendMode.plus
            ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: blur * sharp,
              sigmaY: blur * sharp,
              tileMode: TileMode.decal,
            ),
        );
      }
    });
    shape.dispose();
    return image;
  }

  // [two] over [one], from the pixel [at] of that on, [scale] times as large, and as loose as [loose]. Two that touch run into each other, as strokes of
  // one letter do. The looser one of them is, the nearer it has to come for that, or its neighbour would swell with each of its waves.
  static ui.Image _joined(
    ui.Image one,
    ui.Image two, {
    Offset at = Offset.zero,
    double scale = 1,
    double loose = 0,
  }) {
    final shader = ShapePrograms.join!.fragmentShader();
    for (final (i, v) in [
      1 / one.width,
      1 / one.height,
      -at.dx,
      -at.dy,
      1 / (two.width * scale),
      1 / (two.height * scale),
      .08 + .17 * math.min(loose * 4, 1),
      loose,
    ].indexed) {
      shader.setFloat(i, v);
    }
    shader
      ..setImageSampler(0, one, filterQuality: FilterQuality.low)
      ..setImageSampler(1, two, filterQuality: FilterQuality.low);
    final size = Size(one.width / 1, one.height / 1);
    final image = _picture(
      size,
      (c) => c.drawRect(Offset.zero & size, GlassPrograms.paint(shader)),
    );
    shader.dispose();
    return image;
  }

  static ui.Image _together(List<ui.Image> all) {
    var image = all.first;
    for (final one in all.skip(1)) {
      final both = _joined(image, one);
      image.dispose();
      one.dispose();
      image = both;
    }
    return image;
  }

  // Each group of parts by itself: in a picture with its neighbour each would have a bit of that one's blur in it, and change with it.
  static List<ui.Image> _apart(
    ShapeContent of,
    double sharp, [
    Set<int>? only,
  ]) {
    final area = Offset.zero & of.size, at = _at(of, area, sharp);
    final groups = [
      for (final group in of.groups)
        if (only == null ? group : group.intersection(only) case final parts
            when parts.isNotEmpty)
          parts,
    ];
    return [
      for (final parts in groups.isEmpty ? [<int>{}] : groups)
        _blurred(
          of,
          _box(of, area, sharp),
          sharp,
          (c) => of.paint(
            c
              ..scale(sharp)
              ..translate(at.dx, at.dy),
            parts,
          ),
        ),
    ];
  }

  /// [of] as it stands still, or only those of its parts in [only].
  _Depth rest(ShapeContent of, double dpr, {Object? key, Set<int>? only}) {
    final sharp = _sharp(of, dpr);
    final [image] = _keep(key ?? of, (
      of,
      sharp,
    ), () => [_together(_apart(of, sharp, only))]);
    return _Depth(image, _at(of, Offset.zero & of.size, sharp), sharp);
  }

  /// The parts of [of] that stay, each as far from its place as [places] says, in a picture of [area].
  _Depth stays(
    Object key,
    ShapeContent of,
    double dpr,
    Rect area,
    _Places places,
  ) {
    final sharp = _sharp(of, dpr, area), box = _box(of, area, sharp);
    final own = Offset.zero & of.size;
    final at = _at(of, area, sharp), at0 = _at(of, own, sharp);
    final groups = _keep((of, 'apart'), sharp, () => _apart(of, sharp));
    final [image] = _keep(
      (key, 'stays'),
      _Moved(box, places),
      () => [
        _together([
          for (final (g, letters) in groups.indexed)
            _picture(box, (c) {
              c.drawColor(const Color(0xFF000000), BlendMode.src);
              final whole =
                  Offset.zero & Size(letters.width / 1, letters.height / 1);
              for (final (part, off) in places) {
                if (!of.groups[g].contains(part)) continue;
                final alone = of.aloneOf(part).shift(at0);
                double px(double v) => (v * sharp).roundToDouble();
                final from = Rect.fromLTRB(
                  px(alone.left),
                  px(alone.top),
                  px(alone.right),
                  px(alone.bottom),
                ).intersect(whole);
                if (from.isEmpty) continue;
                c.drawImageRect(
                  letters,
                  from,
                  from.shift((at - at0 + off) * sharp),
                  Paint()
                    ..blendMode = BlendMode.plus
                    ..filterQuality = FilterQuality.low,
                );
              }
            }),
        ]),
      ],
    );
    return _Depth(image, at, sharp);
  }

  /// All of [flow] on its way to [of], [off] from where that will be: what stays, and in a picture of its own what flows.
  _Depth flowing(
    Object key,
    ShapeContent of,
    ShapeFlow flow,
    double dpr,
    Rect area,
    double anchor,
    Offset off,
  ) {
    final width = of.size.width;
    final stills = flow.stills;
    final still = stays(key, of, dpr, area, [
      for (final (i, by) in stills) (i, by + off),
    ]);
    final _Depth(:at, :sharp) = still;
    // As sharp as the shape at rest once that begins to show.
    final fine = flow.rest > 0 ? sharp : math.min(sharp, 2.0);
    final loose = (flow.loose * 255).round() / 255;
    final origin = at + off + Offset(anchor * width, 0);
    final around = flow.bounds
        .shift(origin)
        .inflate(of.em * .017 * loose + 3.2 * of.far + 2);
    final room = Rect.fromLTRB(
      (math.max(around.left, 0) * fine).floorToDouble(),
      (math.max(around.top, 0) * fine).floorToDouble(),
      (math.min(around.right, still.image.width / sharp) * fine).ceilToDouble(),
      (math.min(around.bottom, still.image.height / sharp) * fine)
          .ceilToDouble(),
    );
    if (flow.bounds.isEmpty || room.width <= 0 || room.height <= 0) {
      return still;
    }
    final changes = {for (var i = 0; i < of.parts.length; i++) i}
      ..removeAll([for (final (i, _) in stills) i]);
    final [all] = _keep((key, 'flow'), Object(), () {
      final flowing = _blurred(of, room.size, fine, loose: loose, (c) {
        c
          ..translate(-room.left, -room.top)
          ..scale(fine)
          ..translate(origin.dx, origin.dy);
        flow.drawInto(
          c,
          Rect.fromLTRB(
            room.left / fine,
            room.top / fine,
            room.right / fine,
            room.bottom / fine,
          ).shift(-origin).inflate(1),
          (c) => of.paint(c..translate(-anchor * width, 0), changes),
        );
      });
      final scale = sharp / fine;
      final image = _joined(
        still.image,
        flowing,
        at: room.topLeft * scale,
        scale: scale,
        loose: loose,
      );
      flowing.dispose();
      return [image];
    });
    return _Depth(all, at, sharp);
  }
}

// What a picture of moved parts is of.
@immutable
class _Moved {
  const _Moved(this.box, this.places);

  final Size box;
  final _Places places;

  @override
  bool operator ==(Object other) =>
      other is _Moved && other.box == box && listEquals(other.places, places);

  @override
  int get hashCode => Object.hash(box, places.length);
}

// One drawing of a shape: its depth, where its top left is, and how much of it there is.
typedef _Drawing = ({_Depth depth, Offset at, double strength});

/// Draws a shape of glass as its [motion] has it. Not exported.
mixin GlassShapeBox on RenderBox {
  /// What shows one shape after the other.
  ShapeMotion get motion;

  /// What its glass is like.
  ShapeGlass get glass => _glass!;
  ShapeGlass? _glass;
  set glass(ShapeGlass value) {
    final old = _glass;
    if (old == value) return;
    _glass = value;
    if (attached && !identical(old?.change, value.change)) {
      old?.change.removeListener(markNeedsPaint);
      value.change.addListener(markNeedsPaint);
    }
    if ((old?.fill == null) != (value.fill == null)) {
      markNeedsCompositingBitsUpdate();
    }
    markNeedsPaint();
  }

  final _layer = LayerHandle<_ShapeLayer>();
  final _depths = _Depths();

  /// The shaders that hold the pictures of this shape.
  @visibleForTesting
  Iterable<ui.FragmentShader> get shaders => _layer.layer?._shaders ?? const [];

  // The room that a change has taken up so far, so that the pictures keep their size from frame to frame.
  Rect? _room;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    motion.addListener(_moved);
    glass.change.addListener(markNeedsPaint);
    GlassPrograms.news.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    motion.removeListener(_moved);
    glass.change.removeListener(markNeedsPaint);
    GlassPrograms.news.removeListener(markNeedsPaint);
    super.detach();
  }

  void _moved() => hasSize && constraints.constrain(motion.size) != size
      ? markNeedsLayout()
      : markNeedsPaint();

  void _clear() {
    _room = null;
    _layer.layer = null;
    _depths.dispose();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  // The glass reaches out of its box.
  @override
  Rect get paintBounds {
    final content = motion.now;
    final box = Offset.zero & size;
    return content == null ? box : box.inflate(content.pad);
  }

  /// Draws it at [offset].
  void paintShape(PaintingContext context, Offset offset) {
    final content = motion.now;
    if (content == null || content.size.isEmpty) return _clear();
    if (glass.fill case final fill?) return _paintPlain(context, offset, fill);
    assert(debugCheckHasGlassPage(this));
    final laws = _lawsOf(glass.look, content);
    if (!ShapePrograms.has) {
      ShapePrograms.want();
      return _paintPlain(context, offset, laws.plain);
    }
    final drawings = _drawings(content);
    final group = glassGroupOf(this);
    final ground = group == null || !group.hasSize
        ? _originOf(content) & content.size
        : MatrixUtils.inverseTransformRect(
            getTransformTo(group),
            Offset.zero & group.size,
          );
    final before = glass.change.before;
    final layer = (_layer.layer ??= _ShapeLayer())
      ..set(
        drawings: drawings,
        content: content,
        laws: laws,
        before: before == null ? null : _lawsOf(before, content),
        share: glass.change.share,
        ground: ground,
        glass: glass,
        offset: offset,
      );
    context.addLayer(layer);
    _depths.sweep();
  }

  static GlassLaws _lawsOf(GlassLook look, ShapeContent content) => GlassLaws(
    size: Size.square(content.em),
    radius: 0,
    kind: look.kind,
    dark: look.dark,
    contrast: look.contrast,
    tint: look.tint,
    optics: look.optics,
    amount: look.amount,
    rounded: false,
    // However large it is, its strokes are as a button is: small glass.
    thickest: 44,
    thinnest: content.stroke,
  );

  // From the top, as text lies in its box: a second line comes below the first, which stays.
  Offset _originOf(ShapeContent content) =>
      Offset((size.width - content.size.width) * motion.anchor, 0);

  List<_Drawing> _drawings(ShapeContent content) {
    final dpr = glass.dpr, flow = motion.moving, veils = motion.veils;
    if (flow == null && veils.isEmpty) {
      _room = null;
      return [
        (
          depth: _depths.rest(content, dpr),
          at: _originOf(content),
          strength: 1,
        ),
      ];
    }
    // What comes goes along in whole pixels, as it will lie at rest, and the rest of the way is in its picture.
    (Offset, Offset) inWhole(ShapeContent of) {
      final origin = _originOf(of);
      final whole = Offset(
        (origin.dx * dpr).roundToDouble() / dpr,
        (origin.dy * dpr).roundToDouble() / dpr,
      );
      return (whole, origin - whole);
    }

    Rect roomFor(Rect all) => _room = (_room ?? all).expandToInclude(all);

    if (flow != null) {
      final (whole, off) = inWhole(content);
      final aside = off + Offset(motion.anchor * content.size.width, 0);
      var all = Offset.zero & content.size;
      if (!flow.bounds.isEmpty) {
        all = all.expandToInclude(flow.bounds.shift(aside));
      }
      for (final (i, by) in flow.stills) {
        all = all.expandToInclude(content.rooms[i].shift(by + off));
      }
      return [
        (
          depth: _depths.flowing(
            content,
            content,
            flow,
            dpr,
            roomFor(all),
            motion.anchor,
            off,
          ),
          at: whole,
          strength: 1,
        ),
      ];
    }
    return [
      for (final veil in veils)
        if (veil.strength > 0) _veiled(veil, inWhole(veil.content), dpr),
    ];
  }

  _Drawing _veiled(ShapeVeil veil, (Offset, Offset) origin, double dpr) {
    final of = veil.content;
    final (whole, off) = origin;
    if (veil.flow case final flow?) {
      return (
        depth: _depths.flowing(
          veil,
          of,
          flow,
          dpr,
          (Offset.zero & of.size).expandToInclude(
            flow.bounds.shift(off + Offset(motion.anchor * of.size.width, 0)),
          ),
          motion.anchor,
          off,
        ),
        at: whole,
        strength: veil.strength,
      );
    }
    final places = veil.places;
    if (places.every((place) => place.$2 == Offset.zero)) {
      return (
        depth: _depths.rest(
          of,
          dpr,
          key: veil,
          only: {for (final (i, _) in places) i},
        ),
        at: _originOf(of),
        strength: veil.strength,
      );
    }
    var all = Offset.zero & of.size;
    for (final (i, by) in places) {
      all = all.expandToInclude(of.rooms[i].shift(by + off));
    }
    return (
      depth: _depths.stays(veil, of, dpr, all, [
        for (final (i, by) in places) (i, by + off),
      ]),
      at: whole,
      strength: veil.strength,
    );
  }

  // The shape in one colour.
  void _paintPlain(PaintingContext context, Offset offset, Color fill) {
    _clear();
    final content = motion.now!, canvas = context.canvas;
    void part(ShapeContent of, int i, Offset off) {
      canvas
        ..save()
        ..translate(off.dx, off.dy)
        ..clipRect(of.aloneOf(i));
      of.paint(canvas, of.groups.firstWhere((group) => group.contains(i)));
      canvas.restore();
    }

    void drawn(ShapeContent of, ShapeFlow flow) {
      final width = of.size.width, stills = flow.stills;
      final changes = {for (var i = 0; i < of.parts.length; i++) i}
        ..removeAll([for (final (i, _) in stills) i]);
      canvas
        ..save()
        ..translate(motion.anchor * width, 0);
      flow.drawInto(
        canvas,
        flow.bounds.inflate(of.pad),
        (c) => of.paint(c..translate(-motion.anchor * width, 0), changes),
      );
      canvas.restore();
      for (final (i, off) in stills) {
        part(of, i, off);
      }
    }

    void at(ShapeContent of, VoidCallback draw) {
      final origin = offset + _originOf(of);
      canvas
        ..save()
        ..translate(origin.dx, origin.dy);
      draw();
      canvas.restore();
    }

    final bounds = paintBounds.shift(offset);
    saveWhole(
      canvas,
      bounds,
      Paint()..colorFilter = ColorFilter.mode(fill, BlendMode.srcIn),
    );
    if (motion.moving case final flow?) {
      at(content, () => drawn(content, flow));
    } else if (motion.veils.isEmpty) {
      at(content, () => content.paint(canvas));
    } else {
      for (final veil in motion.veils) {
        if (veil.strength == 0) continue;
        saveWhole(
          canvas,
          bounds,
          Paint()
            ..color = Color.from(
              alpha: veil.strength,
              red: 0,
              green: 0,
              blue: 0,
            )
            ..blendMode = BlendMode.plus,
        );
        at(veil.content, () {
          if (veil.flow case final flow?) return drawn(veil.content, flow);
          for (final (i, off) in veil.places) {
            if (veil.content.lines.any((line) => line.contains(i))) {
              part(veil.content, i, off);
            }
          }
        });
        canvas.restore();
      }
    }
    canvas.restore();
  }
}

// How large a shape is, from 0 to 1: of 64 to 160 points, and of 48 to 200 for its light.
double _largeOf(double em) => ((em - 64) / 96).clamp(0, 1);
double _brightOf(double em) => ((em - 48) / 152).clamp(0, 1);

// A shape of glass on a page.
class _ShapeLayer extends PaneLayer implements Pane {
  List<_Drawing> _drawings = const [];
  late GlassLaws _laws;
  GlassLaws? _before;
  double _share = 1, _dpr = 1, _legibility = 1, _side = 1, _em = 1;
  double _near = 1, _far = 1, _looser = 0;
  Offset _offset = Offset.zero;

  // What it covers, the part of that where its shape can be, and what tells whether it goes to white or to black to be read, in points from
  // [_offset].
  Rect _box = Rect.zero, _room = Rect.zero, _ground = Rect.zero;

  ui.Picture? _picture;
  PageShot? _shot;
  List<double>? _toPage;
  double _amount = 0;
  final _shaders = <ui.FragmentShader>[];

  void set({
    required List<_Drawing> drawings,
    required ShapeContent content,
    required GlassLaws laws,
    required GlassLaws? before,
    required double share,
    required Rect ground,
    required ShapeGlass glass,
    required Offset offset,
  }) {
    _drawings = drawings;
    _laws = laws;
    _before = before;
    _share = share;
    _ground = ground;
    _dpr = glass.dpr;
    _legibility = glass.legibility;
    _side = glass.direction == TextDirection.rtl ? -1 : 1;
    _offset = offset;
    _em = content.em;
    _near = content.near;
    _far = content.far;
    _looser = content.looser;
    _box = drawings.fold(
      Offset.zero & content.size,
      (all, one) => all.expandToInclude(_rectOf(one)),
    );
    // A point less: pictures go out to whole pixels, and letters can touch.
    _room = _box.deflate(content.pad + 1);
    _drop();
  }

  static Rect _rectOf(_Drawing one) {
    final _Depth(:image, :at, :sharp) = one.depth;
    return one.at - at & Size(image.width / 1, image.height / 1) / sharp;
  }

  void _drop() {
    _picture?.dispose();
    _picture = null;
  }

  // The page can change under it while it stands.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  Iterable<Pane> panes(PageLayer page) => [this];

  // Those of [ShapePrograms], which a page doesn't know.
  @override
  Iterable<GlassProgram> get programs => const [];

  List<double> _placed(PageLayer page) => placedOn(this, _offset, 1, page);

  Rect _around(double margin, List<double> to) =>
      boxOn(_box.inflate(margin), to);

  // Without the room for its shadow: letters that stand close to each other don't lie on each other.
  @override
  Rect box(PageLayer page) => boxOn(_room, _placed(page));

  // How far from itself it takes what it shows: as far as the blurs of the page reach.
  double get _seen =>
      math.max(5 + 3 * _laws.softBlur, _laws.out + 3 * _laws.aroundBlur);

  @override
  Rect sight(PageLayer page) {
    final to = _placed(page);
    return _around(_seen, to).expandToInclude(boxOn(_ground, to));
  }

  @override
  Rect focus(PageLayer page) => _around(5, _placed(page));

  @override
  double shrink(PageLayer page) => 1;

  @override
  List<PageLook> looks(PageLayer page, Rect area) {
    final to = _placed(page);
    PageLook look(Rect on, double sigma) {
      final r = on.intersect(area), part = r.isEmpty ? area : r;
      return (
        part: Rect.fromLTRB(
          part.left.floorToDouble(),
          part.top.floorToDouble(),
          part.right.ceilToDouble(),
          part.bottom.ceilToDouble(),
        ),
        sigma: sigma,
        within: null,
        mirrored: false,
      );
    }

    // A little wider than a button's: so it was judged by eye.
    final soft = look(_around(5, to), 1.008 * _laws.softBlur);
    return [
      look(_around(5, to), 0),
      // As glass shows what lies under it.
      look(_around(5, to), math.max(1.55, _laws.detailBlur)),
      soft,
      _laws.out == 0
          ? soft
          : look(_around(_laws.out, to), 1.083 * _laws.aroundBlur),
      _legibility == 0
          ? soft
          : look(
              boxOn(_ground, to),
              (_ground.shortestSide / 4).clamp(16.0, 80.0),
            ),
    ];
  }

  void _prepare(PageRecorder builder) {
    final to = _placed(builder.page);
    if (!box(builder.page)
            .overlaps(Offset.zero & builder.page.size * builder.page.dpr) ||
        !builder.sees(this)) {
      _trim(0);
      return _drop(); // out of view
    }
    if (!GlassPrograms.ready) return;
    final shot = builder.shot(this),
        amount = _laws.amount ?? builder.page.amount;
    if (_picture != null &&
        identical(shot, _shot) &&
        amount == _amount &&
        listEquals(to, _toPage)) {
      return;
    }
    _shot = shot;
    _amount = amount;
    _toPage = to;
    _drop();
    _picture = _draw(shot, to);
  }

  // Each shader keeps the last pictures it drew.
  void _trim(int count) {
    while (_shaders.length > count) {
      _shaders.removeLast().dispose();
    }
  }

  ui.Picture _draw(PageShot shot, List<double> to) {
    final all = [
      for (final (laws, share) in [
        if (_before case final before?) (before, 1 - _share),
        (_laws, _before == null ? 1.0 : _share),
      ])
        for (final one in _drawings)
          if (share * one.strength > 0) (laws, one, share * one.strength),
    ];
    _trim(all.length);
    final recorder = ui.PictureRecorder(), c = Canvas(recorder);
    // One goes over into the other without a dip between them.
    final isMixed = all.length > 1 || all.any((one) => one.$3 < 1);
    if (isMixed) c.saveLayer(_box, Paint());
    for (final (i, (laws, one, strength)) in all.indexed) {
      if (i == _shaders.length) {
        _shaders.add(ShapePrograms.glass!.fragmentShader());
      }
      final shader = _shaders[i];
      _write(shader, laws, one, shot, to);
      c.drawRect(
        _rectOf(one),
        GlassPrograms.paint(shader)
          ..color = Color.from(alpha: strength, red: 0, green: 0, blue: 0)
          ..blendMode = isMixed ? BlendMode.plus : BlendMode.srcOver,
      );
    }
    if (isMixed) c.restore();
    return recorder.endRecording();
  }

  void _write(
    ui.FragmentShader shader,
    GlassLaws laws,
    _Drawing one,
    PageShot shot,
    List<double> to,
  ) {
    final _Depth(:image, :at, :sharp) = one.depth;
    final ground = boxOn(_ground, to);
    for (final (i, v) in <double>[
      at.dx - one.at.dx,
      at.dy - one.at.dy,
      sharp / image.width,
      sharp / image.height,
      _near, _far, 1 / _dpr, 1 / sharp, //
      to[4], to[5], _looser, _largeOf(_em), //
      ...to.take(4),
      for (var i = 0; i < 5; i++) ...shot.map(i),
      ...laws.shape(_amount, large: _brightOf(_em)),
      _legibility, laws.contrast ? 4.5 : 3.0, _side, 0, //
      ground.left, ground.top, ground.width, ground.height,
      0, 0, 0, 0, //
    ].indexed) {
      shader.setFloat(i, v);
    }
    shader
      ..setImageSampler(0, shot.look(0).image, filterQuality: FilterQuality.low)
      ..setImageSampler(1, shot.look(1).image, filterQuality: FilterQuality.low)
      ..setImageSampler(2, image, filterQuality: FilterQuality.low);
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    void draw() {
      if (_picture case final picture?) builder.addPicture(_offset, picture);
    }

    // Out of a page, as in a picture an app takes of a part of it, it is as it was last.
    if (builder is! PageRecorder) return draw();
    _prepare(builder);
    builder.glass(box(builder.page), draw);
  }

  @override
  void dispose() {
    _drop();
    _trim(0);
    super.dispose();
  }
}

class _Silhouette extends SingleChildRenderObjectWidget {
  const _Silhouette({
    required this.glass,
    required this.motion,
    required this.value,
    required this.change,
    required this.duration,
    required this.curve,
    required this.stroke,
    required super.child,
  });

  final ShapeGlass glass;
  final ShapeMotion motion;
  final Object? value;
  final ShapeChange change;
  final Duration? duration;
  final Curve? curve;
  final double stroke;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSilhouette(motion, value, stroke)..glass = glass;

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSilhouette renderObject,
  ) => renderObject
    ..glass = glass
    ..stroke = stroke
    ..show(value, change, duration, curve);
}

class _RenderSilhouette extends RenderProxyBox with GlassShapeBox {
  _RenderSilhouette(this.motion, this._value, this._stroke);

  @override
  final ShapeMotion motion;

  Object? _value;
  (ShapeChange, Duration?, Curve?)? _next;

  double _stroke;
  set stroke(double value) {
    if (value == _stroke) return;
    _stroke = value;
    markNeedsPaint();
  }

  void show(
    Object? value,
    ShapeChange change,
    Duration? duration,
    Curve? curve,
  ) {
    if (value == _value) return;
    _value = value;
    _next = (change, duration, curve);
    markNeedsPaint();
  }

  // What the child paints is never seen itself.
  final _hidden = LayerHandle<_HiddenLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void _moved() => markNeedsPaint();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) {
      _hidden.layer = null;
      _next = null;
      motion.show(null);
      return _clear();
    }
    final hidden = _hidden.layer ??= _HiddenLayer(() {
      if (attached) markNeedsPaint();
    });
    context.pushLayer(hidden, super.paint, Offset.zero);
    final next = _next;
    if (next != null || motion.isAtRest) {
      final now = motion.now;
      // So sharp that its outline can be found in it as well.
      final sharp = _Depths._fit(
        size,
        math.max(
          glass.dpr,
          math.min(192 / size.shortestSide, 2048 / size.longestSide),
        ),
      );
      final content = _ChildContent(
        hidden.picture(size, sharp),
        size,
        size.shortestSide * _stroke,
      );
      if (next == null || now == null) {
        motion.show(content);
      } else {
        motion.show(
          content,
          change: next.$1,
          duration: next.$2,
          curve: next.$3,
        );
      }
      _next = null;
    }
    paintShape(context, offset);
  }

  @override
  void dispose() {
    _hidden.layer = null;
    super.dispose();
  }
}

// Holds what a child paints, and shows nothing of it.
class _HiddenLayer extends OffsetLayer {
  _HiddenLayer(this.onChanged);

  /// Told after a frame in which a part of the child that paints by itself has done so.
  final VoidCallback onChanged;

  var _isSeen = false;
  List<Object?> _taken = const [];

  ui.Image picture(Size size, double sharp) {
    _taken = _all();
    final builder = ui.SceneBuilder();
    final scale = builder.pushTransform(
      Matrix4.diagonal3Values(sharp, sharp, 1).storage,
    );
    _isSeen = true;
    ui.Scene? scene;
    try {
      scene = buildScene(builder);
      return sceneImage(
        scene,
        (size.width * sharp).ceil(),
        (size.height * sharp).ceil(),
      );
    } finally {
      _isSeen = false;
      scene?.dispose();
      scale.dispose();
    }
  }

  // What is in it, and where.
  List<Object?> _all() {
    final found = <Object?>[];
    void visit(Layer? layer) {
      for (; layer != null; layer = layer.nextSibling) {
        found.add(switch (layer) {
          PictureLayer(:final picture) => picture,
          TransformLayer(:final transform, :final offset) => (
            transform,
            offset,
          ),
          OpacityLayer(:final alpha, :final offset) => (alpha, offset),
          OffsetLayer(:final offset) => offset,
          _ => layer,
        });
        if (layer is ContainerLayer) visit(layer.firstChild);
      }
    }

    visit(firstChild);
    return found;
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (_isSeen) return super.addToScene(builder);
    if (!listEquals(_all(), _taken)) {
      SchedulerBinding.instance.addPostFrameCallback((_) => onChanged());
    }
  }
}

// A picture of what a child shows.
class _ChildContent extends ShapeContent {
  _ChildContent(this.image, this.size, this.stroke);

  final ui.Image image;

  @override
  final Size size;

  @override
  double get em => size.shortestSide;

  @override
  final double stroke;

  // All of it is one, whose pieces find their way by themselves.
  @override
  List<String> get parts => const ['shape'];

  @override
  bool get flows => true;

  @override
  List<Rect> get rooms => [Offset.zero & size];

  @override
  bool isAlike(ShapeContent other) => false;

  @override
  Future<List<Placed>> figures(double anchor, Object owner) async {
    final box = Offset.zero & size / em;
    // The image may be gone before it is read.
    final own = image.clone();
    final Figure figure;
    try {
      figure = await figureOf(
        (canvas) => _paintIn(canvas, own, box),
        box,
        1,
        wanted: {owner},
      );
    } finally {
      own.dispose();
    }
    return [
      (
        figure: figure,
        at: Offset(-anchor * size.width, 0),
        size: em,
        wide: size.width,
      ),
    ];
  }

  static void _paintIn(Canvas canvas, ui.Image image, Rect box) =>
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width / 1, image.height / 1),
        box,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = const ColorFilter.mode(
            Color(0xFFFFFFFF),
            BlendMode.srcIn,
          ),
      );

  @override
  void paint(Canvas canvas, [Set<int>? only]) {
    if (only == null || only.isNotEmpty) {
      _paintIn(canvas, image, Offset.zero & size);
    }
  }

  @override
  void dispose() => image.dispose();
}
