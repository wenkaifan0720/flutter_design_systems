import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'message_under.dart';

/// [child], a control of its own size (a number field, a time picker, a drop
/// zone), with [errorText] under it in the danger text colour, as a text
/// field has it. The control keeps the size and place it has alone (it fills
/// a slot it filled, keeps its own width where it had it), and the same
/// widgets stand with an error and without, so it keeps its focus as an
/// error comes and goes.
Widget clayOwnSizeField({
  required Widget child,
  required String? errorText,
  bool enabled = true,
}) => RawInputDecorator(
  errorText: errorText,
  isError: errorText != null,
  enabled: enabled,
  builder: (context, parts) {
    final theme = ClayTheme.of(context);
    return MessageUnder(
      control: parts.control,
      message: switch (parts.error) {
        final error? => Padding(
          padding: const EdgeInsetsDirectional.only(top: ClaySpacing.small),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.dangerText,
            ),
            child: error,
          ),
        ),
        null => null,
      },
    );
  },
  child: child,
);
