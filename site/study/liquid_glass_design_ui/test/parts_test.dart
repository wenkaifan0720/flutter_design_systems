import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) => StintLiquidGlassDesign(launch: launch, repository: repository),
  // Two checks find a part by ui_core's type: the target's gauge (RawGauge) and an entry's start (RawDateTimeField). GlassGauge and
  // GlassDatePicker are the look's own, so study_test.dart runs those two checks against them.
  // The edition presents as an iPhone and iPad app, where a pointer resting on a teammate's avatar shows no card: the Team tab has their facts.
  // A task's bar on a wide window holds its two views, and Back alone leads away from it.
  // A task's row has no menu key: a swipe and a long press hold its commands.
  without: {Without.gauge, Without.segmentedStart, Without.hoverCard, Without.breadcrumb, Without.rowMenu},
  // Task details open in the list's place on a wide window, as an iPad pushes them.
  detailReplacesList: true,
);
