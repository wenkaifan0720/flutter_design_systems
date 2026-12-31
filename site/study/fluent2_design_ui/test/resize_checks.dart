import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintFluent2Design(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintFluent2Design(launch: launch, repository: repository),
  );
}
