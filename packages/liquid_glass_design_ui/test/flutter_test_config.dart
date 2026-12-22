import 'dart:async';

import 'package:liquid_glass_design_ui/src/programs.dart';

/// In the tests of this package its shaders have another path than in an app.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GlassPrograms.folder = 'shaders';
  await testMain();
}
