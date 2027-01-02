import 'package:stint_windows_95/stint_windows_95.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintWindows95(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintWindows95(launch: launch, repository: repository),
  );
}
