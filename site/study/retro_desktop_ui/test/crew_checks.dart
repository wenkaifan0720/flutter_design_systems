import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'retro_desktop_ui',
  app: (launch, repository) =>
      StintRetroDesktop(launch: launch, repository: repository),
  loadFonts: retroDesktopLoadFonts,
);
