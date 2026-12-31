import 'package:nothing_ui/nothing_ui.dart' show nothingLoadFonts;
import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'nothing_ui',
  app: (launch, repository) =>
      StintNothing(launch: launch, repository: repository),
  loadFonts: nothingLoadFonts,
);
