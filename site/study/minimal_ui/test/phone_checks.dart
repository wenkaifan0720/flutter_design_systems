import 'package:stint_minimal/stint_minimal.dart';

import '../../stint_core/test/support/phone.dart';
import 'fonts.dart';

void main() {
  checkPhone(
    loadFonts: loadTestFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintMinimal(launch: launch, repository: repository),
  );
}
