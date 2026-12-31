import 'package:carbon_ui/carbon_ui.dart' show carbonLoadFonts;
import 'package:stint_carbon/design/theme.dart' show siteStyles;
import 'package:stint_carbon/stint_carbon.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintCarbon(launch: launch, repository: repository),
  loadFonts: carbonLoadFonts,
  design: 'carbon_ui',
  styles: siteStyles.keys.toList(),
);
