import 'package:carbon_ui/carbon_ui.dart';
import 'package:stint_carbon/stint_carbon.dart';

import '../../stint_core/test/support/containers.dart';

/// Carbon sets its containers on the carbon: a card (the timer's
/// readout, a reading) or a list group round a group of rows. One is never
/// set on another; a field's or a chart's own box is a control, not a
/// container.
void main() => checkContainers(
  look: 'Carbon',
  app: (launch, repository) =>
      StintCarbon(launch: launch, repository: repository),
  kind: (widget) => switch (widget) {
    CarbonCard() => 'card',
    CarbonListGroup() => 'frame',
    _ => null,
  },
);
