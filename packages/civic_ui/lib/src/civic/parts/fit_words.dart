import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'content.dart';

/// A heading's words at the reader's text size, at most [most] times their
/// size, and never so large that its longest word is wider than the space:
/// it wraps between words, never inside one. A word wider than the space at
/// the heading's own size (a record's title on a page beside a list) sets
/// the heading smaller, by what that word needs, down to [least] of its
/// size; a word wider still stands on one line, cut with an ellipsis.
typedef CivicFitText = CivicFitWords;

/// The same as [CivicFitText], under its old name.
@Deprecated('Use CivicFitText. This was deprecated in civic_ui 4.1.0.')
class CivicFitWords extends StatelessWidget {
  /// [text] in [style].
  const CivicFitWords(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
    this.most = CivicLayout.headingScaleMost,
  });

  /// The text.
  final String text;

  /// Their style.
  final TextStyle style;

  /// Their alignment.
  final TextAlign? textAlign;

  /// The most the reader's text size grows them by.
  final double most;

  /// The least a heading sets at, of its own size, to keep a word whole.
  static const double least = 0.75;

  /// The text scaler [text] in [style] takes in [maxWidth]: the reader's,
  /// at most [most] times, and no larger than fits its longest word, down to
  /// [least] times.
  static TextScaler scalerFor(
    BuildContext context,
    String text,
    TextStyle style,
    double maxWidth, {
    double most = CivicLayout.headingScaleMost,
  }) {
    final asked = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: most);
    final size = style.fontSize ?? 16;
    final scale = asked.scale(size) / size;
    if (!maxWidth.isFinite) return asked;
    final longest = _longestWord(context, text, style, TextScaler.noScaling);
    if (longest <= 0) return asked;
    final fits = maxWidth / longest;
    if (fits >= scale) return asked;
    final floor = math.min(scale, least);
    var fit = math.max(floor, fits);
    // A face set smaller is not narrower in exact proportion.
    final set = _longestWord(context, text, style, TextScaler.linear(fit));
    if (set > maxWidth && fit > floor) {
      fit = math.max(floor, fit * maxWidth / set);
    }
    return TextScaler.linear(fit);
  }

  /// The width of the widest word of [text] in [style] at [scaler]: what
  /// Flutter would break between two letters in a narrower space.
  static double _longestWord(
    BuildContext context,
    String text,
    TextStyle style,
    TextScaler scaler,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final width = painter.minIntrinsicWidth;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final room = constraints.maxWidth;
      final scaler = scalerFor(context, text, style, room, most: most);
      // A word wider than the room even at the least size: one line, cut.
      final cut =
          room.isFinite && _longestWord(context, text, style, scaler) > room;
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        textScaler: scaler,
        maxLines: cut ? 1 : null,
        softWrap: !cut,
        overflow: cut ? TextOverflow.ellipsis : null,
      );
    },
  );
}

/// A heading's [slot] as [CivicFitText] sets its text: a [Text]'s words fit
/// the space (its own style over [style]); any other widget is laid out as
/// given under [style].
Widget civicFitSlot(
  Widget slot, {
  required TextStyle style,
  TextAlign? textAlign,
  double most = CivicLayout.headingScaleMost,
}) {
  if (slot is Text && slot.data != null) {
    final own = slot.style;
    return CivicFitText(
      slot.data!,
      key: slot.key,
      style: own == null ? style : style.merge(own),
      textAlign: slot.textAlign ?? textAlign,
      most: most,
    );
  }
  return civicText(slot, style, textAlign: textAlign);
}
