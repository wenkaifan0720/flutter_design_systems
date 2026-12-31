import 'package:stint_hyper_design/stint_hyper_design.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) =>
        StintHyperDesign(launch: launch, repository: repository),
  );
}
