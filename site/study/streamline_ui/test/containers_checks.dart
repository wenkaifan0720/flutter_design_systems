import 'package:streamline_ui/streamline_ui.dart';
import 'package:stint_streamline/stint_streamline.dart';

import '../../stint_core/test/support/containers.dart';

/// Streamline's containers are its enamel plates: a card (the speedometer, a
/// signal, a reading) or the plate under a group of rows. A plate is never set
/// on another; a field's window and the dial are instruments, not containers.
void main() => checkContainers(
  look: 'Streamline',
  app: (launch, repository) =>
      StintStreamline(launch: launch, repository: repository),
  kind: (widget) => switch (widget) {
    StreamlineCard() => 'plate',
    StreamlineListGroup() => 'group',
    _ => null,
  },
);
