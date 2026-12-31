import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'content.dart';

/// A heading that wraps only between words. It gets smaller when its longest
/// word doesn't fit.
class CivicFitText extends StatelessWidget {
  /// [text] in [style].
  const CivicFitText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
    this.most = CivicLayout.headingScaleMost,
    this.semanticsLabel,
  });

  /// The text.
  final String text;

  /// The text style.
  final TextStyle style;

  /// The alignment.
  final TextAlign? textAlign;

  /// How much the user's text size can enlarge it.
  final double most;

  /// What a screen reader reads; [text] when null.
  final String? semanticsLabel;

  /// The smallest scale it gets, to keep a word whole.
  static const double least = 0.75;

  /// The text scale with which [text] fits [maxWidth].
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

  /// The width of the longest word.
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
        semanticsLabel: semanticsLabel,
      );
    },
  );
}

/// [slot] as a [CivicFitText] when it is a [Text]; any other widget as it is,
/// in [style].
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
      semanticsLabel: slot.semanticsLabel,
    );
  }
  return civicText(slot, style, textAlign: textAlign);
}
