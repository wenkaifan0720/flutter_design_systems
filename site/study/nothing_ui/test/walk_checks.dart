import 'package:nothing_ui/nothing_ui.dart' show nothingLoadFonts;
import 'package:stint_nothing/design/theme.dart' show siteStyles;
import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintNothing(launch: launch, repository: repository),
  loadFonts: nothingLoadFonts,
  design: 'nothing_ui',
  styles: siteStyles.keys.toList(),
);
