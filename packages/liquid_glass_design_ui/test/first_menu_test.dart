@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'first_use.dart';
import 'scene.dart';

// In a file of its own, as a menu needs more than one shader: the tests of a file share them.
void main() {
  SceneBinding.instance;
  sameOnFirstUse('menu', GlassProgram.words);
}
