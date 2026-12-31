import 'package:one_design_ui/one_design_ui.dart' show oneLoadFonts;
import 'package:stint_one_design/stint_one_design.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'one_design_ui',
  app: (launch, repository) =>
      StintOneDesign(launch: launch, repository: repository),
  loadFonts: oneLoadFonts,
);
