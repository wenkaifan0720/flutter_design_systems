import 'package:hyper_design_ui/hyper_design_ui.dart' show hyperLoadFonts;
import 'package:stint_hyper_design/design/theme.dart' show siteStyles;
import 'package:stint_hyper_design/stint_hyper_design.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintHyperDesign(launch: launch, repository: repository),
  loadFonts: hyperLoadFonts,
  design: 'hyper_design_ui',
  styles: siteStyles.keys.toList(),
);
