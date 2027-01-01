import 'package:stint_gloss/stint_gloss.dart';

import '../../stint_core/test/support/crew.dart';
import 'fonts.dart';

void main() => checkCrew(
  design: 'gloss_ui',
  app: (launch, repository) =>
      StintGloss(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
);
