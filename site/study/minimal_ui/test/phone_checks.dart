import 'package:stint_minimal/fonts.dart';
import 'package:stint_minimal/stint_minimal.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: loadMinimalSiteFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintMinimal(launch: launch, repository: repository),
  );
}
