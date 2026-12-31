import 'package:stint_gloss/stint_gloss.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintGloss(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintGloss(launch: launch, repository: repository),
  );
}
