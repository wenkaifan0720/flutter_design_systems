@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'first_use.dart';
import 'scene.dart';

// A tab chosen in an app that has just been started. What is in first_page_test brings its shader too, so it is alone in its file.
void main() {
  SceneBinding.instance;
  sameOnFirstUse('tab', GlassProgram.lens);
}
