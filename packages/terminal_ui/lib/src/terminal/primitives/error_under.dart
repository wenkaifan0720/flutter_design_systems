import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// [child], a control without a frame for its texts, with [errorText] under it
/// after the cross.
Widget termErrorUnder({
  required String? errorText,
  required bool enabled,
  required Widget child,
}) => RawErrorBelow(
  errorText: errorText,
  errorBuilder: (context, _) {
    final theme = TermTheme.of(context);
    // The control says it as its hint.
    return ExcludeSemantics(
      child: Text(
        '${context.termGlyphs.cross} $errorText',
        style: theme.textStyle.copyWith(color: theme.danger),
      ),
    );
  },
  enabled: enabled,
  crossAxisAlignment: CrossAxisAlignment.start,
  child: child,
);
