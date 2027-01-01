// Stint to photograph on Windows and Linux: PROOF is the link's options.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:stint_core/stint_core.dart';

import 'stint_liquid_glass_design.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final out = Platform.environment['PROOF_LOG'],
      asked = Platform.environment['PROOF'] ?? 'page=today';
  void say(String what) {
    if (out != null)
      File(out).writeAsStringSync(
        'stint $asked: $what\n',
        mode: FileMode.append,
        flush: true,
      );
  }

  FlutterError.onError = (details) =>
      say('ERROR ${details.exceptionAsString()}');
  say('Impeller ${ui.ImageFilter.isShaderFilterSupported}');
  runApp(
    await openStintLiquidGlassDesign(
      StintLaunch.fromUri(Uri.parse('https://stint.test/?$asked')),
    ),
  );
  await Future<void>.delayed(const Duration(seconds: 6));
  say('READY');
}
