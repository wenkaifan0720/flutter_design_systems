import 'package:stint_frosted/stint_frosted.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintFrosted(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintFrosted(launch: launch, repository: repository),
  );
}
