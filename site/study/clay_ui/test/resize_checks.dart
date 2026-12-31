import 'package:stint_clay/stint_clay.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintClay(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintClay(launch: launch, repository: repository),
  );
}
