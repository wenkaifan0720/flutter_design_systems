import 'package:stint_gloss/design/theme.dart' show siteStyles;
import 'package:stint_gloss/stint_gloss.dart';

import '../../stint_core/test/support/walk.dart';
import 'fonts.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintGloss(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
  design: 'gloss_ui',
  styles: siteStyles.keys.toList(),
);
