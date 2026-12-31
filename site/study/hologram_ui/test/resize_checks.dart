import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintHologram(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintHologram(launch: launch, repository: repository),
  );
}
