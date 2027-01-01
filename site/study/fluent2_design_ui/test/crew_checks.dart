import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/crew.dart';
import 'fonts.dart';

void main() => checkCrew(
  design: 'fluent2_design_ui',
  app: (launch, repository) =>
      StintFluent2Design(launch: launch, repository: repository),
  loadFonts: loadFonts,
);
