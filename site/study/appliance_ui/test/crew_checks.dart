import 'package:appliance_ui/appliance_ui.dart' show applianceLoadFonts;
import 'package:stint_appliance/stint_appliance.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'appliance_ui',
  app: (launch, repository) =>
      StintAppliance(launch: launch, repository: repository),
  loadFonts: applianceLoadFonts,
);
