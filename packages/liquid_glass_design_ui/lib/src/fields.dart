import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'alert.dart' show glassDimDark, glassDimLight;
import 'bar.dart' show GlassBarPlace, GlassNavigationBar, inGlassBar;
import 'built_in_words.dart';
import 'button.dart';
import 'change.dart';
import 'desk_menu.dart' show ShortcutKeySign;
import 'edit_menu.dart' show GlassEditMenu;
import 'faint.dart';
import 'glass.dart';
import 'group.dart';
import 'hover.dart' show presentsAsDesktop;
import 'laws.dart';
import 'motion.dart';
import 'ring.dart';
import 'run.dart';
import 'scroll_edge.dart';
import 'tone.dart';
import 'tones.dart';

// Sizes and colours are measured on Apple's own fields and steppers, iOS 27.2.

/// How a [GlassTextField] lies on what is behind it.
enum GlassTextFieldStyle {
  /// A capsule that takes a step of light from what is behind it, or gives one in the dark, as Apple's field in an alert does. Reads on glass
  /// and on a page alike.
  ///
  /// The step is taken from what is painted under the field in the same layer: an [Opacity] that fades the field should fade what it lies on
  /// with it, not the field alone.
  filled,

  /// A white box with a hairline round it and small corners, as Apple's field laid on a page (SwiftUI's rounded border style).
  bordered,

  // Measured on TextField and a vertical one of three to six lines in a Form, on an iPhone 16e, iOS
  // 27.2.
  /// No box: the words alone, as SwiftUI's TextField in a Form's row. It lies in a [GlassListSection] as a row does, the card its box: its
  /// words at the row's inset, 20 points beside them and 15 over and under (a row 52 points high for one line at 17 points, 96 for three).
  plain,
}

// A filled field moves what is behind it by the same steps whatever that is, as Apple's field in an alert does: 31 darker in the light, 28
// lighter in the dark, with more contrast and with less transparency alike (Apple's against our glass without the field, beside the words:
// -30.2 to -31.0 and +27.8 to +28.9; on an alert over a white page 233 to 202, over black 32 to 60).
const _darker = 31, _lighter = 28;
final _letter = RegExp(r'\p{L}', unicode: true);

/// The direction of the first letter in [words] (Hebrew, Arabic and the other right-to-left scripts' blocks), null when there is none.
/// Lists share it; the library exports it not.
TextDirection? firstLetterWay(String words) {
  final letter = _letter.firstMatch(words)?.group(0);
  if (letter == null) return null;
  final c = letter.runes.first;
  final back =
      (c >= 0x0590 && c <= 0x08FF) ||
      (c >= 0xFB1D && c <= 0xFDFF) ||
      (c >= 0xFE70 && c <= 0xFEFF) ||
      (c >= 0x10800 && c <= 0x10FFF) ||
      (c >= 0x1E800 && c <= 0x1EFFF);
  return back ? TextDirection.rtl : TextDirection.ltr;
}

// A bordered field: white or black, with a hairline of one device pixel round it.
const _paper = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
);
const _line = Tones(
  Color(0xFFCCCCCC),
  Color(0xFF333333),
  Color(0xFFCCCCCC),
  Color(0xFF333333),
);
// Off, a bordered field keeps its words and its line and only its paper greys a little, as Apple's does (250 and 5, the same with more
// contrast and with less transparency).
const _paperOff = Tones(
  Color(0xFFFAFAFA),
  Color(0xFF050505),
  Color(0xFFFAFAFA),
  Color(0xFF050505),
);
// Words that stand for what is to be typed: Apple's placeholder grey, much darker with more contrast.
// With more contrast 4.5:1 at the least on a field, the filled one included.
const _hint = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xCC3C3C43),
  Color(0x8CEBEBF5),
);
// The search field's placeholder on its glass.
const _second = Tones(
  Color(0x8C3C3C43),
  Color(0x61EBEBF5),
  Color(0xB53C3C43),
  Color(0x85EBEBF5),
);

const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

TextStyle _wordsIn(Color ink) => TextStyle(
  fontSize: 17,
  height: 1.2,
  fontWeight: FontWeight.w400,
  color: ink,
  decoration: TextDecoration.none,
);

/// Shows the ring only where the keyboard brought the focus: a field typed in after a tap shows its caret alone.
///
/// The first answer after the focus came decides, and holds while the field keeps the focus: the keys typed later bring no ring, and a press
/// that moves the caret (or the tap the web's semantics send as a field takes the focus) takes none away.
mixin _KeyRing<T extends StatefulWidget> on State<T> {
  bool ringed = false;
  bool? _byKey;
  late final RawFocusShown _shown;

  @override
  void initState() {
    super.initState();
    _shown = RawFocusShown((shown) {
      final ring = _byKey ??= shown;
      if (ring != ringed && mounted) setState(() => ringed = ring);
    });
  }

  /// For a [Focus.onFocusChange] round the field.
  void focusChanged(bool on) {
    _byKey = null;
    _shown.onFocusChange(on);
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }
}

/// A field to type in: one line, several ([maxLines]), or a password ([obscureText]).
///
/// It is not glass: as on Apple's, what is read and typed lies on a plain surface. [GlassTextFieldStyle.filled] is a soft grey capsule that reads on
/// glass and on a page; [GlassTextFieldStyle.bordered] a white box with a hairline. The caret and the selection take the page's accent
/// ([GlassScope.accentOf]); the ring shows only when the keyboard brought the focus. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassTextField(hintText: 'Name', onChanged: (name) => setState(() => this.name = name))
/// ```
class GlassTextField extends StatefulWidget {
  /// Creates a text field.
  const GlassTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.fieldStyle = GlassTextFieldStyle.filled,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints = const [],
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.brightness,
  });

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Words shown while it is empty, in a faint grey; a screen reader hears them as the field's hint.
  final String? hintText;

  /// A soft grey capsule, or a white box with a hairline.
  final GlassTextFieldStyle fieldStyle;

  /// Whether it can be used; it is faint when not.
  final bool enabled;

  /// Whether its text can be selected but not changed.
  final bool readOnly;

  /// Whether its text is hidden, as a password's. Such a field has one line.
  final bool obscureText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard begins words.
  final TextCapitalization textCapitalization;

  /// Run on every change.
  final List<TextInputFormatter>? inputFormatters;

  /// What the platform's autofill may put in it.
  final Iterable<String> autofillHints;

  /// The most lines it shows before it scrolls; null to grow with its text.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// The most characters it takes.
  final int? maxLength;

  /// Called on every change of its text.
  final ValueChanged<String>? onChanged;

  /// Called by the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing is done.
  final VoidCallback? onEditingComplete;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Comes before the text, such as a small icon.
  final Widget? leading;

  /// Comes after the text, such as a button that clears it.
  final Widget? trailing;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(EnumProperty('fieldStyle', fieldStyle))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _GlassTextFieldState extends State<GlassTextField> with _KeyRing {
  TextEditingController? _own;
  TextEditingController get _words =>
      widget.controller ?? (_own ??= TextEditingController());
  // The direction of the words' first letter, null while they have none.
  TextDirection? _wordsWay;

  @override
  void initState() {
    super.initState();
    _words.addListener(_reword);
    _wordsWay = firstLetterWay(_words.text);
  }

  @override
  void didUpdateWidget(GlassTextField old) {
    super.didUpdateWidget(old);
    final was = old.controller ?? _own;
    if (was == _words) return;
    was?.removeListener(_reword);
    _words.addListener(_reword);
    _wordsWay = firstLetterWay(_words.text);
  }

  void _reword() {
    final way = firstLetterWay(_words.text);
    if (way != _wordsWay) setState(() => _wordsWay = way);
  }

  @override
  void dispose() {
    _words.removeListener(_reword);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bordered = widget.fieldStyle == GlassTextFieldStyle.bordered,
        plain = widget.fieldStyle == GlassTextFieldStyle.plain;
    final single = widget.maxLines == 1, faint = !widget.enabled && !bordered;
    // Apple's: a box of 34 points with corners of 5 and 8 points beside the words; on glass a capsule of 48 with 16 beside them; in a row
    // nothing, the ring of the keys' focus round the row.
    final shape = bordered
        ? const GlassShape.rounded(5)
        : plain
        ? const GlassShape.rounded(12)
        : single
        ? const GlassShape.capsule()
        : const GlassShape.rounded(24);
    // A bordered box keeps 4.3 points above and below its line, 34 high at least, so it grows with the text as Apple's does: 34, 36, 42, 48, 56
    // and 72 at 17, 23, 28, 33, 40 and 53 points (at six text sizes); with more lines 3.2 points (72.3 for three at 17).
    final room = bordered
        ? EdgeInsets.symmetric(horizontal: 8, vertical: single ? 4.3 : 3.2)
        : plain
        ? const EdgeInsets.symmetric(horizontal: 20, vertical: 15)
        : const EdgeInsets.symmetric(horizontal: 16, vertical: 13.8);
    // Apple's lines stand 1.12 times their size and 3.1 points apart, more than the font's own: 22 at 17 points, 29.1 at 23, 34.3 at
    // 28. One line keeps the font's.
    final size = MediaQuery.textScalerOf(context).scale(17),
        apart = single ? null : (1.12 * size + 3.1) / size;
    final accent = GlassScope.accentOf(context),
        dpr = MediaQuery.devicePixelRatioOf(context),
        page = Directionality.of(context);
    // Apple's fields set their words in the words' own direction, the first letter's (NSWritingDirection.natural: Unicode's rules P2 and P3):
    // English words start on the left of a right-to-left page and keep their full stop at the end. An empty field takes its hint's direction;
    // dots, digits and signs follow the page. The leading and trailing parts stay where the page puts them.
    final way = widget.obscureText
        ? page
        : _wordsWay ??
              (_words.text.isEmpty
                  ? firstLetterWay(widget.hintText ?? '')
                  : null) ??
              page;
    Widget field = TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = Color.lerp(_black, _white, dark)!;
        return RawTextField(
          controller: _words,
          textDirection: way,
          focusNode: widget.focusNode,
          hintText: widget.hintText,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          obscureText: widget.obscureText,
          autofocus: widget.autofocus,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          inputFormatters: widget.inputFormatters,
          autofillHints: widget.autofillHints,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          onEditingComplete: widget.onEditingComplete,
          style: _wordsIn(ink).copyWith(height: apart),
          cursorColor: accent,
          selectionControls: _knobs(
            accent,
            Directionality.of(context),
            RawPlatformScope.of(context),
          ),
          contextMenuBuilder: _editMenu(widget.brightness),
          cursorWidth: 2,
          cursorRadius: const Radius.circular(1),
          selectionColor: accent.withValues(alpha: .25),
          keyboardAppearance: dark > .5 ? Brightness.dark : Brightness.light,
          // Off, a filled field's words go faint and its steps half as far, as Faint eases (a layer of its own round the fill would hide
          // from it what lies behind it).
          builder: (context, details) => Eased(
            to: faint ? .5 : 1,
            seconds: Moves.of(context) == Moves.none ? 0 : GlassChange.duration,
            curve: Curves.easeInOut,
            builder: (context, strength, child) => CustomPaint(
              painter: _FieldPainter(
                shape,
                bordered ? 0 : dark,
                plain ? 0 : strength,
                bordered
                    ? (widget.enabled ? _paper : _paperOff).at(dark, strong)
                    : null,
                bordered ? _line.at(dark, strong) : null,
                dpr,
              ),
              foregroundPainter: ringed ? RingPainter(accent, shape) : null,
              child: child,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: bordered ? 34 : (plain ? 52 : 48),
              ),
              child: Padding(
                padding: room,
                child: Faint(
                  off: faint,
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: 17,
                      color: ink,
                      applyTextScaling: true,
                    ),
                    child: Row(
                      crossAxisAlignment: single
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        ?widget.leading,
                        Expanded(
                          child: Directionality(
                            textDirection: way,
                            child: RawTextFieldHint(
                              field: details,
                              hint: Text(
                                widget.hintText ?? '',
                                style: TextStyle(color: _hint.at(dark, strong)),
                              ),
                            ),
                          ),
                        ),
                        ?widget.trailing,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    // A node of its own, whatever lies round it: a field merged into its neighbours, or into a stack it shares, is heard as part of them, and
    // on the web keys don't reach it.
    field = Semantics(
      container: true,
      label: widget.semanticLabel,
      child: field,
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: focusChanged,
      child: field,
    );
  }
}

class _FieldPainter extends CustomPainter {
  const _FieldPainter(
    this.shape,
    this.dark,
    this.strength,
    this.fill,
    this.line,
    this.dpr,
  );

  final GlassShape shape;
  // How far to the dark the filled field's steps have gone, 0 to 1, and how much of them it takes (half when off).
  final double dark, strength;
  // A bordered field's paper; a filled field has none and moves what is behind it instead.
  final Color? fill;
  final Color? line;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.path(Offset.zero & size),
        fill = this.fill,
        line = this.line;
    if (fill != null) {
      canvas.drawPath(path, Paint()..color = fill);
    } else {
      // A difference with a grey takes that grey from every channel (what is behind is lighter than it in the light), a sum adds it.
      final down = (_darker * (1 - dark) * strength).round(),
          up = (_lighter * dark * strength).round();
      if (down > 0) {
        canvas.drawPath(
          path,
          Paint()
            ..color = Color.fromARGB(255, down, down, down)
            ..blendMode = BlendMode.difference,
        );
      }
      if (up > 0) {
        canvas.drawPath(
          path,
          Paint()
            ..color = Color.fromARGB(255, up, up, up)
            ..blendMode = BlendMode.plus,
        );
      }
    }
    if (line == null) return;
    // One device pixel, inside the outline.
    final w = 1 / dpr;
    canvas.drawPath(
      shape.path((Offset.zero & size).deflate(w / 2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..color = line,
    );
  }

  @override
  bool shouldRepaint(_FieldPainter old) =>
      old.shape != shape ||
      old.dark != dark ||
      old.strength != strength ||
      old.fill != fill ||
      old.line != line ||
      old.dpr != dpr;
}

/// Small marks drawn as lines: a lens, a cross in a disc, a cross, a minus and a plus.
enum _Glyph { lens, clear, cross, minus, plus }

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color, [this.hole]);

  final _Glyph glyph;
  final Color color;
  final Color? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide, c = size.center(Offset.zero);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    switch (glyph) {
      case _Glyph.lens:
        pen.strokeWidth = s * .11;
        final r = s * .3, o = c + Offset(-s * .07, -s * .07);
        canvas
          ..drawCircle(o, r, pen)
          ..drawLine(
            o + Offset(r, r) * .7071,
            c + Offset(s * .38, s * .38),
            pen,
          );
      case _Glyph.clear:
        canvas.drawCircle(c, s / 2, Paint()..color = color);
        pen
          ..strokeWidth = s * .11
          ..color = hole ?? _white;
        final d = s * .19;
        canvas
          ..drawLine(c + Offset(-d, -d), c + Offset(d, d), pen)
          ..drawLine(c + Offset(d, -d), c + Offset(-d, d), pen);
      case _Glyph.cross:
        pen.strokeWidth = s * .085;
        final d = s * .3;
        canvas
          ..drawLine(c + Offset(-d, -d), c + Offset(d, d), pen)
          ..drawLine(c + Offset(d, -d), c + Offset(-d, d), pen);
      case _Glyph.minus || _Glyph.plus:
        pen.strokeWidth = s * .11;
        final d = s / 2 - pen.strokeWidth / 2;
        canvas.drawLine(c + Offset(-d, 0), c + Offset(d, 0), pen);
        if (glyph == _Glyph.plus) {
          canvas.drawLine(c + Offset(0, -d), c + Offset(0, d), pen);
        }
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color || old.hole != hole;
}

Widget _glyph(_Glyph glyph, Color color, double size, [Color? hole]) =>
    SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _GlyphPainter(glyph, color, hole)),
    );

// Apple's search bar grows its words with the text up to 20.6 points, x1.21 of 17.
const _searchMost = 20.6 / 17;

/// A search field of glass, as Apple's at the foot of a screen: a capsule with a lens, a button that clears what is typed, and while it is
/// in use a round button beside it that ends the search.
///
/// The round button grows out of the field as it comes and flows back into it as it goes: that is its one change of shape. The field itself
/// presses like a button until it has the keyboard. As Apple's search bar, it keeps its height at every text size and its words grow only
/// a little: to 20.6 points at most. Put it where the keyboard leaves it seen (an app's own padding by [MediaQueryData.viewInsets]). In a
/// [GlassNavigationBar] it is as high as the bar's buttons, 44 points, as an iPad's search field in the bar. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassSearchField(onChanged: (words) => setState(() => query = words), onClose: () => setState(() => query = ''))
/// ```
class GlassSearchField extends StatefulWidget {
  /// Creates a search field.
  const GlassSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onClose,
    this.closeLabel,
    this.clearLabel,
    this.enabled = true,
    this.autofocus = false,
    this.kind = GlassKind.regular,
    this.brightness,
  });

  /// The words searched for; the field keeps its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Shown while it is empty; "Search", in the app's language, when null.
  final String? hintText;

  /// Called on every change of the words.
  final ValueChanged<String>? onChanged;

  /// Called by the keyboard's search key.
  final ValueChanged<String>? onSubmitted;

  /// Called when the search ends: by the round button beside the field, or Escape. The words are cleared and the keyboard leaves first.
  /// Without it there is no round button, and Escape clears the words.
  final VoidCallback? onClose;

  /// What a screen reader calls the round button; "Close", in the app's language, when null.
  final String? closeLabel;

  /// What a screen reader calls the button that clears the words; "Clear text", in the app's language, when null.
  final String? clearLabel;

  /// Whether it can be used; it is faint when not.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  State<GlassSearchField> createState() => _GlassSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(EnumProperty('kind', kind));
  }
}

// How long the field takes to make room for its round button, and to take it back, in seconds, on an ease-out: Apple's field moves so,
// both ways, as the keyboard comes and goes. Quick at first, so the button comes out of the field where it will stay.
const _roomTime = .23;

class _GlassSearchFieldState extends State<GlassSearchField> with _KeyRing {
  String get _hint =>
      widget.hintText ?? RawWidgetsLocalizations.of(context).searchFieldLabel;

  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  bool _focused = false;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'GlassSearchField'));

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.onChanged?.call('');
  }

  void _close() {
    _focus.unfocus();
    if (_text.text.isNotEmpty) _clear();
    widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) {
    final close = widget.onClose;
    // In a bar as high as its buttons (the field 240 by 44 in an iPad's toolbar, 10 from the top as the keys' capsule).
    final high = inGlassBar(context) ? GlassBarPlace.top.height : 48.0;
    // Its height is known before it is laid out, so the room for the round button opens inside it alone: the page around it keeps its layout
    // and its picture, and the other glass on the page keeps its backdrop. Apple's bar keeps its 48 points at every text size, and its words
    // and lens grow with the text only up to 20.6 points (x1.21, reached by xxxLarge and kept to accessibility 5).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _searchMost,
      child: Faint(
        off: !widget.enabled,
        child: SizedBox(
          width: double.infinity,
          height: high,
          child: RepaintBoundary(
            child: GlassGroup(
              // Apple's: 12 points between the field and its round button. Its button comes out of it without leaning it: Apple's search bar
              // moves its field one way only.
              spacing: 12,
              lean: false,
              child: Row(
                children: [
                  Expanded(child: _field(context)),
                  if (close != null)
                    // The field gives up room as the round button comes out of it; the glass is drawn by the group, so nothing here clips it.
                    Eased(
                      to: _focused ? 1 : 0,
                      seconds: Moves.of(context) == Moves.none ? 0 : _roomTime,
                      curve: Curves.easeOutCubic,
                      builder: (context, t, child) => SizedBox(
                        width: t * (high + 12),
                        height: high,
                        child: OverflowBox(
                          alignment: AlignmentDirectional.centerEnd,
                          minWidth: high + 12,
                          maxWidth: high + 12,
                          child: child,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 12),
                        child: GlassButton.round(
                          onPressed: widget.enabled ? _close : null,
                          diameter: high,
                          kind: widget.kind,
                          brightness: widget.brightness,
                          shown: _focused,
                          semanticLabel:
                              widget.closeLabel ??
                              RawWidgetsLocalizations.of(context)
                                  .closeButtonLabel,
                          icon: Builder(
                            builder: (context) => _glyph(
                              _Glyph.cross,
                              IconTheme.of(context).color ?? _black,
                              24,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(BuildContext context) => TonesChange(
    brightness: widget.brightness,
    builder: (context, dark, strong) {
      // Clear glass is dark for everyone who asks for less transparency or more contrast: its words turn light then, as a button's do.
      final shade =
          widget.kind == GlassKind.clear &&
          (GlassScope.highContrastOf(context) ||
              GlassScope.reduceTransparencyOf(context));
      final light = shade ? 1.0 : dark,
          ink = Color.lerp(_black, _white, light)!,
          accent = GlassScope.accentOf(context);
      final grow = MediaQuery.textScalerOf(context).scale(17) / 17;
      return Glass(
        kind: widget.kind,
        brightness: widget.brightness,
        touch: _focused || !widget.enabled ? null : const GlassTouch(),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: (on) {
            focusChanged(on);
            if (on != _focused) setState(() => _focused = on);
          },
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape):
                  widget.onClose == null ? _clear : _close,
            },
            child: CustomPaint(
              foregroundPainter: ringed
                  ? RingPainter(accent, const GlassShape.capsule())
                  : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14, end: 12),
                  child: Row(
                    spacing: 8,
                    children: [
                      ExcludeSemantics(
                        child: _glyph(_Glyph.lens, ink, 20 * grow),
                      ),
                      Expanded(
                        child: Semantics(
                          container: true,
                          child: RawTextField(
                            controller: _text,
                            focusNode: _focus,
                            hintText: _hint,
                            enabled: widget.enabled,
                            autofocus: widget.autofocus,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.search,
                            onChanged: widget.onChanged,
                            onSubmitted: widget.onSubmitted,
                            style: _wordsIn(ink),
                            cursorColor: accent,
                            selectionControls: _knobs(
                              accent,
                              Directionality.of(context),
                              RawPlatformScope.of(context),
                            ),
                            contextMenuBuilder: _editMenu(widget.brightness),
                            cursorWidth: 2,
                            cursorRadius: const Radius.circular(1),
                            selectionColor: accent.withValues(alpha: .25),
                            keyboardAppearance: light > .5
                                ? Brightness.dark
                                : Brightness.light,
                            builder: (context, details) => Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 13.8,
                              ),
                              child: RawTextFieldHint(
                                field: details,
                                // The secondary tone, a step from the glass under it; on clear glass made dark, the dark one.
                                hint: GlassWords(
                                  brightness: shade
                                      ? Brightness.dark
                                      : widget.brightness,
                                  child: DefaultGlassTextTone(
                                    tone: GlassTextTone.secondary,
                                    child: Text(_hint),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      ListenableBuilder(
                        listenable: _text,
                        builder: (context, _) =>
                            _text.text.isEmpty || !widget.enabled
                            ? const SizedBox.shrink()
                            : Semantics(
                                container: true,
                                button: true,
                                label:
                                    widget.clearLabel ??
                                    BuiltInWords.of(context).clearText ??
                                    RawWidgetsLocalizations.of(context)
                                        .clearButtonTooltip,
                                onTap: _clear,
                                child: ExcludeSemantics(
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: _clear,
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: _glyph(
                                          _Glyph.clear,
                                          ink.withValues(alpha: .85),
                                          18 * grow,
                                          light > .5 ? _black : _white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A count to step up and down, as Apple's stepper: a grey capsule with a minus and a plus.
///
/// One keyboard stop: the arrows step it, Home and End go to the ends; a screen reader hears its value and can raise or lower it. A finger
/// held on a half steps again and again. The half that can go no further is faint. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassStepper(value: guests, min: 1, max: 12, semanticLabel: 'Guests', onChanged: (v) => setState(() => guests = v))
/// ```
class GlassStepper extends StatefulWidget {
  /// Creates a stepper.
  const GlassStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.brightness,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(step > 0);

  /// Where it stands, from [min] to [max].
  final double value;

  /// Called with the new value. It is faint and doesn't answer when null.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// How far one press goes.
  final double step;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How a screen reader says a value; the number when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<GlassStepper> createState() => _GlassStepperState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(DoubleProperty('step', step))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _GlassStepperState extends State<GlassStepper> {
  // Apple's stepper: 93 x 32 points; the fill a grey that lets the page through (226 on 242 in the light, 18 on black in the dark).
  static const _size = Size(93, 32);
  static const _trough = Tones(
    Color(0x1F767680),
    Color(0x26767680),
    Color(0x99767680),
    Color(0x66767680),
  );
  // A half held down: darker in the light; in the dark its grey goes, to the black of the page. With more contrast it darkens in both: light
  // 169 to 148 on 242, dark 47 to 26 on black (mapped onto our stills).
  static const _held = Tones(
    Color(0x4D767680),
    Color(0x00767680),
    Color(0xC4767680),
    Color(0x38767680),
  );
  static const _divider = Tones(
    Color(0x4D3C3C43),
    Color(0x4DEBEBF5),
    Color(0xB33C3C43),
    Color(0x8CEBEBF5),
  );
  // Held on a half, a finger steps after half a second and every half second, and from the sixth step on every tenth (Apple's).
  static const _pace = Duration(milliseconds: 500),
      _fast = Duration(milliseconds: 100),
      _slow = 6;

  bool? _up; // the half held down
  int _steps = 0; // how many times it has stepped
  Timer? _again;
  // The value last asked for, until the parent gives it back: steps held down may come faster than frames.
  double? _asked;

  bool _can(bool up, [double? value]) {
    final v = value ?? widget.value;
    return widget.onChanged != null && (up ? v < widget.max : v > widget.min);
  }

  void _go(bool up) {
    final v = _asked ?? widget.value;
    if (!_can(up, v)) return _stop();
    final next = up
        ? math.min(v + widget.step, widget.max)
        : math.max(v - widget.step, widget.min);
    _asked = next;
    widget.onChanged!(next);
  }

  @override
  void didUpdateWidget(GlassStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    _asked = null;
    if (widget.onChanged == null) _stop();
  }

  void _stop() => _hold(null);

  // The finger is on a half, or on none.
  void _hold(bool? up) {
    if (up == _up) return;
    _again?.cancel();
    _again = up == null ? null : Timer(_pace, _repeat);
    _steps = 0;
    if (mounted) setState(() => _up = up);
  }

  void _repeat() {
    _steps++;
    _go(_up!);
    if (_up != null) _again = Timer(_steps < _slow ? _pace : _fast, _repeat);
  }

  // The finger is at [at]: the half under it is held, one that can go no further aside.
  void _move(Offset at) {
    final up =
        (at.dx > _size.width / 2) !=
        (Directionality.of(context) == TextDirection.rtl);
    _hold((Offset.zero & _size).contains(at) && _can(up) ? up : null);
  }

  // Let go on a half that hasn't stepped yet, it steps once.
  void _lift() {
    if (_up case final up? when _steps == 0) _go(up);
  }

  late final _gestures = <Type, GestureRecognizerFactory>{
    _HoldRecognizer: GestureRecognizerFactoryWithHandlers<_HoldRecognizer>(
      () => _HoldRecognizer(debugOwner: this),
      (r) => r
        ..onMove = _move
        ..onLift = _lift
        ..onEnd = _stop,
    ),
  };

  @override
  void dispose() {
    _again?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Apple's stays 93 x 32 at every text size.
    final change = widget.onChanged, size = _size;
    // Off, it looks as it does on: Apple's stepper shows no change when disabled.
    return RawValueHandle(
      value: widget.value.clamp(widget.min, widget.max),
      min: widget.min,
      max: widget.max,
      step: widget.step,
      pageStep: widget.step,
      onChanged: change == null
          ? null
          : (v) => change(v.clamp(widget.min, widget.max)),
      semanticLabel: widget.semanticLabel,
      semanticFormatterCallback:
          widget.semanticFormatterCallback ??
          (v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v',
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: MouseCursor.defer,
      minimumSize: Size(size.width, 40),
      builder: (context, states) => TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) {
          final ink = Color.lerp(_black, _white, dark)!;
          // A half at its end greys its sign to Apple's tertiary grey, on or off (179 on 228 in the light, 84 on 18 in the dark, 95 and 152
          // with more contrast); off, the other signs stay as they are on.
          final end = (
            up: widget.value >= widget.max,
            down: widget.value <= widget.min,
          );
          Widget half(bool up) => Expanded(
            child: MouseRegion(
              cursor: _can(up) ? SystemMouseCursors.click : MouseCursor.defer,
              child: Center(
                child: _glyph(
                  up ? _Glyph.plus : _Glyph.minus,
                  (up ? end.up : end.down) ? _hint.at(dark, strong) : ink,
                  13.5,
                ),
              ),
            ),
          );
          return RawGestureDetector(
            excludeFromSemantics: true,
            gestures: change == null ? const {} : _gestures,
            child: CustomPaint(
              painter: _StepperPainter(
                _trough.at(dark, strong),
                _divider.at(dark, strong),
                _held.at(dark, strong),
                _up,
                Directionality.of(context),
              ),
              foregroundPainter: states.contains(WidgetState.focused)
                  ? RingPainter(
                      GlassScope.accentOf(context),
                      const GlassShape.capsule(),
                    )
                  : null,
              child: SizedBox.fromSize(
                size: size,
                child: Row(children: [half(false), half(true)]),
              ),
            ),
          );
        },
      ),
    );
  }
}

// A finger on a control of a page that may scroll, as Apple's takes it: at once where nothing else wants it, else once it has rested for a
// moment or is lifted. One that moves on before that scrolls the page.
class _HoldRecognizer extends PrimaryPointerGestureRecognizer {
  _HoldRecognizer({super.debugOwner})
    : super(
        deadline: const Duration(milliseconds: 150),
        postAcceptSlopTolerance: null,
      );

  // The finger is the control's and is there; it lifts; it is gone, lifted or lost to another.
  late ValueSetter<Offset> onMove;
  late VoidCallback onLift, onEnd;

  Offset _at = Offset.zero;
  bool _ours = false;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      event.buttons == kPrimaryButton &&
      state == GestureRecognizerState.ready &&
      super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _at = event.localPosition;
  }

  @override
  void didExceedDeadline() => resolve(GestureDisposition.accepted);

  @override
  void acceptGesture(int pointer) {
    super.acceptGesture(pointer);
    if (pointer != primaryPointer) return;
    _ours = true;
    onMove(_at);
  }

  @override
  void handlePrimaryPointer(PointerEvent event) {
    _at = event.localPosition;
    if (event is PointerUpEvent) {
      resolve(GestureDisposition.accepted);
      if (_ours) onLift();
    } else if (event is PointerCancelEvent) {
      resolve(GestureDisposition.rejected);
    } else if (_ours) {
      onMove(_at);
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    super.didStopTrackingLastPointer(pointer);
    _ours = false;
    onEnd();
  }

  @override
  String get debugDescription => 'hold';
}

class _StepperPainter extends CustomPainter {
  const _StepperPainter(this.fill, this.divider, this.held, this.up, this.way);

  final Color fill, divider, held;
  final bool? up;
  final TextDirection way;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ),
        up = this.up;
    if (up == null) {
      canvas.drawRRect(whole, Paint()..color = fill);
    } else {
      // The held half takes its own grey in place of the fill.
      final right = up == (way == TextDirection.ltr), half = size.width / 2;
      canvas
        ..save()
        ..clipRRect(whole)
        ..drawRect(
          Rect.fromLTWH(0, 0, half, size.height),
          Paint()..color = right ? fill : held,
        )
        ..drawRect(
          Rect.fromLTWH(half, 0, half, size.height),
          Paint()..color = right ? held : fill,
        )
        ..restore();
    }
    // Apple's line between the halves: three quarters of the height.
    final x = size.width / 2, h = size.height * .375;
    canvas.drawLine(
      Offset(x, size.height / 2 - h),
      Offset(x, size.height / 2 + h),
      Paint()
        ..color = divider
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_StepperPainter old) =>
      old.fill != fill ||
      old.divider != divider ||
      old.held != held ||
      old.up != up ||
      old.way != way;
}

// Apple's selection knobs on a phone or tablet (iOS 26.2): a dot 16 points across on a bar 2 points wide along the selection's edge,
// through its line; the dot's middle 5.33 points past the line, so that it covers 2.67 of it; round the dot a black shadow at .275,
// blurred by a sigma of 8 (fitted to the shot: rms 1.5 of 255). With the system's blue the dot is #146FE1 and the bar #136BD9, in light
// and dark alike; with an app's accent, the accent. Like iOS's they take no tap. A mouse's systems keep ui_core's (none).
const _knob = 16.0, _knobPast = 16 / 3;

// A field's edit menu: the system's where the field can show it (iOS), the glass one everywhere else.
EditableTextContextMenuBuilder _editMenu(Brightness? brightness) =>
    (context, state) => SystemContextMenu.isSupportedByField(state)
    ? RawTextField.defaultContextMenuBuilder(context, state)
    : GlassEditMenu.editableText(
        editableTextState: state,
        brightness: brightness,
      );

// The knob with its dot on top stands at the selection's start, on the right in right-to-left words, and Flutter calls
// the start's handle the right one there; the field's direction says which is which. The platform in force (a phone's
// look in a desktop's browser is a phone's), as ui_core's text field's own handles are.
TextSelectionControls _knobs(
  Color accent,
  TextDirection way,
  TargetPlatform platform,
) => switch (platform) {
  TargetPlatform.iOS ||
  TargetPlatform.android ||
  TargetPlatform.fuchsia => _Knobs.of(accent, way == TextDirection.rtl),
  final other => RawTextSelectionControls.platform(other),
};

class _Knobs extends RawTextSelectionControls {
  _Knobs(Color dot, Color bar, {required bool rtl})
    : super(
        handleSize: (line) => Size(_knob, line + _knob / 2 + _knobPast),
        handleAnchor: (type, line) => switch (type) {
          TextSelectionHandleType.collapsed => Offset(
            _knob / 2,
            line / 2 + _knob / 4 + _knobPast / 2,
          ),
          // The start's dot stands above the line, its bar down to the line's foot, where the anchor is.
          _ when (type == TextSelectionHandleType.left) != rtl => Offset(
            _knob / 2,
            line + _knob / 2 + _knobPast,
          ),
          // The end's bar runs from the line's top down to its dot under the line; the anchor is at the line's foot.
          _ => Offset(_knob / 2, line),
        },
        handleBuilder: (context, type, line) => switch (type) {
          // The caret has none on iOS; an empty box, so that the caret can still be dragged.
          TextSelectionHandleType.collapsed => const SizedBox.expand(),
          _ => CustomPaint(
            painter: _KnobPainter(
              dot,
              bar,
              top: (type == TextSelectionHandleType.left) != rtl,
            ),
          ),
        },
      );

  static final _made = <(Color, bool), _Knobs>{};

  static _Knobs of(Color accent, bool rtl) =>
      _made.putIfAbsent((accent, rtl), () {
        final system =
            accent == const Color(0xFF0088FF) ||
            accent == const Color(0xFF0091FF);
        return _Knobs(
          system ? const Color(0xFF146FE1) : accent,
          system ? const Color(0xFF136BD9) : accent,
          rtl: rtl,
        );
      });

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) => super.buildHandle(context, type, textLineHeight);
}

class _KnobPainter extends CustomPainter {
  _KnobPainter(this.dot, this.bar, {required this.top});

  final Color dot, bar;
  final bool top;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = Offset(
      size.width / 2,
      top ? _knob / 2 : size.height - _knob / 2,
    );
    canvas
      ..drawCircle(
        middle,
        _knob / 2,
        Paint()
          ..color = const Color(0x46000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawRect(
        Rect.fromLTRB(
          middle.dx - 1,
          top ? middle.dy : 0,
          middle.dx + 1,
          top ? size.height : middle.dy,
        ),
        Paint()..color = bar,
      )
      ..drawCircle(middle, _knob / 2, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.dot != dot || old.bar != bar || old.top != top;
}

// Checkboxes and radio buttons, as macOS 27.3 draws SwiftUI's (Toggle with the checkbox style, Picker with the radio group style;
// every number below is measured on Apple's).

/// How large a [GlassCheckbox] or a [GlassRadio] is drawn: the sizes of a Mac's controls.
enum GlassControlSize {
  /// A box of 12 points, words of 9.
  mini,

  /// A box of 14 points, words of 11.
  small,

  /// A box of 16 points, words of 13.
  regular,

  /// A box of 18 points, words of 13.
  large,
}

// One size's box: its side, its corners, the check's three points and stroke, the mixed state's bar, a chosen radio's dot, the words' size,
// the room between the box and its words, and the step from one radio to the next one under it.
class _Mark {
  const _Mark(
    this.box,
    this.corner,
    this.check,
    this.stroke,
    this.bar,
    this.dot,
    this.words,
    this.gap,
    this.step,
  );

  final double box, corner, stroke, dot, words, gap, step;
  final List<Offset> check;
  final Size bar;
}

const _marks = {
  GlassControlSize.mini: _Mark(
    12,
    3.64,
    [Offset(3.12, 6.66), Offset(5.44, 9.14), Offset(9.22, 3.63)],
    1.45,
    Size(5.4, 1.9),
    4,
    9,
    1,
    18,
  ),
  GlassControlSize.small: _Mark(
    14,
    4.76,
    [Offset(3.37, 7.61), Offset(6.05, 10.63), Offset(10.48, 3.94)],
    1.8,
    Size(6.46, 1.91),
    5,
    11,
    4,
    20.25,
  ),
  GlassControlSize.regular: _Mark(
    16,
    5.41,
    [Offset(4.04, 8.66), Offset(6.94, 12.06), Offset(11.76, 4.67)],
    1.96,
    Size(6.46, 1.95),
    5,
    13,
    5,
    22.5,
  ),
  GlassControlSize.large: _Mark(
    18,
    6.69,
    [Offset(4.21, 10.06), Offset(7.64, 14.09), Offset(13.6, 4.89)],
    2.24,
    Size(7.83, 1.91),
    5,
    13,
    5,
    24,
  ),
};

// Apple's greys here are black or white at a share, so they read on any page: a box 10 % (5 % off), a chosen box that can't be used 7.5 %
// (7 % in the dark), a chosen box in a window that is not the key one 14 %; its mark 87 %. Held, a box takes 10 % more. Words 85 %, off
// 26 % (25 % in the dark), as the mark of a box that can't be used.
const _boxGrey = Tones(
  Color(0x1A000000),
  Color(0x1AFFFFFF),
  Color(0x1A000000),
  Color(0x1AFFFFFF),
);
const _boxOff = Tones(
  Color(0x0D000000),
  Color(0x0DFFFFFF),
  Color(0x0D000000),
  Color(0x0DFFFFFF),
);
const _chosenOff = Tones(
  Color(0x13000000),
  Color(0x12FFFFFF),
  Color(0x13000000),
  Color(0x12FFFFFF),
);
const _chosenAway = Tones(
  Color(0x24000000),
  Color(0x24FFFFFF),
  Color(0x24000000),
  Color(0x24FFFFFF),
);
const _markAway = Tones(
  Color(0xDE000000),
  Color(0xDEFFFFFF),
  Color(0xDE000000),
  Color(0xDEFFFFFF),
);
const _held = Tones(
  Color(0x1A000000),
  Color(0x1AFFFFFF),
  Color(0x1A000000),
  Color(0x1AFFFFFF),
);
const _label = Tones(
  Color(0xD9000000),
  Color(0xD9FFFFFF),
  Color(0xD9000000),
  Color(0xD9FFFFFF),
);
const _labelOff = Tones(
  Color(0x42000000),
  Color(0x40FFFFFF),
  Color(0x42000000),
  Color(0x40FFFFFF),
);

// A Mac's blue for a chosen box (#3375F0, #397BF7 in the dark) when the app keeps the platform's accent; else the app's accent.
const _macBlue = Tones(
  Color(0xFF3375F0),
  Color(0xFF397BF7),
  Color(0xFF3375F0),
  Color(0xFF397BF7),
);

Color _chosen(BuildContext context, double dark, double strong) =>
    systemBlue(context)
    ? _macBlue.at(dark, strong)
    : accentTone(context, dark, strong);

// Whether the window is not the key one: a Mac greys its chosen boxes then. Only a Mac's own app; a web page or a phone keeps its colours.
mixin _KeyWindow<T extends StatefulWidget> on State<T>, WidgetsBindingObserver {
  bool _away = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _away =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.inactive;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final away = state == AppLifecycleState.inactive;
    if (away != _away) setState(() => _away = away);
  }

  bool get away => GlassCheckbox.debugKeyWindow == null
      ? _away && !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS
      : !GlassCheckbox.debugKeyWindow!;
}

/// A checkbox with its words beside it, as a Mac draws SwiftUI's `Toggle` in the checkbox style: a small rounded box, grey when clear,
/// in the accent colour with a white check when checked, or with a white bar when mixed.
///
/// A tap anywhere on the box or its words, or Space, checks or clears it. A mixed box ([value] null, with [tristate]) is checked by a tap,
/// as Apple's is: the user never makes a box mixed, the app does (a box that stands for several others, some of them checked). With
/// [onChanged] null it can't be used and greys. In a window that is not the key one a checked box greys, as a Mac's does.
///
/// ```dart
/// GlassCheckbox(value: remember, onChanged: (on) => setState(() => remember = on), label: const Text('Remember me'))
/// ```
class GlassCheckbox extends StatefulWidget {
  /// Creates a checkbox.
  const GlassCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.label,
    this.size = GlassControlSize.regular,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.brightness,
  }) : assert(tristate || value != null, 'only a tristate checkbox is mixed');

  /// Checked (true), clear (false) or mixed (null, with [tristate]).
  final bool? value;

  /// Called with the new value when it is tapped: true for a clear or a mixed box, false for a checked one. Null: it can't be used.
  final ValueChanged<bool>? onChanged;

  /// Whether [value] may be null, drawn mixed.
  final bool tristate;

  /// Its words, after the box (before it, right to left).
  final Widget? label;

  /// How large it is drawn.
  final GlassControlSize size;

  /// What a screen reader calls it; its [label]'s words when null.
  final String? semanticLabel;

  /// Its focus node, when the caller moves focus itself.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it is first shown.
  final bool autofocus;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// Draws every checkbox and radio button as in a key window (true) or not (false), whatever the platform says; null: the platform's.
  /// For tests and for pictures of the inactive state.
  @visibleForTesting
  @internal
  static bool? debugKeyWindow;

  @override
  State<GlassCheckbox> createState() => _GlassCheckboxState();
}

class _GlassCheckboxState extends State<GlassCheckbox>
    with WidgetsBindingObserver, _KeyWindow {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final value = widget.value,
        onChanged = widget.onChanged,
        mark = _marks[widget.size]!;
    return RawButton(
      onPressed: onChanged == null ? null : () => onChanged(value != true),
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      semanticLabel: widget.semanticLabel,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onStatesChanged: (states) {
        final focused = states.contains(WidgetState.focused);
        if (focused != _focused) setState(() => _focused = focused);
      },
      // The box keeps a Mac's size; what a tap or a click reaches grows to the least the platform's input needs, round the box and its words.
      // It keeps half of Apple's room to the next one over it and under it, so that one under another they stand Apple's step apart, or
      // further where what a tap reaches or the words need more.
      builder: (context, states, _) => RawTapTargetPadding(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: (mark.step - mark.box) / 2),
          child: TonesChange(
            brightness: widget.brightness,
            builder: (context, dark, strong) => _Labelled(
              mark: mark,
              off: onChanged == null,
              dark: dark,
              strong: strong,
              label: widget.label,
              box: Ring(
                shown: _focused,
                shape: GlassShape.rounded(mark.corner),
                child: CustomPaint(
                  size: Size.square(mark.box),
                  painter: _BoxPainter(
                    mark: mark,
                    round: false,
                    state: value == null
                        ? _Marked.mixed
                        : (value ? _Marked.on : _Marked.clear),
                    fill: _fill(
                      context,
                      value != false,
                      onChanged == null,
                      away,
                      dark,
                      strong,
                    ),
                    ink: _ink(onChanged == null, away, dark, strong),
                    held: states.contains(WidgetState.pressed)
                        ? _held.at(dark, strong)
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _fill(
  BuildContext context,
  bool chosen,
  bool off,
  bool away,
  double dark,
  double strong,
) => switch ((chosen, off)) {
  (false, false) => _boxGrey.at(dark, strong),
  (false, true) => _boxOff.at(dark, strong),
  (true, true) => _chosenOff.at(dark, strong),
  (true, false) when away => _chosenAway.at(dark, strong),
  (true, false) => _chosen(context, dark, strong),
};

Color _ink(bool off, bool away, double dark, double strong) => off
    ? _labelOff.at(dark, strong)
    : away
    ? _markAway.at(dark, strong)
    : const Color(0xFFFFFFFF);

/// A radio button with its words beside it, as a Mac draws one of SwiftUI's `Picker` in the radio group style: a small grey circle, in the
/// accent colour with a white dot when chosen.
///
/// It is one of the [RadioGroup] round it (a [GlassRadioGroup] lays several out as Apple's do): a tap anywhere on the circle or its words
/// chooses [value]; the arrow keys move the choice along the group. Off ([enabled] false, or its group off) it greys; in a window that is
/// not the key one a chosen circle greys, as a Mac's does.
///
/// ```dart
/// GlassRadio(value: Plan.monthly, label: const Text('Monthly'))
/// ```
class GlassRadio<T> extends StatefulWidget {
  /// Creates a radio button for [value].
  const GlassRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.size,
    this.focusNode,
    this.autofocus = false,
    this.brightness,
  });

  /// What it chooses.
  final T value;

  /// Its words, after the circle (before it, right to left).
  final Widget? label;

  /// Whether it can be chosen.
  final bool enabled;

  /// How large it is drawn; its [GlassRadioGroup]'s size when null, else regular.
  final GlassControlSize? size;

  /// Its focus node, when the caller moves focus itself.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it is first shown.
  final bool autofocus;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  State<GlassRadio<T>> createState() => _GlassRadioState<T>();
}

class _GlassRadioState<T> extends State<GlassRadio<T>>
    with WidgetsBindingObserver, _KeyWindow {
  FocusNode? _own;

  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'GlassRadio'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_RadioScope>();
    final mark =
        _marks[widget.size ?? scope?.size ?? GlassControlSize.regular]!;
    final registry = RadioGroup.maybeOf<T>(context);
    final enabled =
        widget.enabled && (scope?.enabled ?? true) && registry != null;
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: false,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: registry,
        enabled: enabled,
        builder: (context, radio) {
          final chosen = radio.value ?? false;
          // RawRadio takes the press where its child is hit: all over, the room between the circle and its words too, and round them to
          // the least the platform's input needs, the circle keeping a Mac's size.
          return Listener(
            behavior: HitTestBehavior.opaque,
            child: RawTapTargetPadding(
              alignment: AlignmentDirectional.centerStart,
              // Half of Apple's room to the next one over it and under it, as a checkbox keeps.
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: (mark.step - mark.box) / 2,
                ),
                child: TonesChange(
                  brightness: widget.brightness,
                  builder: (context, dark, strong) => _Labelled(
                    mark: mark,
                    off: !enabled,
                    dark: dark,
                    strong: strong,
                    label: widget.label,
                    box: Ring(
                      shown: radio.states.contains(WidgetState.focused),
                      child: CustomPaint(
                        size: Size.square(mark.box),
                        painter: _BoxPainter(
                          mark: mark,
                          round: true,
                          state: chosen ? _Marked.on : _Marked.clear,
                          fill: _fill(
                            context,
                            chosen,
                            !enabled,
                            away,
                            dark,
                            strong,
                          ),
                          ink: _ink(!enabled, away, dark, strong),
                          held: radio.downPosition != null && enabled
                              ? _held.at(dark, strong)
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// The size and the state a group gives its radio buttons.
class _RadioScope extends InheritedWidget {
  const _RadioScope({
    required this.size,
    required this.enabled,
    required super.child,
  });

  final GlassControlSize size;
  final bool enabled;

  @override
  bool updateShouldNotify(_RadioScope old) =>
      old.size != size || old.enabled != enabled;
}

/// Radio buttons that choose one value, laid out as a Mac lays out SwiftUI's `Picker` in the radio group style: its [label] first, then
/// the buttons one under another 22.5 points apart (at the regular size, or further where what a tap reaches or their words need more), or
/// side by side 8 points apart with [axis] horizontal.
///
/// Its [children] are usually [GlassRadio]s of the same type; it gives them its [size] and, when it is off, takes their choice away. One Tab
/// stop for the group; the arrow keys move the choice in the reading direction.
///
/// ```dart
/// GlassRadioGroup<Plan>(
///   groupValue: plan,
///   onChanged: (next) => setState(() => plan = next!),
///   label: const Text('Billing:'),
///   children: const [
///     GlassRadio(value: Plan.monthly, label: Text('Monthly')),
///     GlassRadio(value: Plan.yearly, label: Text('Yearly')),
///   ],
/// )
/// ```
class GlassRadioGroup<T> extends StatelessWidget {
  /// Creates a group of radio buttons.
  const GlassRadioGroup({
    super.key,
    required this.groupValue,
    required this.onChanged,
    required this.children,
    this.label,
    this.axis = Axis.vertical,
    this.size = GlassControlSize.regular,
    this.brightness,
  });

  /// The value chosen; null: none.
  final T? groupValue;

  /// Called with the value a radio button chooses. Null: the group can't be used and greys.
  final ValueChanged<T?>? onChanged;

  /// The radio buttons.
  final List<Widget> children;

  /// What the group asks, before the buttons (after them, right to left), on the first one's line.
  final Widget? label;

  /// One under another, or side by side.
  final Axis axis;

  /// How large its buttons are drawn.
  final GlassControlSize size;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final mark = _marks[size]!, onChanged = this.onChanged;
    // Each button keeps half of Apple's room over and under it: one under another they stand Apple's step apart, or as far as what a tap
    // reaches or their words need.
    final buttons = axis == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          )
        : Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: children);
    final label = this.label;
    return RadioGroup<T>(
      groupValue: groupValue,
      onChanged: onChanged ?? (_) {},
      child: _RadioScope(
        size: size,
        enabled: onChanged != null,
        child: RawRadioGroupTraversal<T>(
          child: label == null
              ? buttons
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    // Apple's: the question keeps its ink when the group is off.
                    TonesChange(
                      brightness: brightness,
                      builder: (context, dark, strong) =>
                          DefaultTextStyle.merge(
                            style: _words(mark, _label.at(dark, strong)),
                            child: label,
                          ),
                    ),
                    const SizedBox(width: 8),
                    buttons,
                  ],
                ),
        ),
      ),
    );
  }
}

enum _Marked { clear, on, mixed }

// A box's words: their line as tall as the box, so that a row of them is as tall as its box and a group's buttons stand Apple's step apart
// (22.5 points at the regular size) whatever the font.
TextStyle _words(_Mark mark, Color color) => TextStyle(
  fontSize: mark.words,
  height: mark.box / mark.words,
  leadingDistribution: TextLeadingDistribution.even,
  color: color,
  decoration: TextDecoration.none,
);

// A box (or a circle) and its words, the words' line in the middle of the box.
class _Labelled extends StatelessWidget {
  const _Labelled({
    required this.mark,
    required this.off,
    required this.dark,
    required this.strong,
    required this.label,
    required this.box,
  });

  final _Mark mark;
  final bool off;
  final double dark, strong;
  final Widget? label, box;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    if (label == null) return box!;
    // The box stands in the middle of the words' first line, as a Mac's does, however large the text and however many lines it takes.
    final line =
        MediaQuery.textScalerOf(context).scale(mark.words) /
        mark.words *
        mark.box;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: math.max(0, (line - mark.box) / 2)),
          child: box,
        ),
        SizedBox(width: mark.gap),
        Flexible(
          child: DefaultTextStyle.merge(
            style: _words(mark, (off ? _labelOff : _label).at(dark, strong)),
            child: label,
          ),
        ),
      ],
    );
  }
}

class _BoxPainter extends CustomPainter {
  const _BoxPainter({
    required this.mark,
    required this.round,
    required this.state,
    required this.fill,
    required this.ink,
    this.held,
  });

  final _Mark mark;
  final bool round;
  final _Marked state;
  final Color fill, ink;
  final Color? held;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = round
        ? RRect.fromRectAndRadius(rect, Radius.circular(size.width / 2))
        : RRect.fromRectAndRadius(rect, Radius.circular(mark.corner));
    canvas.drawRRect(shape, Paint()..color = fill);
    if (held case final held?) canvas.drawRRect(shape, Paint()..color = held);
    final paint = Paint()..color = ink;
    switch (state) {
      case _Marked.clear:
        break;
      case _Marked.on when round:
        canvas.drawCircle(rect.center, mark.dot / 2, paint);
      case _Marked.on:
        // Apple's check is drawn the same way round in either reading direction.
        final [a, b, c] = mark.check;
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..lineTo(b.dx, b.dy)
            ..lineTo(c.dx, c.dy),
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = mark.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      case _Marked.mixed:
        final bar = Rect.fromCenter(
          center: rect.center,
          width: mark.bar.width,
          height: mark.bar.height,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(bar, Radius.circular(mark.bar.height / 2)),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.mark != mark ||
      old.round != round ||
      old.state != state ||
      old.fill != fill ||
      old.ink != ink ||
      old.held != held;
}

// ---------------------------------------------------------------------------------------------------------------- search in a bar

// How long the bar and the page take to give way to the field and the results, and to come back: a quarter of a second, a
// design of our own.
const _swapTime = Duration(milliseconds: 250);

/// A top bar whose search button gives way to a search field across the bar, and a page whose place the results take while the search is on.
///
/// At rest [barBuilder]'s bar lies over [child]; give its search button the `open` it is handed. Then the bar fades out and a
/// [GlassSearchField] fades in on the bar's row, with the keyboard, and [resultsBuilder] takes the page's place. [child] stays built under
/// the results, so it keeps where it was scrolled to. The field's round button, or Escape, ends the search: the words are cleared, the bar
/// and the page fade back, and the keyboard goes back to where it was. Nothing changes shape: the bar and the field only fade.
///
/// As with a [GlassNavigationBar], the bar and the field lie over the top of the page and of the results, which pad themselves under them.
/// A [GlobalKey] reaches [GlassBarSearchState.open] and [GlassBarSearchState.close], for a keyboard shortcut. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassBarSearch(
///   barBuilder: (context, open) => GlassNavigationBar(
///     title: const Text('Places'),
///     trailing: [GlassButtonGroup(items: [GlassBarItem(icon: const Icon(Symbols.search), semanticLabel: 'Search', onPressed: open)])],
///   ),
///   resultsBuilder: (context, words) => PlaceList(places.where((place) => place.startsWith(words))),
///   child: const PlaceGrid(),
/// )
/// ```
class GlassBarSearch extends StatefulWidget {
  /// Creates it.
  const GlassBarSearch({
    super.key,
    required this.barBuilder,
    required this.resultsBuilder,
    required this.child,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onOpenChanged,
    this.closeLabel,
    this.enabled = true,
    this.kind = GlassKind.regular,
    this.brightness,
  });

  /// Builds the bar at rest, mostly a [GlassNavigationBar]. Its search button calls `open`, which starts the search; `open` is null while the
  /// search can't be used, so that the button is faint.
  final Widget Function(BuildContext context, VoidCallback? open) barBuilder;

  /// Builds what takes the page's place while the search is on, for the words typed so far (none at first).
  final Widget Function(BuildContext context, String words) resultsBuilder;

  /// The page under the bar.
  final Widget child;

  /// The words searched for; it keeps its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Shown in the field while it is empty; "Search", in the app's language, when null.
  final String? hintText;

  /// Called on every change of the words.
  final ValueChanged<String>? onChanged;

  /// Called by the keyboard's search key.
  final ValueChanged<String>? onSubmitted;

  /// Called as the search starts (true) and ends (false).
  final ValueChanged<bool>? onOpenChanged;

  /// What a screen reader calls the field's round button, which ends the search; "Close", in the app's language, when null.
  final String? closeLabel;

  /// Whether the search can be started; the bar's search button is faint when not.
  final bool enabled;

  /// Regular or clear glass for the field.
  final GlassKind kind;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  State<GlassBarSearch> createState() => GlassBarSearchState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(EnumProperty('kind', kind));
  }
}

/// The state of a [GlassBarSearch], which starts and ends the search.
///
/// ```dart
/// final search = GlobalKey<GlassBarSearchState>();
/// // GlassBarSearch(key: search, ...); then, for a shortcut such as Command-F:
/// search.currentState?.open();
/// ```
class GlassBarSearchState extends State<GlassBarSearch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _swap =
      AnimationController(vsync: this, duration: _swapTime)
        ..addStatusListener((status) {
          // Once the field and the results have faded out, they leave.
          if (status == AnimationStatus.dismissed && mounted) setState(() {});
        });
  late final CurvedAnimation _in = CurvedAnimation(
    parent: _swap,
    curve: Curves.easeInOut,
  );
  late final Animation<double> _out = ReverseAnimation(_in);
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  FocusNode? _back;
  bool _open = false;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'GlassBarSearch'));

  /// Whether the search is on.
  bool get isOpen => _open;

  /// Starts the search, as the bar's search button does, unless it can't be used.
  void open() {
    if (_open || !widget.enabled) return;
    _back = FocusManager.instance.primaryFocus;
    setState(() => _open = true);
    _swap.forward();
    // Once the field is built, it takes the keyboard.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _open) _focus.requestFocus();
    });
    widget.onOpenChanged?.call(true);
  }

  /// Ends the search, as the field's round button does: the words are cleared, and the keyboard goes back to where it was.
  void close() {
    if (!_open) return;
    _focus.unfocus();
    if (_text.text.isNotEmpty) {
      _text.clear();
      widget.onChanged?.call('');
    }
    setState(() => _open = false);
    _swap.reverse();
    final back = _back;
    _back = null;
    // Once the bar can be reached again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !_open &&
          back != null &&
          back.context != null &&
          back.canRequestFocus) {
        back.requestFocus();
      }
    });
    widget.onOpenChanged?.call(false);
  }

  @override
  void dispose() {
    _in.dispose();
    _swap.dispose();
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context),
        on = _open,
        shown = on || !_swap.isDismissed;
    return CallbackShortcuts(
      bindings: {
        if (on) const SingleActivator(LogicalKeyboardKey.escape): close,
      },
      child: TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) {
          // As under the bar: with less transparency or more contrast what scrolls under the field is blurred all but flat. The children have
          // keys, so that the bar keeps its state, and its buttons their focus, as the field and the results come and go.
          final dense = GlassScope.reduceTransparencyOf(context),
              contrast = GlassScope.highContrastOf(context);
          return Stack(
            children: [
              Positioned.fill(
                key: const ValueKey('page'),
                child: _Away(away: on, opacity: _out, child: widget.child),
              ),
              if (shown)
                Positioned.fill(
                  key: const ValueKey('results'),
                  child: _Away(
                    away: !on,
                    opacity: _in,
                    child: ListenableBuilder(
                      listenable: _text,
                      builder: (context, _) =>
                          widget.resultsBuilder(context, _text.text),
                    ),
                  ),
                ),
              Positioned(
                key: const ValueKey('bar'),
                left: 0,
                right: 0,
                top: 0,
                child: _Away(
                  away: on,
                  opacity: _out,
                  child: widget.barBuilder(
                    context,
                    widget.enabled ? open : null,
                  ),
                ),
              ),
              if (shown) ...[
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: safe.top + GlassScrollEdge.foot,
                  child: IgnorePointer(
                    child: FadeTransition(
                      opacity: _in,
                      child: GlassScrollEdge(
                        dark: dark,
                        flat: dense || contrast,
                        lift: contrast && !dense,
                      ),
                    ),
                  ),
                ),
                // The field lies on the bar's row, between the bar's sides, 20 points in.
                Positioned(
                  left: 20 + safe.left,
                  right: 20 + safe.right,
                  top: safe.top + (GlassBarPlace.top.height - 48) / 2,
                  child: _Away(
                    away: !on,
                    opacity: _in,
                    child: GlassSearchField(
                      controller: _text,
                      focusNode: _focus,
                      hintText: widget.hintText,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      onClose: close,
                      closeLabel: widget.closeLabel,
                      kind: widget.kind,
                      brightness: widget.brightness,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

// What has given way, or is coming: faded as far as [opacity] says, and while [away] neither touched, reached by the keyboard, heard nor
// ticking.
class _Away extends StatelessWidget {
  const _Away({required this.away, required this.opacity, required this.child});

  final bool away;
  final Animation<double> opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: away,
    child: ExcludeFocus(
      excluding: away,
      child: ExcludeSemantics(
        excluding: away,
        child: TickerMode(
          enabled: !away,
          child: FadeTransition(opacity: opacity, child: child),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------------------------------------------- command palette

/// One command of a [GlassCommandPalette].
///
/// ```dart
/// GlassCommand(
///   label: 'New Album',
///   icon: const Icon(Symbols.add_photo_alternate),
///   shortcut: const SingleActivator(LogicalKeyboardKey.keyN, meta: true, shift: true),
///   keywords: const ['create', 'folder'],
///   onSelected: newAlbum,
/// )
/// ```
@immutable
class GlassCommand {
  /// A command named [label], with an [icon] before it and the [shortcut] that does it too at its end.
  const GlassCommand({
    required this.label,
    this.icon,
    this.shortcut,
    this.keywords = const [],
    required this.onSelected,
    this.destructive = false,
  });

  /// What it says, and what a screen reader says.
  final String label;

  /// Comes before the [label].
  final Widget? icon;

  /// The keys that do it too, shown at the end of its row as a Mac shows them (⇧⌘N), and told to a screen reader. Only shown:
  /// binding them is the app's.
  final SingleActivator? shortcut;

  /// Other words it is found by.
  final List<String> keywords;

  /// Called when it is chosen. It is grey, passed over by the arrows and can't be chosen when null.
  final VoidCallback? onSelected;

  /// Whether it destroys something: it is red.
  final bool destructive;
}

// The commands that have each typed word in their label or keywords; those whose label starts with what was typed come first.
List<GlassCommand> _found(List<GlassCommand> all, String typed) {
  final start = typed.trim().toLowerCase(),
      words = start.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return all;
  final hits = [
    for (final c in all)
      if (words.every(
        [c.label, ...c.keywords].join(' ').toLowerCase().contains,
      ))
        c,
  ];
  return [
    ...hits.where((c) => c.label.toLowerCase().startsWith(start)),
    ...hits.where((c) => !c.label.toLowerCase().startsWith(start)),
  ];
}

// Keys as a Mac's menus show them: the modifiers in the Mac's order, then the key.
List<String> _keysShown(BuildContext context, SingleActivator keys) => [
  if (keys.control) '⌃',
  if (keys.alt) '⌥',
  if (keys.shift) '⇧',
  if (keys.meta) '⌘',
  switch (keys.trigger) {
    LogicalKeyboardKey.backspace => '⌫',
    LogicalKeyboardKey.delete => '⌦',
    LogicalKeyboardKey.enter => '↩',
    LogicalKeyboardKey.escape => '⎋',
    LogicalKeyboardKey.tab => '⇥',
    LogicalKeyboardKey.space => RawWidgetsLocalizations.of(
      context,
    ).keyboardKeySpace,
    LogicalKeyboardKey.arrowLeft => '←',
    LogicalKeyboardKey.arrowUp => '↑',
    LogicalKeyboardKey.arrowRight => '→',
    LogicalKeyboardKey.arrowDown => '↓',
    final key => key.keyLabel.toUpperCase(),
  },
];

// Keys as a screen reader says them.
String _keysSaid(BuildContext context, SingleActivator keys) {
  final own = BuiltInWords.of(context),
      words = RawWidgetsLocalizations.of(context);
  return [
    if (keys.control) own.control ?? words.keyboardKeyControl,
    if (keys.alt) words.keyboardKeyOption,
    if (keys.shift) words.keyboardKeyShift,
    if (keys.meta) words.keyboardKeyMetaMacOs,
    switch (keys.trigger) {
      LogicalKeyboardKey.backspace => own.delete ?? words.keyboardKeyBackspace,
      LogicalKeyboardKey.delete => own.forwardDelete ?? words.keyboardKeyDelete,
      LogicalKeyboardKey.enter => own.enter ?? words.keyboardKeyEnter,
      LogicalKeyboardKey.space => words.keyboardKeySpace,
      final key => key.keyLabel,
    },
  ].join(' ');
}

// The red of a destructive command, as a menu's.
const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE5132A),
  Color(0xFFFF8488),
);

/// A field and the commands that answer what is typed in it, on a menu's glass, as a Mac's command palettes: [showGlassCommandPalette]
/// lays it over the page.
///
/// What is typed finds the commands that have each of its words in their label or [GlassCommand.keywords], those whose label starts with
/// it first. One of them is marked, the first at first: the up and down arrows move the mark (round from the last to the first), on a desktop a
/// pointer moves it too, and Enter chooses the marked one; a tap chooses the one under it. The keyboard stays in the field throughout. A screen
/// reader hears each command as a button, with its keys, and the marked one as selected. On a wide screen it has the sizes of an iPad's
/// menu. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassCommandPalette(
///   commands: [GlassCommand(label: 'New Album', icon: const Icon(Symbols.add_photo_alternate), onSelected: newAlbum)],
///   onClose: () => setState(() => palette = false),
/// )
/// ```
class GlassCommandPalette extends StatefulWidget {
  /// Creates it. It is as wide as it is let be, and no higher than it needs: past the height it is let have, its commands scroll.
  const GlassCommandPalette({
    super.key,
    required this.commands,
    this.onClose,
    this.hintText,
    this.emptyText,
    this.autofocus = true,
    this.brightness,
  });

  /// The commands, in the order they are shown when nothing is typed.
  final List<GlassCommand> commands;

  /// Called by Escape.
  final VoidCallback? onClose;

  /// Shown in the field while it is empty; "Type a command", in the app's language, when null.
  final String? hintText;

  /// Shown when nothing answers what is typed; "No commands", in the app's language, when null.
  final String? emptyText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  State<GlassCommandPalette> createState() => _GlassCommandPaletteState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty('commands', commands.map((c) => c.label)))
      ..add(StringProperty('hintText', hintText, defaultValue: null));
  }
}

class _GlassCommandPaletteState extends State<GlassCommandPalette> {
  String get _hint => widget.hintText ?? BuiltInWords.of(context).typeCommand;

  final _text = TextEditingController();
  final _focus = FocusNode(debugLabel: 'GlassCommandPalette');
  final _scroll = ScrollController();
  final _keys = <GlassCommand, GlobalKey>{};
  late List<GlassCommand> _shown = widget.commands;
  late int? _mark = _from(-1, 1);

  @override
  void didUpdateWidget(GlassCommandPalette old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.commands, widget.commands)) _refilter();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // The next command that can be chosen after [i], going [by], round the ends; none when none can.
  int? _from(int i, int by) {
    final n = _shown.length;
    for (var k = 0; k < n; k++) {
      i = (i + by) % n;
      if (_shown[i].onSelected != null) return i;
    }
    return null;
  }

  // What is typed found again, the first that can be chosen marked.
  void _refilter() {
    _shown = _found(widget.commands, _text.text);
    _mark = _from(-1, 1);
    _keys.removeWhere((c, _) => !_shown.contains(c));
  }

  void _find() {
    setState(_refilter);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _step(int by) {
    if (_shown.isEmpty) return;
    final to = _from(_mark ?? (by > 0 ? -1 : _shown.length), by);
    if (to == null || to == _mark) return;
    setState(() => _mark = to);
    // The marked command stays in sight.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _keys[_shown[to]]?.currentContext;
      if (row != null && mounted) {
        // Whichever way it lies out of sight.
        Scrollable.ensureVisible(
          row,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
        Scrollable.ensureVisible(
          row,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
      }
    });
  }

  void _point(int i) {
    if (i != _mark) setState(() => _mark = i);
  }

  void _enter() {
    final i = _mark;
    if (i != null) _shown[i].onSelected?.call();
  }

  @override
  Widget build(BuildContext context) {
    // A menu's sizes: on a phone its words are 17 points and its rows 42 high, 10 in from glass rounded by 34; on a wide screen 15, 38, 8
    // and 28.
    final wide = MediaQuery.sizeOf(context).shortestSide >= 600,
        scaler = MediaQuery.textScalerOf(context);
    final words = wide ? 15.0 : 17.0,
        least = wide ? 38.0 : 42.0,
        inset = wide ? 8.0 : 10.0,
        apart = wide ? 12.0 : 14.0;
    final box = scaler.scale(wide ? 22 : 24),
        icons = widget.commands.any((c) => c.icon != null);
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = Color.lerp(_black, _white, dark)!,
            soft = _second.at(dark, strong),
            accent = GlassScope.accentOf(context);
        // The mark is the one rows on glass have under a pointer.
        final marked = ink.withValues(
          alpha: ink.computeLuminance() > .5 ? .14 : .135,
        );
        Widget row(int i) {
          final c = _shown[i], act = c.onSelected, keys = c.shortcut;
          final full = c.destructive ? _red.at(dark, strong) : ink,
              color = act == null ? full.withValues(alpha: full.a * .3) : full;
          return MergeSemantics(
            key: _keys.putIfAbsent(c, GlobalKey.new),
            child: Semantics(
              button: true,
              enabled: act != null,
              selected: i == _mark,
              hint: keys == null ? null : _keysSaid(context, keys),
              onTap: act,
              child: MouseRegion(
                cursor: act == null
                    ? MouseCursor.defer
                    : SystemMouseCursors.click,
                onHover: act == null || !presentsAsDesktop(context)
                    ? null
                    : (_) => _point(i),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapDown: act == null ? null : (_) => _point(i),
                  onTap: act,
                  child: CustomPaint(
                    painter: i == _mark ? _MarkBehind(marked) : null,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: least),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 14,
                        ),
                        child: Row(
                          spacing: apart,
                          children: [
                            if (icons)
                              SizedBox.square(
                                dimension: box,
                                child: c.icon == null
                                    ? null
                                    : IconTheme.merge(
                                        data: IconThemeData(
                                          size: wide ? 20 : 22,
                                          color: color,
                                          applyTextScaling: true,
                                        ),
                                        child: Center(child: c.icon),
                                      ),
                              ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Text(
                                  c.label,
                                  style: TextStyle(
                                    fontSize: words,
                                    color: color,
                                  ),
                                ),
                              ),
                            ),
                            if (keys != null)
                              ExcludeSemantics(
                                // Keys read left to right in every language, as a Mac shows them.
                                child: DefaultGlassTextTone(
                                  tone: GlassTextTone.secondary,
                                  opacity: act == null ? .5 : 1,
                                  child: DefaultTextStyle.merge(
                                    style: TextStyle(fontSize: words),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      textDirection: TextDirection.ltr,
                                      spacing: 1,
                                      children: [
                                        for (final key in _keysShown(
                                          context,
                                          keys,
                                        ))
                                          ShortcutKeySign(
                                            key,
                                            side: MediaQuery.textScalerOf(
                                              context,
                                            ).scale(words * 11 / 13),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        final field = CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowDown): () => _step(1),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () => _step(-1),
            if (widget.onClose case final close?)
              const SingleActivator(LogicalKeyboardKey.escape): close,
          },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: least + 6),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
              child: Row(
                spacing: apart,
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: box,
                      child: Center(
                        child: _glyph(
                          _Glyph.lens,
                          soft,
                          scaler.scale(wide ? 17 : 19),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      container: true,
                      child: RawTextField(
                        controller: _text,
                        focusNode: _focus,
                        hintText: _hint,
                        autofocus: widget.autofocus,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.go,
                        onChanged: (_) => _find(),
                        // Enter chooses; the keyboard stays in the field.
                        onEditingComplete: () {},
                        onSubmitted: (_) => _enter(),
                        style: TextStyle(
                          fontSize: words,
                          color: ink,
                          decoration: TextDecoration.none,
                        ),
                        cursorColor: accent,
                        selectionControls: _knobs(
                          accent,
                          Directionality.of(context),
                          RawPlatformScope.of(context),
                        ),
                        contextMenuBuilder: _editMenu(widget.brightness),
                        cursorWidth: 2,
                        cursorRadius: const Radius.circular(1),
                        selectionColor: accent.withValues(alpha: .25),
                        keyboardAppearance: dark > .5
                            ? Brightness.dark
                            : Brightness.light,
                        builder: (context, details) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: RawTextFieldHint(
                            field: details,
                            hint: DefaultGlassTextTone(
                              tone: GlassTextTone.secondary,
                              child: Text(_hint),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        return DefaultTextStyle.merge(
          style: const TextStyle(decoration: TextDecoration.none),
          child: Glass(
            shape: GlassShape.rounded(wide ? 28 : 34),
            brightness: widget.brightness,
            child: Padding(
              padding: EdgeInsets.all(inset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  field,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: SizedBox(
                      height: 1 / MediaQuery.devicePixelRatioOf(context),
                      child: ColoredBox(color: ink.withValues(alpha: .12)),
                    ),
                  ),
                  Flexible(
                    child: _shown.isEmpty
                        ? ConstrainedBox(
                            constraints: BoxConstraints(minHeight: least + 6),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 14,
                                end: 14,
                                top: 6,
                              ),
                              // As tall as its line, not the room: with nothing to show the palette shrinks to its content.
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                heightFactor: 1,
                                child: DefaultGlassTextTone(
                                  tone: GlassTextTone.secondary,
                                  child: Text(
                                    widget.emptyText ??
                                        BuiltInWords.of(context).noCommands,
                                    style: TextStyle(fontSize: words),
                                  ),
                                ),
                              ),
                            ),
                          )
                        // All of them are built, so that the arrows can bring any into sight.
                        : SingleChildScrollView(
                            controller: _scroll,
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < _shown.length; i++) row(i),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// The mark behind a marked command: round at its ends up to 24 points.
class _MarkBehind extends CustomPainter {
  const _MarkBehind(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(math.min(24, size.height / 2)),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_MarkBehind old) => old.color != color;
}

// As an alert comes and goes: the page dims along a critically damped spring of about 25 a second and goes on one of 27.
const _paletteComes = RawMotion.spring(dampingRatio: 1, stiffness: 600);
const _paletteGoes = RawMotion.spring(dampingRatio: 1, stiffness: 730);

/// Lays a [GlassCommandPalette] of [commands] over the page, dimmed, under the top bar's row, with the keyboard in its field.
///
/// A command chosen closes it, and runs once it has begun to close; Escape or a tap on the page closes it with none. The future ends as it
/// begins to close. It comes as an alert does: the page dims, and the palette settles from a little larger, from its top; with less motion
/// it fades. It is as wide as its navigator less 16 points on each side, up to 440 on a phone and 520 on a wide screen. It is no higher than the
/// room above the keyboard; past that its commands scroll. A screen reader hears a dialog named [semanticLabel] ("Commands", in the app's language, when null); the keyboard goes back to
/// where it was as it closes.
///
/// ```dart
/// CallbackShortcuts(
///   bindings: {const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () => showGlassCommandPalette(context, commands: commands)},
///   child: page,
/// )
/// ```
Future<void> showGlassCommandPalette(
  BuildContext context, {
  required List<GlassCommand> commands,
  String? hintText,
  String? emptyText,
  String? semanticLabel,
  Brightness? brightness,
}) async {
  final navigator = Navigator.of(context);
  final dark =
      (brightness ?? MediaQuery.platformBrightnessOf(context)) ==
      Brightness.dark;
  GlassCommand? chosen;
  void Function()? close;
  final offered = [
    for (final c in commands)
      GlassCommand(
        label: c.label,
        icon: c.icon,
        shortcut: c.shortcut,
        keywords: c.keywords,
        destructive: c.destructive,
        onSelected: c.onSelected == null
            ? null
            : () {
                chosen = c;
                close?.call();
              },
      ),
  ];
  await navigator.push(
    RawModalDialogRoute<void>(
      semanticLabel:
          semanticLabel ??
          RawWidgetsLocalizations.of(context).commandPaletteLabel,
      barrierBuilder: (context, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final dim = dark ? glassDimDark : glassDimLight,
              way = 1 - math.pow(1 - animation.value.clamp(0.0, 1.0), 1.3);
          return ColoredBox(
            color: dim.withValues(alpha: dim.a * way),
            child: const SizedBox.expand(),
          );
        },
      ),
      motion: _paletteComes,
      closeMotion: _paletteGoes,
      builder: (context, details) {
        close = details.close;
        final safe = MediaQuery.paddingOf(context),
            wide = MediaQuery.sizeOf(context).shortestSide >= 600;
        // Under the top bar's row: 44 high on a phone and 64 on a wide screen, and 12 or 8 under it.
        final top = safe.top + (wide ? 72.0 : 56.0),
            foot =
                math.max(MediaQuery.viewInsetsOf(context).bottom, safe.bottom) +
                16;
        return Padding(
          padding: EdgeInsets.only(top: top, bottom: foot),
          // As wide as the navigator's room allows, which may be less than the screen's (a column of a split view).
          child: LayoutBuilder(
            builder: (context, room) {
              final width = math.max(
                0.0,
                math.min(
                  room.maxWidth - safe.horizontal - 32,
                  wide ? 520.0 : 440.0,
                ),
              );
              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: width,
                  child: _Settles(
                    animation: details.animation,
                    width: width,
                    child: GlassCommandPalette(
                      commands: offered,
                      onClose: details.close,
                      hintText: hintText,
                      emptyText: emptyText,
                      brightness: brightness,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    ),
  );
  chosen?.onSelected?.call();
}

// Larger as it comes, settling from its top, and fading where it is as it goes: as an alert, which comes 52 points wider than it stays
// (372 for 320).
class _Settles extends StatelessWidget {
  const _Settles({
    required this.animation,
    required this.width,
    required this.child,
  });

  final Animation<double> animation;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final moves = Moves.of(context) == Moves.all;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value.clamp(0.0, 1.0),
            going =
                animation.status == AnimationStatus.reverse ||
                animation.status == AnimationStatus.dismissed;
        return Opacity(
          opacity: going ? math.pow(t, .8).toDouble() : 1 - (1 - t) * (1 - t),
          child: Transform.scale(
            scale: going || !moves ? 1.0 : 1 + 52 / width * (1 - t),
            alignment: Alignment.topCenter,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
