import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:stint_windows_95/design/theme.dart' show siteStyles;
import 'package:stint_windows_95/stint_windows_95.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintWindows95(launch: launch, repository: repository),
  loadFonts: win95LoadFonts,
  design: 'windows_95_ui',
  styles: siteStyles.keys.toList(),
);
