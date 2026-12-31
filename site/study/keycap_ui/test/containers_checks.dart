import 'package:keycap_ui/keycap_parts.dart';
import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/containers.dart';

/// Keycap holds what one reads in wells let into the case. A page in another
/// reads as a box in a box, so none may lie in another.
void main() => checkContainers(
  look: 'Keycap',
  app: (launch, repository) =>
      StintKeycap(launch: launch, repository: repository),
  kind: (widget) => widget is KeycapWell && widget.page ? 'page' : null,
);
