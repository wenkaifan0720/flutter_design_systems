import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'lull.dart';
import 'soft.dart';

/// Text that is still being written: an answer that comes in pieces, live captions, a translation while someone speaks. New words clear out
/// of a blur, one after another, and the rest stands still.
///
/// ```dart
/// GlassArrivingText(answer, done: finished)
/// ```
///
/// Give it all the text so far, again and again. The last word waits until it is whole or the text is [done], so none jumps to the next line as
/// it grows. Text that is there from the start stands still, unless it [isNew]. With Reduce Motion new words are there at once. A design of our own:
/// it has no glass, being read, and is in the page's ink and size unless given a [style].
class GlassArrivingText extends StatelessWidget {
  /// Shows [text] so far.
  const GlassArrivingText(
    String this.text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.style,
    this.textAlign,
  }) : span = null;

  /// Shows [span] so far: words in several styles, with links.
  const GlassArrivingText.rich(
    InlineSpan this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.style,
    this.textAlign,
  }) : text = null;

  /// All the text so far.
  final String? text;

  /// The same in several styles.
  final InlineSpan? span;

  /// Whether nothing more will come.
  final bool done;

  /// Whether the text there from the start comes in too.
  final bool isNew;

  /// The style of the words, over the [DefaultTextStyle].
  final TextStyle? style;

  /// How the lines stand; as the [DefaultTextStyle] says when null.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => RawArrivingText(
    span ?? TextSpan(text: text),
    done: done,
    isNew: isNew,
    style: style,
    textAlign: textAlign,
    motion: const RawMotion.timed(
      duration: Duration(milliseconds: 350),
      curve: Curves.easeOut,
    ),
    painter: const _Clearing(),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text, defaultValue: null))
      ..add(DiagnosticsProperty('span', span, defaultValue: null))
      ..add(FlagProperty('done', value: done, ifFalse: 'arriving'))
      ..add(FlagProperty('isNew', value: isNew, ifTrue: 'new'))
      ..add(DiagnosticsProperty('style', style, defaultValue: null))
      ..add(EnumProperty('textAlign', textAlign, defaultValue: null));
  }
}

// Words clear out of a blur of a sixth of their line's height, as what lies behind glass does when the glass goes.
class _Clearing extends RawArrivalPainter {
  const _Clearing();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    Lull.read();
    final there = arrival.presence.clamp(0.0, 1.0),
        blur = Soft.points(arrival.box.height / 6 * (1 - there)),
        paint = Paint()..color = Color.fromRGBO(0, 0, 0, there);
    if (blur > .1) paint.imageFilter = Soft.filter(blur);
    canvas.saveLayer(arrival.box.inflate(3 * blur + 2), paint);
    arrival.paint();
    canvas.restore();
  }
}
