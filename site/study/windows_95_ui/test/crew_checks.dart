import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:stint_windows_95/stint_windows_95.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'windows_95_ui',
  app: (launch, repository) =>
      StintWindows95(launch: launch, repository: repository),
  loadFonts: win95LoadFonts,
);
