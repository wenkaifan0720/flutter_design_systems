import 'package:clay_ui/clay_ui.dart';
import 'package:stint_clay/design/theme.dart' show siteStyles;
import 'package:stint_clay/stint_clay.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintClay(launch: launch, repository: repository),
  loadFonts: clayLoadFonts,
  design: 'clay_ui',
  styles: siteStyles.keys.toList(),
);
