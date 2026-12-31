import 'package:stint_civic/fonts.dart';
import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: loadCivicSiteFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintCivic(launch: launch, repository: repository),
  );
}
