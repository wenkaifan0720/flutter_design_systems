import 'package:clay_ui/clay_ui.dart' show clayLoadFonts;
import 'package:stint_clay/stint_clay.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: clayLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintClay(launch: launch, repository: repository),
  );
}
