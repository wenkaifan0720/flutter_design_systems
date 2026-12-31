import 'package:clay_ui/clay_ui.dart';
import 'package:stint_clay/stint_clay.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'clay_ui',
  app: (launch, repository) =>
      StintClay(launch: launch, repository: repository),
  loadFonts: clayLoadFonts,
);
