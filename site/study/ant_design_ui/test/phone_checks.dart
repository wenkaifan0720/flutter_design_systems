import 'package:stint_ant_design/stint_ant_design.dart';

import '../../stint_core/test/support/phone.dart';
import 'fonts.dart';

void main() {
  checkPhone(
    loadFonts: loadTestFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintAntDesign(launch: launch, repository: repository),
  );
}
