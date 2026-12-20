import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'surface.dart';

/// Labels and icons on a Polariscope part sit on relieved plastic: round
/// every letter the material is annealed, so fringes never run through type
/// and its contrast holds under any load.
///
/// A part puts its ground colour here; [ReliefText] and the icons read it
/// and draw a halo of it under their strokes.
class Relief extends InheritedWidget {
  /// Relieves the labels in [child] to [ground].
  const Relief({
    super.key,
    required this.ground,
    this.printed = false,
    required super.child,
  });

  /// The part's colour where it holds no stress.
  final Color ground;

  /// Whether [ground] is printed ink. Round a dark print's words the halo
  /// comes in with a press ([ReliefPress]): a hover's soft load lightens
  /// the ink up to the letters, and a halo of the ink as it was would stand
  /// round them as a dark band, a dash reading as three lines. A light
  /// print keeps its halo: there the load darkens the ink, and the halo
  /// reads as relief.
  final bool printed;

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
      ground.computeLuminance() < _dark ? haloNight : halo;

  /// The ground the nearest part relieves its labels to, or null off a part.
  static Color? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Relief>()?.ground;

  /// Whether the nearest part's ground is printed ink (a chosen row): a
  /// glyph on it takes the print's ink, as the part's own words do.
  static bool printedOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Relief>()?.printed ?? false;

  /// How much of the halo shows round the labels in [context], as it
  /// changes: null for all of it, always; for a dark print, its part's
  /// [ReliefPress]. On plastic with bands it is the press near them
  /// instead ([followsPress]).
  static ValueListenable<double>? strengthOf(BuildContext context) {
    final relief = context.dependOnInheritedWidgetOfExactType<Relief>();
    if (relief == null ||
        !relief.printed ||
        relief.ground.computeLuminance() >= _dark) {
      return null;
    }
    return ReliefPress.maybeOf(context) ?? _none;
  }

  /// Whether the halos in [context] come in with a press and by how near it
  /// is ([OnPlastic.pressUnder]): on plastic with bands a halo of the clear
  /// body at rest would stand round every letter.
  static bool followsPress(BuildContext context) =>
      PolariscopeTheme.of(context).effects.bands.strength > 0;

  // Below it a ground is dark: its halo is the night's.
  static const double _dark = 0.2;

  static const ValueListenable<double> _none = AlwaysStoppedAnimation<double>(
    0,
  );

  @override
  bool updateShouldNotify(Relief oldWidget) =>
      ground != oldWidget.ground || printed != oldWidget.printed;
}

/// How hard the part round [child] is pressed: 0 up to a hover's soft load,
/// 1 at a press. A print's halo shows by it.
class ReliefPress extends InheritedWidget {
  /// Gives [child] its part's press [level].
  const ReliefPress({super.key, required this.level, required super.child});

  /// The press, 0 to 1, as it changes.
  final ValueListenable<double> level;

  /// The press of the part round [context], or null off a part.
  static ValueListenable<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReliefPress>()?.level;

  @override
  bool updateShouldNotify(ReliefPress oldWidget) => level != oldWidget.level;
}

/// Paints [painters] under what follows, at [strength]'s share: all of them,
/// none, or through a layer of that opacity.
void _paintHalo(
  Canvas canvas,
  Rect bounds,
  double strength,
  void Function(Canvas canvas) painters,
) {
  if (strength <= 0.004) return;
  if (strength >= 0.996) {
    painters(canvas);
    return;
  }
  canvas.saveLayer(
    bounds,
    Paint()..color = Color.from(alpha: strength, red: 0, green: 0, blue: 0),
  );
  painters(canvas);
  canvas.restore();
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
    this.strutStyle,
    this.semanticsLabel,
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

  /// Its lines' strut.
  final StrutStyle? strutStyle;

  /// What a screen reader hears in place of [data], as [Text.semanticsLabel].
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final ground = Relief.maybeOf(context);
    final base = DefaultTextStyle.of(context);
    final fill = Text(
      data,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
    );
    if (ground == null) return fill;
    var s = base.style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      s = s.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    return _Halo(
      text: TextSpan(text: data, style: s),
      ground: ground,
      strength: Relief.strengthOf(context),
      followsPress: Relief.followsPress(context),
      strutStyle: strutStyle,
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
    required this.strength,
    required this.followsPress,
    required this.strutStyle,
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
  final ValueListenable<double>? strength;
  final bool followsPress;
  final StrutStyle? strutStyle;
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
    with RelayoutWhenSystemFontsChangeMixin, OnPlastic {
  _Halo? _config;
  List<TextPainter> _painters = const [];
  BoxConstraints? _laidFor;

  void configure(_Halo w) {
    final old = _config;
    _config = w;
    if (old?.followsPress != w.followsPress) markNeedsPaint();
    if (old?.strength != w.strength) {
      if (attached) {
        old?.strength?.removeListener(markNeedsPaint);
        w.strength?.addListener(markNeedsPaint);
      }
      markNeedsPaint();
    }
    if (old != null &&
        old.text == w.text &&
        old.ground == w.ground &&
        old.strutStyle == w.strutStyle &&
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
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _config?.strength?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _config?.strength?.removeListener(markNeedsPaint);
    super.detach();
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
            strutStyle: w.strutStyle,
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
    final w = _config;
    final shown = w == null
        ? 0.0
        : w.followsPress
        ? pressUnder
        : w.strength?.value ?? 1;
    if (child != null && shown > 0) {
      _layout(constraints);
      _paintHalo(
        context.canvas,
        (offset & size).inflate(Relief.halo.first.$1),
        shown,
        (canvas) {
          for (final p in _painters) {
            p.paint(canvas, offset);
          }
        },
      );
    }
    super.paint(context, offset);
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }
}

/// Typed words on relieved plastic: under each [EditableText] in [child] a
/// halo of the [Relief] ground, laid out as the editable lays out its text
/// and painted beneath it, so its selection and caret show over the halo as
/// over the plastic. Build it again as the text changes (a text field's
/// builder does); it follows the text's scrolling itself.
class ReliefEditable extends SingleChildRenderObjectWidget {
  /// Relieves the typed words in [child].
  const ReliefEditable({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEditableHalo()
    ..ground = Relief.maybeOf(context)
    ..followsPress = Relief.followsPress(context);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderEditableHalo)
      ..ground = Relief.maybeOf(context)
      ..followsPress = Relief.followsPress(context)
      ..markNeedsPaint();
  }
}

class _EditableHalo {
  _EditableHalo(this.key, this.painters);

  final Object key;
  final List<TextPainter> painters;

  void dispose() {
    for (final p in painters) {
      p.dispose();
    }
  }
}

class _RenderEditableHalo extends RenderProxyBox with OnPlastic {
  Color? ground;
  bool followsPress = false;
  final Map<RenderEditable, _EditableHalo> _halos = {};
  final Map<RenderEditable, ViewportOffset> _scrolls = {};

  // The editables in the subtree: a part inside (a tag's chip) relieves its
  // own words.
  List<RenderEditable> _editables() {
    final out = <RenderEditable>[];
    void visit(RenderObject r) {
      if (r is RenderEditable) {
        out.add(r);
      } else {
        r.visitChildren(visit);
      }
    }

    final c = child;
    if (c != null) visit(c);
    return out;
  }

  void _follow(RenderEditable e) {
    final scroll = _scrolls[e];
    if (identical(scroll, e.offset)) return;
    scroll?.removeListener(markNeedsPaint);
    e.offset.addListener(markNeedsPaint);
    _scrolls[e] = e.offset;
  }

  void _drop(bool Function(RenderEditable e) gone) {
    for (final e in _halos.keys.where(gone).toList()) {
      _halos.remove(e)!.dispose();
    }
    for (final e in _scrolls.keys.where(gone).toList()) {
      _scrolls.remove(e)!.removeListener(markNeedsPaint);
    }
  }

  // The halo's painters for [e]'s text, laid out as RenderEditable lays its
  // own out: its width less the caret's margin, one line unbounded.
  List<TextPainter>? _paintersFor(RenderEditable e, Color ground) {
    final span = e.text;
    if (span == null) return null;
    var placeholder = false;
    span.visitChildren((s) {
      placeholder = s is PlaceholderSpan;
      return !placeholder;
    });
    final style = span.style ?? const TextStyle();
    final colour = style.foreground?.color ?? style.color;
    // A clear style shows no words (a code field's hidden entry).
    if (placeholder || (colour != null && colour.a == 0)) return null;
    final text = span.toPlainText(includeSemanticsLabels: false);
    if (text.isEmpty) return null;
    final room = math.max(0.0, e.constraints.maxWidth - (1 + e.cursorWidth));
    final minWidth = e.forceLine
        ? room
        : math.min(e.constraints.minWidth, room);
    final maxWidth = e.maxLines != 1 ? room : double.infinity;
    final key = (
      text,
      style,
      ground,
      minWidth,
      maxWidth,
      e.textAlign,
      e.textDirection,
      e.textScaler,
      e.maxLines,
      e.strutStyle,
      e.locale,
    );
    final cached = _halos[e];
    if (cached != null && cached.key == key) return cached.painters;
    cached?.dispose();
    final painters = [
      for (final (stroke, alpha) in Relief.haloFor(ground))
        TextPainter(
          text: TextSpan(
            text: text,
            style: style.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = stroke
                ..strokeJoin = StrokeJoin.round
                ..color = ground.withValues(alpha: alpha),
            ),
          ),
          strutStyle: e.strutStyle,
          textAlign: e.textAlign,
          textDirection: e.textDirection,
          textScaler: e.textScaler,
          maxLines: e.maxLines,
          textWidthBasis: e.textWidthBasis,
          textHeightBehavior: e.textHeightBehavior,
          locale: e.locale,
        )..layout(minWidth: minWidth, maxWidth: maxWidth),
    ];
    _halos[e] = _EditableHalo(key, painters);
    return painters;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final g = ground;
    final shown = followsPress ? pressUnder : 1.0;
    final found = g == null || shown <= 0
        ? const <RenderEditable>[]
        : _editables();
    _drop((e) => !found.contains(e));
    for (final e in found) {
      if (!e.hasSize) continue;
      _follow(e);
      final painters = _paintersFor(e, g!);
      if (painters == null) continue;
      final at =
          offset +
          MatrixUtils.transformPoint(e.getTransformTo(this), Offset.zero);
      final scrolled = e.offset.hasPixels ? e.offset.pixels : 0.0;
      final shift = e.maxLines != 1
          ? Offset(0, -scrolled)
          : Offset(-scrolled, 0);
      final bounds = (at & e.size).inflate(Relief.halo.first.$1 / 2);
      final canvas = context.canvas
        ..save()
        ..clipRect(bounds);
      _paintHalo(canvas, bounds, shown, (canvas) {
        for (final p in painters) {
          p.paint(canvas, at + shift);
        }
      });
      canvas.restore();
    }
    super.paint(context, offset);
  }

  @override
  void detach() {
    _drop((_) => true);
    super.detach();
  }

  @override
  void dispose() {
    _drop((_) => true);
    super.dispose();
  }
}

/// The press under a mark, read as the mark is painted.
class PressUnder {
  /// How hard, 0 to 1.
  double value = 0;
}

/// Keeps [press] at the press under [child], for a painter in it to read.
class ReliefMark extends SingleChildRenderObjectWidget {
  /// Follows the press under [child].
  const ReliefMark({
    super.key,
    required this.press,
    required Widget super.child,
  });

  /// Where it is kept.
  final PressUnder press;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReliefMark(press);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReliefMark).press = press;
}

class _RenderReliefMark extends RenderProxyBox with OnPlastic {
  _RenderReliefMark(this.press);

  PressUnder press;

  @override
  void paint(PaintingContext context, Offset offset) {
    press.value = pressUnder;
    super.paint(context, offset);
  }
}
