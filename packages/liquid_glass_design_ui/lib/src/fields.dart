import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'alert.dart' show PageDim;
import 'bar.dart' show GlassBarPlace, GlassNavigationBar, inGlassBar;
import 'bar_flight.dart' show BarSign;
import 'built_in_words.dart';
import 'button.dart';
import 'change.dart';
import 'desk_menu.dart' show ShortcutKeySign;
import 'edit_menu.dart' show GlassEditMenu, systemEditItems;
import 'faint.dart';
import 'field_error.dart';
import 'field_keys.dart';
import 'field_node.dart';
import 'glass.dart';
import 'ground.dart';
import 'group.dart';
import 'reach.dart';
import 'hover.dart' show presentsAsDesktop;
import 'laws.dart';
import 'line.dart';
import 'mac_bezel.dart';
import 'magnifier.dart';
import 'menu_panels.dart' show wideMenus;
import 'motion.dart';
import 'over_all.dart' show navigatorOver;
import 'plain_rows.dart';
import 'pulled_past.dart' show PulledPast;
import 'reader.dart';
import 'return_presses.dart';
import 'ring.dart';
import 'row_picture.dart';
import 'run.dart';
import 'scroll_edge.dart';
import 'search_tokens.dart' show TokenText;
import 'sizes.dart';
import 'squircle.dart' show GlassRoundedSuperellipseBorder;
import 'step_pane.dart';
import 'style.dart' show pageStyle;
import 'tone.dart';
import 'tones.dart';
import 'window_active.dart';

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

  /// A capsule of glass, as [GlassSearchField]'s and the one Messages writes in: for a field over the foot of a page, or beside other glass.
  glass,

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
// A bordered field with a Mac's sizes, as AppKit's: white with a line of one point (235 on a white window); in the dark a paper of 24 and a
// line of 43 (on a window of 33), which still show on a black page. Off, the paper greys a little, as on a phone.
const _deskPaper = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF181818),
  Color(0xFFFFFFFF),
  Color(0xFF181818),
);
const _deskPaperOff = Tones(
  Color(0xFFFAFAFA),
  Color(0xFF202020),
  Color(0xFFFAFAFA),
  Color(0xFF202020),
);
const _deskLine = Tones(
  Color(0xFFEBEBEB),
  Color(0xFF2B2C2C),
  Color(0xFFB0B0B0),
  Color(0xFF5E5E5E),
);

/// The paper of a field in a box with a Mac's sizes, on or off. The library exports it not.
Color deskFieldPaper({
  required bool on,
  required double dark,
  required double strong,
}) => (on ? _deskPaper : _deskPaperOff).at(dark, strong);

/// The line round a field in a box with a Mac's sizes, one point wide. The library exports it not.
Color deskFieldLine(double dark, double strong) => _deskLine.at(dark, strong);

/// The style a field takes when none is asked for: a box with a line with a Mac's sizes, a grey capsule elsewhere. The library exports it
/// not.
GlassTextFieldStyle fieldStyleOf(
  BuildContext context,
  GlassTextFieldStyle? asked,
) =>
    asked ??
    (macSizesAt(context)
        ? GlassTextFieldStyle.bordered
        : GlassTextFieldStyle.filled);

// How wide a text field's caret is.
const _caret = 2.0;

// Words that stand for what is to be typed: Apple's placeholder grey, much darker with more contrast.
// With more contrast they read well on a field, a filled one on a card or an alert included.
const _hint = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xD93C3C43),
  Color(0xA6EBEBF5),
);
// The same grey on a field of glass, as Apple's; more contrast makes it darker there than on a plain field.
const _hintOnGlass = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xB8000000),
  Color(0xCCFFFFFF),
);
// The search field's placeholder on its glass.
const _second = Tones(
  Color(0x8C3C3C43),
  Color(0x61EBEBF5),
  Color(0xB53C3C43),
  Color(0x85EBEBF5),
);

// How the text could go on: Apple's predictions, the same grey in light and dark (iOS 27.2).
const _suggested = Tones(
  Color(0xFF8E8E93),
  Color(0xFF8E8E93),
  Color(0xFF6C6C70),
  Color(0xFFAEAEB2),
);

const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

TextStyle _wordsIn(Color ink, double size) => TextStyle(
  fontSize: size,
  height: 1.2,
  leadingDistribution: TextLeadingDistribution.even,
  fontWeight: FontWeight.w400,
  color: ink,
  decoration: TextDecoration.none,
);

/// Shows the ring only where the keyboard brought the focus: a field typed in after a tap shows its caret alone.
///
/// The first answer after the focus came decides, and holds while the words keep the focus: the keys typed later bring no ring, and a press
/// that moves the caret (or the tap the web's semantics send as a field takes the focus) takes none away. From a tag before the words or a key
/// behind them the focus comes to the words anew.
mixin _KeyRing<T extends StatefulWidget> on State<T> {
  bool ringed = false;
  bool? _byKey;
  bool _wordsHad = false;
  late final RawFocusShown _shown;

  static bool get _wordsHave =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>() !=
      null;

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
    _wordsHad = on && _wordsHave;
    on
        ? FocusManager.instance.addListener(_focusMoved)
        : FocusManager.instance.removeListener(_focusMoved);
    _shown.onFocusChange(on);
  }

  void _focusMoved() {
    final had = _wordsHad;
    _wordsHad = _wordsHave;
    if (had || !_wordsHad) return;
    _byKey = null;
    _shown.onFocusChange(true);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusMoved);
    _shown.dispose();
    super.dispose();
  }
}

/// A field to type in: one line, several ([maxLines]), or a password ([obscureText]).
///
/// What is typed lies on a plain surface, as on Apple's: on a phone and a tablet a soft grey capsule that reads on glass and on a page
/// ([GlassTextFieldStyle.filled]), with a Mac's sizes ([GlassDevice]) a white box with a hairline ([GlassTextFieldStyle.bordered]).
/// [GlassTextFieldStyle.glass] is glass, as Messages' field is. The caret and the selection take the page's accent ([GlassScope.accentOf]).
/// The ring shows only when the keyboard brought the focus; with a Mac's sizes it is round every field that is typed in but one in a row.
/// Needs a [GlassScope] above it.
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
    GlassTextFieldStyle? fieldStyle,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    TextCapitalization? textCapitalization,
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
    this.textAlign = TextAlign.start,
    this.suggestion,
    this.errorText,
    this.brightness,
  }) : fieldStyle = fieldStyle ?? GlassTextFieldStyle.filled,
       _named = fieldStyle != null,
       _capitals = textCapitalization;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Words shown while it is empty, in a faint grey; a screen reader hears them as the field's hint.
  final String? hintText;

  /// A soft grey capsule, a white box with a hairline, a capsule of glass, or no box. A field that names none is the grey capsule; with a
  /// Mac's sizes it is the white box ([GlassTextFieldStyle.bordered]) that the other fields are there, but in a bar.
  final GlassTextFieldStyle fieldStyle;

  final bool _named;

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

  /// The keyboard's action key. Null gives a field of one line an iPhone's and an iPad's grey Return, which ends typing, and Android's
  /// tick; in one of several lines the key starts a line.
  final TextInputAction? textInputAction;

  /// How the keyboard begins words. Without one it begins each sentence with a capital, as Apple's fields do, where plain words are typed, and
  /// none in a field for addresses, numbers, a password or the name of an account, as [keyboardType], [obscureText] and [autofillHints] say.
  TextCapitalization get textCapitalization =>
      _capitals ??
      (!obscureText &&
              (keyboardType == null ||
                  keyboardType == TextInputType.text ||
                  keyboardType == TextInputType.multiline) &&
              !autofillHints.any(_asTyped.contains)
          ? TextCapitalization.sentences
          : TextCapitalization.none);
  final TextCapitalization? _capitals;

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

  /// Called by the keyboard's action key. With a Mac's sizes the field then keeps the keyboard, all its words chosen, as a Mac's do, unless
  /// this gives it to something else.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing is done, before [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Comes before the text, such as a small icon.
  final Widget? leading;

  /// Comes after the text, such as a button that clears it.
  final Widget? trailing;

  /// Where the words and the hint lie across the field: at its end for a number, as Apple's are.
  final TextAlign textAlign;

  /// How the text could read: all of it, with what is typed so far. What it adds stands behind the caret in Apple's grey for predictions,
  /// there and gone at once as theirs, and nothing while the two don't fit, so an answer that comes late does no harm.
  ///
  /// Tab takes it, Option (Ctrl on Windows and Linux) with the right arrow a word of it, and Escape hides it; a finger has a small key behind
  /// the words. Not in a field that hides its text or can only be read.
  final String? suggestion;

  /// What is wrong with the words, in words under it, or null. A screen reader hears them as they come, and the field as invalid.
  final String? errorText;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  // Where a capital would be wrong, whatever keyboard is asked for.
  static const _asTyped = {
    AutofillHints.email,
    AutofillHints.impp,
    AutofillHints.newPassword,
    AutofillHints.newUsername,
    AutofillHints.oneTimeCode,
    AutofillHints.password,
    AutofillHints.photo,
    AutofillHints.url,
    AutofillHints.username,
  };

  // Flutter's own for one line is the blue Done. A line's end ends typing there, and is the grey Return on an iPhone.
  TextInputAction? get _returnKey =>
      textInputAction ??
      (defaultTargetPlatform == TargetPlatform.iOS &&
              (obscureText || maxLines == 1)
          ? TextInputAction.newline
          : null);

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
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null));
  }
}

class _GlassTextFieldState extends State<GlassTextField>
    with _KeyRing, PulledPast {
  TextEditingController? _own;
  TextEditingController get _words =>
      widget.controller ?? (_own ??= TextEditingController());
  // The direction of the words' first letter, null while they have none.
  TextDirection? _wordsWay;
  // Whether it is typed in: its glass doesn't lean under a finger that moves the caret.
  bool _focused = false;
  // Whether the keys are in its words, not on a key beside them, as a password's eye: a desktop's ring shows round one at a time.
  bool _inWords = true;

  void _keysMoved() {
    final words = _KeyRing._wordsHave;
    if (words != _inWords && mounted) setState(() => _inWords = words);
  }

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
    FocusManager.instance.removeListener(_keysMoved);
    _words.removeListener(_reword);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // In a bar it is as high as the keys beside it and keeps its round ends.
    final style = widget._named || inGlassBar(context)
        ? widget.fieldStyle
        : fieldStyleOf(context, null);
    final bordered = style == GlassTextFieldStyle.bordered,
        plain = style == GlassTextFieldStyle.plain,
        glass = style == GlassTextFieldStyle.glass;
    final single = widget.maxLines == 1,
        faint = !widget.enabled && !bordered && !glass;
    final composer =
        context.getInheritedWidgetOfExactType<ComposerField>() != null;
    final sizes = Sizes.of(context),
        desk = macSizesAt(context),
        // In a Mac's bar as high as the keys beside it, and so is a capsule that grows with its lines. A message's at the foot of a
        // conversation is Messages' own: 40.7 high with a line on a phone, 28 on a Mac.
        high = composer
            ? (desk ? 28.0 : 40.67)
            : desk && (inGlassBar(context) || !single)
            ? sizes.key
            : sizes.field;
    // Apple's: a box of 34 points with corners of 5 and 8 points beside the words; on glass a capsule of 48 with 16 beside them; in a row
    // nothing, the ring of the keys' focus round the row. A Mac's box is 24 high; its capsule 28, as high as the buttons it stands beside.
    final shape = bordered
        ? const GlassShape.rounded(5)
        : plain
        ? const GlassShape.rounded(12)
        : single
        ? const GlassShape.capsule()
        : GlassShape.rounded(high / 2);
    // Several lines stand on Apple's place in a picture, to a third of a point: up to 17 points their letters are drawn a point higher than
    // that ([SystemTextStyle] says why), so they start a point lower.
    final double low =
        single ||
            composer ||
            desk ||
            MediaQuery.textScalerOf(context).scale(sizes.body) > 18
        ? 0
        : 1;
    // A bordered box keeps 4.3 points above and below its line, 34 high at least, so it grows with the text as Apple's does: 34, 36, 42, 48, 56
    // and 72 at 17, 23, 28, 33, 40 and 53 points (at six text sizes); with more lines 3.2 points (72.3 for three at 17).
    // A message's keeps 16 before its words and 6.3 after what comes after them, which lies at its foot.
    final EdgeInsetsGeometry room = composer
        ? EdgeInsetsDirectional.only(
            start: desk ? 12 : 16,
            end: widget.trailing == null ? (desk ? 12 : 16) : (desk ? 4 : 6.33),
          )
        : bordered
        ? EdgeInsets.symmetric(
                horizontal: desk ? 8 : 7,
                vertical: single ? 0 : 3.2,
              ) -
              EdgeInsets.only(bottom: low)
        : EdgeInsets.symmetric(
                horizontal: plain
                    ? PlainRows.insetOf(context)
                    : (desk ? 12 : 16),
                vertical: single
                    ? 0
                    : (plain ? (desk ? 8 : 15) : (desk ? 10 : 13.8)),
              ) -
              EdgeInsets.only(bottom: low);
    // One line keeps that room above and below its words alone, so that what lies beside them, as a key a finger reaches, may stand
    // taller than the line within the field's height.
    final double line = composer || !single
        ? 0
        : bordered
        ? (desk ? 4 : 4.3)
        : plain
        ? (desk ? 8 : 15)
        : (desk ? 6 : 13.8);
    // Apple's lines stand 1.12 times their size and 3.1 points apart, more than the font's own: 22 at 17 points, 29.1 at 23, 34.3 at
    // 28; a Mac's 16 at its 13. One line keeps the font's.
    final size = MediaQuery.textScalerOf(context).scale(sizes.body),
        apart = composer
            // Messages' lines stand 20 points apart at 17, as close as the font's own.
            ? (desk ? macLineHeight : 20 / 17)
            : single
            ? null
            : desk
            ? macLineHeight
            : (1.12 * size + 3.1) / size;
    final trailing = widget.trailing;
    final accent = GlassScope.accentOf(context),
        dpr = MediaQuery.devicePixelRatioOf(context),
        page = Directionality.of(context),
            // In a row a field has the row's ring.
            around =
            desk && !plain;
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
    // A message's field holds what goes with its words over them, in the same glass, and its ring goes round all of the glass.
    final composing = glass
        ? context.getInheritedWidgetOfExactType<ComposerField>()
        : null;
    final ringShown = around ? _focused && _inWords : ringed;
    // Apple's stands a little over the edge of a field on the page.
    final double lap = !around
        ? Ring.wide
        : bordered
        ? 1.5
        : glass
        ? 0
        : .5;
    Widget field = TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = pageInk(context).at(dark, strong);
        final (:complete, :submitted) = FieldKeys.onReturn(
          context,
          _words,
          action: widget.textInputAction,
          complete: widget.onEditingComplete,
          submitted: widget.onSubmitted,
        );
        return RawTextField(
          scrollController: scroll,
          controller: _words,
          textDirection: way,
          textAlign: widget.textAlign,
          focusNode: widget.focusNode,
          hintText: widget.hintText,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          obscureText: widget.obscureText,
          selectAllOnFocus: presentsAsDesktop(context) ? null : false,
          autofocus: widget.autofocus,
          keyboardType: widget.keyboardType,
          textInputAction: widget._returnKey,
          textCapitalization: widget.textCapitalization,
          inputFormatters: widget.inputFormatters,
          autofillHints: widget.autofillHints,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          onChanged: widget.onChanged,
          onSubmitted: submitted,
          onEditingComplete: complete,
          suggestion: widget.suggestion,
          suggestionStyle: TextStyle(color: _suggested.at(dark, strong)),
          suggestionButtonBuilder:
              desk &&
                  FocusManager.instance.highlightMode ==
                      FocusHighlightMode.traditional
              ? null
              : (context, take) => _TakeKey(
                  onTap: take,
                  words: sizes.body,
                  color: _suggested.at(dark, strong),
                ),
          style: _wordsIn(ink, sizes.body).copyWith(
            height: apart,
            leadingDistribution: TextLeadingDistribution.even,
          ),
          cursorColor: accent,
          selectionControls: fieldKnobs(context, accent),
          contextMenuBuilder: _editMenu(widget.brightness),
          magnifierConfiguration: glassMagnifier(widget.brightness),
          cursorWidth: _caret,
          cursorRadius: const Radius.circular(1),
          selectionColor: markedWash(context, accent, dark),
          keyboardAppearance: dark > .5 ? Brightness.dark : Brightness.light,
          // Off, a filled field's words go faint and its steps half as far, as Faint eases (a layer of its own round the fill would hide
          // from it what lies behind it).
          builder: (context, details) => Eased(
            to: faint ? .5 : 1,
            seconds: Moves.of(context) == Moves.none ? 0 : GlassChange.duration,
            curve: Curves.easeInOut,
            builder: (context, strength, child) => GlassStepFill(
              toned: !bordered && !plain && !glass,
              painter: _FieldPainter(
                shape,
                bordered ? 0 : dark,
                plain || glass ? 0 : strength,
                bordered
                    ? desk
                          ? deskFieldPaper(
                              on: widget.enabled,
                              dark: dark,
                              strong: strong,
                            )
                          : (widget.enabled ? _paper : _paperOff).at(
                              dark,
                              strong,
                            )
                    : null,
                bordered ? (desk ? _deskLine : _line).at(dark, strong) : null,
                desk && bordered ? 1 : 1 / dpr,
                ground: GlassWords.of(context) == null
                    ? Ground.of(context)
                    : null,
              ),

              child: child,
            ),
            child: Ring(
              shown: composing == null && ringShown,
              shape: shape,
              lap: lap,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: bordered
                      ? (desk ? 24 : 34)
                      : (plain ? sizes.row : high),
                ),
                child: Padding(
                  padding: room,
                  child: Faint(
                    off: faint,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: sizes.body,
                        color: ink,
                        applyTextScaling: true,
                      ),
                      child: Row(
                        crossAxisAlignment: composer
                            ? CrossAxisAlignment.end
                            : single
                            ? CrossAxisAlignment.center
                            : CrossAxisAlignment.start,
                        spacing: composer ? (desk ? 4 : 6) : 8,
                        children: [
                          ?widget.leading,
                          Expanded(
                            child: Padding(
                              // A message's words 10.3 from its top and foot, 6 on a Mac.
                              padding:
                                  EdgeInsets.symmetric(
                                    vertical: composer
                                        ? (desk ? 6 : 10.33)
                                        : line,
                                  ) +
                                  EdgeInsets.only(top: low),
                              child: Directionality(
                                textDirection: way,
                                child: SystemLine(
                                  child: RawTextFieldHint(
                                    field: details,
                                    fadeDuration: Duration.zero,
                                    // As wide as the words' room, so that it stands where they will: left to right that ends by the caret and 1
                                    // before the field's right edge, right to left at the edge.
                                    hint: Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.only(
                                        right: way == TextDirection.rtl
                                            ? 0
                                            : _caret + 1,
                                      ),
                                      // A message's is one line, cut short, as Apple's in a field that grows: it holds the
                                      // field's height once there are words. Without a hint it is a space: the baseline of an empty
                                      // line lies lower than the words', and made the field higher.
                                      child: _HintWords(
                                        (widget.hintText ?? '').isEmpty
                                            ? ' '
                                            : widget.hintText!,
                                        textAlign: widget.textAlign,
                                        maxLines: composer ? 1 : null,
                                        overflow: composer
                                            ? TextOverflow.ellipsis
                                            : null,
                                        style: TextStyle(
                                          color: (glass ? _hintOnGlass : _hint)
                                              .at(dark, strong),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ?trailing,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (glass) {
      // A message's field grows no higher than it may, its words scrolling within.
      if (composing != null) {
        field = ConstrainedBox(
          constraints: BoxConstraints(maxHeight: composing.maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?composing.above,
              if (composing.maxHeight.isFinite)
                Flexible(child: field)
              else
                field,
            ],
          ),
        );
      }
      field = Glass(
        shape: shape,
        brightness: widget.brightness,
        touch: _focused || !widget.enabled ? null : fingerTouch,
        child: field,
      );
      if (composing != null) {
        field = Ring(shown: ringShown, shape: shape, lap: lap, child: field);
      }
      field = Faint(off: !widget.enabled, child: field);
    }
    // A node of its own, whatever lies round it: a field merged into its neighbours, or into a stack it shares, is heard as part of them, and
    // on the web keys don't reach it.
    field = FieldNode(
      // In a number field it is part of the field's node, which says its number and steps it. So it is in a tag field.
      isOwn: context.dependOnInheritedWidgetOfExactType<PartOfField>() == null,
      label: widget.semanticLabel,
      child: field,
    );
    return FieldWithError(
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: widget.focusNode,
      style: style,
      brightness: widget.brightness,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (on) {
          focusChanged(on);
          if (on != _focused) setState(() => _focused = on);
          // Within it the keys may move between its words and a key beside them.
          if (on && widget.trailing != null) {
            FocusManager.instance.addListener(_keysMoved);
            _keysMoved();
          } else {
            FocusManager.instance.removeListener(_keysMoved);
            _inWords = true;
          }
        },
        child: FieldKeys(
          child: ReturnField.maybeOf(context) != null
              ? field
              : ReturnField(
                  submit:
                      widget.onSubmitted == null &&
                          widget.onEditingComplete == null
                      ? null
                      : () {
                          widget.onEditingComplete?.call();
                          widget.onSubmitted?.call(_words.text);
                        },
                  child: field,
                ),
        ),
      ),
    );
  }
}

// The key behind the suggested words that takes them, for a finger: Tab's arrow on a small grey capsule, no taller than the words.
class _TakeKey extends StatelessWidget {
  const _TakeKey({
    required this.onTap,
    required this.words,
    required this.color,
  });

  final VoidCallback onTap;
  // How large the words are.
  final double words;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final high = MediaQuery.textScalerOf(context).scale(words);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: CustomPaint(
            size: Size(high * 1.6, high),
            painter: _TakePainter(
              color,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
  }
}

class _TakePainter extends CustomPainter {
  const _TakePainter(this.color, {required this.rtl});

  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height, c = size.center(Offset.zero), way = rtl ? -1 : 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(h / 2)),
      Paint()..color = color.withValues(alpha: .2),
    );
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * .09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset at(double x, double y) => c + Offset(x * way, y) * h;
    canvas
      ..drawLine(at(-.38, 0), at(.24, 0), pen)
      ..drawPath(
        Path()
          ..moveTo(at(.04, -.2).dx, at(0, -.2).dy)
          ..lineTo(at(.24, 0).dx, c.dy)
          ..lineTo(at(.04, .2).dx, at(0, .2).dy),
        pen,
      )
      ..drawLine(at(.4, -.22), at(.4, .22), pen);
  }

  @override
  bool shouldRepaint(_TakePainter old) => old.color != color || old.rtl != rtl;
}

class _FieldPainter extends GlassStep {
  const _FieldPainter(
    this.shape,
    this.dark,
    this.strength,
    this.fill,
    this.line,
    this.lineWidth, {
    this.ground,
  });

  final GlassShape shape;
  // How far to the dark the filled field's steps have gone, 0 to 1, and how much of them it takes (half when off).
  final double dark, strength;
  // A bordered field's paper; a filled field has none and moves what is behind it instead.
  final Color? fill;
  final Color? line;
  // How wide the line is.
  final double lineWidth;
  // The page's or the card's colour under a filled field, where it is known.
  final Color? ground;

  // The step to the dark by [levels] as a share of black, which comes to the same over the ground; null where that isn't known, or is too dark
  // for the step. A share of black needs no copy of what is behind it, as the step does (see [glassStepPaint]).
  Color? _shade(int levels) {
    final ground = this.ground;
    if (ground == null) return null;
    final share = levels / 85 / (ground.r + ground.g + ground.b);
    return share < .5
        ? Color.from(alpha: share, red: 0, green: 0, blue: 0)
        : null;
  }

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
        canvas.drawPath(path, switch (_shade(down)) {
          final shade? => Paint()..color = shade,
          null =>
            Paint()
              ..color = Color.fromARGB(255, down, down, down)
              ..blendMode = BlendMode.difference,
        });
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
    // Inside the outline.
    final w = lineWidth;
    canvas.drawPath(
      shape.path((Offset.zero & size).deflate(w / 2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..color = line,
    );
  }

  // In a layer of its own a step would show as itself, nearly black: there it is Apple's fill for fields.
  @override
  _FieldPainter get apart {
    if (fill != null) return this;
    final flat = Color.lerp(
      const Color(0x1F767680),
      const Color(0x3D767680),
      dark,
    )!;
    return _FieldPainter(
      shape,
      dark,
      0,
      flat.withValues(alpha: flat.a * strength),
      line,
      lineWidth,
    );
  }

  @override
  _FieldPainter at(double strength) => _FieldPainter(
    shape,
    dark,
    this.strength * strength,
    fill,
    line,
    lineWidth,
    ground: ground,
  );

  @override
  bool shouldRepaint(_FieldPainter old) =>
      old.shape != shape ||
      old.dark != dark ||
      old.strength != strength ||
      old.fill != fill ||
      old.line != line ||
      old.lineWidth != lineWidth ||
      old.ground != ground;
}

/// Small marks drawn as lines: a lens, a cross in a disc, a cross, a minus and a plus.
enum _Glyph { lens, fineLens, tabLens, clear, cross, fineCross, minus, plus }

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final _Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide, c = size.center(Offset.zero);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    switch (glyph) {
      case _Glyph.lens || _Glyph.fineLens || _Glyph.tabLens:
        // Measured on Apple's, in a square of 20 points: a ring 13.5 across and 1.7 thick, a handle of 2.3 that ends 16.4 from the ring's far
        // side. A find bar's is drawn 1.4 and 1.9 thick, a tab bar's, which is larger, 1.5 and 2.
        final o = c - Offset(s * .0725, s * .085),
            r = s * .295,
            thick =
                s *
                switch (glyph) {
                  _Glyph.lens => .085,
                  _Glyph.tabLens => .075,
                  _ => .07,
                };
        canvas
          ..drawCircle(o, r, pen..strokeWidth = thick)
          ..drawLine(
            o + Offset(r, r) * .82,
            o + Offset(s * .425, s * .43),
            pen..strokeWidth = thick * 1.36,
          );
      case _Glyph.clear:
        // The glass shows through its cross.
        canvas
          ..saveLayer(Offset.zero & size, Paint())
          ..drawCircle(c, s / 2, Paint()..color = color);
        pen
          ..strokeWidth = s * .1
          ..color = _black
          ..blendMode = BlendMode.dstOut;
        final d = s * .165;
        canvas
          ..drawLine(c + Offset(-d, -d), c + Offset(d, d), pen)
          ..drawLine(c + Offset(d, -d), c + Offset(-d, d), pen)
          ..restore();
      case _Glyph.cross || _Glyph.fineCross:
        // Measured on Apple's: a find bar's is 17 across and 1.6 thick, in a square of 20.
        final fine = glyph == _Glyph.fineCross;
        pen.strokeWidth = s * (fine ? .08 : .085);
        final d = s * (fine ? .385 : .3);
        canvas
          ..drawLine(c + Offset(-d, -d), c + Offset(d, d), pen)
          ..drawLine(c + Offset(d, -d), c + Offset(-d, d), pen);
      case _Glyph.minus || _Glyph.plus:
        pen.strokeWidth = s * .135;
        final d = s / 2 - pen.strokeWidth / 2;
        canvas.drawLine(c + Offset(-d, 0), c + Offset(d, 0), pen);
        if (glyph == _Glyph.plus) {
          canvas.drawLine(c + Offset(0, -d), c + Offset(0, d), pen);
        }
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}

Widget _glyph(_Glyph glyph, Color color, double size) => SizedBox.square(
  dimension: size,
  child: CustomPaint(painter: _GlyphPainter(glyph, color)),
);

/// A capsule that is a step in the glass it lies on, as a filled field. Not exported.
class FilledStep extends StatelessWidget {
  /// Puts [child] on it.
  const FilledStep({super.key, required this.child});

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: null,
    builder: (context, dark, _) => GlassStepFill(
      painter: _FieldPainter(
        const GlassShape.capsule(),
        dark,
        1,
        Color.lerp(const Color(0x1F767680), const Color(0x3D767680), dark),
        null,
        1,
      ),
      child: child,
    ),
  );
}

// Apple's search bar grows its words with the text up to 20.6 points, x1.21 of 17.
@internal
const searchMost = 20.6 / 17;

/// A search field's lens, for a tab bar's search; [fine], as it is drawn where it is larger.
@internal
Widget searchLensGlyph(Color color, double size, {bool fine = false}) =>
    _glyph(fine ? _Glyph.tabLens : _Glyph.lens, color, size);

/// The cross on a search field's round button, for a tab bar's search button that opens into the field.
@internal
Widget searchCloseGlyph(Color color, double size) =>
    _glyph(_Glyph.cross, color, size);

/// The one on a find bar's.
@internal
Widget findCloseGlyph(Color color, double size) =>
    _glyph(_Glyph.fineCross, color, size);

/// A search field of glass, as Apple's at the foot of a screen: a capsule with a lens, a button that clears what is typed, and while it is
/// in use a round button beside it that ends the search.
///
/// It is in use from when it gets the keyboard until that leaves it empty, or the round button ends it: the keyboard's search key puts the
/// keyboard away, and the words and the round button stay beside what was found.
///
/// The round button grows out of the field as it comes and flows back into it as it goes: that is its one change of shape. The field itself
/// presses like a button until it has the keyboard. As Apple's search bar, it keeps its height at every text size and its words grow only
/// a little: to 20.6 points at most. Put it where the keyboard leaves it seen (an app's own padding by [MediaQueryData.viewInsets]). In a
/// [GlassNavigationBar] it is as high as the bar's buttons, 44 points, as an iPad's search field in the bar. With a Mac's sizes
/// ([GlassDevice]) it is 28 high, 36 in a bar, and has a ring round it while it is typed in. Needs a [GlassScope] above it.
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
    this.textCapitalization = TextCapitalization.sentences,
    this.kind = GlassKind.regular,
    this.brightness,
  }) : opened = false,
       apart = 12;

  /// The same, with what only this package's own parts set.
  @internal
  const GlassSearchField.internal({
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
    this.textCapitalization = TextCapitalization.sentences,
    this.kind = GlassKind.regular,
    this.brightness,
    this.opened = false,
    this.apart = 12,
  });

  /// The text; null creates a controller.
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

  /// How the keyboard begins words: with a capital first, as in the searches of Apple's apps, when nothing is said.
  final TextCapitalization textCapitalization;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// Whether it is built with its round button out already, as where it takes the place of a tab bar's search button that has opened into it.
  @internal
  final bool opened;

  /// How far its round button lies from the field.
  @internal
  final double apart;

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

class _GlassSearchFieldState extends State<GlassSearchField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  late bool _used = widget.opened;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'GlassSearchField'));

  // Apple's: the search goes on without the keyboard while there are words.
  void _focusChanged(bool on) =>
      setState(() => _used = on || _used && _text.text.isNotEmpty);

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _close() {
    _focus.unfocus();
    if (_text.text.isNotEmpty) {
      _text.clear();
      widget.onChanged?.call('');
    }
    setState(() => _used = false);
    widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) {
    final close = widget.onClose;
    // In a bar as high as its buttons (the field 240 by 44 in an iPad's toolbar, 10 from the top as the keys' capsule).
    final sizes = Sizes.of(context),
        high = inGlassBar(context) ? sizes.key : sizes.field;
    // Its height is known before it is laid out, so the room for the round button opens inside it alone: the page around it keeps its layout
    // and its picture, and the other glass on the page keeps its backdrop. Apple's bar keeps its 48 points at every text size, and its words
    // and lens grow with the text only up to 20.6 points (x1.21, reached by xxxLarge and kept to accessibility 5).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: searchMost,
      child: Faint(
        off: !widget.enabled,
        child: SizedBox(
          width: double.infinity,
          height: high,
          child: RepaintBoundary(
            // Its button is a part of it: were it done with as the keyboard goes on to the button, the button would go and give the focus back,
            // and Tab would never leave the field.
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              onFocusChange: _focusChanged,
              child: GlassGroup.internal(
                // Apple's: 12 points between the field and its round button. Its button comes out of it without leaning it: Apple's search bar
                // moves its field one way only.
                spacing: widget.apart,
                lean: false,
                child: Row(
                  children: [
                    Expanded(child: _field(high)),
                    if (close != null)
                      // The field gives up room as the round button comes out of it; the glass is drawn by the group, so nothing here clips it.
                      Eased(
                        to: _used ? 1 : 0,
                        seconds: Moves.of(context) == Moves.none
                            ? 0
                            : _roomTime,
                        curve: Curves.easeOutCubic,
                        builder: (context, t, child) => SizedBox(
                          width: t * (high + widget.apart),
                          height: high,
                          child: OverflowBox(
                            alignment: AlignmentDirectional.centerEnd,
                            minWidth: high + widget.apart,
                            maxWidth: high + widget.apart,
                            child: child,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: widget.apart,
                          ),
                          child: GlassButton.round(
                            onPressed: widget.enabled ? _close : null,
                            diameter: high,
                            kind: widget.kind,
                            brightness: widget.brightness,
                            shown: _used,
                            semanticLabel:
                                widget.closeLabel ??
                                RawWidgetsLocalizations.of(context)
                                    .closeButtonLabel,
                            icon: Builder(
                              builder: (context) => _glyph(
                                _Glyph.cross,
                                IconTheme.of(context).color ?? _black,
                                macSizesAt(context) ? 24 * high / 44 : 24,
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
  }

  Widget _field(double high) => SearchPill(
    controller: _text,
    focusNode: _focus,
    high: high,
    hintText: widget.hintText,
    clearLabel: widget.clearLabel,
    enabled: widget.enabled,
    autofocus: widget.autofocus,
    textCapitalization: widget.textCapitalization,
    kind: widget.kind,
    brightness: widget.brightness,
    onChanged: widget.onChanged,
    onSubmitted: widget.onSubmitted,
    onEscape: widget.onClose == null ? null : _close,
  );
}

/// The glass of a search field: its lens, its words, and the button that clears them. [GlassSearchField] and a [GlassToolbar]'s search draw
/// it. Not exported.
@internal
class SearchPill extends StatefulWidget {
  /// Creates it.
  const SearchPill({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.high,
    this.hintText,
    this.clearLabel,
    this.enabled = true,
    this.autofocus = false,
    this.kind = GlassKind.regular,
    this.brightness,
    this.onChanged,
    this.onSubmitted,
    this.onFocusChange,
    this.onEscape,
    this.onTapOutside,
    this.arrange,
    this.button,
    this.glows = false,
    this.flat = false,
    this.filled = false,
    this.room,
    this.note,
    this.clears = true,
    this.finds = false,
    this.textCapitalization = TextCapitalization.sentences,
    this.action = TextInputAction.search,
    this.onEditingComplete,
    this.hintWay,
    this.hintLook,
    this.caret = true,
  });

  /// The text.
  final TextEditingController controller;

  /// The words' focus.
  final FocusNode focusNode;

  /// How high the glass is at least.
  final double high;

  /// See [GlassSearchField.hintText].
  final String? hintText;

  /// See [GlassSearchField.clearLabel].
  final String? clearLabel;

  /// See [GlassSearchField.textCapitalization]. Words to find on the page begin as they are typed.
  final TextCapitalization textCapitalization;

  /// See [GlassSearchField.enabled].
  final bool enabled;

  /// See [GlassSearchField.autofocus].
  final bool autofocus;

  /// See [GlassSearchField.kind].
  final GlassKind kind;

  /// See [GlassSearchField.brightness].
  final Brightness? brightness;

  /// See [GlassSearchField.onChanged].
  final ValueChanged<String>? onChanged;

  /// See [GlassSearchField.onSubmitted].
  final ValueChanged<String>? onSubmitted;

  /// Called as the words get the keyboard or lose it.
  final ValueChanged<bool>? onFocusChange;

  /// What Escape does; it clears the words when null.
  final VoidCallback? onEscape;

  /// What a touch outside it does; as [FieldKeys] has it when null.
  final TapRegionCallback? onTapOutside;

  /// Lays out what is on the glass, the lens and the words with their button; side by side when null.
  final Widget Function(BuildContext context, Widget lens, Widget words)?
  arrange;

  /// The button that lies on the glass while it is only that, with the lens for it; the glass then gives way under a finger as a button's, and
  /// is as wide as that button where it may be.
  final Widget Function(BuildContext context, Widget lens)? button;

  /// Whether the light of the finger that has asked for the words stays on the glass.
  final bool glows;

  /// Whether its glass isn't there (see [GlassShared]): it lies flat on the page.
  final bool flat;

  /// Whether it is a step in the glass it lies on, as a filled field, and no glass of its own.
  final bool filled;

  /// How far what is on it stays from its ends; its own when null.
  final EdgeInsetsGeometry? room;

  /// What stands after the words, before the button that clears them.
  final Widget? note;

  /// Whether that button is there once something is typed.
  final bool clears;

  /// Whether it is a find bar's. Measured on Apple's: its hint and its clear button are fainter there, and its caret is black.
  final bool finds;

  /// What the keyboard's key does.
  final TextInputAction action;

  /// What Return does with the keyboard; as [FieldKeys] has it when null.
  final VoidCallback? onEditingComplete;

  /// What tells that [hintLook] has changed.
  final Listenable? hintWay;

  /// How strong and how blurred, in points, the hint is while the field comes or goes. It fades by itself: under an [Opacity] it would be a
  /// flat grey.
  final (double, double) Function()? hintLook;

  /// Whether the caret shows in a field that has the focus.
  final bool caret;

  @override
  State<SearchPill> createState() => _SearchPillState();
}

class _SearchPillState extends State<SearchPill> with _KeyRing, PulledPast {
  // Apple's secondary label.
  static const _hint = Tones(
    Color(0x993C3C43),
    Color(0x99EBEBF5),
    Color(0xCC3C3C43),
    Color(0xB3EBEBF5),
  );

  bool _focused = false;

  void _clear() {
    widget.controller.clear();
    _changed('');
  }

  // With a Mac's sizes a second Escape leaves the field: there no tap beside it does.
  void _escape() => macSizesAt(context) && widget.controller.text.isEmpty
      ? widget.focusNode.unfocus()
      : _clear();

  // What was typed, without the letters that stand for tokens.
  String _said(String text) => switch (widget.controller) {
    TokenText(:final words) => words.text,
    _ => text,
  };

  String? _last;
  void _changed(String text) {
    final words = _said(text);
    // Not where only a token has gone.
    if (words == _last && widget.controller is TokenText) return;
    _last = words;
    widget.onChanged?.call(words);
  }

  @override
  Widget build(BuildContext context) => FieldKeys(
    child: ReturnField(
      keeps: widget.finds,
      submit: widget.onSubmitted == null && widget.onEditingComplete == null
          ? null
          : () {
              widget.onEditingComplete?.call();
              widget.onSubmitted?.call(_said(widget.controller.text));
            },
      child: _pill(context),
    ),
  );

  Widget _pill(BuildContext context) => TonesChange(
    brightness: widget.brightness,
    builder: (context, dark, strong) {
      final shade = clearTurnsDark(context, widget.kind);
      final light = shade ? 1.0 : dark,
          ink = Color.lerp(_black, _white, light)!,
          accent = GlassScope.accentOf(context);
      final desk = macSizesAt(context),
          body = Sizes.of(context).body,
          size = MediaQuery.textScalerOf(context).scale(body),
          grow = size / 17,
          high = widget.high,
          hint =
              widget.hintText ??
              RawWidgetsLocalizations.of(context).searchFieldLabel;
      final submitted = widget.onSubmitted == null
              ? null
              : (String text) => widget.onSubmitted!(_said(text)),
          // A find bar goes on to the next place found, and its words stay as they are.
          keys = widget.finds
              ? (complete: widget.onEditingComplete, submitted: submitted)
              : FieldKeys.onReturn(
                  context,
                  widget.controller,
                  action: widget.action,
                  complete: widget.onEditingComplete,
                  submitted: submitted,
                );
      // A press on the lens is one beside the words.
      final lens = IgnorePointer(
        child: ExcludeSemantics(
          child: _glyph(
            widget.finds ? _Glyph.fineLens : _Glyph.lens,
            ink,
            20 * grow,
          ),
        ),
      );
      Widget on({required Widget child}) => widget.filled
          ? FilledStep(child: child)
          : Glass(
              kind: widget.kind,
              brightness: widget.brightness,
              touch: _focused || !widget.enabled || widget.flat
                  ? (widget.glows ? afterglow : null)
                  : widget.button != null
                  ? const GlassTouch()
                  : fingerTouch,
              child: child,
            );
      return on(
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(child: _beside(context)),
            // Not round the button: that has a focus of its own.
            Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              onFocusChange: (on) {
                focusChanged(on);
                if (on == _focused) return;
                setState(() => _focused = on);
                widget.onFocusChange?.call(on);
              },
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape):
                      widget.onEscape ?? _escape,
                },
                child: Ring(
                  shown: desk ? _focused : ringed,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: high),
                    child: Padding(
                      padding:
                          widget.room ??
                          (desk
                              ? const EdgeInsetsDirectional.only(
                                  start: 10,
                                  end: 6,
                                )
                              // Measured on Apple's: the lens 14 points from the glass's end, the words 40.7, on a field 44 high 39.7.
                              : const EdgeInsetsDirectional.only(
                                  start: 12.2,
                                  end: 10.4,
                                )),
                      child: _arranged(
                        context,
                        desk
                            ? 6
                            : high < 48
                            ? 7.5
                            : 8.5,
                        lens,
                        Row(
                          spacing: desk ? 6 : 8,
                          children: [
                            Expanded(
                              child: ListenableBuilder(
                                listenable: widget.controller,
                                builder: (context, field) => Semantics(
                                  container: true,
                                  // Its name goes with the hint as somebody types.
                                  label: widget.controller.text.isEmpty
                                      ? null
                                      : hint,
                                  customSemanticsActions: switch (widget
                                      .controller) {
                                    TokenText(:final tokens, :final remove)
                                        when tokens.isNotEmpty =>
                                      {
                                        for (final token in tokens)
                                          CustomSemanticsAction(
                                            label:
                                                '${RawWidgetsLocalizations.of(context).tagInputDeleteLabel} ${token.label}',
                                          ): () =>
                                              remove(token),
                                      },
                                    _ => null,
                                  },
                                  child: field,
                                ),
                                child: RawTextField(
                                  scrollController: scroll,
                                  controller: widget.controller,
                                  focusNode: widget.focusNode,
                                  // The cursor stays where it was when the focus comes back from a menu.
                                  selectAllOnFocus:
                                      widget.finds ||
                                          !presentsAsDesktop(context)
                                      ? false
                                      : null,
                                  hintText: hint,
                                  enabled: widget.enabled,
                                  autofocus: widget.autofocus,
                                  keyboardType: TextInputType.text,
                                  textInputAction: widget.action,
                                  // As the keyboard of iOS's search.
                                  textCapitalization: widget.finds
                                      ? TextCapitalization.none
                                      : widget.textCapitalization,
                                  onEditingComplete: keys.complete,
                                  onChanged: _changed,
                                  onSubmitted: keys.submitted,
                                  onTapOutside: widget.onTapOutside,
                                  style: _wordsIn(ink, body),
                                  cursorColor: !widget.caret
                                      ? accent.withValues(alpha: 0)
                                      : widget.finds
                                      ? ink
                                      : accent,
                                  selectionControls: fieldKnobs(
                                    context,
                                    accent,
                                  ),
                                  contextMenuBuilder: _editMenu(
                                    widget.brightness,
                                  ),
                                  magnifierConfiguration: glassMagnifier(
                                    widget.brightness,
                                  ),
                                  cursorWidth: 2,
                                  cursorRadius: const Radius.circular(1),
                                  selectionColor: markedWash(
                                    context,
                                    accent,
                                    dark,
                                  ),
                                  keyboardAppearance: light > .5
                                      ? Brightness.dark
                                      : Brightness.light,
                                  builder: (context, details) => Padding(
                                    padding: EdgeInsets.symmetric(
                                      // In the middle of the glass at every size of the words.
                                      vertical: math.max(
                                        0,
                                        (high - 1.2 * size) / 2,
                                      ),
                                    ),
                                    child: SystemLine(
                                      child: RawTextFieldHint(
                                        field: details,
                                        // Apple's is never seen with the first letter.
                                        fadeDuration: Duration.zero,
                                        // The secondary tone, a step from the glass under it; on clear glass made dark, the dark one. On a style's glass, the
                                        // stronger step, as on its panes, since its clearer glass lets more of the page through than Apple's (our own rules).
                                        hint: ListenableBuilder(
                                          listenable:
                                              widget.hintWay ??
                                              kAlwaysCompleteAnimation,
                                          builder: (context, words) {
                                            final (opacity, blur) =
                                                widget.hintLook?.call() ??
                                                (1.0, 0.0);
                                            if (widget.flat) {
                                              final color = _hint.at(
                                                light,
                                                strong,
                                              );
                                              return DefaultTextStyle.merge(
                                                style: TextStyle(
                                                  color: color.withValues(
                                                    alpha: color.a * opacity,
                                                  ),
                                                ),
                                                child: words!,
                                              );
                                            }
                                            return GlassWords(
                                              brightness: shade
                                                  ? Brightness.dark
                                                  : widget.brightness,
                                              panel:
                                                  pageStyle(context)
                                                      .optics
                                                      .milk >
                                                  0,
                                              child: SoftGlassTextTone(
                                                tone: widget.finds
                                                    ? GlassTextTone.tertiary
                                                    : GlassTextTone.secondary,
                                                opacity: opacity,
                                                blur: blur,
                                                // Off glass the field's own pane, opaque, is what lies under it.
                                                ground: widget.filled
                                                    ? null
                                                    : groundOffGlass(
                                                        context,
                                                        widget.kind,
                                                        dark,
                                                      ),
                                                child: words!,
                                              ),
                                            );
                                          },
                                          child: _HintWords(
                                            hint,
                                            // Stronger in the bar of an iPad.
                                            style:
                                                !desk &&
                                                    inGlassBar(context) &&
                                                    wideMenus(context)
                                                ? const TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                  )
                                                : null,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ?widget.note,
                                ListenableBuilder(
                                  listenable: widget.controller,
                                  builder: (context, _) => BarSign(
                                    index: 2,
                                    end: true,
                                    child: _ClearMark(
                                      shown:
                                          widget.controller.text.isNotEmpty &&
                                          widget.enabled &&
                                          widget.clears,
                                      label:
                                          widget.clearLabel ??
                                          BuiltInWords.of(context).clearText ??
                                          RawWidgetsLocalizations.of(context)
                                              .clearButtonTooltip,
                                      onPressed: _clear,
                                      color: widget.finds
                                          ? ink.withValues(alpha: .22)
                                          : desk
                                          ? ink.withValues(alpha: .85)
                                          : ink,
                                      size: (desk ? 18 : 17) * grow,
                                      box: 8 + 18 * grow,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.button case final button?) button(context, lens),
          ],
        ),
      );
    },
  );

  // Under the words: a press on the glass beside them, on the lens or at an end, begins to write, as in Apple's (iOS 27.2), and in a Mac's
  // marks what is in the field (macOS 27.3).
  Widget _beside(BuildContext context) => TextFieldTapRegion(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: widget.enabled
          ? () {
              widget.focusNode.requestFocus();
              if (!macSizesAt(context)) return;
              widget.controller.selection = TextSelection(
                baseOffset: 0,
                extentOffset: widget.controller.text.length,
              );
            }
          : null,
    ),
  );

  Widget _arranged(
    BuildContext context,
    double apart,
    Widget lens,
    Widget words,
  ) =>
      widget.arrange?.call(
        context,
        lens,
        Padding(
          padding: EdgeInsetsDirectional.only(start: apart),
          child: words,
        ),
      ) ??
      Row(
        spacing: apart,
        children: [
          lens,
          Expanded(child: words),
        ],
      );
}

/// The field a bar's title is renamed in: the name in the title's weight on a flat grey, all of it marked, and a cross that takes it away.
/// Not exported.
class BarNameField extends StatefulWidget {
  /// Starts with [name].
  const BarNameField({
    super.key,
    required this.name,
    required this.onDone,
    required this.centred,
    this.brightness,
  });

  /// What it starts with.
  final String name;

  /// Told once, as it is over, what is in it, or null for the old name: after Escape, or with nothing in it. [keys] says whether a key ended
  /// it, and not a press beside it.
  final void Function(String? name, {required bool keys}) onDone;

  /// Whether the name stands in the middle, as in the whole width of a phone's bar.
  final bool centred;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// How high it is: 34 on a phone and an iPad as Apple's, and 24 with a Mac's sizes.
  static double heightOf(BuildContext context) => macSizesAt(context) ? 24 : 34;

  @override
  State<BarNameField> createState() => BarNameFieldState();
}

/// Ends the field from outside ([keep]).
class BarNameFieldState extends State<BarNameField> with PulledPast {
  // Marked from the end to the start, so that a name too long for the field shows its start.
  late final _words = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.name,
      selection: TextSelection(baseOffset: widget.name.length, extentOffset: 0),
    ),
  );
  final _focus = FocusNode(debugLabel: 'GlassNavigationBar name');
  bool _had = false, _over = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_moved);
    // The menu it was chosen in gives the keyboard back to the title as it closes, at the end of this frame.
    SchedulerBinding.instance
      ..addPostFrameCallback(
        (_) => SchedulerBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_over) _focus.requestFocus();
        }),
      )
      ..scheduleFrame();
  }

  // Somebody went on elsewhere, and not to another app for a moment.
  void _moved() {
    if (_focus.hasFocus) {
      _had = true;
    } else if (_had &&
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
            AppLifecycleState.resumed) {
      keep();
    }
  }

  /// Ends it with what is in it.
  void keep({bool keys = false}) => _done(_words.text, keys: keys);

  void _done(String? name, {required bool keys}) {
    if (_over) return;
    // The title stands there again at once: only the grey is left to fade.
    setState(() => _over = true);
    widget.onDone(
      name == null || name.trim().isEmpty ? null : name,
      keys: keys,
    );
  }

  @override
  void dispose() {
    _focus.dispose();
    _words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: widget.brightness,
    builder: (context, dark, strong) {
      final desk = macSizesAt(context),
          high = BarNameField.heightOf(context),
          size = desk ? 15.0 : 17.0,
          ink = pageInk(context).at(dark, strong),
          accent = GlassScope.accentOf(context),
          words = BuiltInWords.of(context);
      return CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              _done(null, keys: true),
        },
        // With the cross, a press on which isn't one beside the field.
        child: TextFieldTapRegion(
          child: DecoratedBox(
            // Apple's tertiary fill: 227, 227, 233 on a page of 242, 242, 247. Its corners are 9.
            decoration: ShapeDecoration(
              color: _nameFill.at(dark, strong),
              shape: GlassRoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(desk ? 6 : 9),
              ),
            ),
            child: SizedBox(
              height: high,
              child: Opacity(
                opacity: _over ? 0 : 1,
                child: Row(
                  children: [
                    const SizedBox(width: 7),
                    Expanded(
                      child: Semantics(
                        container: true,
                        label: words.rename,
                        child: RawTextField(
                          scrollController: scroll,
                          controller: _words,
                          focusNode: _focus,
                          selectAllOnFocus: false,
                          textAlign: widget.centred
                              ? TextAlign.center
                              : TextAlign.start,
                          textInputAction: TextInputAction.done,
                          textCapitalization: TextCapitalization.sentences,
                          onEditingComplete: () {},
                          onSubmitted: (_) => keep(keys: true),
                          onTapOutside: (_) => keep(),
                          style: _wordsIn(
                            ink,
                            size,
                          ).copyWith(fontWeight: FontWeight.w600),
                          cursorColor: accent,
                          selectionControls: fieldKnobs(context, accent),
                          contextMenuBuilder: _editMenu(widget.brightness),
                          magnifierConfiguration: glassMagnifier(
                            widget.brightness,
                          ),
                          cursorWidth: 2,
                          cursorRadius: const Radius.circular(1),
                          selectionColor: markedWash(context, accent, dark),
                          keyboardAppearance: dark > .5
                              ? Brightness.dark
                              : Brightness.light,
                          builder: (context, details) => Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: math.max(0, (high - 1.2 * size) / 2),
                            ),
                            child: SystemLine(child: details.editableText),
                          ),
                        ),
                      ),
                    ),
                    // The cross stands 15 in from the end, and its room stays without it: the name is in the middle of the rest.
                    SizedBox(
                      width: high + 1,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: ListenableBuilder(
                          listenable: _words,
                          builder: (context, _) => _ClearMark(
                            shown: _words.text.isNotEmpty,
                            label:
                                words.clearText ??
                                RawWidgetsLocalizations.of(context)
                                    .clearButtonTooltip,
                            onPressed: _words.clear,
                            color: _nameCross.at(dark, strong),
                            size: desk ? 14 : 17,
                            box: desk ? 22 : 30,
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
    },
  );
}

// 182, 182, 186 on the fill in the light.
const _nameCross = Tones(
  Color(0x453C3C43),
  Color(0x4CEBEBF5),
  Color(0x993C3C43),
  Color(0x99EBEBF5),
);

const _nameFill = Tones(
  Color(0x1F767680),
  Color(0x3D767680),
  Color(0x33767680),
  Color(0x52767680),
);

/// The words of an empty field, on lines as high as those typed into it: a script that the field's own font doesn't have, as Thai in an app with a
/// font of its own, comes from one with a higher line.
class _HintWords extends StatelessWidget {
  const _HintWords(
    this.words, {
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String words;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) => Text(
    words,
    style: style,
    // As EditableText's.
    strutStyle: StrutStyle.fromTextStyle(
      DefaultTextStyle.of(context).style.merge(style),
      forceStrutHeight: true,
    ),
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
  );
}

// Measured on Apple's: the round mark that clears a search is a quarter strong under a finger. It stays so for .15 s after the words have
// gone, and shrinks away in .1. Where they go by themselves, as when the search ends, it is gone in .07.
class _ClearMark extends StatefulWidget {
  const _ClearMark({
    required this.shown,
    required this.label,
    required this.onPressed,
    required this.color,
    required this.size,
    required this.box,
  });

  final bool shown;
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final double size, box;

  @override
  State<_ClearMark> createState() => _ClearMarkState();
}

class _ClearMarkState extends State<_ClearMark> {
  bool _down = false;

  @override
  void didUpdateWidget(_ClearMark old) {
    super.didUpdateWidget(old);
    if (widget.shown && !old.shown) _down = false;
  }

  void _press(bool down) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) {
    final moves = Moves.of(context);
    return Eased(
      to: widget.shown ? 1 : 0,
      seconds: moves == Moves.none
          ? 0
          : widget.shown
          ? .1
          : _down
          ? .25
          : .07,
      curve: !widget.shown && _down ? const Interval(.6, 1) : Curves.easeOut,
      builder: (context, there, _) {
        if (there == 0 && !widget.shown) return const SizedBox.shrink();
        final mark = SizedBox.square(
          dimension: widget.box,
          child: Strength(
            strength: (_down ? .25 : 1) * there,
            child: Transform.scale(
              scale: moves == Moves.all ? .7 + .3 * there : 1,
              child: Center(
                child: _glyph(_Glyph.clear, widget.color, widget.size),
              ),
            ),
          ),
        );
        if (!widget.shown) {
          return IgnorePointer(child: ExcludeSemantics(child: mark));
        }
        return Semantics(
          container: true,
          button: true,
          label: widget.label,
          onTap: widget.onPressed,
          child: ExcludeSemantics(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => _press(true),
                onTapCancel: () => _press(false),
                onTap: widget.onPressed,
                child: mark,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A count to step up and down, as Apple's stepper: a grey capsule with a minus and a plus; with a Mac's sizes ([GlassDevice]) AppKit's, a
/// pair of arrows one over the other, 20 by 24, greyed where it can't be used.
///
/// One keyboard stop: the arrows step it, Home and End go to the ends; a screen reader hears its value and can raise or lower it. A finger
/// or a mouse held on a half steps again and again. The half that can go no further is faint. Needs a [GlassScope] above it.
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

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How a screen reader says a value; the number when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Light or dark; null follows the platform.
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
  // Apple's stepper: 93 x 32 points, on a Mac 24 high in the same shape; the fill a grey that lets the page through (226 on 242 in the light, 18 on black in the dark).
  Size get _size => Sizes.of(context).stepper;
  // The value last asked for, until the parent gives it back: steps held down may come faster than frames.
  double? _asked;

  // Steps, or says that it can go no further.
  bool _go(bool up) {
    final v = _asked ?? widget.value;
    if (up ? v >= widget.max : v <= widget.min) return false;
    final next = up
        ? math.min(v + widget.step, widget.max)
        : math.max(v - widget.step, widget.min);
    _asked = next;
    widget.onChanged!(next);
    return true;
  }

  @override
  void didUpdateWidget(GlassStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    _asked = null;
  }

  @override
  Widget build(BuildContext context) {
    // Apple's keeps its size at every text size.
    final change = widget.onChanged,
        desk = macSizesAt(context),
        size = desk ? macStepper : _size;
    // Off, an iPhone's looks as it does on: its stepper shows no change when disabled; a Mac's greys, as AppKit's does.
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
          RawWidgetsLocalizations.of(context).formatDecimal,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: MouseCursor.defer,
      minimumSize: Size(size.width, desk ? size.height : 40),
      builder: (context, states) => TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) {
          final ink = Color.lerp(_black, _white, dark)!,
              end = _hint.at(dark, strong);
          // A half at its end greys its sign to Apple's tertiary grey, on or off (179 on 228 in the light, 84 on 18 in the dark, 95 and 152
          // with more contrast); off, the other signs stay as they are on.
          final more = widget.value < widget.max,
              less = widget.value > widget.min;
          Widget sign(_Glyph glyph, {required bool on}) =>
              _glyph(glyph, on ? ink : end, 13 * size.height / 32);
          return Ring(
            shown: states.contains(WidgetState.focused),
            shape: desk
                ? const GlassShape.rounded(macCorner)
                : const GlassShape.capsule(),
            child: StepPane(
              size: size,
              dark: dark,
              strong: strong,
              onStep: change == null ? null : _go,
              can: (up: more, down: less),
              upright: desk,
              up: desk ? null : sign(_Glyph.plus, on: more),
              down: desk ? null : sign(_Glyph.minus, on: less),
            ),
          );
        },
      ),
    );
  }
}

/// A number to type, with a stepper beside it that steps it up and down, as Apple sets a field and a stepper side by side.
///
/// The number lies at the end of a soft grey capsule as wide as the widest number it can hold ([width]), the stepper is Apple's grey one
/// with a minus and a plus. With a [label] it is a row: the label at the start, the field and the stepper at the end. With a Mac's sizes
/// ([GlassDevice]) the field is AppKit's white box with a line, 24 high, with the accent's ring while it has the keyboard, and the stepper the
/// Mac's small upright one, 20 by 24; [fieldStyle] asks for the grey capsule there. The number is written in the reader's digits
/// and separators; one that is typed is taken with Enter or when the field is left, kept within [min] and [max], and one that doesn't read
/// puts the last back. In the field Up and Down step it, Page Up and Page Down by [pageStep]. Held, a half of the stepper steps again and
/// again, and the half that can go no further is grey. The stepper is no stop for the keyboard and no node for a screen reader: the field is
/// both, and a screen reader raises and lowers it. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassNumberField(label: const Text('Guests'), value: guests, min: 1, max: 12, onChanged: (v) => setState(() => guests = v ?? 1))
/// ```
class GlassNumberField extends StatelessWidget {
  /// Creates a number field.
  const GlassNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.width,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.hintText,
    this.fieldStyle,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.errorText,
    this.brightness,
  }) : assert(step > 0),
       assert(min == null || max == null || min <= max);

  /// The number shown; null while the field is empty.
  final double? value;

  /// Called with the number as it is taken (Enter, the field left, a step), or null when the field is emptied. It is faint and doesn't
  /// answer when null.
  final ValueChanged<double?>? onChanged;

  /// What the number is, in front of it, as "Guests". A [Text] is also what a screen reader calls the field, unless [semanticLabel] says
  /// otherwise.
  final Widget? label;

  /// How wide the field is, without the stepper. When null, as wide as the widest number between [min] and [max] with its decimals, at
  /// least 80 (a Mac's 64), and wider with larger text; four digits where there is no end.
  final double? width;

  /// The least number; null for none.
  final double? min;

  /// The greatest number; null for none.
  final double? max;

  /// How far a step goes: to the next multiple of it, counted from [min] or 0. One by default, whole numbers, with no decimal key.
  final double step;

  /// How far Page Up and Page Down go; ten steps when null.
  final double? pageStep;

  /// The decimals a typed number keeps; as many as [step] and [min] have when null.
  final int? fractionDigits;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Shown while it is empty, in a faint grey.
  final String? hintText;

  /// The field's look: with a Mac's sizes a white box with a line ([GlassTextFieldStyle.bordered]), elsewhere a grey capsule
  /// ([GlassTextFieldStyle.filled]), when null.
  final GlassTextFieldStyle? fieldStyle;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How a screen reader says the numbers a step goes to ("3 guests"); the number when null.
  final String Function(double value)? semanticFormatterCallback;

  /// What is wrong with the number, in words under it, or null. A screen reader hears them as they come, and the field as invalid.
  final String? errorText;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  // Between the field and the stepper: ours, as between two parts side by side in a row; a Mac's as AppKit's date picker has it.
  static double _gap(bool desk) => desk ? 4 : 8;

  // Held on a half, a pointer steps after half a second, as Apple's stepper, and then every tenth: Apple's quicker pace.
  static const _wait = Duration(milliseconds: 500),
      _pace = Duration(milliseconds: 100);

  // The decimals of [v], as it is written in the shortest way.
  static int _decimals(double v) {
    final s = v.toString(), dot = s.indexOf('.');
    if (dot < 0 || s.contains('e')) return 0;
    return s.substring(dot + 1).replaceFirst(RegExp(r'0+$'), '').length;
  }

  // As wide as the widest number it holds, with the field's room on each side: ours.
  double _width(BuildContext context, bool desk, GlassTextFieldStyle style) {
    final most = [
          min,
          max,
        ].whereType<double>().fold(0.0, (a, v) => math.max(a, v.abs())),
        whole = min == null || max == null
            ? 4
            : math.max(1, most.truncate().toString().length),
        decimals =
            fractionDigits ??
            math.max(_decimals(step), min == null ? 0 : _decimals(min!)),
        sign = (min ?? -1) < 0 ? '-' : '',
        words = sign + '8' * whole + (decimals > 0 ? '.' + '8' * decimals : ''),
        size = MediaQuery.textScalerOf(context).scale(Sizes.of(context).body);
    final painter = TextPainter(
      text: TextSpan(
        text: words,
        style: DefaultTextStyle.of(context).style.copyWith(fontSize: size),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final wide = painter.width;
    painter.dispose();
    return math.max(
      desk ? 64 : 80,
      (wide +
              (style == GlassTextFieldStyle.bordered
                  ? 16
                  : desk
                  ? 24
                  : 32) +
              2)
          .ceilToDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final desk = macSizesAt(context), on = onChanged != null;
    final label = this.label,
        named = semanticLabel ?? (label is Text ? label.data : null),
        style = fieldStyleOf(context, fieldStyle),
        wide = width ?? _width(context, desk, style);
    final input = RawNumberField(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      pageStep: pageStep,
      fractionDigits: fractionDigits,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: named,
      semanticFormatterCallback: semanticFormatterCallback,
      repeatDelay: _wait,
      repeatInterval: _pace,
      fieldBuilder: (context, field) => PartOfField(
        // A click beside it that leaves it the keyboard tells the number typed too: a button there reads the app's.
        child: FieldKeys(
          beside: field.onEditingComplete,
          child: ReturnField(
            tell: field.onEditingComplete,
            child: GlassTextField(
              controller: field.controller,
              focusNode: field.focusNode,
              keyboardType: field.keyboardType,
              inputFormatters: field.inputFormatters,
              onEditingComplete: field.onEditingComplete,
              hintText: hintText,
              enabled: on,
              fieldStyle: style,
              textAlign: TextAlign.end,
              brightness: brightness,
            ),
          ),
        ),
      ),
      // The room between the field and the stepper lies in the boxes of the halves beside it, undrawn and taking no tap, so that a screen
      // reader's box of the field ends where its capsule does, as far as a tap reaches it.
      buttonBuilder: (context, button) => _StepHalf(
        button: button,
        upright: desk,
        before: desk || !button.isIncrement ? _gap(desk) : 0,
        brightness: brightness,
      ),
      layoutBuilder: (context, field, decrement, increment) {
        // A Mac's: AppKit's stepper beside a field, 20 by 24 and 4 from it, as the date picker's time has it.
        final size = desk ? const Size(20, 24) : Sizes.of(context).stepper,
            gap = _gap(desk),
            rtl = Directionality.of(context) == TextDirection.rtl;
        Widget steps = TonesChange(
          brightness: brightness,
          builder: (context, dark, strong) => desk
              ? _MacSteps(
                  room: gap,
                  rtl: rtl,
                  dark: dark,
                  strong: strong,
                  off: !on,
                  can: (
                    up: value == null || max == null || value! < max!,
                    down: value == null || min == null || value! > min!,
                  ),
                  child: SizedBox(
                    width: size.width + gap,
                    height: size.height,
                    child: Column(
                      children: [
                        Expanded(child: increment),
                        Expanded(child: decrement),
                      ],
                    ),
                  ),
                )
              : CustomPaint(
                  foregroundPainter: _StepLine(
                    stepColours(dark, strong).line,
                    gap,
                    rtl: rtl,
                  ),
                  child: ClipPath(
                    clipper: _StepClip(gap, rtl: rtl),
                    child: SizedBox(
                      width: size.width + gap,
                      height: size.height,
                      child: Row(
                        children: [
                          SizedBox(
                            width: gap + size.width / 2,
                            child: decrement,
                          ),
                          Expanded(child: increment),
                        ],
                      ),
                    ),
                  ),
                ),
        );
        if (!desk) steps = Reach(child: steps);
        // Never wider than the room there is beside the stepper.
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SizedBox(width: wide, child: field),
            ),
            steps,
          ],
        );
      },
    );
    Widget told(GlassTextFieldStyle? style, Widget child) => FieldWithError(
      errorText: errorText,
      enabled: on,
      focusNode: focusNode,
      style: style,
      brightness: brightness,
      child: child,
    );
    if (label == null) {
      return told(style, input);
    }
    // The label as a row's words: the body's size, in ink, a faint grey when it can't be used. Where the field and the stepper don't fit
    // beside it, as with large text, they go under it, as Apple's rows of a form do. It stands outside the field's node, which a tap reaches
    // all over.
    final words = TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => DefaultTextStyle.merge(
        style: TextStyle(
          fontSize: Sizes.of(context).body,
          color: (on ? pageInk(context) : _hint).at(dark, strong),
        ),
        child: SystemLine.own(
          child: named == null ? label : ExcludeSemantics(child: label),
        ),
      ),
    );
    return told(
      null,
      SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: desk ? 8 : 16,
          runSpacing: desk ? 4 : 8,
          children: [words, input],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// Round the text field of a number field or a tag field: its node is part of that field's own. Not exported.
@internal
class PartOfField extends InheritedWidget {
  /// Marks [child].
  const PartOfField({super.key, required super.child});

  @override
  bool updateShouldNotify(PartOfField old) => false;
}

// A half of a number field's stepper: its part of the grey capsule, darker while it is held, and its sign, grey where it can go no further.
class _StepHalf extends StatelessWidget {
  const _StepHalf({
    required this.button,
    required this.upright,
    required this.before,
    required this.brightness,
  });

  final RawNumberFieldButtonDetails button;
  final bool upright;
  // The room before it, towards the field: in its box, but neither drawn nor tapped.
  final double before;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) {
      final colours = stepColours(dark, strong),
          up = button.isIncrement,
          states = button.states,
          ink = states.contains(WidgetState.disabled)
              ? _hint.at(dark, strong)
              : Color.lerp(_black, _white, dark)!;
      if (upright) {
        // A Mac's: AppKit's arrow on the ground that [_MacSteps] lays under both halves.
        return Padding(
          padding: EdgeInsetsDirectional.only(start: before),
          child: MacArrow(
            up: up,
            color:
                (states.contains(WidgetState.disabled)
                        ? macOffInk
                        : macArrowInk)
                    .at(dark, strong),
          ),
        );
      }
      return Padding(
        padding: EdgeInsetsDirectional.only(start: before),
        child: ColoredBox(
          color: states.contains(WidgetState.pressed)
              ? colours.held
              : colours.fill,
          child: Center(
            child: _glyph(
              up ? _Glyph.plus : _Glyph.minus,
              ink,
              13 * Sizes.of(context).stepper.height / 32,
            ),
          ),
        ),
      );
    },
  );
}

// A Mac's stepper beside a number field: AppKit's ground under the field's two step buttons, which draw their arrows on it. The half a
// pointer holds down takes the held grey and the line goes, while the pointer stays on that half, as AppKit's; a half that can go no
// further takes none.
class _MacSteps extends StatefulWidget {
  const _MacSteps({
    required this.room,
    required this.rtl,
    required this.dark,
    required this.strong,
    required this.off,
    required this.can,
    required this.child,
  });

  // The room before the stepper, towards the field: in the box, but not drawn.
  final double room;
  final bool rtl;
  final double dark, strong;
  final bool off;
  final ({bool up, bool down}) can;
  final Widget child;

  @override
  State<_MacSteps> createState() => _MacStepsState();
}

class _MacStepsState extends State<_MacSteps> {
  int? _pointer; // the pointer that pressed, while it is down
  bool? _pressed; // the half it pressed
  bool? _held; // the half drawn held

  // The half at [at], where one can be held there.
  bool? _half(Offset at) {
    final box = context.size;
    if (box == null || widget.off) return null;
    final steps = _capsule(box, widget.room, rtl: widget.rtl);
    if (!steps.contains(at)) return null;
    final up = at.dy < steps.center.dy;
    return (up ? widget.can.up : widget.can.down) ? up : null;
  }

  void _show(bool? held) {
    if (mounted && held != _held) setState(() => _held = held);
  }

  void _end(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = _pressed = null;
    _show(null);
  }

  @override
  void didUpdateWidget(_MacSteps old) {
    super.didUpdateWidget(old);
    // A half that has gone as far as it can lets go.
    if (_held case final up?
        when widget.off || !(up ? widget.can.up : widget.can.down)) {
      _held = null;
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) {
      if (_pointer != null) return;
      _pointer = e.pointer;
      _show(_pressed = _half(e.localPosition));
    },
    onPointerMove: (e) {
      if (e.pointer != _pointer || _pressed == null) return;
      _show(_half(e.localPosition) == _pressed ? _pressed : null);
    },
    onPointerUp: _end,
    onPointerCancel: _end,
    child: CustomPaint(
      painter: MacStepPainter(
        dark: widget.dark,
        strong: widget.strong,
        held: _held,
        off: widget.off,
        before: widget.room,
        rtl: widget.rtl,
      ),
      child: widget.child,
    ),
  );
}

// Where a stepper's capsule lies in its box: past the room before it, towards the field.
Rect _capsule(Size size, double room, {required bool rtl}) =>
    Rect.fromLTWH(rtl ? 0 : room, 0, size.width - room, size.height);

// Apple's line between a stepper's halves: three quarters of its height.
class _StepLine extends CustomPainter {
  const _StepLine(this.color, this.room, {required this.rtl});

  final Color color;
  final double room;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final x = _capsule(size, room, rtl: rtl).center.dx, h = size.height * .375;
    canvas.drawLine(
      Offset(x, size.height / 2 - h),
      Offset(x, size.height / 2 + h),
      Paint()
        ..color = color
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_StepLine old) =>
      old.color != color || old.room != room || old.rtl != rtl;
}

// A stepper's capsule, past the room before it.
class _StepClip extends CustomClipper<Path> {
  const _StepClip(this.room, {required this.rtl});

  final double room;
  final bool rtl;

  @override
  Path getClip(Size size) {
    final r = _capsule(size, room, rtl: rtl);
    return Path()..addRRect(
      RRect.fromRectAndRadius(r, Radius.circular(r.shortestSide / 2)),
    );
  }

  @override
  bool shouldReclip(_StepClip old) => old.room != room || old.rtl != rtl;
}

// Apple's selection knobs on a phone or tablet (iOS 27.2), in the accent: a dot 16 points across on a bar 2 points wide along the selection's
// edge, through its line; the dot's middle 5.33 points past the line, so that it covers 2.67 of it; the dot's shadow, black at .31, 2 points
// down and blurred by a sigma of 8, lies on the bar too. Like iOS's they take no tap. A mouse's systems keep ui_core's (none).
const _knob = 16.0, _knobPast = 16 / 3;

// A field's edit menu: the system's where the field can show it (iOS), the glass one everywhere else.
EditableTextContextMenuBuilder _editMenu(Brightness? brightness) =>
    (context, state) => SystemContextMenu.isSupportedByField(state)
    ? SystemContextMenu.editableText(
        editableTextState: state,
        items: systemEditItems(context, state),
      )
    : GlassEditMenu.editableText(
        editableTextState: state,
        brightness: brightness,
      );

/// What lies under marked words, in a field and on a page, as the page is [dark], from 0 to 1. Not exported.
//
// Apple's: on iOS the accent at .2, in the dark at .35. A Mac's is solid: the accent at .3 over white, in the dark over a grey.
Color markedWash(BuildContext context, Color accent, double dark) {
  if (!macSizesAt(context)) {
    return accent.withValues(alpha: .2 + .15 * dark);
  }
  if (calmAt(context)) return calmChosen.at(dark, 0);
  final wash = accent.withValues(alpha: .3);
  return Color.lerp(
    wash,
    Color.alphaBlend(wash, const Color(0xFF5A5A5A)),
    dark,
  )!;
}

/// The knobs at the ends of marked words, in a field and on a page. Not exported.
//
// The knob with its dot on top stands at the selection's start, on the right in right-to-left words, and Flutter calls
// the start's handle the right one there; the field's direction says which is which. The platform in force (a phone's
// look in a desktop's browser is a phone's), as ui_core's text field's own handles are. With a Mac's sizes there are none, whatever it is.
TextSelectionControls fieldKnobs(BuildContext context, Color accent) =>
    switch (RawPlatformScope.of(context)) {
      _ when macSizesAt(context) => RawTextSelectionControls.platform(
        TargetPlatform.macOS,
      ),
      TargetPlatform.iOS ||
      TargetPlatform.android ||
      TargetPlatform.fuchsia => _Knobs.of(
        context,
        accent,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
      final other => RawTextSelectionControls.platform(other),
    };

class _Knobs extends RawTextSelectionControls {
  _Knobs(BuildContext words, this.accent, {required this.rtl})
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
          _ => _UnderBars(
            words: words,
            top: (type == TextSelectionHandleType.left) != rtl,
            child: CustomPaint(
              painter: _KnobPainter(
                accent,
                top: (type == TextSelectionHandleType.left) != rtl,
              ),
            ),
          ),
        },
      );

  final Color accent;
  final bool rtl;

  // Flutter builds the knobs again when it is given others, so the words keep theirs.
  static final _made = Expando<_Knobs>();

  static _Knobs of(BuildContext words, Color accent, {required bool rtl}) {
    final last = _made[words];
    if (last != null && last.accent == accent && last.rtl == rtl) return last;
    return _made[words] = _Knobs(words, accent, rtl: rtl);
  }

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) => super.buildHandle(context, type, textLineHeight);
}

// A knob is drawn over the page, its bars too. An iPhone's goes under a bar with its line: this one fades as the bar comes over the line.
class _UnderBars extends StatefulWidget {
  const _UnderBars({
    required this.words,
    required this.top,
    required this.child,
  });

  // The field or the page that the marked words are in.
  final BuildContext words;

  // Whether the dot stands over the line, not under it.
  final bool top;

  final Widget child;

  @override
  State<_UnderBars> createState() => _UnderBarsState();
}

class _UnderBarsState extends State<_UnderBars> {
  double _shows = 1;

  @override
  void initState() {
    super.initState();
    _look();
  }

  // After each frame there is, as where a knob is is known only then: it follows its line without being built or painted again.
  void _look() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final shows = _free();
    if (shows != _shows) setState(() => _shows = shows);
    _look();
  });

  // How much of its line no bar covers.
  double _free() {
    final words = widget.words,
        page = words.mounted
            ? words.getElementForInheritedWidgetOfExactType<RawScrollPadding>()
            : null;
    if (page == null) return 1;
    final box = context.findRenderObject()! as RenderBox,
        dot = _knob / 2 + _knobPast,
        line = MatrixUtils.transformRect(
          box.getTransformTo(null),
          widget.top
              ? Rect.fromLTRB(0, dot, box.size.width, box.size.height)
              : Rect.fromLTRB(0, 0, box.size.width, box.size.height - dot),
        ),
        view = View.of(context),
        safe = EdgeInsets.fromViewPadding(
          view.viewPadding,
          view.devicePixelRatio,
        ),
        screen = view.physicalSize.height / view.devicePixelRatio,
        free = RawScrollPadding.freeOf(page);
    // Nothing to see on a page that is still as small as nothing.
    if (line.isEmpty) return _shows;
    // The clock and the line at the screen's foot cover nothing.
    final over = free.top > safe.top + 1 ? free.top - line.top : 0.0,
        under = free.bottom < screen - safe.bottom - 1
            ? line.bottom - free.bottom
            : 0.0;
    final shows = 1 - math.max(over, under) / line.height;
    // In steps, so that a hair over the line isn't a layer of its own.
    return clampDouble((shows * 100).roundToDouble() / 100, 0, 1);
  }

  @override
  Widget build(BuildContext context) =>
      Opacity(opacity: _shows, child: widget.child);
}

class _KnobPainter extends CustomPainter {
  _KnobPainter(this.accent, {required this.top});

  final Color accent;
  final bool top;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = Offset(
      size.width / 2,
      top ? _knob / 2 : size.height - _knob / 2,
    );
    canvas
      ..drawRect(
        Rect.fromLTRB(
          middle.dx - 1,
          top ? middle.dy : 0,
          middle.dx + 1,
          top ? size.height : middle.dy,
        ),
        Paint()..color = accent,
      )
      ..drawCircle(
        middle + const Offset(0, 2),
        _knob / 2,
        Paint()
          ..color = const Color(0x4F000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawCircle(middle, _knob / 2, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.accent != accent || old.top != top;
}

// Checkboxes and radio buttons, as macOS 27.3 draws SwiftUI's (Toggle with the checkbox style, Picker with the radio group style;
// every number in [_macMarks] is measured on Apple's).

/// How large a [GlassCheckbox] or a [GlassRadio] is drawn: the sizes of a Mac's controls, and with a phone's sizes ([GlassDevice]) larger
/// ones, with words as large as an iPhone's.
enum GlassControlSize {
  /// A box of 12 points and words of 9; on a phone and an iPad 18 and 13.
  mini,

  /// A box of 14 points and words of 11; on a phone and an iPad 20 and 15.
  small,

  /// A box of 16 points and words of 13; on a phone and an iPad 22 and 17.
  regular,

  /// A box of 18 points and words of 13; on a phone and an iPad 25 and 17.
  large,
}

// One size's box: its side, its corners, the check's three points and stroke, the mixed state's bar, a chosen radio's dot, the words' size,
// the room between the box and its words, the step from one radio to the next one under it, and the room to the next one beside it.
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
    this.step, [
    this.beside = 8,
  ]);

  final double box, corner, stroke, dot, words, gap, step, beside;
  final List<Offset> check;
  final Size bar;

  // Drawn larger, for a finger.
  _Mark _for(
    double box, {
    required double words,
    required double gap,
    required double step,
  }) {
    final by = box / this.box;
    return _Mark(
      box,
      corner * by,
      [for (final point in check) point * by],
      stroke * by,
      bar * by,
      dot * by,
      words,
      gap,
      step,
      2 * gap,
    );
  }

  static _Mark of(BuildContext context, GlassControlSize size) =>
      (macSizesAt(context) ? _macMarks : _touchMarks)[size]!;
}

// Ours: Apple has neither on an iPhone or an iPad. The words are iOS's Footnote, Subheadline and Body, and a box is as high as their line, as
// a Mac's is; so at the regular size it is as large as a check circle there.
final _touchMarks = {
  GlassControlSize.mini: _macMarks[GlassControlSize.mini]!._for(
    18,
    words: 13,
    gap: 6,
    step: 28,
  ),
  GlassControlSize.small: _macMarks[GlassControlSize.small]!._for(
    20,
    words: 15,
    gap: 7,
    step: 31,
  ),
  GlassControlSize.regular: _macMarks[GlassControlSize.regular]!._for(
    22,
    words: 17,
    gap: 8,
    step: 34,
  ),
  GlassControlSize.large: _macMarks[GlassControlSize.large]!._for(
    25,
    words: 17,
    gap: 8,
    step: 37,
  ),
};

const _macMarks = {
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

// A chosen box. A Mac's blue stays deep enough for its white mark with more contrast too.
Color _chosen(BuildContext context, double dark, double strong) =>
    systemBlue(context) && macSizesAt(context)
    ? accentUnderWhite(context, dark, strong)
    : controlTone(context, dark, strong);

/// A checkbox with its words beside it, as a Mac draws SwiftUI's `Toggle` in the checkbox style: a small rounded box, grey when clear,
/// in the accent colour with a white check when checked, or with a white bar when mixed. On a phone and an iPad, where Apple has none, it is
/// larger and its words are as large as those round it; [GlassDevice] chooses.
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

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassCheckbox> createState() => _GlassCheckboxState();
}

class _GlassCheckboxState extends State<GlassCheckbox> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final value = widget.value,
        onChanged = widget.onChanged,
        mark = _Mark.of(context, widget.size);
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
      // What a tap or a click reaches grows to the least the platform's input needs, round the box and its words. It keeps half of the room
      // to the next one over it and under it, so that one under another they stand their step apart, on a Mac Apple's, or further where what
      // a tap reaches or the words need more.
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
                      calmAt(context),
                      dark,
                      strong,
                    ),
                    ink: _ink(onChanged == null, calmAt(context), dark, strong),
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
/// accent colour with a white dot when chosen. On a phone and an iPad, where Apple has none, it is larger and its words are as large as those
/// round it; [GlassDevice] chooses.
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

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Light or dark; its [GlassRadioGroup]'s when null, else the platform's.
  final Brightness? brightness;

  @override
  State<GlassRadio<T>> createState() => _GlassRadioState<T>();
}

class _GlassRadioState<T> extends State<GlassRadio<T>> {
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
    final mark = _Mark.of(
      context,
      widget.size ?? scope?.size ?? GlassControlSize.regular,
    );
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
          // the least the platform's input needs.
          return Listener(
            behavior: HitTestBehavior.opaque,
            child: RawTapTargetPadding(
              alignment: AlignmentDirectional.centerStart,
              // Half of the room to the next one over it and under it, as a checkbox keeps.
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: (mark.step - mark.box) / 2,
                ),
                child: TonesChange(
                  brightness: widget.brightness ?? scope?.brightness,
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
                            calmAt(context),
                            dark,
                            strong,
                          ),
                          ink: _ink(!enabled, calmAt(context), dark, strong),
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
    required this.brightness,
    required this.enabled,
    required super.child,
  });

  final GlassControlSize size;
  final Brightness? brightness;
  final bool enabled;

  @override
  bool updateShouldNotify(_RadioScope old) =>
      old.size != size ||
      old.brightness != brightness ||
      old.enabled != enabled;
}

/// Radio buttons that choose one value, laid out as a Mac lays out SwiftUI's `Picker` in the radio group style: its [label] first, then
/// the buttons one under another 22.5 points apart (at the regular size, or further where what a tap reaches or their words need more), or
/// side by side 8 points apart with [axis] horizontal. On a phone and an iPad they stand 34 and 16 apart. Where they don't fit beside the
/// [label] they go under it, and side by side they go on in another line.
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

  /// What the group asks, before the buttons (after them, right to left), on the first one's line; over them where there is no room for both.
  final Widget? label;

  /// One under another, or side by side.
  final Axis axis;

  /// How large its buttons are drawn.
  final GlassControlSize size;

  /// Light or dark, for the question and the buttons; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final mark = _Mark.of(context, size), onChanged = this.onChanged;
    // Each button keeps half of the room to the next one over and under it: one under another they stand their step apart, on a Mac Apple's,
    // or as far as what a tap reaches or their words need.
    final buttons = axis == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          )
        : Wrap(spacing: mark.beside, children: children);
    final label = this.label;
    return RadioGroup<T>(
      groupValue: groupValue,
      onChanged: onChanged ?? (_) {},
      child: _RadioScope(
        size: size,
        brightness: brightness,
        enabled: onChanged != null,
        child: RawRadioGroupTraversal<T>(
          child: label == null
              ? buttons
              // A node round both, which the question names.
              : Semantics(
                  container: true,
                  child: Wrap(
                    spacing: mark.beside,
                    children: [
                      // As high as a button, and so on the first one's line.
                      RawTapTargetPadding(
                        minSize: Size(
                          0,
                          RawTapTargets.of(context).sizeOn().height,
                        ),
                        alignment: AlignmentDirectional.centerStart,
                        mergeSemantics: false,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: (mark.step - mark.box) / 2,
                          ),
                          // Apple's: the question keeps its ink when the group is off.
                          child: TonesChange(
                            brightness: brightness,
                            builder: (context, dark, strong) =>
                                DefaultTextStyle.merge(
                                  style: _words(mark, _label.at(dark, strong)),
                                  child: label,
                                ),
                          ),
                        ),
                      ),
                      buttons,
                    ],
                  ),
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
/// A search that is one of a bar's own buttons or fields, as Apple's, is a `GlassToolbarSearch`.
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

  /// The text; null creates a controller.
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

  /// Light or dark; null follows the platform.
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
///   onPressed: newAlbum,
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
    this.section,
    required this.onPressed,
    this.isDestructiveAction = false,
  });

  /// What it says, and what a screen reader says.
  final String label;

  /// Comes before the [label].
  final Widget? icon;

  /// The keys that do it too, shown at the end of its row as the system writes them (⇧⌘N on a Mac, Ctrl Shift N on Windows), and told to a
  /// screen reader. Only shown: binding them is the app's.
  final SingleActivator? shortcut;

  /// Other words it is found by.
  final List<String> keywords;

  /// The heading it stands under, together with all that have the same one ("Go to"). Those without one come before all headings.
  final String? section;

  /// Called when it is chosen. It is grey, passed over by the arrows and can't be chosen when null.
  final VoidCallback? onPressed;

  /// Whether it destroys something: it is red.
  final bool isDestructiveAction;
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

// [all] with those of one section together, the sections in the order of their first command and those without one before them.
List<GlassCommand> _bySection(List<GlassCommand> all) {
  if (all.every((c) => c.section == null)) return all;
  final sections = <String?, List<GlassCommand>>{null: []};
  for (final c in all) {
    (sections[c.section] ??= []).add(c);
  }
  return [for (final commands in sections.values) ...commands];
}

// Keys as a Mac's menus show them, the modifiers in the Mac's order, then the key; or in the words of another system, as its menus have them.
List<String> _keysShown(BuildContext context, SingleActivator keys) {
  final platform = RawPlatformScope.of(context);
  if (!_apple(platform)) {
    return rawShortcutKeys(context, keys, platform: platform);
  }
  return [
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
}

bool _apple(TargetPlatform platform) =>
    platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;

// Keys as a screen reader says them.
String _keysSaid(BuildContext context, SingleActivator keys) {
  final platform = RawPlatformScope.of(context);
  if (!_apple(platform)) {
    return rawShortcutKeys(
      context,
      keys,
      platform: platform,
      appleSymbols: false,
    ).join(' ');
  }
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
/// menu. Commands with a [GlassCommand.section] stand under its name, also while one types: the section with the best answer first. Needs a
/// [GlassScope] above it.
///
/// ```dart
/// GlassCommandPalette(
///   commands: [GlassCommand(label: 'New Album', icon: const Icon(Symbols.add_photo_alternate), onPressed: newAlbum)],
///   onClose: () => setState(() => palette = false),
/// )
/// ```
class GlassCommandPalette extends StatefulWidget {
  /// Creates it. It is as wide as it is let be, and no higher than its commands need: past the height it is let have, they scroll. On a wide
  /// screen and with a Mac's sizes it keeps that height while one types.
  const GlassCommandPalette({
    super.key,
    required this.commands,
    this.onClose,
    this.hintText,
    this.emptyText,
    this.autofocus = true,
    this.textCapitalization = TextCapitalization.sentences,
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

  /// How the keyboard begins words: with a capital first, as in the searches of Apple's apps, when nothing is said.
  final TextCapitalization textCapitalization;

  /// Light or dark; null follows the platform.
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

class _GlassCommandPaletteState extends State<GlassCommandPalette>
    with PulledPast {
  String get _hint => widget.hintText ?? BuiltInWords.of(context).typeCommand;

  final _text = TextEditingController();
  final _focus = FocusNode(debugLabel: 'GlassCommandPalette');
  final _scroll = ScrollController();
  final _keys = <GlassCommand, GlobalKey>{};
  late List<GlassCommand> _shown = _bySection(widget.commands);
  late int? _mark = _from(-1, 1);

  // The commands its height was found for: a new object where they are others.
  Object _offered = Object();

  @override
  void didUpdateWidget(GlassCommandPalette old) {
    super.didUpdateWidget(old);
    if (listEquals(old.commands, widget.commands)) return;
    _offered = Object();
    _refilter();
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
      if (_shown[i].onPressed != null) return i;
    }
    return null;
  }

  // What is typed found again, the first that can be chosen marked.
  void _refilter() {
    _shown = _bySection(_found(widget.commands, _text.text));
    _mark = _from(-1, 1);
    _keys.removeWhere((c, _) => !_shown.contains(c));
  }

  // The command a screen reader last heard marked.
  String? _heard;

  // A screen reader hears how many there are as that changes, the command that Return takes then, and the one that the arrows mark: the keyboard
  // stays in the field.
  void _find() {
    final before = _shown.length;
    setState(_refilter);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    final now = _shown.length;
    final marked = _mark == null ? null : _shown[_mark!].label;
    if (now == before && marked == _heard) return;
    _heard = marked;
    tellReader(
      context,
      [
        if (now != before)
          RawWidgetsLocalizations.of(context).commandPaletteResultsMessage(now),
        ?marked,
      ].join('. '),
    );
  }

  void _step(int by) {
    if (_shown.isEmpty) return;
    final to = _from(_mark ?? (by > 0 ? -1 : _shown.length), by);
    if (to == null || to == _mark) return;
    setState(() => _mark = to);
    tellReader(context, _heard = _shown[to].label);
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
    if (i != null) _shown[i].onPressed?.call();
  }

  // The keys of [c] beside or under its [words].
  Widget _keysOf(GlassCommand c, double words) {
    final platform = RawPlatformScope.of(context),
        side = MediaQuery.textScalerOf(context).scale(words * 11 / 13);
    return ExcludeSemantics(
      child: DefaultGlassTextTone(
        tone: GlassTextTone.secondary,
        opacity: c.onPressed == null ? .5 : 1,
        child: DefaultTextStyle.merge(
          style: TextStyle(fontSize: words),
          // They read left to right in every language, as a Mac shows them. Signs stand close, words a little apart.
          child: Wrap(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: _apple(platform) ? 1 : 3,
            children: [
              for (final key in _keysShown(context, c.shortcut!))
                ShortcutKeySign(key, platform: platform, side: side),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A menu's sizes: on a phone its words are 17 points and its rows 42 high, 10 in from glass rounded by 34; on a wide screen 15, 38, 8
    // and 28; and with a Mac's sizes 13, 28, 6 and 20 (ours).
    final scaler = MediaQuery.textScalerOf(context),
        sizes = macSizesAt(context)
            ? _paletteDesktop
            : MediaQuery.sizeOf(context).shortestSide >= 600
            ? _paletteWide
            : _palettePhone,
        holds = sizes != _palettePhone;
    final (
      :words,
      :least,
      :inset,
      :apart,
      :side,
      :box,
      :icon,
      :lens,
      :round,
      :head,
    ) = sizes;
    final room = scaler.scale(box),
        icons = widget.commands.any((c) => c.icon != null),
            // Ours: in words the keys take the room of the command's own where the text is as large as in an accessibility size, and go under it.
            keysUnder =
            !_apple(RawPlatformScope.of(context)) && scaler.scale(17) >= 28;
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
          final c = _shown[i], act = c.onPressed, keys = c.shortcut;
          final full = c.isDestructiveAction ? _red.at(dark, strong) : ink,
              color = act == null ? full.withValues(alpha: full.a * .3) : full;
          final under = c.section,
              heads =
                  under != null && (i == 0 || _shown[i - 1].section != under);
          final line = MergeSemantics(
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
                        padding: EdgeInsets.symmetric(horizontal: side),
                        child: Row(
                          spacing: apart,
                          children: [
                            if (icons)
                              SizedBox.square(
                                dimension: room,
                                child: c.icon == null
                                    ? null
                                    : IconTheme.merge(
                                        data: IconThemeData(
                                          size: icon,
                                          color: color,
                                          applyTextScaling: true,
                                        ),
                                        child: Center(
                                          child: RowPicture(child: c.icon!),
                                        ),
                                      ),
                              ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.label,
                                      style: TextStyle(
                                        fontSize: words,
                                        color: color,
                                      ),
                                    ),
                                    if (keys != null && keysUnder)
                                      _keysOf(c, words),
                                  ],
                                ),
                              ),
                            ),
                            if (keys != null && !keysUnder) _keysOf(c, words),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          return KeyedSubtree(
            key: _keys.putIfAbsent(c, GlobalKey.new),
            child: !heads
                ? line
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          side,
                          i == 0 ? _headFirst : _headOver,
                          side,
                          _headUnder,
                        ),
                        child: Semantics(
                          container: true,
                          header: true,
                          child: DefaultGlassTextTone(
                            tone: GlassTextTone.secondary,
                            child: Text(
                              under,
                              style: TextStyle(
                                fontSize: head,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      line,
                    ],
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
              padding: EdgeInsets.symmetric(horizontal: side),
              child: Row(
                spacing: apart,
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: room,
                      child: Center(
                        child: _glyph(_Glyph.lens, soft, scaler.scale(lens)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      container: true,
                      // Its name goes with the hint as somebody types.
                      label: _text.text.isEmpty ? null : _hint,
                      child: RawTextField(
                        scrollController: scroll,
                        controller: _text,
                        focusNode: _focus,
                        hintText: _hint,
                        autofocus: widget.autofocus,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.go,
                        textCapitalization: widget.textCapitalization,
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
                        selectionControls: fieldKnobs(context, accent),
                        contextMenuBuilder: _editMenu(widget.brightness),
                        magnifierConfiguration: glassMagnifier(
                          widget.brightness,
                        ),
                        cursorWidth: 2,
                        cursorRadius: const Radius.circular(1),
                        selectionColor: markedWash(context, accent, dark),
                        keyboardAppearance: dark > .5
                            ? Brightness.dark
                            : Brightness.light,
                        builder: (context, details) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: RawTextFieldHint(
                            field: details,
                            fadeDuration: Duration.zero,
                            hint: DefaultGlassTextTone(
                              tone: GlassTextTone.secondary,
                              child: _HintWords(_hint),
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
            shape: GlassShape.rounded(round),
            brightness: widget.brightness,
            child: Padding(
              padding: EdgeInsets.all(inset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Return chooses the command.
                  FieldKeys(child: ReturnField(keeps: true, child: field)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: SizedBox(
                      height: 1 / MediaQuery.devicePixelRatioOf(context),
                      child: ColoredBox(color: ink.withValues(alpha: .12)),
                    ),
                  ),
                  Flexible(
                    child: _Holds(
                      of: holds ? _offered : null,
                      child: _shown.isEmpty
                          ? ConstrainedBox(
                              constraints: BoxConstraints(minHeight: least + 6),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(side, 6, side, 0),
                                // As tall as its line, not the room: with nothing to show a phone's palette shrinks to its content.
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
                                  for (var i = 0; i < _shown.length; i++)
                                    row(i),
                                ],
                              ),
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

// What is under the palette's field, as high as it was with all commands while [of] stays the same: on a wide screen the glass keeps its height
// while one types, and a phone's, with a null [of], goes with what is found.
class _Holds extends SingleChildRenderObjectWidget {
  const _Holds({required this.of, required super.child});

  final Object? of;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHolds(of);

  @override
  void updateRenderObject(BuildContext context, _RenderHolds renderObject) =>
      renderObject.of = of;
}

class _RenderHolds extends RenderProxyBox {
  _RenderHolds(this._of);

  Object? _of;
  set of(Object? value) {
    if (value == _of) return;
    _of = value;
    _high = 0;
    markNeedsLayout();
  }

  // The highest it was, at this width.
  double _high = 0, _wide = 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child!.getDryLayout(constraints);
    return constraints.constrain(
      Size(size.width, math.max(size.height, _held(constraints))),
    );
  }

  double _held(BoxConstraints constraints) =>
      _of == null || constraints.maxWidth != _wide ? 0 : _high;

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    final high = math.max(child!.size.height, _held(constraints));
    _high = high;
    _wide = constraints.maxWidth;
    size = constraints.constrain(Size(child!.size.width, high));
  }
}

// The command palette's measures: its words, the least height of a row, the room round the rows, between a row's parts and beside them, the
// boxes and the size of its icons, its lens, its corners, and the words of a section's heading.
typedef _PaletteSizes = ({
  double words,
  double least,
  double inset,
  double apart,
  double side,
  double box,
  double icon,
  double lens,
  double round,
  double head,
});

// The room over a section's heading, over the first one, and between it and its commands.
const _headOver = 12.0, _headFirst = 4.0, _headUnder = 4.0;

// How high a palette is at least for its field and one whole command, at the words' size: a row is as tall as its line and 6 over and
// under it, or as its icon's box; the field as its line and 10, or its lens's box; each no lower than its least. A section's heading over it
// shows whole too.
double _paletteLeast(
  BuildContext context, {
  required bool icons,
  required bool sections,
}) {
  final sizes = macSizesAt(context)
      ? _paletteDesktop
      : MediaQuery.sizeOf(context).shortestSide >= 600
      ? _paletteWide
      : _palettePhone;
  final scaler = MediaQuery.textScalerOf(context),
      text = DefaultTextStyle.of(context);
  double lineOf(double size) {
    final line = TextPainter(
      text: TextSpan(
        text: ' ',
        style: text.style.merge(TextStyle(fontSize: size)),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      textHeightBehavior: text.textHeightBehavior,
    )..layout();
    final high = line.height;
    line.dispose();
    return high;
  }

  final tall = lineOf(sizes.words),
      lens = scaler.scale(sizes.box),
      least = sizes.least;
  final field = math.max(least + 6, math.max(tall + 20, lens)),
      row = math.max(least, math.max(tall + 12, icons ? lens : 0.0));
  return 2 * sizes.inset +
      field +
      1 / MediaQuery.devicePixelRatioOf(context) +
      6 +
      (sections ? _headFirst + lineOf(sizes.head) + _headUnder : 0) +
      row;
}

const _PaletteSizes _palettePhone = (
  words: 17,
  least: 42,
  inset: 10,
  apart: 14,
  side: 14,
  box: 24,
  icon: 22,
  lens: 19,
  round: 34,
  head: 13,
);
const _PaletteSizes _paletteWide = (
  words: 15,
  least: 38,
  inset: 8,
  apart: 12,
  side: 14,
  box: 22,
  icon: 20,
  lens: 17,
  round: 28,
  head: 13,
);
const _PaletteSizes _paletteDesktop = (
  words: 13,
  least: 28,
  inset: 6,
  apart: 8,
  side: 10,
  box: 18,
  icon: 16,
  lens: 14,
  round: 20,
  head: 11,
);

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

// How high it is at most on a wide screen and with a Mac's sizes, at the default text size.
const _paletteHigh = 480.0;

// As an alert comes and goes: the page dims along a critically damped spring of about 25 a second and goes on one of 27.
const _paletteComes = RawMotion.spring(dampingRatio: 1, stiffness: 600);
const _paletteGoes = RawMotion.spring(dampingRatio: 1, stiffness: 730);

/// Lays a [GlassCommandPalette] of [commands] over the page, dimmed, under the top bar's row, with the keyboard in its field.
///
/// A command chosen closes it, and runs once it has begun to close; Escape or a tap on the page closes it with none. The future ends as it
/// begins to close. It comes as an alert does: the page dims, and the palette settles from a little larger, from its top; with less motion
/// it fades. It is as wide as its navigator less 16 points on each side, up to 440 on a phone and 520 on a wide screen. On a phone it is no higher
/// than the room above the keyboard, on a wide screen and with a Mac's sizes 480 points or that, and more with larger text; past that its
/// commands scroll. A screen reader hears a dialog named [semanticLabel] ("Commands", in the app's language, when null); the keyboard goes back to
/// where it was as it closes.
///
/// [brightness] is light or dark glass; the platform's when null.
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
  TextCapitalization textCapitalization = TextCapitalization.sentences,
  Brightness? brightness,
}) async {
  final (navigator, look) = navigatorOver(context);
  GlassCommand? chosen;
  void Function()? close;
  final offered = [
    for (final c in commands)
      GlassCommand(
        label: c.label,
        icon: c.icon,
        shortcut: c.shortcut,
        keywords: c.keywords,
        section: c.section,
        isDestructiveAction: c.isDestructiveAction,
        onPressed: c.onPressed == null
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
      barrierBuilder: (context, animation) =>
          look(PageDim(animation: animation, brightness: brightness)),
      motion: _paletteComes,
      closeMotion: _paletteGoes,
      builder: (_, details) => look(
        Builder(
          builder: (context) {
            close = details.close;
            final safe = MediaQuery.paddingOf(context),
                wide = MediaQuery.sizeOf(context).shortestSide >= 600,
                under = math.max(
                  MediaQuery.viewInsetsOf(context).bottom,
                  safe.bottom,
                );
            // As wide as the navigator's room allows, which may be less than the screen's (a column of a split view).
            return LayoutBuilder(
              builder: (context, room) {
                // Under the top bar's row: 44 high on a phone, 64 on a wide screen and 52 with a Mac's sizes, and 12 or 8 under it; 16 over
                // the keyboard.
                var top = macSizesAt(context)
                        ? 60.0
                        : wide
                        ? 72.0
                        : 56.0,
                    foot = 16.0;
                // Too low for its field and one whole command there (a phone on its side, its keyboard up): it rises over the bar's row to 8
                // under the top, then comes to 8 over the keyboard, then closer to both.
                var short =
                    top +
                    foot -
                    (room.maxHeight - safe.top - under) +
                    _paletteLeast(
                      context,
                      icons: commands.any((c) => c.icon != null),
                      sections: commands.any((c) => c.section != null),
                    );
                if (short > 0) {
                  final rise = math.min(short, math.max(0.0, top - 8));
                  top -= rise;
                  short -= rise;
                  final fall = math.min(short, foot - 8);
                  foot -= fall;
                  short -= fall;
                  final both = math.min(short, 16.0) / 2;
                  top -= both;
                  foot -= both;
                }
                return Padding(
                  padding: EdgeInsets.only(
                    top: safe.top + top,
                    bottom: under + foot,
                  ),
                  child: Builder(
                    builder: (context) {
                      final width = math.max(
                        0.0,
                        math.min(
                          room.maxWidth - safe.horizontal - 32,
                          wide ? 520.0 : 440.0,
                        ),
                      );
                      final desk = macSizesAt(context),
                          larger =
                              MediaQuery.textScalerOf(context).scale(17) / 17;
                      return Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: BoxConstraints.tightFor(width: width)
                              .copyWith(
                                maxHeight: wide || desk
                                    ? _paletteHigh * math.max(1, larger)
                                    : null,
                              ),
                          child: _Settles(
                            animation: details.animation,
                            width: width,
                            child: GlassCommandPalette(
                              commands: offered,
                              onClose: details.close,
                              hintText: hintText,
                              emptyText: emptyText,
                              textCapitalization: textCapitalization,
                              brightness: brightness,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    ),
  );
  chosen?.onPressed?.call();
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

/// Over a [GlassTextField], asks for a message's field at the foot of a conversation, as Messages' is: its lines 20 points apart at 17, the
/// words 10.3 from its top and foot, corners as round as a line's field, and what comes after the words at its foot; [above] in the same
/// glass over the words, and no higher than [maxHeight], its words scrolling within. Not exported.
class ComposerField extends InheritedWidget {
  /// Asks it of the field in [child].
  const ComposerField({
    super.key,
    this.above,
    this.maxHeight = double.infinity,
    required super.child,
  });

  /// What lies over the words in the field's glass.
  final Widget? above;

  /// How high the field grows at the most, with what lies over its words.
  final double maxHeight;

  @override
  bool updateShouldNotify(ComposerField old) => false;
}
