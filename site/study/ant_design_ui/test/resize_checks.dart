import 'package:stint_ant_design/stint_ant_design.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) =>
        StintAntDesign(launch: launch, repository: repository),
  );
}
