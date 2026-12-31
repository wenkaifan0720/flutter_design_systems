import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/containers.dart';

/// Brutalism's containers are the cells of its sheet, and what is pasted on
/// one: a talk's cards. A frame in a frame reads as a mistake, so none may
/// stand in another.
void main() => checkContainers(
  look: 'Brutalism',
  app: (launch, repository) =>
      StintBrutal(launch: launch, repository: repository),
  kind: (widget) => switch ('${widget.runtimeType}') {
    '_Cell' => 'cell',
    '_Pasted' => 'card',
    _ => null,
  },
);
