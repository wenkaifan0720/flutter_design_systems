import 'package:stint_minimal/design/theme.dart' show siteStyles;
import 'package:stint_minimal/fonts.dart';
import 'package:stint_minimal/stint_minimal.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintMinimal(launch: launch, repository: repository),
  loadFonts: loadMinimalSiteFonts,
  design: 'minimal_ui',
  styles: siteStyles.keys.toList(),
);
