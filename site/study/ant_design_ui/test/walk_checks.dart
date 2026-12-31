import 'package:stint_ant_design/design/theme.dart' show siteStyles;
import 'package:stint_ant_design/stint_ant_design.dart';

import '../../stint_core/test/support/walk.dart';
import 'fonts.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintAntDesign(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
  design: 'ant_design_ui',
  styles: siteStyles.keys.toList(),
);
