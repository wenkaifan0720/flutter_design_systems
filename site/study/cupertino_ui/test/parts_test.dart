import 'package:stint_cupertino/stint_cupertino.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintCupertino(launch: launch, repository: repository),
  // What Flutter's Cupertino has no part for: a day's entries stand in a
  // section of their own, an entry's start is on a wheel, a client's
  // projects stand in a section of their own, no tooltip names a teammate,
  // and a project's hours are a figure, not a chart.
  without: {
    Without.dayFolds,
    Without.gauge,
    Without.segmentedStart,
    Without.toolbar,
    Without.report,
    Without.tour,
    Without.todayParts,
    Without.tree,
    Without.hoverCard,
    Without.chart,
  },
);
