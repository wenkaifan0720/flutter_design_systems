import 'package:stint_streamline/stint_streamline.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) =>
        StintStreamline(launch: launch, repository: repository),
  );
}
