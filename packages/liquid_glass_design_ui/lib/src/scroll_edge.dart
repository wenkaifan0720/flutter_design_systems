import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

// Measured on an iPhone 16e (iOS 27.2): columns of black, white, grey and a 12-point grating that scroll under a navigation bar, against the
// same with the effect hidden; the page white, F2F2F7, red, black and 1C1C1E. Apple's bottom toolbar and tab bar over rows: none.
/// What scrolls under a bar, blurred and veiled so that the bar's words and buttons stand clear of it, as on iOS. Every bar that has one
/// uses this one.
///
/// A veil lies evenly over the band: .69 of it on a light page, .72 on a dark one, so that about a third of what scrolls under shows
/// through. Its colour is the page's, a fifth of the way to what scrolls under it taken as a whole: whiter over a light list, darker over
/// dark photos. What lies under it is blurred by 4.4 points near the top (4.1 dark), easing to 2.45
/// (2.0) over the last 39 points; the band ends 54 points under the safe area, 10 under the bar's glass, and stops there. Apple's bottom
/// toolbar and tab bar have none over rows; with less transparency they lie on [GlassScrollEdge.backing].
class GlassScrollEdge extends StatelessWidget {
  /// The edge under a top bar, [shown] as far as it has come in.
  const GlassScrollEdge({
    super.key,
    required this.dark,
    this.shown = 1,
    this.color,
    this.flat = false,
    this.lift = false,
  }) : _backing = false;

  // Measured on Apple's.
  /// What lies under a bar blurred all but flat and nothing more: a bottom bar's backing with less transparency.
  const GlassScrollEdge.backing({super.key})
    : dark = 0,
      shown = 0,
      color = null,
      flat = true,
      lift = false,
      _backing = true;

  /// How dark the bar's words are, from 0 to 1, as they change over.
  final double dark;

  /// How far the edge has come in, from 0 to 1: it comes as something goes under the bar.
  final double shown;

  /// The colour what scrolls under the bar fades to. White on a light page and near black (0E0E0E) on a dark one when null, as iOS's is
  /// over a grouped list's grey too.
  final Color? color;

  /// With less transparency or more contrast: what is under the bar blurred all but flat (its detail at .04 to .15 of the page's).
  final bool flat;

  // Measured on Apple's.
  /// With more contrast alone: lifted by about 8 levels (37 where the photo is 29; with less transparency 29).
  final bool lift;

  final bool _backing;

  /// Whether a browser still has to compile the blurs, which would hold somebody's first scroll for half a second. Until then the edge is a
  /// veil alone, a closer one.
  static final plain = ValueNotifier(false);

  /// Whether one has been shown with its blurs.
  static var blurred = false;

  /// Where the band ends under a top bar's safe area.
  static const foot = 54.0;

  /// The blur that leaves a backdrop all but flat.
  static const flatBlur = 10.0;

  /// The blur that takes what scrolls under the band as a whole, for the veil's colour.
  static const wide = 48.0;

  // It is blurred more above the last 31 points: the middle of the ease, 23 points under the safe area.
  static const _foot = 31.0;

  /// The blurs of one of [size], each with its place, from the lowest up: the near one, what is added to it higher up, and over both a share of
  /// the whole of what lies under it.
  static List<(Rect, ui.ImageFilter)> blurs(
    Size size,
    double dark, [
    double shown = 1,
  ]) {
    ui.ImageFilter blur(double sigma) => ui.ImageFilter.blur(
      sigmaX: sigma,
      sigmaY: sigma,
      tileMode: TileMode.mirror,
    );
    final all = Offset.zero & size,
        low = ui.lerpDouble(2.45, 2.0, dark)!,
        high = ui.lerpDouble(4.4, 4.1, dark)!,
        a = _cover(dark, shown);
    return [
      (all, blur(low)),
      if (size.height > _foot)
        (
          Rect.fromLTRB(0, 0, size.width, size.height - _foot),
          blur(math.sqrt(high * high - low * low)),
        ),
      if (a > 0)
        (
          all,
          ui.ImageFilter.compose(
            outer: ui.ColorFilter.matrix(<double>[
              ...[1, 0, 0, 0, 0],
              ...[0, 1, 0, 0, 0],
              ...[0, 0, 1, 0, 0],
              ...[0, 0, 0, .2 * a / (1 - .8 * a), 0],
            ]),
            inner: blur(wide),
          ),
        ),
    ];
  }

  // What shows is (1 - a) of what scrolls under, blurred, and a of a veil a fifth of the way from the page to the whole of it: 232 over
  // columns of black, white and grey on white, 27 on black; 251 over a grouped Form's F2F2F7, 254 over its cards, 10 over a dark one's
  // black. The whole is a wide blur laid over the near one, the page over both.
  static double _cover(double dark, double shown) =>
      ui.lerpDouble(.69, .72, dark)! * shown;

  @override
  Widget build(BuildContext context) {
    if (_backing) {
      return IgnorePointer(
        child: ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: flatBlur,
              sigmaY: flatBlur,
              tileMode: TileMode.mirror,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      );
    }
    if (flat) {
      // With less transparency or more contrast, as measured: all but flat under a veil from .9 to .82.
      final veil =
          color ??
          Color.lerp(const Color(0xFFFFFFFF), const Color(0xFF0E0E0E), dark)!;
      final cover = [
        for (final (light, night) in const [(.9, .87), (.89, .83), (.82, .76)])
          ui.lerpDouble(light, night, dark)!,
      ];
      return IgnorePointer(
        child: ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: flatBlur,
              sigmaY: flatBlur,
              tileMode: TileMode.mirror,
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                color: lift ? const Color(0x09FFFFFF) : null,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, .6, 1],
                    colors: [
                      for (final c in cover) veil.withValues(alpha: c * shown),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final page =
        color ??
        Color.lerp(const Color(0xFFFFFFFF), const Color(0xFF0E0E0E), dark)!;
    final veil = page.withValues(alpha: .8 * _cover(dark, shown));
    return ValueListenableBuilder(
      valueListenable: plain,
      builder: (context, plain, whole) {
        if (!plain) {
          blurred = true;
          return whole!;
        }
        return IgnorePointer(
          child: ColoredBox(color: page.withValues(alpha: .9 * shown)),
        );
      },
      child: IgnorePointer(
        child: ClipRect(
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              fit: StackFit.expand,
              children: [
                for (final (place, blur) in blurs(box.biggest, dark, shown))
                  Positioned.fromRect(
                    rect: place,
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: blur,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                DecoratedBox(decoration: BoxDecoration(color: veil)),
                if (lift)
                  const DecoratedBox(
                    decoration: BoxDecoration(color: Color(0x09FFFFFF)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
