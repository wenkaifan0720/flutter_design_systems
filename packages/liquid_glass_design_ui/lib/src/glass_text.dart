import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'fonts.dart';
import 'glass.dart' show Glass, GlassScope;
import 'laws.dart' show GlassKind;
import 'shape/content.dart';
import 'shape/motion.dart';
import 'shape/picture.dart' show TextFigures;
import 'silhouette.dart';
import 'style.dart' show GlassSettings;

/// Text made of glass, such as a large clock.
///
/// ```dart
/// GlassText(
///   '9:41',
///   style: TextStyle(fontSize: 120, fontWeight: FontWeight.w600),
/// )
/// ```
///
/// It bends, blurs and lights the page under it as a [Glass] does. It takes any font, size and script, and as many lines as there are. It looks
/// best large and bold over a picture: small or thin letters have little room for glass and are easier to read as plain text. Glass doesn't show
/// glass, so words of glass on a [Glass] read badly.
///
/// Another text comes out of the one before: each letter flows into the next, and what both have stays where it is. [change], [duration] and
/// [curve] say otherwise. Numerals of one width ([FontFeature.tabularFigures]) keep a clock from moving.
///
/// It shows the page that was painted before it in the nearest [GlassScope].
///
/// With Reduce Transparency, and where a [GlassSettings] turns glass off, the letters are filled in the colour of labels, or in [tint]. A screen
/// reader reads the text, and never what lies between two.
///
/// See also:
///
///  * [GlassSilhouette], for symbols, logos and drawings.
class GlassText extends StatelessWidget {
  /// Makes glass of [data].
  const GlassText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.kind = GlassKind.regular,
    this.brightness,
    this.tint,
    this.change,
    this.duration,
    this.curve,
    this.legibility = 1,
    this.stroke,
  });

  /// The text.
  final String data;

  /// Its font and its size, over those of the [DefaultTextStyle]. Its colours don't count.
  final TextStyle? style;

  /// As on [Text]. While a new text takes more or less room, the letters keep to this side.
  final TextAlign? textAlign;

  /// As on [Text].
  final TextDirection? textDirection;

  /// As on [Text].
  final Locale? locale;

  /// As on [Text].
  final bool? softWrap;

  /// As on [Text], but [TextOverflow.fade] clips.
  final TextOverflow? overflow;

  /// As on [Text].
  final TextScaler? textScaler;

  /// As on [Text].
  final int? maxLines;

  /// As on [Text].
  final String? semanticsLabel;

  /// Regular or clear.
  final GlassKind kind;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// A colour to dye the glass in. Its opacity is the strength of the dye.
  final Color? tint;

  /// How another text comes out of this one.
  ///
  /// When null, letters flow into each other. Words whose letters are joined, as in Arabic, and texts of more than sixty letters fade: on their way
  /// to others they couldn't be read. With Reduce Motion the new text is there at once.
  final GlassShapeChange? change;

  /// How long that takes. When null, a flow moves on springs and is done in about three quarters of a second, and a fade takes half of one.
  final Duration? duration;

  /// Along which curve it changes; [Curves.easeInOut] when null. A flow on its springs, without a [duration], has none.
  final Curve? curve;

  /// How far it keeps itself easy to read, from 0 to 1; see [GlassSilhouette.legibility].
  final double legibility;

  /// About how wide its strokes are, as a share of the font size. The wider they are, the further in its rim bends the page. When null it goes by the
  /// weight of the [style]; a typeface that is much heavier or lighter than others of its weight looks best with its own.
  final double? stroke;

  @override
  Widget build(BuildContext context) {
    final around = DefaultTextStyle.of(context);
    var own = style;
    if (own == null || own.inherit) own = around.style.merge(own);
    if (MediaQuery.boldTextOf(context)) {
      own = own.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    Fonts.follow(context);
    return Semantics(
      label: semanticsLabel ?? data,
      textDirection: textDirection,
      child: ExcludeSemantics(
        child: ShapeHost(
          kind: kind,
          brightness: brightness,
          tint: tint,
          legibility: legibility,
          builder: (context, glass, motion) => _Words(
            glass: glass,
            motion: motion,
            text: data,
            style: own!,
            align: textAlign ?? around.textAlign ?? TextAlign.start,
            direction: textDirection ?? Directionality.of(context),
            locale: locale ?? Localizations.maybeLocaleOf(context),
            wraps: softWrap ?? around.softWrap,
            overflow: overflow ?? own.overflow ?? around.overflow,
            scaler: textScaler ?? MediaQuery.textScalerOf(context),
            maxLines: maxLines ?? around.maxLines,
            widthBasis: around.textWidthBasis,
            heightBehavior:
                around.textHeightBehavior ??
                DefaultTextHeightBehavior.maybeOf(context),
            stroke: stroke,
            change: change == null ? null : shapeChange(context, change!),
            usual: shapeChange(context, GlassShapeChange.flow),
            duration: duration,
            curve: curve,
          ),
        ),
      ),
    );
  }
}

class _Words extends LeafRenderObjectWidget {
  const _Words({
    required this.glass,
    required this.motion,
    required this.text,
    required this.style,
    required this.align,
    required this.direction,
    required this.locale,
    required this.wraps,
    required this.overflow,
    required this.scaler,
    required this.maxLines,
    required this.widthBasis,
    required this.heightBehavior,
    required this.stroke,
    required this.change,
    required this.usual,
    required this.duration,
    required this.curve,
  });

  final ShapeGlass glass;
  final ShapeMotion motion;
  final String text;
  final TextStyle style;
  final TextAlign align;
  final TextDirection direction;
  final Locale? locale;
  final bool wraps;
  final TextOverflow overflow;
  final TextScaler scaler;
  final int? maxLines;
  final TextWidthBasis widthBasis;
  final TextHeightBehavior? heightBehavior;
  final double? stroke;

  // How it changes where somebody says so, and where nobody does: a flow, or nothing where less is to move.
  final ShapeChange? change;
  final ShapeChange usual;
  final Duration? duration;
  final Curve? curve;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWords(this);

  @override
  void updateRenderObject(BuildContext context, _RenderWords renderObject) =>
      renderObject.words = this;
}

class _RenderWords extends RenderBox
    with RelayoutWhenSystemFontsChangeMixin, GlassShapeBox {
  _RenderWords(this._words) {
    glass = _words.glass;
  }

  @override
  ShapeMotion get motion => _words.motion;

  _Words _words;
  set words(_Words value) {
    final old = _words;
    _words = value;
    glass = value.glass;
    if (old.text != value.text ||
        old.style != value.style ||
        old.align != value.align ||
        old.direction != value.direction ||
        old.locale != value.locale ||
        old.wraps != value.wraps ||
        old.overflow != value.overflow ||
        old.scaler != value.scaler ||
        old.maxLines != value.maxLines ||
        old.widthBasis != value.widthBasis ||
        old.heightBehavior != value.heightBehavior ||
        old.stroke != value.stroke) {
      markNeedsLayout();
    }
  }

  // What is shown or gone to, and one only laid out to be measured.
  TextContent? _shown, _measured;
  var _isStale = false;

  @override
  void systemFontsDidChange() {
    super.systemFontsDidChange();
    TextFigures.clear();
    _isStale = true;
  }

  TextContent _laid(double least, double most) => TextContent(
    _words.text,
    style: _words.style,
    direction: _words.direction,
    align: _words.align,
    scaler: _words.scaler,
    maxLines: _words.maxLines,
    ellipsis: _words.overflow == TextOverflow.ellipsis ? '…' : null,
    locale: _words.locale,
    widthBasis: _words.widthBasis,
    heightBehavior: _words.heightBehavior,
    stroke: _words.stroke,
    minWidth: least,
    maxWidth: _words.wraps || _words.overflow == TextOverflow.ellipsis
        ? most
        : double.infinity,
  );

  TextContent _measure([double least = 0, double most = double.infinity]) {
    _measured?.dispose();
    return _measured = _laid(least, most);
  }

  @override
  double computeMinIntrinsicWidth(double height) => _measure().widths.least;

  @override
  double computeMaxIntrinsicWidth(double height) => _measure().widths.most;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _measure(width, width).size.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _measure(width, width).size.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _measure(constraints.minWidth, constraints.maxWidth).size,
  );

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) =>
      _measure(constraints.minWidth, constraints.maxWidth).baselineOf(baseline);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      switch (_shown) {
        final shown? =>
          shown.baselineOf(baseline) + (size.height - shown.size.height) / 2,
        null => null,
      };

  double get _anchor => switch ((_words.align, _words.direction)) {
    (TextAlign.center, _) => .5,
    (TextAlign.right, _) ||
    (TextAlign.end, TextDirection.ltr) ||
    (TextAlign.start || TextAlign.justify, TextDirection.rtl) => 1,
    _ => 0,
  };

  @override
  void performLayout() {
    final next = _laid(constraints.minWidth, constraints.maxWidth),
        old = _shown;
    if (old != null && !_isStale && next.isSame(old)) {
      next.dispose();
    } else {
      // Where only its room has changed, as with a window, it goes along at once.
      final isNew = old != null && !_isStale && !next.isSameText(old);
      motion.show(
        next,
        change: !isNew
            ? ShapeChange.none
            : _words.change ??
                  (_words.usual == ShapeChange.none || next.flows && old.flows
                      ? _words.usual
                      : ShapeChange.fade),
        duration: _words.duration,
        curve: _words.curve,
        anchor: _anchor,
      );
      _shown = next;
      _isStale = false;
    }
    size = constraints.constrain(motion.size);
  }

  @override
  bool hitTestSelf(Offset position) => true;

  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    final isClipped =
        _words.overflow != TextOverflow.visible &&
        motion.isAtRest &&
        (_shown!.size.width > size.width + .5 ||
            _shown!.size.height > size.height + .5);
    _clip.layer = isClipped
        ? context.pushClipRect(
            true,
            offset,
            Offset.zero & size,
            paintShape,
            oldLayer: _clip.layer,
          )
        : null;
    if (!isClipped) paintShape(context, offset);
  }

  @override
  void dispose() {
    _clip.layer = null;
    _measured?.dispose();
    super.dispose();
  }
}
