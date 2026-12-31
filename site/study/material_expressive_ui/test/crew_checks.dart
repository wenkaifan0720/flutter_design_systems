import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:stint_material_expressive/stint_material_expressive.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'material_expressive_ui',
  app: (launch, repository) =>
      StintMaterialExpressive(launch: launch, repository: repository),
  loadFonts: expressiveLoadFonts,
);
