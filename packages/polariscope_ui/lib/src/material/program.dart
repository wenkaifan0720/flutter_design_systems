import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'lut.dart';
import 'resting.dart';

/// The material's one shader program and its colour table.
///
/// Every Polariscope part draws through this program, with the same paint, so
/// the renderer compiles it once. Flutter tests cannot load a package's
/// shader asset: [load] then completes with null, and every part lays out
/// and paints its content without the material.
abstract final class PolariscopeMaterial {
  static ui.FragmentProgram? _program;
  static ui.Image? _lut;
  static Future<bool>? _loading;
  static Future<void>? _warming;
  static bool _warm = false;

  /// The program, once loaded.
  static ui.FragmentProgram? get programOrNull => _program;

  /// The colour table, once uploaded.
  static ui.Image? get colorTableOrNull => _lut;

  /// Whether the program and the table are loaded.
  static bool get isLoaded => _program != null && _lut != null;

  /// Whether [warmUp] has finished, successfully or not.
  static bool get isWarm => _warm;

  /// Floats the program takes: 27 vec4 uniform declarations.
  static const int uniformFloats = 27 * 4;

  // Lives as long as the app: a listenable of its own, not a ChangeNotifier
  // (which leak tracking would count as never disposed).
  static final _Ready _ready = _Ready();

  /// True once the program and the table are loaded; parts listen to it so the
  /// material appears in the first frame after loading.
  static ValueListenable<bool> get ready => _ready;

  /// Loads the program and uploads the colour table; completes with whether
  /// both are available.
  static Future<bool> load() {
    if (isLoaded) return Future<bool>.value(true);
    return _loading ??= _load();
  }

  static Future<bool> _load() async {
    try {
      final results = await Future.wait<Object>([
        ui.FragmentProgram.fromAsset(
          'packages/polariscope_ui/shaders/polariscope.frag',
        ),
        _upload(),
      ]);
      _program = results[0] as ui.FragmentProgram;
      _lut = results[1] as ui.Image;
      _ready.value = true;
      return true;
    } catch (_) {
      // Tests, or an asset that failed to load: the next part to mount asks
      // again on the web, where a load can fail transiently.
      if (kIsWeb) _loading = null;
      return false;
    }
  }

  static Future<ui.Image> _upload() {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      // The resting colours lie under the table's own rows.
      (BytesBuilder()
            ..add(MichelLevyTable.instance.rgba())
            ..add(restingRows())
            ..add(
              Uint8List(
                kPolariscopeLutWidth *
                    4 *
                    (kPolariscopeLutTable - kPolariscopeLutRows - kRestingRows),
              ),
            ))
          .takeBytes(),
      kPolariscopeLutWidth,
      kPolariscopeLutTable,
      ui.PixelFormat.rgba8888,
      done.complete,
    );
    return done.future;
  }

  /// Loads the program and runs it once off screen, so the renderer builds its
  /// pipeline before the first part paints.
  ///
  /// Call it before `runApp` to keep the first touch of every part free of a
  /// compile; [PolariscopeApp] holds its first frame for it on its own.
  ///
  /// ```dart
  /// Future<void> main() async {
  ///   WidgetsFlutterBinding.ensureInitialized();
  ///   await warmUpPolariscope();
  ///   runApp(const MyApp());
  /// }
  /// ```
  static Future<void> warmUp() => _warming ??= _warmUp();

  static Future<void> _warmUp() async {
    if (await load()) {
      try {
        final shader = _program!.fragmentShader();
        for (var i = 0; i < uniformFloats; i++) {
          shader.setFloat(i, 0);
        }
        // A real execution with every feature off: the cheapest run, but a run,
        // which is what makes the backend build the pipeline. The paint is
        // the parts' own paint.
        shader
          ..setFloat(0, 8)
          ..setFloat(1, 8)
          ..setFloat(6, 1)
          ..setFloat(7, 1)
          ..setImageSampler(0, _lut!, filterQuality: FilterQuality.low);
        // Twice: Skia folds an opacity layer round a single draw into that
        // draw's paint alpha, which is another program where the paint is
        // opaque (not on the web, see [PolariscopePaint.forShader]). The parts
        // never fade themselves; ui_core fades a dialog under Reduce Motion
        // and the toasts as a modal opens, and those draws must not compile
        // then.
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..drawRect(
            const Rect.fromLTWH(0, 0, 8, 8),
            PolariscopePaint.forShader(shader),
          )
          ..drawRect(
            const Rect.fromLTWH(0, 0, 8, 8),
            PolariscopePaint.forShader(shader)..color = const Color(0x80000000),
          );
        final paragraphs = _warmPlainDraws(
          canvas,
          const Color(0xFF808080),
          text: true,
        );
        final picture = recorder.endRecording();
        // Larger than every warm-up draw: the renderer turns an opaque draw
        // over a whole target into a clear and drops the draws before it.
        final image = picture.toImageSync(64, 64);
        // Skwasm rasterises an image only when something reads it; this runs
        // once, before the first frame, never on an interaction.
        await image.toByteData();
        image.dispose();
        picture.dispose();
        for (final p in paragraphs) {
          p.dispose();
        }
        shader.dispose();
        await _warmLens();
      } catch (_) {
        // A backend that refuses the off-screen draw builds the pipeline on the
        // first real frame instead.
      }
    }
    _warm = true;
  }
}

/// Builds, off screen, the programs of the lens a text field shows over a
/// drag on a phone (ui_core's RawTextMagnifier, drawn by Flutter's
/// RawMagnifier): its smoothed backdrop, its shape's clip with elliptical or
/// round corners, its faded layers and its blurred shadow. Each otherwise
/// compiles as the lens first appears under a held finger: a dozen
/// programs, a stall of half a second on a cold phone. The scene repeats
/// RawMagnifier's own layers, with the platform's lens, at one and at the
/// device's pixel ratio, faded and not.
Future<void> _warmLens() async {
  final apple = switch (defaultTargetPlatform) {
    TargetPlatform.iOS => true,
    TargetPlatform.android => false,
    _ => null,
  };
  if (apple == null) return;
  final size = apple ? const Size(80, 47.5) : const Size(77.37, 37.9);
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(
      apple ? const Radius.elliptical(60, 50) : const Radius.circular(40),
    ),
    side: apple
        ? const BorderSide(color: Color(0xFF808080), width: 2)
        : BorderSide.none,
  );
  final shadows = apple
      ? const [
          BoxShadow(
            color: Color.fromARGB(25, 0, 0, 0),
            blurRadius: 11,
            spreadRadius: 0.2,
            blurStyle: BlurStyle.outer,
          ),
        ]
      : const [
          BoxShadow(
            blurRadius: 1.5,
            offset: Offset(0, 2),
            spreadRadius: 0.75,
            color: Color.fromARGB(25, 0, 0, 0),
          ),
        ];
  final lens = Offset.zero & size;
  ui.Picture record(void Function(Canvas canvas) draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    return recorder.endRecording();
  }

  final ground = record(
    (c) => c.drawRect(
      const Rect.fromLTWH(0, 0, 1216, 528),
      Paint()..color = const Color(0xFF808080),
    ),
  );
  final glass = record(
    (c) => c.drawRect(lens, Paint()..color = const Color(0x089E9E9E)),
  );
  final style = record((c) {
    final painter = ShapeDecoration(
      shape: shape,
      shadows: shadows,
    ).createBoxPainter(() {});
    painter.paint(c, Offset.zero, ImageConfiguration(size: size));
    painter.dispose();
  });
  final ratio =
      ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1;
  final builder = ui.SceneBuilder()..addPicture(Offset.zero, ground);
  // The lens as RawMagnifier composes it, at [at], cut by [cut] (in the
  // lens's own space) when given.
  void lensAt(Offset at, double scale, int alpha, Rect? cut) {
    // A lens follows the finger: its backdrop moves by fractions of a pixel.
    final matrix = Matrix4.identity()
      ..translateByDouble(2.5, 2.25, 0, 1)
      ..scaleByDouble(apple ? 1 : 1.25, apple ? 1 : 1.25, 1, 1);
    builder.pushTransform(
      (Matrix4.identity()
            ..translateByDouble(at.dx, at.dy, 0, 1)
            ..scaleByDouble(scale, scale, 1, 1))
          .storage,
    );
    if (cut != null) builder.pushClipRect(cut);
    builder.pushClipPath(shape.getOuterPath(lens));
    if (alpha < 255) builder.pushOpacity(alpha);
    builder
      ..pushBackdropFilter(
        ui.ImageFilter.matrix(
          matrix.storage,
          filterQuality: FilterQuality.high,
        ),
      )
      ..addPicture(Offset.zero, glass)
      ..pop();
    if (alpha < 255) builder.pop();
    builder.pop();
    if (alpha < 255) builder.pushOpacity(alpha);
    builder
      ..pushClipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(const Rect.fromLTWH(-64, -64, 256, 192))
          ..addPath(shape.getInnerPath(lens), Offset.zero),
      )
      ..addPicture(Offset.zero, style)
      ..pop();
    if (alpha < 255) builder.pop();
    if (cut != null) builder.pop();
    builder.pop();
  }

  // Whole, and cut by the edge of a field or the screen on a side and on
  // the top: a clip of four corners alike, and of corners that differ.
  final cuts = <Rect?>[
    null,
    Rect.fromLTRB(size.width / 3, -64, 256, 192),
    Rect.fromLTRB(-64, size.height / 3, 256, 192),
  ];
  // Each lens in a cell of its own, large enough for one at the device's
  // ratio (a lens off the image would be culled, and build nothing).
  var i = 0;
  for (final scale in {1.0, ratio}) {
    for (final alpha in const [255, 128]) {
      for (final cut in cuts) {
        lensAt(
          Offset(8 + 300.0 * (i % 4), 8 + 170.0 * (i ~/ 4)),
          scale,
          alpha,
          cut,
        );
        i++;
      }
    }
  }
  final scene = builder.build();
  final image = await scene.toImage(1216, 528);
  await image.toByteData();
  image.dispose();
  scene.dispose();
  ground.dispose();
  glass.dispose();
  style.dispose();
}

/// The renderer's own programs that the parts use beside the material: a
/// solid fill on whole pixels and off them (a barrier, a scrolled rule), filled
/// and stroked circles and ovals (pins, rings, a moving pin), a stroked path
/// (icons and their halos) and filled and stroked text (labels, halos). On the
/// web each is a program that otherwise compiles on the first frame that
/// needs it, half a second on a cold phone, which may be under a touch.
List<ui.Paragraph> _warmPlainDraws(
  Canvas canvas,
  Color color, {
  required bool text,
}) {
  final fill = Paint()..color = color;
  final stroke = Paint()
    ..color = const Color(0x80808080)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final icon = Path()
    ..moveTo(2, 8)
    ..lineTo(6, 12)
    ..cubicTo(8, 4, 12, 4, 14, 2)
    ..addOval(const Rect.fromLTWH(3, 3, 7, 7));
  // Opaque and translucent, and at a device pixel ratio as well as at one:
  // the renderer keys a program by its blend and its transform too.
  for (final scale in const [1.0, 2.0]) {
    canvas
      ..save()
      ..scale(scale);
    for (final alpha in const [0x80, 0xFF]) {
      fill.color = color.withAlpha(alpha);
      stroke.color = fill.color;
      // A rect over each filled shape before its stroke: the renderer merges
      // a filled and a stroked circle drawn back to back into one stroked
      // draw, and the filled-only program (a lone dot) never builds.
      canvas
        ..drawRect(const Rect.fromLTWH(0, 0, 4, 4), fill)
        ..drawRect(const Rect.fromLTWH(0.5, 0.5, 4, 4), fill)
        ..drawCircle(const Offset(4.3, 4.3), 3, fill)
        ..drawRect(const Rect.fromLTWH(0, 0, 8, 8), fill)
        ..drawCircle(const Offset(4.3, 4.3), 3, stroke)
        ..drawOval(const Rect.fromLTWH(0.5, 1.5, 7, 4), fill)
        ..drawRect(const Rect.fromLTWH(0, 0, 8, 8), fill)
        ..drawOval(const Rect.fromLTWH(0.5, 1.5, 7, 4), stroke);
    }
    // A fill under a clip with four round corners (a carousel's window, a
    // printed face), which the renderer cuts with a program of its own.
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 8, 8),
          const Radius.circular(3),
        ),
      )
      ..drawRect(const Rect.fromLTWH(0, 0, 8, 8), fill)
      ..drawRect(const Rect.fromLTWH(0.5, 0.5, 7, 7), fill)
      ..restore()
      ..restore();
  }
  canvas
    ..drawPath(icon, fill)
    ..drawPath(
      icon,
      Paint()
        ..color = color.withAlpha(0x80)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  final paragraphs = <ui.Paragraph>[];
  if (!text) return paragraphs;
  for (final foreground in [fill, stroke..strokeJoin = StrokeJoin.round]) {
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 12))
      ..pushStyle(ui.TextStyle(foreground: foreground))
      ..addText('Aa');
    final paragraph = builder.build()
      ..layout(const ui.ParagraphConstraints(width: 40));
    canvas.drawParagraph(paragraph, Offset.zero);
    paragraphs.add(paragraph);
  }
  // Words under a clip with four round corners (a printed chip's label):
  // the renderer cuts glyphs with a program of its own.
  canvas
    ..save()
    ..clipRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 8, 8),
        const Radius.circular(3),
      ),
    )
    ..drawParagraph(paragraphs.first, Offset.zero)
    ..restore();
  return paragraphs;
}

/// Draws, once, the renderer's plain programs on the screen itself, in
/// [ground] over [ground], so nothing shows.
///
/// The off-screen warm-up builds the programs; on the web the screen needs a
/// pipeline of its own for each as well, which a cold phone otherwise builds
/// under the first touch that needs it (a switch's moving pin, a barrier).
/// [PolariscopeHost] calls it on its first paint.
///
/// [devicePixelRatio] sizes the busy frame's paths in device pixels: the
/// renderer fills a frame's small paths through a path atlas with one pair
/// of programs, and switches to another pair once the atlas holds more than
/// about fifty path segments over more than 256 x 256 pixels, as a page full
/// of icons does on its first frame, or on a touch that draws them anew.
void warmPlainDrawsOnScreen(
  Canvas canvas,
  Color ground, {
  required double devicePixelRatio,
}) {
  _warmPlainDraws(canvas, ground, text: false);
  // Three paths, each its own (the atlas reuses a repeated path), even-odd so
  // they stencil apart from the small icon above, which keeps the first pair.
  final fill = Paint()..color = ground;
  final side = 200 / devicePixelRatio;
  for (var k = 0; k < 3; k++) {
    final path = Path()..fillType = PathFillType.evenOdd;
    const n = 24;
    for (var i = 0; i <= n; i++) {
      final a = 2 * math.pi * i / n + k;
      final r = side / 2 * (i.isEven ? 1 : 0.7);
      final p = Offset(side / 2 + r * math.cos(a), side / 2 + r * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.quadraticBezierTo(side / 2, side / 2, p.dx, p.dy);
      }
    }
    canvas.drawPath(path..close(), fill);
  }
}

/// The one paint every part draws its material with.
abstract final class PolariscopePaint {
  /// A paint for [shader]: not anti-aliased (the shader computes coverage),
  /// source-over, its opacity a uniform scaled by [opacityScale].
  ///
  /// On the web the renderer builds the program twice over, once for an
  /// opaque paint and once for a paint with alpha (it folds a fading layer
  /// round a single draw into that draw's alpha). So there the paint is a
  /// hair short of opaque, every draw takes the one program, and the shader
  /// makes up the difference: the first visit builds one program, not two.
  static Paint forShader(ui.FragmentShader shader) => Paint()
    ..shader = shader
    ..isAntiAlias = false
    ..color = const Color.fromARGB(kIsWeb ? 254 : 255, 0, 0, 0);

  /// What a part's opacity is scaled by in the shader, to make up for the
  /// paint's own alpha.
  static const double opacityScale = kIsWeb ? 255 / 254 : 1;
}

/// Loads the Polariscope material and runs it once before the first frame.
///
/// See [PolariscopeMaterial.warmUp].
Future<void> warmUpPolariscope() => PolariscopeMaterial.warmUp();

class _Ready implements ValueListenable<bool> {
  final List<VoidCallback> _listeners = [];
  bool _value = false;

  @override
  bool get value => _value;

  set value(bool v) {
    if (v == _value) return;
    _value = v;
    for (final l in List<VoidCallback>.of(_listeners)) {
      l();
    }
  }

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);
}
