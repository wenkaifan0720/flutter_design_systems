import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the Roboto that comes with Flutter, for tests that need words as wide as real ones: [roboto] is its family.
Future<void> loadRoboto() async {
  final font = File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  final loader = FontLoader(roboto)
    ..addFont(font.readAsBytes().then((b) => ByteData.sublistView(b)));
  await loader.load();
}

const roboto = 'Roboto for tests';
