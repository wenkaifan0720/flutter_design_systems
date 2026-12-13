import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintPolariscope(launch: launch, repository: repository),
  // Its start is one button that opens a calendar over a time; study_test.dart
  // picks from it.
  without: {Without.segmentedStart},
);
