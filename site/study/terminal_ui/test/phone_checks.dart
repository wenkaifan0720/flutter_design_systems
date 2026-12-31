import 'package:flutter_test/flutter_test.dart';
import 'package:stint_terminal/stint_terminal.dart';
import 'package:terminal_ui/terminal_ui.dart' show termLoadFonts;
import 'package:terminal_ui/terminal_ui.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  setUpAll(termLoadFonts);
  checkPhone(
    loadFonts: termLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintTerminal(launch: launch, repository: repository),
  );
}
