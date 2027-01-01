import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'theme.dart';

/// The text of an [error] under a control, with its icon.
///
/// {@category Forms}
Widget sketchErrorLine(BuildContext context, Widget error) {
  final theme = SketchTheme.of(context);
  final small = theme.textTheme.bodySmall;
  final danger = theme.colors.danger;
  return Padding(
    padding: const EdgeInsets.only(top: SketchSpacing.small),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: (small.fontSize ?? 14) * (small.height ?? 1),
          child: Center(
            child: sketchGlyph(
              context,
              RawGlyph.error,
              size: 16,
              color: danger,
            ),
          ),
        ),
        const SizedBox(width: SketchSpacing.small),
        Expanded(
          child: DefaultTextStyle(
            style: small.copyWith(color: danger),
            child: error,
          ),
        ),
      ],
    ),
  );
}
