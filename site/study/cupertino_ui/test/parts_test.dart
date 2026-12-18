import 'package:stint_cupertino/stint_cupertino.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintCupertino(launch: launch, repository: repository),
  // What Flutter's Cupertino has no part for: a day's entries stand in a
  // section of their own, and an entry's start is on a wheel.
  without: {
    Without.dayFolds,
    Without.gauge,
    Without.segmentedStart,
    Without.toolbar,
    Without.report,
    Without.tour,
    Without.todayParts,
  },
);
