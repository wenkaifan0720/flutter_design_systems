import 'package:stint_fluent2_design/design/theme.dart' show siteStyles;
import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintFluent2Design(launch: launch, repository: repository),
  loadFonts: loadStintFluent2Fonts,
  design: 'fluent2_design_ui',
  styles: siteStyles.keys.toList(),
);
