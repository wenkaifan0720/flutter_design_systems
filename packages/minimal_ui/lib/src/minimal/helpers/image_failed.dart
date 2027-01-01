/// What stands in the place of an image that couldn't be loaded.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/button.dart';
import '../theme.dart';

/// Says that an image couldn't be loaded, with a button to try again.
class MinimalImageFailed extends StatelessWidget {
  /// The button calls [retry].
  const MinimalImageFailed({super.key, required this.retry});

  /// Loads the image again.
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: t.bodySmall.c(t.mutedForeground),
        ),
        const SizedBox.square(dimension: MinimalSpacing.s12),
        MinimalButton(
          onPressed: retry,
          variant: MinimalButtonVariant.secondary,
          child: Text(words.retryButtonLabel),
        ),
      ],
    );
  }
}
