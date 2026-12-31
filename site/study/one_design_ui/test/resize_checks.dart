import 'package:stint_one_design/stint_one_design.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) =>
        StintOneDesign(launch: launch, repository: repository),
  );
}
