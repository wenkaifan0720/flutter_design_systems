/// [ExpressiveShellInsets]: the bottom allowance the shell asks each branch
/// root to reserve, apart from the shell itself (`shell.dart`), so a part
/// that keeps clear of the shell's bar never takes the router the shell
/// stands on. Snackbars keep clear of the bar by ui_core's
/// `RawToasterKeepClear`, which the shell sets round it.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawShellInsets;

import '../chrome_metrics.dart';

/// The bottom allowance the shell asks each branch root to reserve
///: the bar (64dp) + the system's
/// bottom inset + the floating action button's clearance + the docked
/// accessory. The shell publishes it through the shared
/// `RawShellInsets`; a screen reads it with [of].
abstract final class ExpressiveShellInsets {
  /// The allowance [context]'s page reserves: the shell's on a branch root,
  /// 0 on a pushed page, a sheet, or outside a shell (`RawShellInsets.of`).
  static double of(BuildContext context) => RawShellInsets.of(context);

  /// The allowance of a phone's shell before it has measured itself: the
  /// bar over [systemInset], the [accessory]'s height, and with an
  /// [action] the floating action button and its 16dp gap.
  static double allowance({
    required double systemInset,
    bool action = false,
    double accessory = 0,
  }) =>
      ExpressiveChromeMetrics.navBarHeight +
      systemInset +
      accessory +
      (action ? ExpressiveChromeMetrics.fabClearance : 0);
}
