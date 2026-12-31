import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:stint_hyper_design/stint_hyper_design.dart';

import '../../stint_core/test/support/containers.dart';

/// Hyper's containers are its cards. None may stand on another; a field is a
/// control, not a container.
void main() => checkContainers(
  look: 'Hyper',
  app: (launch, repository) =>
      StintHyperDesign(launch: launch, repository: repository),
  kind: (widget) =>
      widget is HyperCard || widget is HyperListGroup ? 'card' : null,
);
