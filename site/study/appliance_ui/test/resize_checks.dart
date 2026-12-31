import 'package:stint_appliance/stint_appliance.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintAppliance(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintAppliance(launch: launch, repository: repository),
  );
}
