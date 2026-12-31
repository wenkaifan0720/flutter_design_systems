import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintCivic(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintCivic(launch: launch, repository: repository),
  );
}
