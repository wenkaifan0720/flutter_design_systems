import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintLedger(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintLedger(launch: launch, repository: repository),
  );
}
