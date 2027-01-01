// Polariscope's shader drawn once, or its gallery, on Windows. PROOF names which, PROOF_LOG the file it writes to.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'main.dart' show Gallery;

final _clock = Stopwatch()..start();
void say(String what) {
  if (Platform.environment['PROOF_LOG'] case final to?) {
    File(to).writeAsStringSync(
      '${_clock.elapsedMilliseconds} ${Platform.environment['PROOF']}: $what\n',
      mode: FileMode.append,
      flush: true,
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) =>
      say('ERROR ${details.exceptionAsString()}');
  say(
    'platform $defaultTargetPlatform, Impeller ${ui.ImageFilter.isShaderFilterSupported}',
  );
  WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
    (_) => say('first frame drawn'),
  );
  if (Platform.environment['PROOF'] != 'shader') return runApp(const Gallery());
  runApp(const ColoredBox(color: Color(0xFF204060)));
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  final dot = ui.PictureRecorder();
  ui.Canvas(dot).drawPaint(ui.Paint());
  final image = await dot.endRecording().toImage(64, 64);
  final shader = (await ui.FragmentProgram.fromAsset(
    'packages/polariscope_ui/shaders/polariscope.frag',
  )).fragmentShader()..setImageSampler(0, image);
  final clock = Stopwatch()..start(), rec = ui.PictureRecorder();
  ui.Canvas(
    rec,
  ).drawRect(const ui.Rect.fromLTWH(0, 0, 64, 64), ui.Paint()..shader = shader);
  await (await rec.endRecording().toImage(64, 64)).toByteData();
  say('DREW polariscope.frag: ${clock.elapsedMilliseconds} ms');
  say('READY');
}
