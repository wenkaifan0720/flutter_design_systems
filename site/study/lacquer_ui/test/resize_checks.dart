import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintLacquer(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintLacquer(launch: launch, repository: repository),
  );
}
