// Callers of what 2.0.0 changes, as written before: `dart fix --compare-to-golden test_fixes` checks that
// fix_data.yaml turns them into renamed_2_0_0.dart.expect.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

const RetroDesktopTypeface brand = RetroDesktopTypeface(
  chromeFamily: 'Brand Display',
  bodyFamily: 'Brand Text',
);

const RetroDesktopTypeface figures = RetroDesktopTypeface(
  monoFamily: 'Brand Mono',
);

Curve stateCurve(BuildContext context) =>
    RetroDesktopMotion.of(context).standard;

Curve raiseCurve(BuildContext context) => RetroDesktopMotion.of(context).enter;

Curve leaveCurve(BuildContext context) => RetroDesktopMotion.of(context).exit;
