import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_neumorphism/stint_neumorphism.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'neumorphism_ui',
  app: (launch, repository) =>
      StintNeumorphism(launch: launch, repository: repository),
  loadFonts: neumorphicLoadFonts,
);
