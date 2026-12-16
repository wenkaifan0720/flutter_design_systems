import 'package:streamline_ui/streamline_ui.dart';
import 'package:stint_streamline/stint_streamline.dart';

import '../../stint_core/test/support/containers.dart';

/// Streamline's containers are its plates: a group of rows, a reading, a
/// chart, a task in the list. None may stand on another; a field's window
/// is a control, not a container.
void main() => checkContainers(
  look: 'Streamline',
  app: (launch, repository) =>
      StintStreamline(launch: launch, repository: repository),
  kind: (widget) => widget is StreamlineCard ? 'plate' : null,
  padding: (widget) => widget is StreamlineCard
      ? widget.padding.resolve(TextDirection.ltr)
      : null,
);
