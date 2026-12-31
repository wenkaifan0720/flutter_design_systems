import 'package:cyberdeck_ui/cyberdeck_ui.dart' show cyberdeckLoadFonts;
import 'package:stint_cyberdeck/design/theme.dart' show siteStyles;
import 'package:stint_cyberdeck/stint_cyberdeck.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintCyberdeck(launch: launch, repository: repository),
  loadFonts: cyberdeckLoadFonts,
  design: 'cyberdeck_ui',
  styles: siteStyles.keys.toList(),
);
