import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import '../../stint_core/test/support/today_alignment.dart';

// The shared Today check, in its stacked composition: the timer's card above the week's two figures at every width, the hours tile
// carrying the week's line. Read in the faces the app draws in, Roboto and Noto Sans Arabic, and its icons.
void main() {
  checkTodayAlignment(
    hero: TodayHero.stacked,
    hasTimerLamp: true,
    loadFonts: () => rawLoadFonts({
      'Roboto': [
        for (final face in const ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/Roboto-$face.ttf',
      ],
      'NotoSansArabic': [
        for (final weight in const [400, 700]) 'assets/fonts/NotoSansArabic-$weight.ttf',
      ],
      'packages/cupertino_icons/CupertinoIcons': ['packages/cupertino_icons/assets/CupertinoIcons.ttf'],
    }),
    app: (launch, repository) => StintLiquidGlassDesign(launch: launch, repository: repository),
  );
}
