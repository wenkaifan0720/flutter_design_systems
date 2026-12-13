import 'package:flutter/widgets.dart';

/// Labels and icons on a Polariscope part sit on relieved plastic: round
/// every letter the material is annealed, so fringes never run through type
/// and its contrast holds under any load.
///
/// A part puts its ground colour here; [ReliefText] and the icons read it
/// and draw a halo of it under their strokes.
class Relief extends InheritedWidget {
  /// Relieves the labels in [child] to [ground].
  const Relief({super.key, required this.ground, required super.child});

  /// The part's colour where it holds no stress.
  final Color ground;

  /// The halo: stroke widths (logical pixels, both sides) and their opacity,
  /// widest first; the last one solid.
  static const List<(double, double)> halo = [
    (9, 0.28),
    (7, 0.3),
    (5, 0.34),
    (3.4, 1),
  ];

  /// The ground the nearest part relieves its labels to, or null off a part.
  static Color? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Relief>()?.ground;

  @override
  bool updateShouldNotify(Relief oldWidget) => ground != oldWidget.ground;
}

/// Text on relieved plastic: a halo of the part's ground under the letters.
///
/// Off a part it is a plain [Text].
class ReliefText extends StatelessWidget {
  /// Shows [data] in [style] (the [DefaultTextStyle]'s when null).
  const ReliefText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  });

  /// The text.
  final String data;

  /// Its style, over the [DefaultTextStyle].
  final TextStyle? style;

  /// Its alignment.
  final TextAlign? textAlign;

  /// At most this many lines.
  final int? maxLines;

  /// What shows where it overflows.
  final TextOverflow? overflow;

  /// Whether it wraps.
  final bool? softWrap;

  @override
  Widget build(BuildContext context) {
    final ground = Relief.maybeOf(context);
    final base = DefaultTextStyle.of(context);
    final s = base.style.merge(style);
    Text text(TextStyle st) => Text(
      data,
      style: st,
      textAlign: textAlign ?? base.textAlign,
      maxLines: maxLines ?? base.maxLines,
      overflow: overflow ?? base.overflow,
      softWrap: softWrap ?? base.softWrap,
    );
    final fill = text(s);
    if (ground == null) return fill;
    return Stack(
      alignment: AlignmentDirectional.topStart,
      children: [
        for (final (w, a) in Relief.halo)
          Positioned.fill(
            child: ExcludeSemantics(
              child: text(
                s.copyWith(
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = w
                    ..strokeJoin = StrokeJoin.round
                    ..color = ground.withValues(alpha: a),
                ),
              ),
            ),
          ),
        fill,
      ],
    );
  }
}
