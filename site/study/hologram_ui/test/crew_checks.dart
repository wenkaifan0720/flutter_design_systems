import 'package:hologram_ui/hologram_ui.dart';
import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'hologram_ui',
  app: (launch, repository) =>
      StintHologram(launch: launch, repository: repository),
  loadFonts: hologramLoadFonts,
);
