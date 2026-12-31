import 'package:stint_material/stint_material.dart';

import '../../stint_core/test/support/walk.dart';
import 'fonts.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintMaterial(launch: launch, repository: repository),
  loadFonts: loadRoboto,
  design: 'material_ui',
);
