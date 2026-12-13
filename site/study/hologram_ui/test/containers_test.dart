import 'package:hologram_ui/hologram_ui.dart';
import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/containers.dart';

/// Hologram stands its containers as planes of light: a card (the timer's
/// readout, a chart) or a group of rows. A plane is never projected on
/// another; a field's or a chart's own box is a control, not a container.
void main() => checkContainers(
  look: 'Hologram',
  app: (launch, repository) =>
      StintHologram(launch: launch, repository: repository),
  kind: (widget) => switch (widget) {
    HologramSurface(kind: HologramSurfaceKind.plane) => 'plane',
    _ => null,
  },
);
