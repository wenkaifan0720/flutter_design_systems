import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'well.dart';

/// A part with no well of its own (a month of days, a time's wheels, a
/// number's stepper) as a field: [errorText] under it in the over text
/// colour and read with it, as a field's. [builder] draws the part, told
/// whether it is wrong: by [errorText] or by a form field round it.
Widget frostedErrorField({
  required String? errorText,
  required bool enabled,
  required Widget Function(BuildContext context, bool wrong) builder,
}) => RawInputDecorator(
  errorText: errorText,
  isError: errorText != null,
  enabled: enabled,
  mergeSemantics: false,
  builder: frostedFieldColumn,
  child: Builder(
    builder: (context) =>
        builder(context, RawInputDecorator.isErrorOf(context)),
  ),
);

/// [child] on the danger's tint while [shown], as a wrong field's glass
/// takes it; a month of days has no glass of its own to take it. The tint
/// stands a little past the child; the tree is the same in error and out,
/// so the focus inside stays.
Widget frostedTintBehind(
  BuildContext context, {
  required bool shown,
  required Widget child,
}) {
  final t = FrostedTheme.pageOf(context);
  const reach = 8.0;
  return Stack(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: -reach,
        top: -reach,
        right: -reach,
        bottom: -reach,
        child: IgnorePointer(
          child: shown
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.colorScheme.overTint,
                    borderRadius: BorderRadius.circular(
                      t.corner(RawCorner.large, FrostedCorners.r18),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
      child,
    ],
  );
}
