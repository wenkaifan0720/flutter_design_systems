import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_neumorphism/design/theme.dart' show siteStyles;
import 'package:stint_neumorphism/stint_neumorphism.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintNeumorphism(launch: launch, repository: repository),
  loadFonts: neumorphicLoadFonts,
  design: 'neumorphism_ui',
  styles: siteStyles.keys.toList(),
);
