import 'package:appliance_ui/appliance_ui.dart' show applianceLoadFonts;
import 'package:stint_appliance/design/theme.dart' show siteStyles;
import 'package:stint_appliance/stint_appliance.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintAppliance(launch: launch, repository: repository),
  loadFonts: applianceLoadFonts,
  design: 'appliance_ui',
  styles: siteStyles.keys.toList(),
);
