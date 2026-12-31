import 'dart:async';

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Hologram's shader: loads it and prepares it before it is needed.
///
/// All surfaces are drawn with this one shader in all their states, so it has
/// to be prepared only once: before the first frame, or in a browser with the
/// first page.
///
/// [HologramApp] does this by itself. An app that uses Hologram without it
/// calls [warmUpHologram] before `runApp`.
///
/// {@category Material}
abstract final class HologramProgram {
  static ui.FragmentProgram? _program;
  static Future<ui.FragmentProgram?>? _loading;
  static Future<void>? _warming;
  static bool _warm = false;

  /// The file of the shader.
  static const String asset = 'packages/hologram_ui/shaders/hologram.frag';

  /// How many numbers the shader takes: twelve `vec4` and a `vec2`.
  static const int floats = 50;

  /// The shader, loaded on the first call; null when it can't be loaded, as in
  /// a widget test. Surfaces are drawn in a simpler way then.
  static Future<ui.FragmentProgram?> load() {
    if (_program != null) return SynchronousFuture(_program);
    return _loading ??= ui.FragmentProgram.fromAsset(asset)
        .then<ui.FragmentProgram?>((p) => _program = p)
        .catchError((Object _) {
          if (kIsWeb) _loading = null; // the next surface asks again
          return null;
        });
  }

  /// The shader, or null while it isn't loaded.
  static ui.FragmentProgram? get programOrNull => _program;

  /// Whether [warmUp] has finished.
  static bool get isWarm => _warm;

  /// Loads the shader and draws it once off screen, so that the first surface
  /// doesn't wait. In a browser it only loads. More calls do nothing, and it
  /// also completes when the shader can't be loaded.
  static Future<void> warmUp() => _warming ??= _warmUp();

  static Future<void> _warmUp() async {
    final program = await load();
    // A browser runs what is drawn off screen on a surface of its own, and
    // would build the program there and once more for the page. The page's
    // first picture does it.
    if (program != null && !kIsWeb) {
      try {
        final shader = program.fragmentShader();
        // A real execution with every effect at its rest value except the
        // ones a state change turns on, so no branch is first taken later.
        final u = List<double>.filled(floats, 0);
        u[0] = 2;
        u[1] = 2;
        u[2] = 12;
        u[3] = 12; // rect
        u[4] = 4;
        u[5] = 2;
        u[6] = 1; // radius, margin, dpr
        for (var i = 8; i < 12; i++) {
          u[i] = 1; // sides
        }
        u[12] = 0.5;
        u[13] = 0.8;
        u[14] = 0.9; // light; day 0
        u[16] = 1;
        u[17] = 1;
        u[18] = 1;
        u[19] = 1; // core, opacity 1
        u[20] = 0.1;
        u[22] = 1;
        u[23] = 0.3; // fill, edge, bloom
        u[24] = 6;
        u[25] = 0.4;
        u[26] = 3;
        u[27] = 0.1; // bloom r, raster, pitch, band
        u[28] = 140;
        u[29] = 1;
        u[30] = 0.5;
        u[31] = 1; // band p, rise, base, beam
        u[32] = 0.5;
        u[33] = 0.5;
        u[34] = 1;
        u[35] = 1; // pulse, build, dir, jitter
        u[36] = 1;
        u[37] = 1; // cone, fringe
        u[40] = 0.5;
        u[41] = 2; // dropout
        u[44] = 0.1;
        u[45] = 0.1;
        u[46] = 0.1;
        u[47] = 1; // panel blank
        u[48] = 0.5;
        u[49] = 4; // outline between the corners, a bracket's arm
        for (var i = 0; i < floats; i++) {
          shader.setFloat(i, u[i]);
        }
        final rec = ui.PictureRecorder();
        final canvas = ui.Canvas(rec);
        final paint = Paint()
          ..shader = shader
          ..isAntiAlias = false;
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        u[15] = 1; // the light branch
        shader.setFloat(15, 1);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        final pic = rec.endRecording();
        final img = pic.toImageSync(16, 16);
        await img.toByteData();
        img.dispose();
        pic.dispose();
        shader.dispose();
      } catch (_) {
        // Best effort: a backend that refuses the off-screen draw builds the
        // pipeline on the first real frame instead.
      }
    }
    _warm = true;
  }
}

/// Loads and prepares Hologram's shader. Call it before `runApp` in an app
/// without [HologramApp] or `HologramHost`, which do this by themselves.
///
/// {@category Material}
Future<void> warmUpHologram() => HologramProgram.warmUp();

/// Whether the first frame waits for the shader: on the web, where it is
/// downloaded. A widget test doesn't wait, as time stands still there. Not
/// exported.
bool hologramHoldsFirstFrame =
    kIsWeb && WidgetsBinding.instance is WidgetsFlutterBinding;

/// The longest time the first frame waits. Not exported.
Duration hologramFirstFrameHoldLimit = const Duration(seconds: 3);

bool _held = false;

/// Holds the first frame until the shader is loaded, once; the browser's
/// loading screen shows meanwhile. Not exported.
void holdFirstFrameForHologram() {
  if (!hologramHoldsFirstFrame || _held || HologramProgram.isWarm) {
    HologramProgram.load();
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

  final limit = Timer(hologramFirstFrameHoldLimit, allow);
  HologramProgram.warmUp().whenComplete(() {
    limit.cancel();
    allow();
    SchedulerBinding.instance.ensureVisualUpdate();
  });
}
