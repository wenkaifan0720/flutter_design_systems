import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintBrutal(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintBrutal(launch: launch, repository: repository),
  );
}
