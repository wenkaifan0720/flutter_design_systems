import 'package:hologram_ui/hologram_ui.dart' show hologramLoadFonts;
import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: hologramLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintHologram(launch: launch, repository: repository),
  );
}
