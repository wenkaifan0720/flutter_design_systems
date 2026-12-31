import 'package:stint_minimal/stint_minimal.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintMinimal(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintMinimal(launch: launch, repository: repository),
  );
}
