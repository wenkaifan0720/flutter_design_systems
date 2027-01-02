import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:stint_windows_95/stint_windows_95.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintWindows95(launch: launch, repository: repository),
    loadFonts: win95LoadFonts,
  );
}
