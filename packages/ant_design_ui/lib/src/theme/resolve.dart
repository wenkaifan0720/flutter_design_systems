import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'metrics.dart';
import 'theme.dart';

// Not exported.

final Expando<Map<(AntDevice, TargetPlatform, bool), AntThemeData>> _known =
    Expando();

/// [data] for one window: with the set of [device], the fonts of [platform]
/// and, when [strong], the colours for high contrast.
AntThemeData antResolve(
  AntThemeData data, {
  required AntDevice device,
  required TargetPlatform platform,
  required bool strong,
}) => (_known[data] ??= {})[(device, platform, strong)] ??= _made(
  antOn(data, device),
  platform,
  strong,
);

final Expando<Map<AntDevice, AntThemeData>> _on = Expando();

/// [data] with the set of [device], the same object each time.
AntThemeData antOn(AntThemeData data, AntDevice device) => data.device == device
    ? data
    : (_on[data] ??= {})[device] ??= data.copyWith(device: device);

AntThemeData _made(AntThemeData data, TargetPlatform platform, bool strong) {
  final was = data.isMobile ? data.mobile : data.desktop;
  var tokens = was.copyWith(textTheme: was.textTheme.on(platform));
  if (strong) {
    final colors = was.colors.strong;
    TextStyle inked(TextStyle style) => style.color == was.colors.text
        ? style.copyWith(color: colors.text)
        : style;
    tokens = tokens.copyWith(
      colors: colors,
      textTheme: tokens.textTheme.map(inked),
    );
  }
  return data.isMobile
      ? data.copyWith(mobile: tokens)
      : data.copyWith(desktop: tokens);
}
