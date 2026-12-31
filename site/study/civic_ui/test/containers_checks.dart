import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/containers.dart';

/// Civic's containers are its white cards. A card in a card reads as a mistake,
/// so none may stand in another.
void main() => checkContainers(
  look: 'Civic',
  app: (launch, repository) =>
      StintCivic(launch: launch, repository: repository),
  kind: (widget) => '${widget.runtimeType}' == '_Card' ? 'card' : null,
);
