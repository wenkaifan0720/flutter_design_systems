import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';

/// Text that comes in word by word, such as an answer while it is written.
/// Each word is there at once; none fades.
///
/// ```dart
/// MacOs9ArrivingText(answer, done: isComplete)
/// ```
///
/// {@category Text}
class MacOs9ArrivingText extends StatelessWidget {
  /// Creates a text of which more comes until it is [done].
  MacOs9ArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
  }) : span = TextSpan(text: text);

  /// Creates a text with several styles of which more comes until it is [done].
  const MacOs9ArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
  });

  /// What has come so far.
  final InlineSpan span;

  /// Whether all of it has come. A screen reader reads it then.
  final bool done;

  /// Whether what is there at first comes in as well.
  final bool isNew;

  /// The type, over that of the text around it.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) => RawArrivingText(
    span,
    done: done,
    isNew: isNew,
    oneByOne: true,
    style: MacOs9Theme.of(context).textTheme.body.merge(textStyle),
    motion: const RawMotion.timed(duration: Duration(milliseconds: 40)),
    painter: const _ByTheWord(),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('span', span.toPlainText()))
      ..add(
        FlagProperty('done', value: done, ifTrue: 'done', ifFalse: 'arriving'),
      )
      ..add(FlagProperty('isNew', value: isNew, ifTrue: 'new'));
  }
}

class _ByTheWord extends RawArrivalPainter {
  const _ByTheWord();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    if (arrival.presence > 0) arrival.paint();
  }
}
