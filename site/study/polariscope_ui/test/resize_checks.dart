import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintPolariscope(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintPolariscope(launch: launch, repository: repository),
  );
}
