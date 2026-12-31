import 'package:stint_civic/design/theme.dart' show siteStyles;
import 'package:stint_civic/fonts.dart';
import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintCivic(launch: launch, repository: repository),
  loadFonts: loadCivicSiteFonts,
  design: 'civic_ui',
  styles: siteStyles.keys.toList(),
);
