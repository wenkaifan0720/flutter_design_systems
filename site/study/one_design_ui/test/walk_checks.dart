import 'package:one_design_ui/one_design_ui.dart' show oneLoadFonts;
import 'package:stint_one_design/design/theme.dart' show siteStyles;
import 'package:stint_one_design/stint_one_design.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintOneDesign(launch: launch, repository: repository),
  loadFonts: oneLoadFonts,
  design: 'one_design_ui',
  styles: siteStyles.keys.toList(),
);
