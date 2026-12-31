import 'package:stint_northern_lights/stint_northern_lights.dart';

import '../../stint_core/test/support/containers.dart';

/// Northern Lights' containers are its panels. None may stand on another; a
/// field's well is a control, not a container.
void main() => checkContainers(
  look: 'Northern Lights',
  app: (launch, repository) =>
      StintNorthernLights(launch: launch, repository: repository),
  kind: (widget) => '${widget.runtimeType}' == '_Panel' ? 'panel' : null,
);
