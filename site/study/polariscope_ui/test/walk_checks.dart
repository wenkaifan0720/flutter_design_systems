import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_polariscope/design/theme.dart' show siteStyles;
import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintPolariscope(launch: launch, repository: repository),
  loadFonts: polariscopeLoadFonts,
  design: 'polariscope_ui',
  styles: siteStyles.keys.toList(),
);
