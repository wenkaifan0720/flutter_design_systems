import 'package:polariscope_ui/polariscope_ui.dart' show polariscopeLoadFonts;
import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: polariscopeLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintPolariscope(launch: launch, repository: repository),
  );
}
