import 'package:stint_streamline/design/theme.dart' show siteStyles;
import 'package:stint_streamline/stint_streamline.dart';
import 'package:streamline_ui/streamline_ui.dart' show streamlineLoadFonts;

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintStreamline(launch: launch, repository: repository),
  loadFonts: streamlineLoadFonts,
  design: 'streamline_ui',
  styles: siteStyles.keys.toList(),
);
