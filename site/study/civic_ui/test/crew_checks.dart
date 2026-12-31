import 'package:stint_civic/fonts.dart';
import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'civic_ui',
  app: (launch, repository) =>
      StintCivic(launch: launch, repository: repository),
  loadFonts: loadCivicSiteFonts,
);
