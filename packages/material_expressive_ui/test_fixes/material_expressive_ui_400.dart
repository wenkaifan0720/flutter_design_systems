// Each name 4.0.0 renamed, used once; dart fix renames it
// (material_expressive_ui_400.dart.expect).
import 'package:material_expressive_ui/material_expressive_ui.dart';

Widget group() => ExpressiveAvatarGroup(faces: const [ExpressiveFace('Ada')]);

Widget media(Widget child) => ExpressiveMediaGround(child: child);

Widget splash() => const ExpressiveSplashScreenMark(
  ground: ExpressiveSplashScreenGround.primary,
);

Color splashColor(ExpressiveSplashScreenMark mark, ExpressiveThemeData theme) =>
    mark.groundColor(theme);

Size target(BuildContext context) =>
    ExpressiveMinimumInteractiveSize.floorAt(context);

double width(ExpressiveDensity density) => density.width(40, floor: 24);
