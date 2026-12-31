import 'package:one_design_ui/one_design_ui.dart';
import 'package:stint_one_design/stint_one_design.dart';

import '../../stint_core/test/support/containers.dart';

/// One UI's containers are its cards. None may stand on another; a field is a
/// control, not a container.
void main() => checkContainers(
  look: 'One UI',
  app: (launch, repository) =>
      StintOneDesign(launch: launch, repository: repository),
  kind: (widget) => widget is OneCard || widget is OneListGroup ? 'card' : null,
);
