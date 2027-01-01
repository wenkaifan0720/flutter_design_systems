import 'package:flutter/widgets.dart';

import 'theme.dart';

/// The text of an [error] under a control, with its glyph.
Widget lacquerErrorLine(
  BuildContext context,
  Widget error, {
  EdgeInsets padding = const EdgeInsets.only(top: LacquerSpacing.small),
  double? iconSize,
  Color? iconColor,
}) {
  final theme = LacquerTheme.of(context);
  final secondary = theme.textTheme.secondary;
  final danger = theme.colors.danger;
  return Padding(
    padding: padding,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: (secondary.fontSize ?? 14) * (secondary.height ?? 1),
          child: Center(
            child: lacquerGlyph(
              context,
              LacquerGlyph.invalid,
              size: iconSize ?? 15,
              color: iconColor ?? danger,
            ),
          ),
        ),
        const SizedBox(width: LacquerSpacing.small),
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
