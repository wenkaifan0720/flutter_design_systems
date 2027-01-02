/// Centres a one-line label or text field by its capital letters
/// ([RawCapCenter]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'internal/cut_line.dart';
import 'internal/label_line.dart';
import 'typeface.dart';

/// Centres a one-line label by its capital letters, so that it looks centred in
/// a button or beside an icon.
///
/// Flutter centres the whole line, and many fonts then look a pixel or two too
/// high or too low. This moves only what is painted, so don't clip the label
/// tightly.
///
/// Put it round a [Text] or a `TextField` with a collapsed decoration, not
/// round an icon. A label of more than one line isn't moved. A
/// [RawTypefaceScope] tells it the height of the capital letters.
///
/// ```dart
/// RawCapCenter(capHeightFactor: 0.711, child: Text('Save'))
/// ```
///
/// {@category Recipes}
/// {@category Styles & themes}
class RawCapCenter extends SingleChildRenderObjectWidget {
  /// Centres [child] by its capital letters.
  const RawCapCenter({
    super.key,
    this.capHeightFactor,
    required Widget super.child,
  });

  /// The height of the capital letters as a share of the font size, such as
  /// 0.7, for a font that is neither in a [RawTypefaceScope] nor in
  /// [knownCapHeights]; null uses the font of the platform.
  ///
  /// [capHeightFactorOf] reads it from a font file.
  final double? capHeightFactor;

  /// The capital heights of some common fonts, by family, as shares of the font
  /// size.
  ///
  /// Deprecated: list the fonts of a design system in a [RawTypefaceScope]
  /// instead.
  @Deprecated(
    "Declare a face's cap height with a RawTypeface in a RawTypefaceScope. "
    'This was deprecated in ui_core 3.1.0.',
  )
  static const Map<String, double> knownCapHeights = _knownCapHeights;

  // The table [knownCapHeights] publishes, read by [RenderCapCenter].
  static const Map<String, double> _knownCapHeights = {
    // The platforms' faces, by the names their files give (a style that
    // names the platform's face by an alias, as Cupertino's
    // CupertinoSystemText, takes the factor given, as in 1.x).
    'SF Pro': 0.705,
    'SF Compact': 0.667,
    'Roboto': 1456 / 2048, // 0.711, read from the file Flutter ships.
    'Segoe UI': 0.700,
    'Ubuntu Sans': 0.693,
    'Ubuntu': 0.693,
    'Adwaita Sans': 0.728,
    'Cantarell': 0.694,
    'Noto Sans': 0.714,
    'DejaVu Sans': 0.729,
    // Google Fonts families.
    'Inter': 0.728,
    'Lato': 0.717,
    'Merriweather': 0.743,
    'Montserrat': 0.700,
    'Playfair Display': 0.708,
    'Open Sans': 0.714,
    'Poppins': 0.698,
    'Lora': 0.700,
    'Raleway': 0.710,
    'Noto Serif': 0.714,
    'Source Sans 3': 0.660,
    'Nunito': 0.711,
    'Source Serif 4': 0.670,
    'IBM Plex Sans': 0.698,
    'Work Sans': 0.660,
    'Instrument Serif': 0.720,
    'DM Sans': 0.700,
    'Manrope': 0.720,
    'Roboto Mono': 0.711,
    'Plus Jakarta Sans': 0.745,
    'Geist': 0.710,
    'JetBrains Mono': 0.730,
    'Space Grotesk': 0.700,
    'Public Sans': 0.723,
    'IBM Plex Mono': 0.698,
    'Figtree': 0.700,
    'Outfit': 0.676,
    'Rubik': 0.700,
    'Sora': 0.730,
    'Jost': 0.700,
    'Barlow': 0.700,
    'Atkinson Hyperlegible Next': 0.668,
    'Bricolage Grotesque': 0.660,
    'Jersey 15': 0.556,
    'Caveat': 0.720,
    'Bangers': 0.740,
  };

  /// Reads the height of the capital letters from a TrueType or OpenType font
  /// file, as a share of the font size; null if the file doesn't have it.
  ///
  /// Use it in a test to check the number you give to [capHeightFactor]:
  ///
  /// ```dart
  /// final font = await rootBundle.load('assets/fonts/Mine-Regular.ttf');
  /// expect(RawCapCenter.capHeightFactorOf(font), closeTo(0.711, 0.0005));
  /// ```
  static double? capHeightFactorOf(ByteData font) {
    try {
      var base = 0;
      if (font.getUint32(0) == 0x74746366) base = font.getUint32(12); // ttcf
      final version = font.getUint32(base);
      // TrueType outlines (1.0, or Apple's 'true'), or CFF ones ('OTTO').
      if (version != 0x00010000 &&
          version != 0x74727565 &&
          version != 0x4F54544F) {
        return null;
      }
      int? head;
      int? os2;
      final tables = font.getUint16(base + 4);
      for (var i = 0; i < tables; i++) {
        final entry = base + 12 + 16 * i;
        final tag = font.getUint32(entry);
        if (tag == 0x68656164) head = font.getUint32(entry + 8); // head
        if (tag == 0x4F532F32) os2 = font.getUint32(entry + 8); // OS/2
      }
      if (head == null || os2 == null || font.getUint16(os2) < 2) return null;
      final unitsPerEm = font.getUint16(head + 18);
      final capHeight = font.getInt16(os2 + 88);
      if (unitsPerEm == 0 || capHeight <= 0) return null;
      return capHeight / unitsPerEm;
    } on RangeError {
      return null;
    }
  }

  @override
  RenderCapCenter createRenderObject(BuildContext context) => RenderCapCenter(
    capHeightFactor: capHeightFactor,
    typefaces: RawTypefaceScope.maybeOf(context)?.typefaces ?? const [],
  );

  @override
  void updateRenderObject(BuildContext context, RenderCapCenter renderObject) {
    renderObject
      ..capHeightFactor = capHeightFactor
      ..typefaces = RawTypefaceScope.maybeOf(context)?.typefaces ?? const [];
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DoubleProperty('capHeightFactor', capHeightFactor, defaultValue: null),
    );
  }
}

/// The render object of [RawCapCenter]. Use the widget; this is public only for
/// the checks in `package:ui_core_test`.
///
/// {@category Styles & themes}
class RenderCapCenter extends RenderProxyBox
    with RelayoutWhenSystemFontsChangeMixin {
  /// Centres the label of its child by its capital letters.
  RenderCapCenter({this._capHeightFactor, this._typefaces = const []});

  double? _capHeightFactor;

  /// See [RawCapCenter.capHeightFactor].
  double? get capHeightFactor => _capHeightFactor;
  set capHeightFactor(double? value) {
    if (value == _capHeightFactor) return;
    _capHeightFactor = value;
    _changed();
  }

  List<RawTypeface> _typefaces;

  /// The fonts of the nearest [RawTypefaceScope].
  List<RawTypeface> get typefaces => _typefaces;
  set typefaces(List<RawTypeface> value) {
    if (listEquals(value, _typefaces)) return;
    _typefaces = value;
    _changed();
  }

  void _changed() {
    _forget();
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  /// The height of the capital letters that is used for the label, as a share
  /// of the font size.
  double get effectiveCapHeightFactor {
    final child = this.child;
    final line = child == null ? null : labelLine(child);
    return _factorFor(line == null ? null : _familyOf(line));
  }

  // The family [line]'s words are set in, as its style names it.
  static String? _familyOf(RenderBox line) => switch (line) {
    RenderParagraph(:final text) => text.style?.fontFamily,
    RenderEditable(:final text) => text?.style?.fontFamily,
    _ => null,
  };

  double _factorFor(String? family) {
    final scoped = RawTypefaceScope.capHeightIn(_typefaces, family);
    if (scoped != null) return scoped;
    if (family != null) {
      // A packaged face is named packages/<package>/<family>.
      final bare = family.startsWith('packages/')
          ? family.split('/').skip(2).join('/')
          : family;
      final known = RawCapCenter._knownCapHeights[bare];
      if (known != null) return known;
    }
    return _capHeightFactor ?? _platformFactor(defaultTargetPlatform);
  }

  // The platform's own face's ([RawCapCenter.capHeightFactor]'s table; on
  // Linux, Noto Sans').
  static double _platformFactor(TargetPlatform platform) => switch (platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => 0.705,
    TargetPlatform.android || TargetPlatform.fuchsia => 1456 / 2048,
    TargetPlatform.windows => 0.700,
    TargetPlatform.linux => 0.714,
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DoubleProperty('capHeightFactor', capHeightFactor, defaultValue: null),
      )
      ..add(
        IterableProperty<RawTypeface>(
          'typefaces',
          typefaces,
          defaultValue: const <RawTypeface>[],
        ),
      );
  }

  // The label's capitals as last measured, and what its line laid its words
  // out from then: kept between paints, hit tests and transforms while the
  // line lays out the same (a fresh measure lays the words out again each
  // time). A label whose text, style or box changes lays out again, maybe
  // without this box: it is measured afresh. This box lays out again when
  // the system's fonts change (a web font arriving), as the label does, and
  // forgets them.
  RenderBox? _line;
  InlineSpan? _text;
  Object? _layout;
  ({double top, double baseline})? _caps;

  // The capitals of [line] when it is one line (null when it is not): a
  // paragraph by its laid-out lines, so one told a face's height (its line
  // drawn at its box's top) is one line all the same; an editable by its
  // box, as a text entry's box centres its line.
  ({double top, double baseline})? _capsOf(RenderBox line) {
    final text = switch (line) {
      RenderParagraph(:final text) => text,
      RenderEditable(:final text) => text,
      _ => null,
    };
    final layout = _layoutOf(line);
    if (identical(line, _line) && identical(text, _text) && layout == _layout) {
      return _caps;
    }
    _line = line;
    _text = text;
    _layout = layout;
    final one =
        _keepsToOneLine(line) ||
        isOneLine(line) ||
        laysOneLine(line) ||
        _severalLines(line) != null;
    return _caps = one
        ? drawnCaps(
            line,
            _factorFor(_familyOf(line)),
            laid: identical(line, _told) ? _baseline : null,
          )
        : null;
  }

  // An entry of several lines: its first line's middle, from its top. The entry
  // moves by what would bring its first line's capitals there, however many
  // lines it has: nothing jumps as the second one comes.
  static double? _severalLines(RenderBox line) =>
      line is RenderEditable && line.maxLines != 1
      ? line.preferredLineHeight / 2
      : null;

  // A paragraph that may never take a second line.
  static bool _keepsToOneLine(RenderBox line) =>
      line is RenderParagraph && line.maxLines == 1;

  void _forget() {
    _line = null;
    _text = null;
    _layout = null;
    _caps = null;
  }

  // What a line's baseline is measured from besides its text (`laidBaseline`
  // lays its words out from these), its constraints and the size it took.
  static Object _layoutOf(RenderBox line) => switch (line) {
    final RenderParagraph p => (
      p.textAlign,
      p.textDirection,
      p.textScaler,
      p.maxLines,
      p.overflow,
      p.softWrap,
      p.locale,
      p.strutStyle,
      p.textWidthBasis,
      p.textHeightBehavior,
      p.childCount,
      p.constraints,
      p.size,
    ),
    final RenderEditable e => (
      e.textAlign,
      e.textDirection,
      e.textScaler,
      e.maxLines,
      e.locale,
      e.strutStyle,
      e.textWidthBasis,
      e.textHeightBehavior,
      e.cursorWidth,
      e.constraints,
      e.size,
    ),
    _ => (line.constraints, line.size),
  };

  // The child's text and the baseline it was laid out on, asked for as this box
  // lays out: the text needn't be laid out a second time to measure it, and
  // this box lays out again whenever the text does.
  RenderParagraph? _told;
  double? _baseline;

  @override
  void performLayout() {
    _forget();
    super.performLayout();
    final child = this.child;
    final text = child == null ? null : onlyParagraph(child);
    _told = text == null || holdsWidgets(text) ? null : text;
    _baseline = _told == null
        ? null
        : child!.getDistanceToBaseline(TextBaseline.alphabetic, onlyReal: true);
  }

  // How far down to draw the child: the box's middle less the middle of the
  // label's capitals as the engine will draw them, in this box's units.
  double get _shift {
    final child = this.child;
    if (child == null || !child.hasSize || !hasSize) return 0;
    final p = labelLine(child);
    if (p == null) return 0;
    final caps = _capsOf(p);
    if (caps == null) return 0;
    // The child is at this box's top left.
    final toChild = p.getTransformTo(child);
    final top = MatrixUtils.transformPoint(toChild, Offset(0, caps.top)).dy;
    final base = MatrixUtils.transformPoint(
      toChild,
      Offset(0, caps.baseline),
    ).dy;
    final middle = switch (_severalLines(p)) {
      final first? => MatrixUtils.transformPoint(toChild, Offset(0, first)).dy,
      null => size.height / 2,
    };
    final shift = middle - (top + base) / 2;
    return shift.isFinite ? shift : 0;
  }

  // [_shift] for a box [height] high, from what may be read while an
  // ancestor lays out: Flutter's debug check then allows no box's size but
  // this one's, so the label's lines are told from its constraints, not its
  // size, as [isOneLine] and [laysOneLine] tell them. Not kept: an ancestor
  // asks once for each layout.
  double _laidShift(double height, {bool isLaid = false}) {
    final child = this.child;
    if (child == null || !child.hasSize) return 0;
    final p = labelLine(child);
    if (p == null) return 0;
    final several = _severalLines(p);
    if (several == null && !_oneLine(p)) return 0;
    final caps = drawnCaps(
      p,
      _factorFor(_familyOf(p)),
      laid: isLaid && identical(p, _told) ? _baseline : null,
    );
    if (caps == null) return 0;
    final toChild = p.getTransformTo(child);
    final top = MatrixUtils.transformPoint(toChild, Offset(0, caps.top)).dy;
    final base = MatrixUtils.transformPoint(
      toChild,
      Offset(0, caps.baseline),
    ).dy;
    final middle = several == null
        ? height / 2
        : MatrixUtils.transformPoint(toChild, Offset(0, several)).dy;
    final shift = middle - (top + base) / 2;
    return shift.isFinite ? shift : 0;
  }

  // Whether [line] is one line, as [isOneLine] or [laysOneLine] says, read
  // without its size: a paragraph that lays out more than one line is one
  // line high only in a box less than one and a half lines high; an
  // editable of one line, in such a box.
  static bool _oneLine(RenderBox line) => switch (line) {
    final RenderParagraph p when !holdsWidgets(p) =>
      _keepsToOneLine(p) ||
          laysOneLine(p) ||
          p.constraints.maxHeight <
              p.getFullHeightForCaret(const TextPosition(offset: 0)) * 1.5,
    final RenderEditable e when e.maxLines == 1 =>
      e.preferredLineHeight > 0 &&
          e.constraints.constrainHeight(e.preferredLineHeight) <
              e.preferredLineHeight * 1.5,
    _ => false,
  };

  // The child's baseline as drawn: moved by the shift.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final own = super.computeDistanceToActualBaseline(baseline);
    return own == null ? null : own + _laidShift(size.height, isLaid: true);
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final own = child.getDryBaseline(constraints, baseline);
    if (own == null) return null;
    return own + _laidShift(child.getDryLayout(constraints).height);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    // Labels centred by their capitals are set on lines lower than their
    // font's: one cut short keeps the feet of its letters.
    paintWholeLetters(context, child, offset.translate(0, _shift));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: Offset(0, _shift),
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(0, _shift, 0, 1);
  }
}

/// Centres a [Text] or [RichText] by its capital letters, as [RawCapCenter]
/// does, and leaves any other widget as it is.
///
/// Use it for a label that an app can give as text or as a widget.
///
/// ```dart
/// const RawLabel(child: Text('Save'))
/// ```
///
/// {@category Styles & themes}
class RawLabel extends StatelessWidget {
  /// Centres [child] if it is text.
  const RawLabel({super.key, required this.child, this.capHeightFactor});

  /// The label.
  final Widget child;

  /// The height of the capital letters, as in [RawCapCenter.capHeightFactor].
  final double? capHeightFactor;

  @override
  Widget build(BuildContext context) => switch (child) {
    Text() ||
    RichText() => RawCapCenter(capHeightFactor: capHeightFactor, child: child),
    _ => child,
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DoubleProperty('capHeightFactor', capHeightFactor, defaultValue: null),
    );
  }
}
