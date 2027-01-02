import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:stint_mac_os_9/stint_mac_os_9.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'mac_os_9_ui',
  app: (launch, repository) =>
      StintMacOs9(launch: launch, repository: repository),
  loadFonts: macOs9LoadFonts,
);
