import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

/// Whether the app presents as a desktop: [RawPlatformScope] says macOS, Windows or Linux. Only there does a pointer passing over a part mark
/// it, and what marks it shows and goes within one frame and jumps from part to part, as on a Mac. A place of a tab bar or a segmented
/// control it marks nowhere: there the chosen place's pill is the only mark. On an iPad, as on an iPhone, nothing marks a part before a press.
bool presentsAsDesktop(BuildContext context) =>
    switch (RawPlatformScope.of(context)) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      TargetPlatform.android ||
      TargetPlatform.fuchsia ||
      TargetPlatform.iOS => false,
    };

/// Whether the app presents as an iPhone: [RawPlatformScope] says iOS in a window of a phone's size, its shorter side under 600 (an iPad's
/// is 744 or more). An iPhone has no pointer: a mouse is taken as a finger, its press shows and its release acts.
bool presentsAsPhone(BuildContext context) =>
    RawPlatformScope.of(context) == TargetPlatform.iOS &&
    (MediaQuery.maybeSizeOf(context)?.shortestSide ?? double.infinity) < 600;

/// Whether a part in [states] shows a pointer over it: only where the app [presentsAsDesktop].
bool hoverShown(BuildContext context, Set<WidgetState> states) =>
    states.contains(WidgetState.hovered) && presentsAsDesktop(context);

/// Tells whether a pointer is over a part, as [hoverShown] says: 0 or 1, at once.
mixin Hovers<T extends StatefulWidget> on State<T>, TickerProvider {
  /// 1 while a pointer is over the part on a desktop, else 0.
  late final AnimationController hover = AnimationController(vsync: this);

  /// Follows the [states] of the part.
  void follow(Set<WidgetState> states) =>
      hover.value = hoverShown(context, states) ? 1 : 0;

  @override
  void dispose() {
    hover.dispose();
    super.dispose();
  }
}

// Measured over the lone toolbar button of a Mac (from 255 to 243.5 and from 69 to 78).
/// What a pointer lays on a part that presses, as on a lone button on a Mac: a 4.6 % black in the light, a 4.8 % white in the dark, [share]
/// of it. [dark] goes from 0 in the light to 1 in the dark.
Color pointed(double dark, double share) => Color.lerp(
  const Color(0xFF000000),
  const Color(0xFFFFFFFF),
  dark,
)!.withValues(alpha: (.046 + .002 * dark) * share);

/// [pointed] for glass that may be [dyed], on a page or in a [bar]: a light one gets a 7 % black on a page and a 10 % white in a bar (green
/// from 122 to 113 and from 124 to 137 on a Mac's blue ones).
Color shadeOver(double dark, {required bool dyed, required bool bar}) => dyed
    ? Color.lerp(
        bar ? const Color(0x1AFFFFFF) : const Color(0x12000000),
        pointed(1, 1),
        dark,
      )!
    : pointed(dark, 1);
