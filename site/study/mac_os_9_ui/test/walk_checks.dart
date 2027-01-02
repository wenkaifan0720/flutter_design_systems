import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:stint_mac_os_9/design/theme.dart' show siteStyles;
import 'package:stint_mac_os_9/stint_mac_os_9.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintMacOs9(launch: launch, repository: repository),
  loadFonts: macOs9LoadFonts,
  design: 'mac_os_9_ui',
  styles: siteStyles.keys.toList(),
);
