import 'package:hologram_ui/hologram_ui.dart';
import 'package:stint_hologram/design/theme.dart' show siteStyles;
import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintHologram(launch: launch, repository: repository),
  loadFonts: hologramLoadFonts,
  design: 'hologram_ui',
  styles: siteStyles.keys.toList(),
);
