import 'package:stint_material/stint_material.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintMaterial(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintMaterial(launch: launch, repository: repository),
  );
}
