import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintKeycap(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintKeycap(launch: launch, repository: repository),
  );
}
