import 'package:cyberdeck_ui/cyberdeck_ui.dart' show cyberdeckLoadFonts;
import 'package:stint_cyberdeck/stint_cyberdeck.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'cyberdeck_ui',
  app: (launch, repository) =>
      StintCyberdeck(launch: launch, repository: repository),
  loadFonts: cyberdeckLoadFonts,
);
