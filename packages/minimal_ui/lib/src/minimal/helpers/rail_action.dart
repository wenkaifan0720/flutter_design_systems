import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../components/pressable.dart';
import '../components/app_shell.dart';
import 'styled.dart';
import '../localizations.dart';
import 'slots.dart';
import '../theme.dart';
import '../components/shell_action.dart';

/// The shell's act as a rail's leading square: the ink square (the accent's
/// when [MinimalShellAction.primary]) the bottom bar ends with, standing at the
/// top of the rail instead. [MinimalAppShell] and `MinimalPreview` stand it in
/// their rail form.
class MinimalRailAction extends StatelessWidget {
  /// The rail's square for [action].
  const MinimalRailAction({super.key, required this.action});

  /// The act it performs.
  final MinimalShellAction action;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return MinimalPressable(
      key: action.key,
      onPressed: () => action.onPressed(context),
      semanticLabel: action.label ?? MinimalLocalizations.of(context).create,
      child: Container(
        width: MinimalChromeMetrics.tabAction,
        height: MinimalChromeMetrics.tabAction,
        decoration: minimalFrame(
          t.shapes.small,
          fill: action.primary ? t.primary : t.foreground,
        ),
        child: minimalGlyph(
          action.icon,
          color: action.primary ? t.primaryForeground : t.background,
        ),
      ),
    );
  }
}
