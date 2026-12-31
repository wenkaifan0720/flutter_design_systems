import 'package:stint_we_design/stint_we_design.dart';

import '../../stint_core/test/support/phone.dart';
import 'fonts.dart';

void main() {
  checkPhone(
    loadFonts: loadTestFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintWeDesign(launch: launch, repository: repository),
  );
}
