import 'package:sketch_ui/sketch_ui.dart';
import 'package:stint_sketch/design/theme.dart' show siteStyles;
import 'package:stint_sketch/stint_sketch.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintSketch(launch: launch, repository: repository),
  loadFonts: sketchLoadFonts,
  design: 'sketch_ui',
  styles: siteStyles.keys.toList(),
);
