import 'package:stint_we_design/stint_we_design.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) =>
        StintWeDesign(launch: launch, repository: repository),
  );
}
