import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:stint_material_expressive/design/theme.dart' show siteStyles;
import 'package:stint_material_expressive/stint_material_expressive.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintMaterialExpressive(launch: launch, repository: repository),
  loadFonts: expressiveLoadFonts,
  design: 'material_expressive_ui',
  styles: siteStyles.keys.toList(),
);
