import 'package:keycap_ui/keycap_ui.dart';
import 'package:stint_keycap/design/theme.dart' show siteStyles;
import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintKeycap(launch: launch, repository: repository),
  loadFonts: keycapLoadFonts,
  design: 'keycap_ui',
  styles: siteStyles.keys.toList(),
);
