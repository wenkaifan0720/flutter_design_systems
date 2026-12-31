import 'package:stint_northern_lights/stint_northern_lights.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintNorthernLights(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintNorthernLights(launch: launch, repository: repository),
  );
}
