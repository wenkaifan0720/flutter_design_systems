import 'package:stint_carbon/stint_carbon.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) => StintCarbon(launch: launch, repository: repository),
  );
}
