/// A one-line label or text entry drawn with its capitals on the middle of
/// its own box.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'control_box.dart' show RawControlBox;
import 'internal/cut_line.dart';
import 'internal/label_line.dart';
import 'typeface.dart';
import 'whole_letters.dart' show RawWholeLetters;

/// Draws a one-line label or text entry so that the middle of its capitals
/// is the middle of its own box, as [Baseline] puts a baseline where it is
/// told.
///
/// A text's box is its line: the font's ascent above the baseline and its
/// descent below, and the engine puts the baseline on a whole pixel. So a label
/// centred by its box sits a pixel or two off the middle, by a different amount
/// in each typeface and size, and a visible box that centres its label looks as
/// if it did not. This widget keeps its [child]'s size and moves only what it
/// paints: up or down, so that the capitals' middle, where the engine will draw
/// it (its whole-pixel baseline paid in advance), is the box's middle. Whatever
/// centres this box then centres the capitals: a [Row]'s cross axis, [Center],
/// [Align], a button's visible box, a tab, a title bar, a list row. Within half
/// a device pixel, at any pixel ratio, text scale, fractional offset or scale,
/// where the engine draws the font's outlines as they are (Core Text: iOS and
/// macOS). An engine that hints them (FreeType: Linux, and the web's CanvasKit)
/// also snaps the capitals' top to the pixel grid, up to a device pixel from
/// the font's cap height, which moves their middle up to half of that further.
///
/// Wrap the label alone, never an icon: in a centred [Row], an icon's box and
/// this box share a middle, and the icon is drawn on it. A design system wraps
/// the label of each control once, in its own widgets; page code never writes
/// it.
///
/// It reads the text entry under [child] when it holds one (a `TextField`'s
/// editable line), else the first paragraph that is not an icon's glyph, with
/// its font size through its own text scaler. A label that wraps to more than
/// one line, or a child without a paragraph, is drawn where it is laid out: the
/// middle of two lines' capitals is no one line's. A label told more height
/// than its line (a [SizedBox] of the visible box's height round the label: a
/// [Text] draws its line at its box's top) is one line all the same, and its
/// capitals go to the middle of the box it is given. A text entry is one line
/// where its box hugs its line, as a `RawTextEntryBox`'s does; told a taller
/// box, it stays where it is laid out, taps and all.
///
/// A label cut short keeps whole letters, as in a [RawWholeLetters].
///
/// Around a text entry, wrap its one-line `TextField` (its decoration
/// collapsed), inside the design system's own box: the line is placed by the
/// field's style, whether text is typed or its hint shows, and the caret, the
/// selection, the hint and taps move with it. A row that holds a field and a
/// button then holds their capitals on one line, whatever their sizes.
///
/// Where the box hugs its label's line, the move is at most a few pixels; a
/// label told a taller box moves by up to half the room it leaves. What it
/// paints may reach that far past the box; hit testing and semantics follow
/// what is painted. So a label that is a node of its own (not merged into its
/// control's, as a button's is) reports a rect that reaches past the box by the
/// move: let the box hug the line ([RawControlBox] centres it) rather than tell
/// the label its visible box's height. And a clip drawn exactly round a text
/// entry's 48 px reach trims its node by the move (a tap target test reads
/// 47.7): a design system leaves the clip room for the move (or clips nothing
/// round the entry).
///
/// The label's capitals are found by its own family: the cap height a
/// [RawTypefaceScope] above gives its typeface, else [knownCapHeights]' entry
/// for the family, else [capHeightFactor], else the platform font's. So a label
/// an app sets in a typeface of its own centres by that typeface's capitals,
/// wherever a design system wraps it.
///
/// ```dart
/// RawCapCenter(capHeightFactor: 0.711, child: Text('Save'))
/// ```
///
/// {@category Recipes}
/// {@category Styles & themes}
class RawCapCenter extends SingleChildRenderObjectWidget {
  /// Draws [child], a one-line label or text entry, with its capitals on its
  /// box's middle.
  const RawCapCenter({
    super.key,
    this.capHeightFactor,
    required Widget super.child,
  });

  /// The height of the label's capitals as a fraction of its font size, for a
  /// label whose family neither a [RawTypefaceScope] nor [knownCapHeights]
  /// lists (a design system's bundled font it has not put in its scope); null:
  /// the platform font's (on Linux, Noto Sans'). A factor is the typeface's cap
  /// height (its OS/2 table's `sCapHeight`) over its units per em (its head
  /// table's `unitsPerEm`), read once from the font file ([capHeightFactorOf]
  /// reads it from a font asset's bytes).
  ///
  /// Measured from the font files (regular weight; one factor holds for every
  /// weight and width of these families). A label in the platform's own
  /// font (no `fontFamily`) takes its platform's:
  ///
  /// | Platform | System font | Factor |
  /// | --- | --- | --- |
  /// | iOS, iPadOS, macOS | SF Pro | 0.705 |
  /// | watchOS | SF Compact | 0.667 |
  /// | Android, Fuchsia | Roboto | 0.711 |
  /// | Windows | Segoe UI | 0.700 |
  /// | Linux: Ubuntu | Ubuntu Sans (Ubuntu before 23.10: Ubuntu) | 0.693 |
  /// | Linux: GNOME 48 on | Adwaita Sans | 0.728 |
  /// | Linux: GNOME before 48 | Cantarell | 0.694 \* |
  /// | Linux: KDE Plasma, many others | Noto Sans | 0.714 |
  /// | Linux: no other font | DejaVu Sans | 0.729 \* |
  ///
  /// \* The file has no `sCapHeight` (an OS/2 table before version 2): the
  /// factor is its capital H's height.
  ///
  /// Google Fonts families:
  ///
  /// | Family | Factor | Family | Factor | Family | Factor |
  /// | --- | --- | --- | --- | --- | --- |
  /// | Inter | 0.728 | Lato | 0.717 | Merriweather | 0.743 |
  /// | Roboto | 0.711 | Montserrat | 0.700 | Playfair Display | 0.708 |
  /// | Open Sans | 0.714 | Poppins | 0.698 | Lora | 0.700 |
  /// | Noto Sans | 0.714 | Raleway | 0.710 | Noto Serif | 0.714 |
  /// | Source Sans 3 | 0.660 | Nunito | 0.705 | Source Serif 4 | 0.670 |
  /// | IBM Plex Sans | 0.698 | Work Sans | 0.660 | Instrument Serif | 0.720 |
  /// | DM Sans | 0.700 | Manrope | 0.720 | Roboto Mono | 0.711 |
  /// | Plus Jakarta Sans | 0.745 | Geist | 0.710 | JetBrains Mono | 0.730 |
  /// | Space Grotesk | 0.700 | Public Sans | 0.723 | IBM Plex Mono | 0.698 |
  /// | Figtree | 0.700 | Outfit | 0.676 | Rubik | 0.700 |
  /// | Sora | 0.730 | Jost | 0.700 | Barlow | 0.700 |
  /// | Atkinson Hyperlegible Next | 0.668 | Bricolage Grotesque | 0.660 | Jersey 15 (pixel) | 0.556 |
  ///
  /// A few files' `sCapHeight` is not their capitals' height: Caveat's says
  /// 0.610 and its H stands 0.720, Bangers' 0.721 against 0.740, Nunito's
  /// 0.705 against 0.711. Give the capitals' height where they differ: the
  /// label is drawn by its glyphs, not by the table. [knownCapHeights] holds
  /// these fonts' capitals.
  final double? capHeightFactor;

  /// The cap height factors of the fonts in the tables above
  /// ([capHeightFactor]), by family: the platforms' own fonts and the Google
  /// Fonts families, each its capitals' height. A label in one of these
  /// families centres by it unless a [RawTypefaceScope] gives its typeface
  /// another.
  ///
  /// Deprecated: a design system declares its fonts' cap heights with a
  /// [RawTypeface] in its [RawTypefaceScope]. ui_core still centres these
  /// families by them.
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

  /// The cap height factor a font file declares ([capHeightFactor]): its OS/2
  /// table's `sCapHeight` over its head table's `unitsPerEm`, from the bytes
  /// of a TrueType or OpenType file (a collection's first font), as
  /// `rootBundle.load('assets/fonts/Mine-Regular.ttf')` gives them.
  ///
  /// Null where the bytes are not such a file (a WOFF, say), or the file
  /// declares no cap height (an OS/2 table before version 2, as Cantarell's
  /// and DejaVu Sans'): give those fonts their capital H's height. A test
  /// can hold a design system's constant to its bundled font with it:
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

/// The render object of [RawCapCenter]: keeps its child's size and
/// paints it moved up or down so that its one-line label's capitals sit on
/// the box's middle.
///
/// Public, as [RenderBaseline] is [Baseline]'s, so that a check reading the
/// drawn pixels (`DesignLabelCheck` in `package:ui_core_test`) can find
/// the cap center a label is drawn in and
/// read the factor it centres by ([effectiveCapHeightFactor]). A design
/// system writes [RawCapCenter], never this.
///
/// Its baseline is the label's as drawn, the child's moved with it, so a
/// [Row] aligned by [CrossAxisAlignment.baseline] lines up the drawn label
/// with its neighbours.
///
/// The move is worked out where it is used (paint, hit testing, transforms),
/// after any layout of the label below it: a label whose text changes inside
/// a box of fixed size lays out again without this one. The label's baseline
/// is measured once for each layout of its line and kept between those uses;
/// this box lays out again when the system's fonts change, as the label
/// does.
///
/// {@category Styles & themes}
class RenderCapCenter extends RenderProxyBox
    with RelayoutWhenSystemFontsChangeMixin {
  /// Draws its child's label with its capitals on its middle, found by the
  /// label's family ([RawCapCenter]): in [typefaces], then
  /// [RawCapCenter.knownCapHeights], then [capHeightFactor], then the platform
  /// font's.
  RenderCapCenter({this._capHeightFactor, this._typefaces = const []});

  double? _capHeightFactor;

  /// The factor for a label whose family neither [typefaces] nor
  /// [RawCapCenter.knownCapHeights] lists ([RawCapCenter.capHeightFactor]);
  /// null: the platform font's.
  double? get capHeightFactor => _capHeightFactor;
  set capHeightFactor(double? value) {
    if (value == _capHeightFactor) return;
    _capHeightFactor = value;
    _changed();
  }

  List<RawTypeface> _typefaces;

  /// The typefaces in use ([RawTypefaceScope.typefaces]).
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

  /// The factor the label is centred by: its family's ([typefaces], then
  /// [RawCapCenter.knownCapHeights]), else [capHeightFactor], else the
  /// platform font's.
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
    final one = isOneLine(line) || laysOneLine(line);
    return _caps = one ? drawnCaps(line, _factorFor(_familyOf(line))) : null;
  }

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

  @override
  void performLayout() {
    _forget();
    super.performLayout();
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
    final shift = size.height / 2 - (top + base) / 2;
    return shift.isFinite ? shift : 0;
  }

  // [_shift] for a box [height] high, from what may be read while an
  // ancestor lays out: Flutter's debug check then allows no box's size but
  // this one's, so the label's lines are told from its constraints, not its
  // size, as [isOneLine] and [laysOneLine] tell them. Not kept: an ancestor
  // asks once for each layout.
  double _laidShift(double height) {
    final child = this.child;
    if (child == null || !child.hasSize) return 0;
    final p = labelLine(child);
    if (p == null || !_oneLine(p)) return 0;
    final caps = drawnCaps(p, _factorFor(_familyOf(p)));
    if (caps == null) return 0;
    final toChild = p.getTransformTo(child);
    final top = MatrixUtils.transformPoint(toChild, Offset(0, caps.top)).dy;
    final base = MatrixUtils.transformPoint(
      toChild,
      Offset(0, caps.baseline),
    ).dy;
    final shift = height / 2 - (top + base) / 2;
    return shift.isFinite ? shift : 0;
  }

  // Whether [line] is one line, as [isOneLine] or [laysOneLine] says, read
  // without its size: a paragraph that lays out more than one line is one
  // line high only in a box less than one and a half lines high; an
  // editable of one line, in such a box.
  static bool _oneLine(RenderBox line) => switch (line) {
    final RenderParagraph p when !holdsWidgets(p) =>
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
    return own == null ? null : own + _laidShift(size.height);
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

/// What a design system wraps each label slot in: a [Text] or [RichText]
/// child has its capitals centred on its box ([RawCapCenter], by the label's
/// own family); any other child (an icon beside text in a [Row], a picture)
/// is drawn as given.
///
/// So a part whose label an app may give as text or as a widget
/// (`labelWidget`) centres the text and leaves the widget alone.
///
/// ```dart
/// const RawLabel(child: Text('Save'))
/// ```
///
/// {@category Styles & themes}
class RawLabel extends StatelessWidget {
  /// Wraps [child], a label slot's content.
  const RawLabel({super.key, required this.child, this.capHeightFactor});

  /// The label: text is cap-centred, anything else drawn as given.
  final Widget child;

  /// [RawCapCenter.capHeightFactor] for text in a family no scope or table
  /// lists; null: the platform font's.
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
