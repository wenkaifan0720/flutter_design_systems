import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:stint_ant_design/stint_ant_design.dart';

import '../../stint_core/test/support/containers.dart';

/// Ant Design's containers are its cards. None may stand on another; what an
/// agent asks in a talk has a card of its own in its bubble, which is no
/// container of the page.
void main() => checkContainers(
  look: 'Ant Design',
  app: (launch, repository) =>
      StintAntDesign(launch: launch, repository: repository),
  kind: (widget) => widget is AntCard || widget is AntCollapse ? 'card' : null,
);
