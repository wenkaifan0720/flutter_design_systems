import 'package:keycap_ui/keycap_ui.dart' show keycapLoadFonts;
import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: keycapLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintKeycap(launch: launch, repository: repository),
  );
}
