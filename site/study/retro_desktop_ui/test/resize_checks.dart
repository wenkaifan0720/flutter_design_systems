import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintRetroDesktop(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintRetroDesktop(launch: launch, repository: repository),
  );
}
