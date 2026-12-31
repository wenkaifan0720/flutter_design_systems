import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/containers.dart';

/// Hologram's containers are its panes. None may stand on another; a
/// field's well is a control, not a container.
void main() => checkContainers(
  look: 'Hologram',
  app: (launch, repository) =>
      StintHologram(launch: launch, repository: repository),
  kind: (widget) => '${widget.runtimeType}' == '_Pane' ? 'panel' : null,
);
