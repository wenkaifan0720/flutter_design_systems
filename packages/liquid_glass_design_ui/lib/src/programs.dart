import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart'
    show Matrix4, WidgetsBinding, WidgetsFlutterBinding;

import 'lull.dart';
import 'scroll_edge.dart';

/// The shader programs: one pane of glass, several that flow together, the lens of a control, and the blur of the page behind them.
abstract final class GlassPrograms {
  static ui.FragmentProgram? _glass,
      _still,
      _group,
      _lens,
      _blur,
      _words,
      _tail;
  static Future<void>? _loading;

  /// Where they are. In the tests of this package itself they have another path.
  @visibleForTesting
  static String folder = 'packages/liquid_glass_design_ui/shaders';

  /// One pane, or null until [load] has finished.
  static ui.FragmentProgram? get glass => _glass;

  /// One pane that is neither touched nor tinted, or null until [load] has finished.
  static ui.FragmentProgram? get still => _still;

  /// Panes that flow together, or null until [load] has finished.
  static ui.FragmentProgram? get group => _group;

  /// The lens over a chosen place, or null until [load] has finished.
  static ui.FragmentProgram? get lens => _lens;

  /// What lies on glass that opens or closes, or null until [load] has finished.
  static ui.FragmentProgram? get words => _words;

  /// One pane with a tail, or null until [load] has finished.
  static ui.FragmentProgram? get tail => _tail;

  /// The blur, or null until [load] has finished.
  static ui.FragmentProgram? get blur => _blur;

  /// Whether all of them are there. What was drawn without them listens, to draw itself again.
  static ValueListenable<bool> get ready => _ready;
  static final _ready = ValueNotifier(false);

  // Ours: it tries again a second after a failure, then after twice as long each time, up to half a minute.
  static const _soonest = Duration(seconds: 1), _latest = Duration(seconds: 30);
  static var _wait = _soonest;

  /// Whether glass stays a plain fill: in a web build without WebAssembly, unless the app asks for glass there too. Each capture of the page
  /// is drawn on the browser's main thread in that build, and a page with glass comes to a few frames a second.
  static bool get plain => withoutWasm && !_anyway;
  static var _anyway = false, _told = false;

  /// Whether this is a web build without WebAssembly.
  @visibleForTesting
  static var withoutWasm = kIsWeb && !kIsWasm;

  /// Loads all of them, once, unless glass stays [plain]; [anyway] asks for it in every build. A failure is reported as Flutter reports
  /// errors, once, and they are asked for again until they come.
  static Future<void> load({bool anyway = false}) async {
    if (anyway) _anyway = true;
    if (plain) {
      if (kDebugMode && !_told) {
        _told = true;
        debugPrint(
          'liquid_glass_design_ui: this web build has no WebAssembly, so glass is a plain fill. To see glass: flutter run -d chrome --wasm',
        );
      }
      return;
    }
    if (!_ready.value) await (_loading ??= _load());
  }

  static Future<void> _load() async {
    try {
      final programs = await Future.wait([
        for (final name in [
          'glass',
          'lens',
          'group',
          'words',
          'tail',
          'still',
          'blur',
        ])
          _program('$folder/$name.frag'),
      ]);
      _glass = programs[0];
      _lens = programs[1];
      _group = programs[2];
      _words = programs[3];
      _tail = programs[4];
      _still = programs[5];
      _blur = programs[6];
      _ready.value = true;
      unawaited(_warm(programs));
    } catch (error, stack) {
      _loading = null;
      if (_wait == _soonest) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'liquid_glass_design_ui',
            context: ErrorDescription('while loading the shaders of the glass'),
            informationCollector: () => [
              ErrorHint(
                'Glass is drawn as a plain fill until they load. They are asked for again by themselves.',
              ),
            ],
          ),
        );
      }
      Timer(_wait, load);
      _wait = _wait * 2 < _latest ? _wait * 2 : _latest;
    }
  }

  // The web engine remembers a program that failed to load and never asks for it again. So the file is fetched first, and once it is here the
  // engine finds it in the browser's cache.
  static Future<ui.FragmentProgram> _program(String asset) async {
    if (kIsWeb) await rootBundle.load(asset);
    return ui.FragmentProgram.fromAsset(asset);
  }

  static final _edge = Completer<void>();
  static var _edged = false;

  /// What the first frame waits for besides [load]: on a visitor's first time the soft edge of a bar, if there is one.
  static Future<void> get edge async {
    if (_edged) await _edge.future;
  }

  /// Draws the soft edge of a bar once on the web, of [height] and as [dark] as its page, from 0 to 1, so that its programs are compiled before
  /// anything scrolls under the bar. That takes most of a second on a visitor's first time, and next to nothing from then on.
  static Future<void> drawEdge(double dark, double height) async {
    if (!kIsWeb || plain || _edged) return;
    _edged = true;
    final binding = WidgetsBinding.instance, lull = Lull();
    if (binding.sendFramesToEngine) _edge.complete();
    await binding.endOfFrame;
    // Over a page of its real size: where a blur ends at the page's border it needs other programs than within.
    final view = binding.platformDispatcher.views.first,
        dpr = view.devicePixelRatio,
        size = view.physicalSize,
        rec = ui.PictureRecorder();
    ui.Canvas(rec).drawPaint(ui.Paint()..color = const ui.Color(0xFF808080));
    final page = rec.endRecording();
    for (final (place, blur) in GlassScrollEdge.blurs(
      ui.Size(size.width / dpr, height),
      dark,
    )) {
      if (_edge.isCompleted) await lull.next();
      final clock = Stopwatch()..start();
      final scene =
          (ui.SceneBuilder()
                ..pushTransform(Matrix4.diagonal3Values(dpr, dpr, 1).storage)
                ..addPicture(ui.Offset.zero, page)
                ..pushClipRect(place, clipBehavior: ui.Clip.hardEdge)
                ..pushBackdropFilter(blur))
              .build();
      await _drawn(scene.toImageSync(size.width.ceil(), size.height.ceil()));
      scene.dispose();
      // The browser still had it: the page can show, and the rest wait for a moment in which nobody presses or scrolls.
      if (clock.elapsedMilliseconds < 100 && !_edge.isCompleted) {
        _edge.complete();
      }
    }
    if (!_edge.isCompleted) _edge.complete();
    lull.dispose();
    page.dispose();
  }

  // Comes back once [image] has been drawn, and frees it. One pixel is read back: that waits for all of it.
  static Future<void> _drawn(ui.Image image) async {
    final rec = ui.PictureRecorder();
    ui.Canvas(rec).drawImage(image, ui.Offset.zero, ui.Paint());
    final picture = rec.endRecording(), pixel = picture.toImageSync(1, 1);
    await pixel.toByteData();
    pixel.dispose();
    picture.dispose();
    image.dispose();
  }

  // Once the first frame is on the screen. A browser hears of a frame's timings only with a later frame, and a page at rest draws none:
  // waiting for those timings, the warming waited for the first touch, and the first glass to open paid for it (100 ms programs in its
  // frames). The first frame is laid out, painted and drawn in one task, so a timer that finds it laid out finds it drawn.
  static Future<void> _shown() async {
    final binding = WidgetsBinding.instance;
    if (!kIsWeb) return binding.waitUntilFirstFrameRasterized;
    while (!binding.firstFrameRasterized &&
        !(binding.sendFramesToEngine &&
            binding.renderViews.any((view) => view.child?.hasSize ?? false))) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  /// A paint for [shader]. All of them round their own edges; if the renderer did too, each would be compiled twice, once for each place between
  /// two pixels and once for whole ones.
  static ui.Paint paint(ui.FragmentShader shader) => ui.Paint()
    ..isAntiAlias = false
    ..shader = shader;

  // On the web the first use of a program costs a visitor a tenth of a second or two, as it is compiled then. The first frame compiles what it
  // shows. The others follow one by one, each in a moment in which nobody presses, scrolls or types.
  static Future<void> _warm(List<ui.FragmentProgram> programs) async {
    await _shown();
    final lull = Lull(), dot = ui.PictureRecorder();
    ui.Canvas(dot).drawPaint(ui.Paint());
    final page = dot.endRecording(), image = page.toImageSync(64, 64);
    Future<void> use(void Function(ui.Canvas canvas) draw) async {
      await lull.next();
      final rec = ui.PictureRecorder();
      draw(ui.Canvas(rec));
      final picture = rec.endRecording();
      await _drawn(picture.toImageSync(64, 64));
      picture.dispose();
    }

    for (final (i, samplers) in const [5, 3, 5, 1, 5, 5, 1].indexed) {
      final shader = programs[i].fragmentShader();
      for (var k = 0; k < samplers; k++) {
        shader.setImageSampler(k, image, filterQuality: ui.FilterQuality.low);
      }
      await use(
        (c) => c.drawRect(const ui.Rect.fromLTWH(0, 0, 8, 8), paint(shader)),
      );
      shader.dispose();
    }
    // What lies on glass comes out of a blur while a menu opens. The engine has other programs for each of these widths.
    for (final sigma in const [9.0, 4.0, 3.0, 2.0, 1.0, .6, .3]) {
      await use(
        (c) => c.drawImage(
          image,
          ui.Offset.zero,
          ui.Paint()
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: ui.TileMode.decal,
            ),
        ),
      );
    }
    // It is lit under a finger, at whole pixels and between them.
    for (final at in const [0.0, .5]) {
      await use(
        (c) => c
          ..saveLayer(null, ui.Paint())
          ..drawImage(image, ui.Offset.zero, ui.Paint())
          ..drawRect(
            ui.Rect.fromLTWH(at, at, 8, 8),
            ui.Paint()
              ..blendMode = ui.BlendMode.srcATop
              ..shader = ui.Gradient.radial(
                const ui.Offset(4, 4),
                4,
                [
                  for (var i = 0; i <= 12; i++)
                    ui.Color.fromRGBO(255, 255, 255, i / 12),
                ],
                [for (var i = 0; i <= 12; i++) i / 12],
              ),
          )
          ..restore(),
      );
    }
    lull.dispose();
    image.dispose();
    page.dispose();
  }
}

/// Loads the glass shaders. An app without a `GlassHost` awaits it before `runApp`, so that the first frame already has its glass.
///
/// It never throws. If the shaders can't be loaded, that is reported through [FlutterError.onError], and glass is drawn as a plain fill until
/// a later try brings them.
///
/// In a web build without WebAssembly it loads nothing, and glass is drawn as with Reduce Transparency: that build is too slow for it. With
/// [glassWithoutWasm] glass is drawn there too.
Future<void> loadGlass({bool glassWithoutWasm = false}) {
  WidgetsFlutterBinding.ensureInitialized();
  return GlassPrograms.load(anyway: glassWithoutWasm);
}
