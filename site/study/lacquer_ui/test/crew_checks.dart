import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/crew.dart';
import 'fonts.dart';

void main() => checkCrew(
  design: 'lacquer_ui',
  app: (launch, repository) =>
      StintLacquer(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
);
