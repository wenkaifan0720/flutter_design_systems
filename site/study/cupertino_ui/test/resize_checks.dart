import 'package:stint_cupertino/stint_cupertino.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintCupertino(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintCupertino(launch: launch, repository: repository),
  );
}
