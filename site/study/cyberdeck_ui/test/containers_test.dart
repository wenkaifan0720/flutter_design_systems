import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:stint_cyberdeck/stint_cyberdeck.dart';

import '../../stint_core/test/support/containers.dart';

/// Cyberdeck frames its containers as cut plates on the grid: a card (the
/// timer's readout, a reading) or a data frame round a group of rows. A
/// plate is never set on another; a field's or a chart's own box is a
/// control, not a container.
void main() => checkContainers(
  look: 'Cyberdeck',
  app: (launch, repository) =>
      StintCyberdeck(launch: launch, repository: repository),
  kind: (widget) => switch (widget) {
    CyberdeckCard() => 'card',
    CyberdeckDataFrame() => 'frame',
    _ => null,
  },
);
