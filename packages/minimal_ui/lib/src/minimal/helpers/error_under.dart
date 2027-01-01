import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../theme.dart';
import 'message_reveal.dart';

/// [child], a control without a label, with [errorText] under it as a form
/// field prints it. A [group] is several controls, such as radios.
Widget minimalErrorUnder({
  required String? errorText,
  required bool enabled,
  bool group = false,
  CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.stretch,
  required Widget child,
}) => RawErrorBelow(
  errorText: errorText,
  errorBuilder: (context, error) {
    final t = context.minimalTheme;
    final line = MinimalMessageReveal(
      id: errorText,
      child: Padding(
        padding: const EdgeInsets.only(top: MinimalChromeMetrics.iconGap),
        child: DefaultTextStyle(
          style: t.caption.c(t.destructiveText),
          child: error,
        ),
      ),
    );
    return enabled ? line : Opacity(opacity: t.disabledOpacity, child: line);
  },
  enabled: enabled,
  mergeSemantics: group ? false : null,
  crossAxisAlignment: crossAxisAlignment,
  child: child,
);
