/// What a hovering pointer lays over a Minimal press, as shadcn/ui tints
/// its buttons: the accent fill under a bare or bordered part
/// (`hover:bg-accent`), a filled part at 90% (`hover:bg-primary/90`). Not
/// exported.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The share of its press colour a hovering pointer lays over a part filled
/// with [fill] (null for a bare one).
///
/// A part on one of the theme's neutral surfaces takes the share that puts
/// shadcn's accent fill under it: 4.5% of the text colour in the light
/// appearance (ten levels off a white page, shadcn's `#F5F5F5`) and 12% in
/// the dark one (its `#262626` on `#0A0A0A`). A part with a fill of its own
/// (the primary, the destructive) takes a tenth, which is that fill at 90%
/// over the page.
double minimalHoverShare(MinimalThemeData t, Color? fill) {
  final neutral =
      fill == null ||
      fill.a == 0 ||
      fill == t.background ||
      fill == t.card ||
      fill == t.muted ||
      fill == t.sunken;
  if (!neutral) return 0.1;
  return t.isLightAppearance ? 0.045 : 0.12;
}

/// The parts under it stay as they are under a hovering pointer: a
/// checkbox, a radio and a switch, which shadcn/ui gives no hover tint.
class MinimalStillUnderPointer extends InheritedWidget {
  /// [child], untinted under the pointer.
  const MinimalStillUnderPointer({super.key, required super.child});

  /// Whether the part at [context] stays as it is under the pointer.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MinimalStillUnderPointer>() !=
      null;

  @override
  bool updateShouldNotify(MinimalStillUnderPointer oldWidget) => false;
}
