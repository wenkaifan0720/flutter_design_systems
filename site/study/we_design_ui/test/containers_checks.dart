import 'package:stint_we_design/stint_we_design.dart';
import 'package:we_design_ui/we_design_ui.dart';

import '../../stint_core/test/support/containers.dart';

/// WeUI's containers are its white blocks: a group of rows and a card. None may
/// stand on another.
void main() => checkContainers(
  look: 'WeUI',
  app: (launch, repository) =>
      StintWeDesign(launch: launch, repository: repository),
  kind: (widget) => widget is WeCard || widget is WeListGroup ? 'block' : null,
);
