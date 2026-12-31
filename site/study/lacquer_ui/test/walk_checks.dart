import 'package:stint_lacquer/design/theme.dart' show siteStyles;
import 'package:stint_lacquer/fonts.dart';
import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintLacquer(launch: launch, repository: repository),
  loadFonts: loadLacquerSiteFonts,
  design: 'lacquer_ui',
  styles: siteStyles.keys.toList(),
);
