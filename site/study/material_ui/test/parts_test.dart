import 'package:stint_material/stint_material.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintMaterial(launch: launch, repository: repository),
  // What Flutter's Material has no part for: its panels take no arrow keys,
  // an entry's day and times are pickers of their own, a client's projects
  // stand under its name, a tooltip names a teammate, and a project's hours
  // are a figure, not a chart.
  without: {
    Without.dayArrows,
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
