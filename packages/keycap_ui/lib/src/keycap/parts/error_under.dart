import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The text of an [error] under a control, with its glyph.
Widget keycapErrorLine(BuildContext context, Widget error) {
  final theme = KeycapTheme.of(context);
  final secondary = theme.textTheme.secondary;
  final danger = theme.colors.dangerText;
  return Padding(
    padding: const EdgeInsets.only(top: KeycapSpacing.small),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: (secondary.fontSize ?? 14) * (secondary.height ?? 1),
          child: Center(
            child: keycapGlyph(
              context,
              RawGlyph.error,
              size: 16,
              color: danger,
            ),
          ),
        ),
        const SizedBox(width: KeycapSpacing.small),
        Expanded(
          child: DefaultTextStyle(
            style: secondary.copyWith(color: danger),
            child: error,
          ),
        ),
      ],
    ),
  );
}
