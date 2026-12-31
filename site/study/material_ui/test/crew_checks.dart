import 'package:stint_material/stint_material.dart';

import '../../stint_core/test/support/crew.dart';
import 'fonts.dart';

void main() => checkCrew(
  design: 'material_ui',
  app: (launch, repository) =>
      StintMaterial(launch: launch, repository: repository),
  loadFonts: loadRoboto,
);
