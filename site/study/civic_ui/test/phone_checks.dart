import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/phone.dart';
import 'fonts.dart';

void main() {
  checkPhone(
    loadFonts: loadTestFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintCivic(launch: launch, repository: repository),
  );
}
