import 'package:material_expressive_ui/material_expressive_ui.dart'
    show expressiveLoadFonts;
import 'package:stint_material_expressive/stint_material_expressive.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  loadFonts: expressiveLoadFonts,
  app: (launch, repository) =>
      StintMaterialExpressive(launch: launch, repository: repository),
  // Material Expressive has no tree nor hover card: its projects stand in a
  // list section under each client, and a teammate's avatar names them in a
  // tooltip, the Team tab saying the rest.
  without: {Without.tree, Without.hoverCard},
);
