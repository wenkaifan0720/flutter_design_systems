import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:stint_mac_os_9/stint_mac_os_9.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintMacOs9(launch: launch, repository: repository),
    loadFonts: macOs9LoadFonts,
  );
}
