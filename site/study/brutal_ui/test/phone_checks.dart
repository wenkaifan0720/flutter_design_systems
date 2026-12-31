import 'package:brutal_ui/brutal_ui.dart' show brutalLoadFonts;
import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: brutalLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintBrutal(launch: launch, repository: repository),
  );
}
