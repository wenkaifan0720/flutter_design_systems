import 'package:stint_cyberdeck/stint_cyberdeck.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) =>
        StintCyberdeck(launch: launch, repository: repository),
  );
}
