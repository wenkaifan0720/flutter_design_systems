import 'package:stint_civic/design/theme.dart' show siteStyles;
import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/walk.dart';
import 'fonts.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintCivic(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
  design: 'civic_ui',
  styles: siteStyles.keys.toList(),
);
