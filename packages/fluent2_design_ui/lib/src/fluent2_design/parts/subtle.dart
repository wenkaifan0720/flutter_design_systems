import 'package:flutter/widgets.dart';

import '../theme.dart';

/// A part's fill under the pointer, under a press or chosen, where the part
/// may stand on the page itself ([token] is one of Fluent's light steps: a
/// subtle part's `subtleBackgroundHover`, `…Pressed` and `…Selected`, a
/// calendar day's `brandBackgroundInvertedHover`, `…Pressed` and
/// `…Selected`): in light mode the step the token is from white, laid over
/// whatever stands under the part (#F5F5F5 is 4% black, #EBEBEB 8%, #E0E0E0
/// 12%), so the three stay apart on every ground. On a
/// card that is Fluent's colour itself; on the page, #F5F5F5 too on the web,
/// it is the same step darker, where the token would not show at all. In
/// dark mode the token.
Color fluent2SubtleStep(Fluent2ThemeData t, Color token) {
  if (t.brightness == Brightness.dark || token.a < 1) return token;
  // The least of the step's ink that, over white, gives the token.
  final step = [
    1 - token.r,
    1 - token.g,
    1 - token.b,
  ].reduce((a, b) => a > b ? a : b);
  if (step <= 0) return token;
  return Color.from(
    alpha: step,
    red: 1 - (1 - token.r) / step,
    green: 1 - (1 - token.g) / step,
    blue: 1 - (1 - token.b) / step,
  );
}
