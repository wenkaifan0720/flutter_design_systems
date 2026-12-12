import 'package:stint_material_expressive/stint_material_expressive.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintMaterialExpressive(launch: launch, repository: repository),
);
