import 'package:stint_studio/design/theme.dart' show siteStyles;
import 'package:stint_studio/stint_studio.dart';
import 'package:studio_ui/studio_ui.dart' show studioLoadFonts;

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintStudio(launch: launch, repository: repository),
  loadFonts: studioLoadFonts,
  design: 'studio_ui',
  styles: siteStyles.keys.toList(),
);
