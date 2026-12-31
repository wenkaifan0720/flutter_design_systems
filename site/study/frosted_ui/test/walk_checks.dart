import 'package:frosted_ui/frosted_ui.dart' show frostedLoadFonts;
import 'package:stint_frosted/design/theme.dart' show siteStyles;
import 'package:stint_frosted/stint_frosted.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintFrosted(launch: launch, repository: repository),
  loadFonts: frostedLoadFonts,
  design: 'frosted_ui',
  styles: siteStyles.keys.toList(),
);
