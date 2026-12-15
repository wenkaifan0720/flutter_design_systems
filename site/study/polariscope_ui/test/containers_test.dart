import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/containers.dart';

/// Polariscope's containers are its plates: a group of rows, a reading, a
/// chart, a task in the list. None may stand on another; a field's window
/// is a control, not a container.
void main() => checkContainers(
  look: 'Polariscope',
  app: (launch, repository) =>
      StintPolariscope(launch: launch, repository: repository),
  kind: (widget) => widget is PolariscopeCard ? 'plate' : null,
  padding: (widget) => widget is PolariscopeCard
      ? widget.padding.resolve(TextDirection.ltr)
      : null,
);
