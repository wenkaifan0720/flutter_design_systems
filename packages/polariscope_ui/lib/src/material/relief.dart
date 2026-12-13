import 'package:flutter/rendering.dart';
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

  /// The halo by night, on a dark ground: two strokes, so it never reads as
  /// a dark outline where stress or the focus tint lights the plastic behind
  /// the letters.
  static const List<(double, double)> haloNight = [(5.5, 0.3), (3.4, 1)];

  /// The halo for labels relieved to [ground].
  static List<(double, double)> haloFor(Color ground) =>
      ground.computeLuminance() < 0.2 ? haloNight : halo;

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
    final fill = Text(
      data,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
    if (ground == null) return fill;
    var s = base.style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      s = s.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    return _Halo(
      text: TextSpan(text: data, style: s),
      ground: ground,
      textAlign: textAlign ?? base.textAlign ?? TextAlign.start,
      textDirection: Directionality.of(context),
      maxLines: maxLines ?? base.maxLines,
      ellipsis: (overflow ?? base.overflow) == TextOverflow.ellipsis,
      softWrap: softWrap ?? base.softWrap,
      textScaler: MediaQuery.textScalerOf(context),
      textWidthBasis: base.textWidthBasis,
      textHeightBehavior:
          base.textHeightBehavior ?? DefaultTextHeightBehavior.maybeOf(context),
      locale: Localizations.maybeLocaleOf(context),
      child: fill,
    );
  }
}

/// Paints [Relief.haloFor] its ground of [text] behind its [Text]: one render
/// object that lays its strokes out as the text itself was laid out (the same
/// width constraints, the same wrapping), so the halo follows every line
/// break and ellipsis of the text above it. Laid out again at the text's
/// measured width instead, a line of Arabic with Arabic digits measures a
/// hair under what its own line breaker needs, and the halo's last word
/// wrapped to a line below the text. When the system's fonts change (a
/// language's font arriving after the first frame), it lays out again, as
/// the text does.
class _Halo extends SingleChildRenderObjectWidget {
  const _Halo({
    required this.text,
    required this.ground,
    required this.textAlign,
    required this.textDirection,
    required this.maxLines,
    required this.ellipsis,
    required this.softWrap,
    required this.textScaler,
    required this.textWidthBasis,
    required this.textHeightBehavior,
    required this.locale,
    required Widget super.child,
  });

  final TextSpan text;
  final Color ground;
  final TextAlign textAlign;
  final TextDirection textDirection;
  final int? maxLines;
  final bool ellipsis;
  final bool softWrap;
  final TextScaler textScaler;
  final TextWidthBasis textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Locale? locale;

  @override
  _RenderHalo createRenderObject(BuildContext context) =>
      _RenderHalo()..configure(this);

  @override
  void updateRenderObject(BuildContext context, _RenderHalo renderObject) =>
      renderObject.configure(this);
}

class _RenderHalo extends RenderProxyBox
    with RelayoutWhenSystemFontsChangeMixin {
  _Halo? _config;
  List<TextPainter> _painters = const [];
  BoxConstraints? _laidFor;

  void configure(_Halo w) {
    final old = _config;
    _config = w;
    if (old != null &&
        old.text == w.text &&
        old.ground == w.ground &&
        old.textAlign == w.textAlign &&
        old.textDirection == w.textDirection &&
        old.maxLines == w.maxLines &&
        old.ellipsis == w.ellipsis &&
        old.softWrap == w.softWrap &&
        old.textScaler == w.textScaler &&
        old.textWidthBasis == w.textWidthBasis &&
        old.textHeightBehavior == w.textHeightBehavior &&
        old.locale == w.locale) {
      return;
    }
    _clear();
    markNeedsPaint();
  }

  @override
  void systemFontsDidChange() {
    super.systemFontsDidChange();
    _clear();
    markNeedsPaint();
  }

  void _clear() {
    for (final p in _painters) {
      p.dispose();
    }
    _painters = const [];
    _laidFor = null;
  }

  void _layout(BoxConstraints box) {
    final w = _config!;
    if (_painters.isEmpty) {
      final style = w.text.style ?? const TextStyle();
      _painters = [
        for (final (stroke, alpha) in Relief.haloFor(w.ground))
          TextPainter(
            text: TextSpan(
              text: w.text.text,
              style: style.copyWith(
                color: null,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = stroke
                  ..strokeJoin = StrokeJoin.round
                  ..color = w.ground.withValues(alpha: alpha),
              ),
            ),
            textAlign: w.textAlign,
            textDirection: w.textDirection,
            maxLines: w.maxLines,
            ellipsis: w.ellipsis ? '\u2026' : null,
            textScaler: w.textScaler,
            textWidthBasis: w.textWidthBasis,
            textHeightBehavior: w.textHeightBehavior,
            locale: w.locale,
          ),
      ];
    }
    if (_laidFor == box) return;
    // As RenderParagraph lays its text out: the width matters only when the
    // text wraps or ends in an ellipsis.
    final wraps = w.softWrap || w.ellipsis;
    for (final p in _painters) {
      p.layout(
        minWidth: box.minWidth,
        maxWidth: wraps ? box.maxWidth : double.infinity,
      );
    }
    _laidFor = box;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child != null && _config != null) {
      _layout(constraints);
      for (final p in _painters) {
        p.paint(context.canvas, offset);
      }
    }
    super.paint(context, offset);
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }
}
