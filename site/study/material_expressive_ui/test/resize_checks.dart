import 'package:stint_material_expressive/stint_material_expressive.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintMaterialExpressive(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintMaterialExpressive(launch: launch, repository: repository),
  );
}
