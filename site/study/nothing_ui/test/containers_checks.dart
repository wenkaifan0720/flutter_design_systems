import 'package:nothing_ui/nothing_ui.dart';
import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/containers.dart';

/// Nothing's containers are its cards and its groups of rows. None may stand
/// on another.
void main() => checkContainers(
  look: 'Nothing',
  app: (launch, repository) =>
      StintNothing(launch: launch, repository: repository),
  kind: (widget) => switch (widget) {
    NothingCard() => 'card',
    NothingListGroup() => 'group',
    _ => null,
  },
);
