import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_retro_desktop/design/theme.dart' show siteStyles;
import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintRetroDesktop(launch: launch, repository: repository),
  loadFonts: retroDesktopLoadFonts,
  design: 'retro_desktop_ui',
  styles: siteStyles.keys.toList(),
);
