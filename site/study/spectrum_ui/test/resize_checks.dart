import 'package:stint_spectrum/stint_spectrum.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) =>
        StintSpectrum(launch: launch, repository: repository),
  );
}
