import 'package:stint_minimal/stint_minimal.dart';

import '../../stint_core/test/support/pages.dart';
import 'fonts.dart';

void main() => checkPages(
  design: 'minimal_ui',
  app: (launch, repository) =>
      StintMinimal(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
);
