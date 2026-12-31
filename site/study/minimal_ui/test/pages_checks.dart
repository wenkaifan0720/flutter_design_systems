import 'package:stint_minimal/fonts.dart';
import 'package:stint_minimal/stint_minimal.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'minimal_ui',
  app: (launch, repository) =>
      StintMinimal(launch: launch, repository: repository),
  loadFonts: loadMinimalSiteFonts,
);
