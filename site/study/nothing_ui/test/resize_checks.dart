import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) =>
        StintNothing(launch: launch, repository: repository),
  );
}
