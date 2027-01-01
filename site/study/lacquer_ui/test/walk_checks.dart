import 'package:stint_lacquer/design/theme.dart' show siteStyles;
import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/walk.dart';
import 'fonts.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintLacquer(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
  design: 'lacquer_ui',
  styles: siteStyles.keys.toList(),
);
