import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// The shader that draws all light. A surface without light doesn't use it.
///
/// An `AuroraApp` and an `AuroraHost` load it by themselves before the first
/// frame. With another app widget, call [warmUpNorthernLights] before `runApp`.
///
/// {@category Light}
abstract final class AuroraProgram {
  static ui.FragmentProgram? _program;
  static Future<ui.FragmentProgram?>? _loading;
  static Future<void>? _warming;
  static bool _warm = false;

  /// The name of the shader's asset.
  static const String asset =
      'packages/northern_lights_ui/shaders/northern_lights.frag';

  /// Loads the shader, once. Null if it can't be loaded: everything is then
  /// grey.
  static Future<ui.FragmentProgram?> load() {
    if (_program != null) return SynchronousFuture(_program);
    return _loading ??= ui.FragmentProgram.fromAsset(asset)
        // This package's own tests find it without the package's name.
        .catchError(
          (Object _) =>
              ui.FragmentProgram.fromAsset('shaders/northern_lights.frag'),
        )
        .then<ui.FragmentProgram?>((p) => _program = p)
        .catchError((Object _) {
          if (kIsWeb) _loading = null; // the next piece asks again
          return null;
        });
  }

  /// The shader, or null if it isn't loaded.
  static ui.FragmentProgram? get programOrNull => _program;

  /// Whether [warmUp] has finished.
  static bool get isWarm => _warm;

  /// Loads the shader and draws with it once, so that the first light doesn't
  /// make the app wait. It completes too if the shader can't be loaded.
  static Future<void> warmUp() => _warming ??= _warmUp();

  static Future<void> _warmUp() async {
    final program = await load();
    if (program != null) {
      try {
        final shader = program.fragmentShader();
        final numbers = AuroraNumbers()
          ..box(8, 8, 7, 7)
          ..shape(4, 1, 1, light: false)
          ..fill(0.1, 0.1, 0.1, 1)
          ..edge(0.05, 0.5, 1.6, 0.5)
          ..touch(0, 0, 0.5, 34)
          ..ring(0, 0, 4, 0.5)
          ..head(0.5, 0.5, 1, below: true)
          ..hot(0, 4, 1, 3)
          ..hang(4, 5)
          ..fall(2, 1)
          ..clip(8, 8, 8, 8, 4)
          ..edges = 1
          ..rays = 1;
        numbers.values[AuroraNumbers.p + 2] = 4;
        numbers.values[AuroraNumbers.p + 3] = 9;
        numbers.values[AuroraNumbers.q + 3] = 1;
        numbers.values[AuroraNumbers.x + 1] = 4;
        numbers.values[AuroraNumbers.x + 2] = 9;
        numbers.values[AuroraNumbers.y + 3] = 1;
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        final paint = Paint()
          ..shader = shader
          ..isAntiAlias = false;
        numbers.write(shader);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        numbers
          ..shape(4, 1, 1, light: true)
          ..write(shader);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        final picture = recorder.endRecording();
        final image = picture.toImageSync(16, 16);
        await image.toByteData(); // Skwasm rasterises only what is read
        image.dispose();
        picture.dispose();
        shader.dispose();
      } catch (_) {
        // A backend that refuses the draw off screen builds the pipeline on
        // the first lit piece instead.
      }
    }
    _warm = true;
  }
}

/// Loads the shader of Northern Lights. Call it once before `runApp` in an app
/// without an `AuroraApp` or an `AuroraHost`.
///
/// {@category Light}
Future<void> warmUpNorthernLights() => AuroraProgram.warmUp();

/// The numbers that the shader takes, in its order.
class AuroraNumbers {
  /// The greatest number of patches on an edge.
  static const int patches = 14;

  /// The greatest number of rays.
  static const int most = 9;

  /// Where the numbers of the patches and the rays start.
  static const int p = 44,
      q = p + patches * 4,
      x = q + patches * 4,
      y = x + most * 4,
      count = y + most * 4;

  /// The numbers.
  final Float32List values = Float32List(count)..[40] = -1;

  /// How many patches and rays there are.
  int edges = 0, rays = 0;

  void _four(int at, double a, double b, double c, double d) {
    values[at] = a;
    values[at + 1] = b;
    values[at + 2] = c;
    values[at + 3] = d;
  }

  /// The middle and half the size of the surface.
  void box(double x, double y, double w, double h) => _four(0, x, y, w, h);

  /// The corners, the pixels of the screen, the opacity, and whether it is
  /// dark.
  void shape(
    double radius,
    double dpr,
    double opacity, {
    required bool light,
  }) => _four(4, radius, dpr, opacity, light ? 1 : 0);

  /// The background colour, with a negative [r] for none, and how strong the
  /// light is.
  void fill(double r, double g, double b, double light) =>
      _four(8, r, g, b, light);

  /// Only the shadow, blurred by [sigma].
  void shadow(double sigma) => _four(8, -2, sigma, 0, 0);

  /// The outline, the focus line, and how much of the whole edge is lit.
  void edge(double hairline, double line, double width, double open) =>
      _four(12, hairline, line, width, open);

  /// The light under the pointer.
  void touch(double x, double y, double amount, double radius) =>
      _four(16, x, y, amount, radius);

  /// The light that a press starts.
  void ring(double x, double y, double radius, double amount) =>
      _four(20, x, y, radius, amount);

  /// The light that runs around the edge, and how strong that at one edge is.
  void head(double place, double amount, double flare, {required bool below}) =>
      _four(24, place, amount, flare, below ? 1 : -1);

  /// The bright middle of the light at an edge, and the height of a curtain.
  void hot(double x, double width, double white, double curtain) =>
      _four(28, x, width, white, curtain);

  /// Half the width of a curtain, and its time.
  void hang(double width, double time) {
    values[32] = width;
    values[33] = time;
  }

  /// How fast the light gets weaker, and how high it rises.
  void fall(double power, double rise) {
    values[34] = power;
    values[35] = rise;
  }

  /// The rounded box that the surface is in.
  void clip(double x, double y, double w, double h, double radius) {
    _four(36, x, y, w, h);
    values[40] = radius;
  }

  /// No box around it.
  void noClip() => values[40] = -1;

  /// Gives the numbers to [shader].
  void write(ui.FragmentShader shader) {
    // A strength of zero ends the list.
    if (edges < patches) values[q + edges * 4 + 3] = 0;
    if (rays < most) values[y + rays * 4 + 3] = 0;
    for (var i = 0; i < count; i++) {
      shader.setFloat(i, values[i]);
    }
  }
}

/// Whether the first frame waits for the shader: only on the web. A widget test
/// doesn't wait, as time stands still there.
bool auroraHoldsFirstFrame =
    kIsWeb && WidgetsBinding.instance is WidgetsFlutterBinding;

/// How long the first frame waits at most.
Duration auroraFirstFrameHoldLimit = const Duration(seconds: 3);

bool _held = false;

/// Lets the first frame of the app wait until the shader is ready.
void auroraHoldFirstFrame() {
  if (!auroraHoldsFirstFrame || _held || AuroraProgram.isWarm) {
    AuroraProgram.load();
    return;
  }
  _held = true;
  final binding = RendererBinding.instance..deferFirstFrame();
  var holding = true;
  void allow() {
    if (!holding) return;
    holding = false;
    binding.allowFirstFrame();
  }

  final limit = Timer(auroraFirstFrameHoldLimit, allow);
  unawaited(
    AuroraProgram.warmUp().whenComplete(() {
      limit.cancel();
      allow();
      SchedulerBinding.instance.ensureVisualUpdate();
    }),
  );
}
