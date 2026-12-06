// The shell's bottom allowance without its router: what a branch root reserves
// under the tab bar. The screen and the toast read it, so they stand without
// go_router. The act and the tabs a declared shell names, as the bar and the
// pane take them, are the example's (preview.dart, design.shell).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawShellInsets;

import '../chrome_metrics.dart';
import 'nav_bar.dart';

/// The bottom allowance the shell asks each branch root to reserve: the
/// tab bar over the device inset, the act and any accessory over it. The
/// shell publishes it through the shared `RawShellInsets`; a screen
/// reads it with [of].
abstract final class Fluent2ShellInsets {
  /// The allowance [context]'s page reserves: the shell's on a branch
  /// root, 0 on a pushed page, a sheet, at desktop width, or outside a
  /// shell (`RawShellInsets.of`).
  static double of(BuildContext context) => RawShellInsets.of(context);

  /// The allowance of a shell before it has measured itself.
  static double allowance({
    required double systemInset,
    bool action = false,
    double accessory = 0,
  }) =>
      fluent2BarAllowance(systemInset, action: action) +
      (accessory > 0 ? accessory + Fluent2ChromeMetrics.accessoryGap : 0);
}
