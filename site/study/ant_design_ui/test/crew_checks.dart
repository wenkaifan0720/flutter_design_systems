import 'package:stint_ant_design/stint_ant_design.dart';

import '../../stint_core/test/support/crew.dart';
import 'fonts.dart';

void main() => checkCrew(
  design: 'ant_design_ui',
  app: (launch, repository) =>
      StintAntDesign(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
);
