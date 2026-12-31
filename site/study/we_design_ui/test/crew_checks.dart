import 'package:stint_we_design/stint_we_design.dart';

import '../../stint_core/test/support/crew.dart';
import 'fonts.dart';

void main() => checkCrew(
  design: 'we_design_ui',
  app: (launch, repository) =>
      StintWeDesign(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
);
