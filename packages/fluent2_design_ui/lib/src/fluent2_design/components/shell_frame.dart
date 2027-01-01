// The shell's bottom allowance without its router: what a branch root reserves
// under the tab bar. The screen and the toast read it, so they stand without
// go_router. The act and the tabs a declared shell names, as the bar and the
// pane take them, are the example's (preview.dart, design.shell).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawShellInsets;

import '../chrome_metrics.dart';
import '../theme.dart';
import 'nav_bar.dart';

/// How much height a [Fluent2AppShell]'s tab bar covers at the bottom of a
/// page.
abstract final class Fluent2ShellInsets {
  /// The height to keep free here; 0 without a tab bar.
  static double of(BuildContext context) => RawShellInsets.of(context);

  /// The height a tab bar takes with its [accessory] and [action] in [theme],
  /// before it has been measured; the web's when [theme] is null.
  static double allowance({
    required double systemInset,
    bool action = false,
    double accessory = 0,
    Fluent2ThemeData? theme,
  }) =>
      fluent2BarAllowance(systemInset, action: action, theme: theme) +
      (accessory > 0 ? accessory + Fluent2ChromeMetrics.accessoryGap : 0);
}
