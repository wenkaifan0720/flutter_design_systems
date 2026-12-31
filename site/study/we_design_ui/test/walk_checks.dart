import 'package:stint_we_design/design/theme.dart' show siteStyles;
import 'package:stint_we_design/stint_we_design.dart';

import '../../stint_core/test/support/walk.dart';
import 'fonts.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintWeDesign(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
  design: 'we_design_ui',
  styles: siteStyles.keys.toList(),
);
