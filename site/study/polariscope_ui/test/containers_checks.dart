import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/containers.dart';

/// Polariscope's containers are its pieces of plastic. None may lie on another.
void main() => checkContainers(
  look: 'Polariscope',
  app: (launch, repository) =>
      StintPolariscope(launch: launch, repository: repository),
  kind: (widget) => '${widget.runtimeType}' == '_Piece' ? 'piece' : null,
);
