import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

/// Keeps a picture of each frame that is asked for, as it was built for the screen.
///
/// `toImage` on a boundary builds a scene a second time, after the frame: what is wrong only in the first one can't be seen there.
class SceneBinding extends AutomatedTestWidgetsFlutterBinding {
  /// The one of this test file.
  static final SceneBinding instance = SceneBinding();

  ui.Image? _seen;

  // Drawing it takes most of a test's time, so only what is looked at is drawn.
  var _looks = false;
  // How much of it, from the top left: in a whole test, and in one frame.
  Size? _part, _corner;

  /// Where the layers that begin in the scene of each frame are noted, if anywhere.
  List<ui.EngineLayer>? begun;

  @override
  ui.SceneBuilder createSceneBuilder() =>
      _Builder(super.createSceneBuilder(), begun, (scene) {
        if (!_looks) return;
        final view = platformDispatcher.implicitView!.physicalSize,
            corner = _corner ?? _part ?? view;
        _seen?.dispose();
        final size = Size(
          math.min(view.width, corner.width),
          math.min(view.height, corner.height),
        );
        _seen = scene.toImageSync(size.width.round(), size.height.round());
      });
}

/// What was on the screen in one frame, one pixel a point.
class Seen {
  Seen._(this._px, this.width, this.height)
    : _whole = _px.buffer.asUint32List();

  final Uint8List _px;
  final Uint32List _whole;

  /// In points.
  final int width, height;

  int _apart(int i, Seen other) {
    if (_whole[i >> 2] == other._whole[i >> 2]) return 0;
    var most = 0;
    for (var c = 0; c < 3; c++) {
      most = math.max(most, (_px[i + c] - other._px[i + c]).abs());
    }
    return most;
  }

  /// Its pixels, red, green, blue and alpha, row by row.
  Uint8List get rgba => _px;

  /// How bright it is at [p], 0 to 255.
  double at(Offset p) {
    final i = (p.dy.floor() * width + p.dx.floor()) * 4;
    return .2126 * _px[i] + .7152 * _px[i + 1] + .0722 * _px[i + 2];
  }

  /// Its colour at [p], red, green and blue from 0 to 255.
  List<int> colour(Offset p) {
    final i = (p.dy.floor() * width + p.dx.floor()) * 4;
    return [_px[i], _px[i + 1], _px[i + 2]];
  }

  /// The box around all that looks other than in [other].
  Rect changed(Seen other, {int by = 10}) {
    var l = width, t = height, r = 0, b = 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (_apart((y * width + x) * 4, other) <= by) continue;
        l = math.min(l, x);
        r = math.max(r, x + 1);
        t = math.min(t, y);
        b = math.max(b, y + 1);
      }
    }
    return r > l
        ? Rect.fromLTRB(l.toDouble(), t.toDouble(), r.toDouble(), b.toDouble())
        : Rect.zero;
  }

  /// How many points look other than in [before] and in [after], while those two look alike there. Lines that pass by don't count.
  int flash(Seen before, Seen after, {int by = 12}) {
    var n = 0;
    for (var y = 0; y + 4 <= height; y += 4) {
      for (var x = 0; x + 4 <= width; x += 4) {
        var all = true;
        for (var k = 0; all && k < 16; k++) {
          final i = ((y + k ~/ 4) * width + x + k % 4) * 4;
          all =
              _apart(i, before) > by &&
              _apart(i, after) > by &&
              before._apart(i, after) <= by ~/ 2;
        }
        if (all) n += 16;
      }
    }
    return n;
  }
}

/// Loads the shaders and makes a point one pixel. [part] is the corner that [see] draws in this test where it is given none of its own.
Future<void> ready(
  WidgetTester t, {
  Size size = const Size(440, 480),
  Size? part,
}) async {
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  if (part != null) {
    SceneBinding.instance._part = part;
    addTearDown(() => SceneBinding.instance._part = null);
  }
  addTearDown(t.view.reset);
  await t.runAsync(() => GlassPrograms.bring(GlassProgram.values));
}

/// Shows the next frame, [wait] later, and reads it from the screen: all of it, or its top left [corner], where that has what is asked for. Glass
/// takes some 100 ms to draw on a whole screen and less the less of it is drawn; within 40 of the corner's edge its blur may look otherwise.
Future<Seen> see(
  WidgetTester t, [
  Duration wait = const Duration(microseconds: 16667),
  Size? corner,
]) async {
  final binding = SceneBinding.instance
    .._looks = true
    .._corner = corner;
  // One at rest too.
  t.binding.scheduleFrame();
  await t.pump(wait);
  binding._looks = false;
  final image = binding._seen!;
  final data = (await t.runAsync(() => image.toByteData()))!;
  return Seen._(data.buffer.asUint8List(), image.width, image.height);
}

/// Shows [count] frames.
Future<List<Seen>> film(WidgetTester t, int count) async => [
  for (var i = 0; i < count; i++) await see(t),
];

/// Shows the next frame, [wait] later, as [see] does, and draws nothing of it. Drawing a frame takes most of a test's time: a frame that
/// nobody looks at goes by this way.
Future<void> pass(
  WidgetTester t, [
  Duration wait = const Duration(microseconds: 16667),
]) async {
  t.binding.scheduleFrame();
  await t.pump(wait);
}

/// Shows [count] frames and reads only the last from the screen, or its top left [corner].
Future<Seen> seeLast(WidgetTester t, int count, [Size? corner]) async {
  const frame = Duration(microseconds: 16667);
  for (var i = 1; i < count; i++) {
    await pass(t, frame);
  }
  return see(t, frame, corner);
}

/// Fails if anything in [film] is there for a single frame, or any side of what looks other than on [page] goes further than [jump] and comes back.
void expectSteady(
  List<Seen> film,
  Seen page, {
  String what = '',
  double jump = 5,
  int flash = 200,
}) {
  // Deeper than any shadow, whose edge would come and go by a single level.
  final boxes = [for (final f in film) f.changed(page, by: 16)];
  for (var i = 1; i + 1 < film.length; i++) {
    expect(
      film[i].flash(film[i - 1], film[i + 1]),
      lessThanOrEqualTo(flash),
      reason: '$what: points that flash in frame $i',
    );
    for (final (side, of) in <(String, double Function(Rect r))>[
      ('left', (r) => r.left),
      ('top', (r) => r.top),
      ('right', (r) => r.right),
      ('bottom', (r) => r.bottom),
    ]) {
      if (boxes.sublist(i - 1, i + 2).any((b) => b.isEmpty)) continue;
      final a = of(boxes[i]) - of(boxes[i - 1]),
          b = of(boxes[i]) - of(boxes[i + 1]);
      expect(
        a * b > 0 ? math.min(a.abs(), b.abs()) : 0,
        lessThanOrEqualTo(jump),
        reason: '$what: $side side in frame $i, ${boxes.sublist(i - 1, i + 2)}',
      );
    }
  }
}

/// Builds a scene, as a capture does, and notes in [begun] the layers that begin in it.
ui.SceneBuilder noting(List<ui.EngineLayer> begun) =>
    _Builder(ui.SceneBuilder(), begun, (_) {});

class _Builder implements ui.SceneBuilder {
  _Builder(this._to, this._begun, this._built);

  final ui.SceneBuilder _to;
  final List<ui.EngineLayer>? _begun;
  final void Function(ui.Scene scene) _built;

  T _new<T extends ui.EngineLayer>(T layer) {
    _begun?.add(layer);
    return layer;
  }

  @override
  ui.Scene build() {
    final scene = _to.build();
    _built(scene);
    return scene;
  }

  @override
  void pop() => _to.pop();

  @override
  void addRetained(ui.EngineLayer retainedLayer) =>
      _to.addRetained(retainedLayer);

  @override
  void addPicture(
    Offset offset,
    ui.Picture picture, {
    bool isComplexHint = false,
    bool willChangeHint = false,
  }) => _to.addPicture(
    offset,
    picture,
    isComplexHint: isComplexHint,
    willChangeHint: willChangeHint,
  );

  @override
  void addTexture(
    int textureId, {
    Offset offset = Offset.zero,
    double width = 0,
    double height = 0,
    bool freeze = false,
    FilterQuality filterQuality = FilterQuality.low,
  }) => _to.addTexture(
    textureId,
    offset: offset,
    width: width,
    height: height,
    freeze: freeze,
    filterQuality: filterQuality,
  );

  @override
  ui.TransformEngineLayer pushTransform(
    Float64List matrix4, {
    ui.TransformEngineLayer? oldLayer,
  }) => _new(_to.pushTransform(matrix4, oldLayer: oldLayer));

  @override
  ui.OffsetEngineLayer pushOffset(
    double dx,
    double dy, {
    ui.OffsetEngineLayer? oldLayer,
  }) => _new(_to.pushOffset(dx, dy, oldLayer: oldLayer));

  @override
  ui.ClipRectEngineLayer pushClipRect(
    Rect rect, {
    Clip clipBehavior = Clip.antiAlias,
    ui.ClipRectEngineLayer? oldLayer,
  }) => _new(
    _to.pushClipRect(rect, clipBehavior: clipBehavior, oldLayer: oldLayer),
  );

  @override
  ui.ClipRRectEngineLayer pushClipRRect(
    RRect rrect, {
    Clip clipBehavior = Clip.antiAlias,
    ui.ClipRRectEngineLayer? oldLayer,
  }) => _new(
    _to.pushClipRRect(rrect, clipBehavior: clipBehavior, oldLayer: oldLayer),
  );

  @override
  ui.ClipRSuperellipseEngineLayer pushClipRSuperellipse(
    RSuperellipse rsuperellipse, {
    Clip clipBehavior = Clip.antiAlias,
    ui.ClipRSuperellipseEngineLayer? oldLayer,
  }) => _new(
    _to.pushClipRSuperellipse(
      rsuperellipse,
      clipBehavior: clipBehavior,
      oldLayer: oldLayer,
    ),
  );

  @override
  ui.ClipPathEngineLayer pushClipPath(
    Path path, {
    Clip clipBehavior = Clip.antiAlias,
    ui.ClipPathEngineLayer? oldLayer,
  }) => _new(
    _to.pushClipPath(path, clipBehavior: clipBehavior, oldLayer: oldLayer),
  );

  // One that is whole changes nothing here, but a browser draws what it holds apart from what lies under it.
  @override
  ui.OpacityEngineLayer pushOpacity(
    int alpha, {
    Offset? offset = Offset.zero,
    ui.OpacityEngineLayer? oldLayer,
  }) {
    if (alpha == 255) throw StateError('A whole opacity needs no layer.');
    return _new(_to.pushOpacity(alpha, offset: offset, oldLayer: oldLayer));
  }

  @override
  ui.ImageFilterEngineLayer pushImageFilter(
    ui.ImageFilter filter, {
    Offset offset = Offset.zero,
    ui.ImageFilterEngineLayer? oldLayer,
  }) => _new(_to.pushImageFilter(filter, offset: offset, oldLayer: oldLayer));

  @override
  ui.ShaderMaskEngineLayer pushShaderMask(
    Shader shader,
    Rect maskRect,
    BlendMode blendMode, {
    ui.ShaderMaskEngineLayer? oldLayer,
    FilterQuality filterQuality = FilterQuality.low,
  }) => _new(
    _to.pushShaderMask(
      shader,
      maskRect,
      blendMode,
      oldLayer: oldLayer,
      filterQuality: filterQuality,
    ),
  );

  @override
  ui.BackdropFilterEngineLayer pushBackdropFilter(
    ui.ImageFilter filter, {
    BlendMode blendMode = BlendMode.srcOver,
    ui.BackdropFilterEngineLayer? oldLayer,
    int? backdropId,
  }) => _new(
    _to.pushBackdropFilter(
      filter,
      blendMode: blendMode,
      oldLayer: oldLayer,
      backdropId: backdropId,
    ),
  );

  @override
  ui.ColorFilterEngineLayer pushColorFilter(
    ColorFilter filter, {
    ui.ColorFilterEngineLayer? oldLayer,
  }) => _new(_to.pushColorFilter(filter, oldLayer: oldLayer));

  // There are none in a test.
  @override
  void addPlatformView(
    int viewId, {
    Offset offset = Offset.zero,
    double width = 0,
    double height = 0,
  }) {}

  // Nothing here uses the others.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// An app's page with [child] in the middle: keys work, and the settings are as given.
Widget stage(
  Widget child, {
  Color color = const Color(0xFF808080),
  Brightness brightness = Brightness.light,
  double text = 1,
  TextDirection way = TextDirection.ltr,
  bool? dense,
  bool contrast = false,
  GlassAccent? accent,
  GlassStyle? style,
  Size size = const Size(440, 480),
}) => MediaQuery(
  data: MediaQueryData(
    size: size,
    platformBrightness: brightness,
    textScaler: TextScaler.linear(text),
    highContrast: contrast,
  ),
  child: Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: Directionality(
          textDirection: way,
          child: GlassScope(
            reduceTransparency: dense,
            accent: accent,
            style: style,
            child: ColoredBox(
              color: color,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// Fails where a word under [part] is cut short or stands outside [part]'s box, or where anything was thrown, as an overflow is.
void expectWordsWhole(WidgetTester t, Finder part, {String reason = ''}) {
  final box = t.getRect(part);
  for (final e
      in find
          .descendant(of: part, matching: find.byType(RichText))
          .evaluate()) {
    final p = e.renderObject! as RenderParagraph;
    if (!p.attached || !p.hasSize || p.size.isEmpty) continue;
    final at = MatrixUtils.transformRect(
          p.getTransformTo(null),
          Offset.zero & p.size,
        ),
        words = p.text.toPlainText();
    expect(p.didExceedMaxLines, isFalse, reason: '$reason: "$words" cut short');
    expect(
      box.inflate(.5).contains(at.topLeft) &&
          box.inflate(.5).contains(at.bottomRight),
      isTrue,
      reason: '$reason: "$words" at $at, outside $box',
    );
  }
  expect(t.takeException(), isNull, reason: reason);
}
