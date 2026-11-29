import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/containers.dart';

/// Lacquer sets its containers on the lacquer: a card (the timer's
/// readout, a reading) or a list group round a group of rows. One is never
/// set on another; a field's or a chart's own box is a control, not a
/// container.
void main() => checkContainers(
  look: 'Lacquer',
  app: (launch, repository) =>
      StintLacquer(launch: launch, repository: repository),
  kind: (widget) => switch (widget) {
    LacquerCard() => 'card',
    LacquerListGroup() => 'frame',
    _ => null,
  },
);
