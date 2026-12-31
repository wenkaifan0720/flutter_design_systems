import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'polariscope_ui',
  app: (launch, repository) =>
      StintPolariscope(launch: launch, repository: repository),
  loadFonts: polariscopeLoadFonts,
);
