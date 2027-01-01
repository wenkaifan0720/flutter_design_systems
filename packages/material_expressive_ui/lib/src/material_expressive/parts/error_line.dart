import 'package:flutter/widgets.dart';

import '../spacing.dart';
import '../theme.dart';

/// The [error] under a control, with the space above it.
Widget expressiveErrorLine(BuildContext context, Widget error) {
  final t = context.expressiveTheme;
  return Padding(
    padding: const EdgeInsets.only(top: ExpressiveSpacing.s4),
    child: DefaultTextStyle(
      style: t.type.bodySmall.copyWith(color: t.colors.error),
      child: error,
    ),
  );
}
