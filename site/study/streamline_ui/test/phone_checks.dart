import 'package:streamline_ui/streamline_ui.dart' show streamlineLoadFonts;
import 'package:stint_streamline/stint_streamline.dart';

import '../../stint_core/test/support/phone.dart';

void main() => checkPhone(
  talk: 'chat',
  keepsChanges: true,
  app: (launch, repository) =>
      StintStreamline(launch: launch, repository: repository),
  loadFonts: streamlineLoadFonts,
);
