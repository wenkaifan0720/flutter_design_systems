import 'dart:async';

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import 'prime.dart';

/// Hologram's one shader program: loading it, and building its pipeline
/// before anything needs it.
///
/// Every surface of every part draws with this one program, in one paint
/// (opaque, not anti-aliased, no clip and no layer of its own), whatever its
/// state: a press pulse, a focus beam or a materialising overlay is a
/// uniform, never another paint. So a backend builds exactly one pipeline,
/// and [warmUp] builds it before the first frame, where a phone's browser
/// would otherwise build it on the first tap.
///
/// [HologramApp] holds the web's first frame for the warm-up by itself. An
/// app that hosts Hologram some other way calls [warmUpHologram] before
/// `runApp`.
///
/// {@category Material}
abstract final class HologramProgram {
  static ui.FragmentProgram? _program;
  static Future<ui.FragmentProgram?>? _loading;
  static Future<void>? _warming;
  static bool _warm = false;

  /// The shader asset.
  static const String asset = 'packages/hologram_ui/shaders/hologram.frag';

  /// How many floats the program takes: twelve `vec4` uniforms.
  static const int floats = 48;

  /// The program, loaded on the first call; null if the asset cannot load
  /// (a widget test cannot read a package's shaders), in which case
  /// surfaces draw a plain stand-in.
  static Future<ui.FragmentProgram?> load() {
    if (_program != null) return SynchronousFuture(_program);
    return _loading ??= ui.FragmentProgram.fromAsset(asset)
        .then<ui.FragmentProgram?>((p) => _program = p)
        .catchError((Object _) {
          if (kIsWeb) _loading = null; // the next surface asks again
          return null;
        });
  }

  /// The loaded program, or null while (or if) it is unavailable.
  static ui.FragmentProgram? get programOrNull => _program;

  /// Whether [warmUp] has finished.
  static bool get isWarm => _warm;

  /// Loads the program and draws it once off screen, so the backend builds
  /// its pipeline now rather than on a part's first frame or first touch.
  /// Idempotent; completes normally when the asset is unavailable.
  static Future<void> warmUp() => _warming ??= _warmUp();

  static Future<void> _warmUp() async {
    final program = await load();
    if (program != null) {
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
        for (var i = 0; i < floats; i++) {
          shader.setFloat(i, u[i]);
        }
        final rec = ui.PictureRecorder();
        final canvas = ui.Canvas(rec);
        final paint = Paint()
          ..shader = shader
          ..isAntiAlias = false;
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        u[15] = 1; // the day branch
        shader.setFloat(15, 1);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        // And every plain shape the parts draw, at the device's scale.
        final scale =
            ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1;
        hologramPrimeShapes(canvas, scale);
        final pic = rec.endRecording();
        final side = (44 * scale).ceil();
        final img = pic.toImageSync(side, side);
        await img.toByteData(); // Skwasm rasterises only what is read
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

/// Loads Hologram's shader and builds its pipeline: call it once before
/// `runApp` when Hologram is hosted by something other than [HologramApp]
/// or `HologramHost` (which hold the first frame on the web for it).
///
/// {@category Material}
Future<void> warmUpHologram() => HologramProgram.warmUp();

/// Whether the first frame is held for the warm-up: on the web, where a
/// program is compiled on its first draw. Tests turn it on. Not exported.
bool hologramHoldsFirstFrame = kIsWeb;

/// The longest the first frame waits. Not exported.
Duration hologramFirstFrameHoldLimit = const Duration(seconds: 3);

bool _held = false;

/// Holds the app's first frame until the program is built, once per isolate,
/// so the browser's own loading screen covers the compile and no tap waits
/// for it. Not exported.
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
