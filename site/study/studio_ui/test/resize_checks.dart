import 'package:stint_studio/stint_studio.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintStudio(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintStudio(launch: launch, repository: repository),
  );
}
