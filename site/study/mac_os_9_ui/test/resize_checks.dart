import 'package:stint_mac_os_9/stint_mac_os_9.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintMacOs9(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintMacOs9(launch: launch, repository: repository),
  );
}
