import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:stint_northern_lights/design/theme.dart' show siteStyles;
import 'package:stint_northern_lights/stint_northern_lights.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintNorthernLights(launch: launch, repository: repository),
  loadFonts: auroraLoadFonts,
  design: 'northern_lights_ui',
  styles: siteStyles.keys.toList(),
);
