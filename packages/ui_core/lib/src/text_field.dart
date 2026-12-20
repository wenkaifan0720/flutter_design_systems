import 'dart:ui' as ui show BoxHeightStyle, BoxWidthStyle;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart' show RawPopoverTapRegion;
import 'form_field.dart';
import 'internal/text_field_scope.dart';
import 'internal/text_selection_gestures.dart';
import 'localizations.dart';
import 'platform.dart';
import 'text_selection.dart';

/// What a [RawTextField]'s builder lays out: the text being edited, and what
/// the frame around it shows.
///
/// {@category Forms & fields}
@immutable
class RawTextFieldDetails {
  /// The parts of a field; [RawTextField] makes these.
  const RawTextFieldDetails({
    required this.editableText,
    required this.states,
    required this.isEmpty,
    required this.currentLength,
    this.maxLength,
    this.maxLines,
    this.expands = false,
    this.style,
    this.hintText,
    this.errorText,
    this.semanticCounterText,
    this.obscureText = false,
  });

  /// The text being edited, with its caret and selection. Lay it out where
  /// the typed text goes. A tap anywhere in what the builder returns reaches
  /// it, as a tap on a `TextField`'s decoration does.
  final Widget editableText;

  /// The field's states: [WidgetState.focused], [WidgetState.hovered],
  /// [WidgetState.disabled] and [WidgetState.error].
  final Set<WidgetState> states;

  /// Whether the field has focus.
  bool get focused => states.contains(WidgetState.focused);

  /// Whether a mouse is over the field.
  bool get hovered => states.contains(WidgetState.hovered);

  /// Whether the field takes input.
  bool get enabled => !states.contains(WidgetState.disabled);

  /// Whether the field is in its error state: it has [errorText], was told
  /// so ([RawTextField.isError]), a field round it is in error
  /// (`RawInputDecorator.isErrorOf`), or it holds more than [maxLength]
  /// characters.
  bool get isError => states.contains(WidgetState.error);

  /// Whether there is no text yet: the time to show [hintText]. Draw the hint
  /// inside an [ExcludeSemantics]: the field says it itself.
  final bool isEmpty;

  /// [RawTextField.hintText].
  final String? hintText;

  /// [RawTextField.errorText], or the form's error under a
  /// [RawTextFormField].
  final String? errorText;

  /// The characters typed, counted as a reader sees them (grapheme
  /// clusters), as `TextField`'s counter counts them.
  final int currentLength;

  /// [RawTextField.maxLength].
  final int? maxLength;

  /// [RawTextField.maxLines]: the most lines the text shows, null for as
  /// many as it holds. [RawTextFieldHint] holds the hint to as many, as
  /// `TextField` holds its hint (`InputDecoration.hintMaxLines`).
  final int? maxLines;

  /// [RawTextField.expands]: whether the field fills the height it is given.
  /// [RawTextFieldHint] then does, as `TextField`'s `InputDecorator` does.
  final bool expands;

  /// The style the field draws its text in: the ambient [DefaultTextStyle]
  /// merged with [RawTextField.style] for the field's states. [RawTextFieldHint]
  /// draws the hint in it, under the hint's own style, as `TextField` merges
  /// its hint style on its text style and `CupertinoTextField` its
  /// placeholder style.
  final TextStyle? style;

  /// What a screen reader hears of a counter ("7 characters remaining",
  /// [RawWidgetsLocalizations.remainingTextFieldCharacterCount]), or null
  /// with no positive [maxLength]. Give it to the counter's node, as
  /// `InputDecoration.semanticCounterText`.
  final String? semanticCounterText;

  /// Whether the text is hidden (a password's reveal button reads it).
  final bool obscureText;
}

/// A [RawTextField]'s typed text with its [hint] under it, laid as
/// `TextField`'s `InputDecorator` lays its hint: on the text's baseline, at
/// its start, as wide as the text at most; shown while the field is empty,
/// fading over [fadeDuration]; the box as tall as the taller of the two, and
/// as tall as it is let be where the field expands
/// ([RawTextFieldDetails.expands]). The hint is drawn in the field's text
/// style ([RawTextFieldDetails.style]) under its own, on as many lines as the
/// field's text at most ([RawTextFieldDetails.maxLines]), cut short with an
/// ellipsis, unless its own [Text] says otherwise. It is left out of the
/// semantics tree: give its words to [RawTextField.hintText], and the field
/// says them.
///
/// For a [RawTextFieldBuilder], in place of [RawTextFieldDetails.editableText]:
///
/// ```dart
/// RawTextField(
///   hintText: 'Your name',
///   builder: (context, field) => RawTextFieldHint(
///     field: field,
///     hint: Text(
///       field.hintText!,
///       style: const TextStyle(color: Color(0xFF8A8A8A)),
///     ),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawTextFieldHint extends StatelessWidget {
  /// [field]'s text with [hint] under it.
  const RawTextFieldHint({
    super.key,
    required this.field,
    required this.hint,
    this.fadeDuration = const Duration(milliseconds: 20),
  });

  /// The field, from the builder.
  final RawTextFieldDetails field;

  /// What shows while the field is empty, often a [Text] in a dimmer colour.
  final Widget hint;

  /// How long the hint takes to fade in and out; `InputDecoration`'s
  /// `hintFadeDuration` is 20 ms by default.
  final Duration fadeDuration;

  @override
  Widget build(BuildContext context) => _HintLayout(
    textDirection: Directionality.of(context),
    expands: field.expands,
    children: [
      field.editableText,
      ExcludeSemantics(
        child: AnimatedOpacity(
          opacity: field.isEmpty ? 1 : 0,
          duration: fadeDuration,
          curve: Curves.fastOutSlowIn,
          // InputDecorator's hint: in the field's text style, the field's
          // lines at most, ellipsized.
          child: DefaultTextStyle.merge(
            style: field.style,
            maxLines: field.maxLines,
            overflow: field.maxLines == null ? null : TextOverflow.ellipsis,
            child: hint,
          ),
        ),
      ),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTextFieldDetails>('field', field))
      ..add(
        DiagnosticsProperty<Duration>(
          'fadeDuration',
          fadeDuration,
          defaultValue: const Duration(milliseconds: 20),
        ),
      );
  }
}

// The text (first child) and the hint (second) on one baseline; the hint is
// painted first, under the text, as InputDecorator paints it.
class _HintLayout extends MultiChildRenderObjectWidget {
  const _HintLayout({
    required this.textDirection,
    required this.expands,
    required super.children,
  });

  final TextDirection textDirection;
  final bool expands;

  @override
  _RenderHintLayout createRenderObject(BuildContext context) =>
      _RenderHintLayout(textDirection, expands);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHintLayout renderObject,
  ) {
    renderObject
      ..textDirection = textDirection
      ..expands = expands;
  }
}

class _RenderHintLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, MultiChildLayoutParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, MultiChildLayoutParentData> {
  _RenderHintLayout(this._textDirection, this._expands);

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  // Whether the box fills the height it is let be, as InputDecorator's
  // container does for a field that expands.
  bool _expands;
  set expands(bool value) {
    if (value == _expands) return;
    _expands = value;
    markNeedsLayout();
  }

  RenderBox get _text => firstChild!;
  RenderBox get _hint => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! MultiChildLayoutParentData) {
      child.parentData = MultiChildLayoutParentData();
    }
  }

  // Where each child stands: both on the lower of their two baselines.
  ({Size size, Offset hint, Offset text, double baseline}) _place(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
    double? Function(RenderBox, BoxConstraints) baselineOf,
  ) {
    // Loose, as InputDecorator lays its input: a box held taller keeps the
    // text at its top, the text no taller than its lines.
    final loose = constraints.loosen();
    final textSize = layoutChild(_text, loose);
    final hintConstraints = BoxConstraints(maxWidth: textSize.width);
    final hintSize = layoutChild(_hint, hintConstraints);
    final textBaseline = baselineOf(_text, loose) ?? textSize.height;
    final hintBaseline = baselineOf(_hint, hintConstraints) ?? hintSize.height;
    final baseline = textBaseline > hintBaseline ? textBaseline : hintBaseline;
    final textTop = baseline - textBaseline;
    final hintTop = baseline - hintBaseline;
    final height = _expands && constraints.hasBoundedHeight
        ? constraints.maxHeight
        : constraints.constrainHeight(
            textTop + textSize.height > hintTop + hintSize.height
                ? textTop + textSize.height
                : hintTop + hintSize.height,
          );
    final width = constraints.constrainWidth(textSize.width);
    final hintLeft = switch (_textDirection) {
      TextDirection.ltr => 0.0,
      TextDirection.rtl => width - hintSize.width,
    };
    return (
      size: Size(width, height),
      hint: Offset(hintLeft, hintTop),
      text: Offset(0, textTop),
      baseline: baseline,
    );
  }

  @override
  void performLayout() {
    final placed = _place(constraints, (child, constraints) {
      child.layout(constraints, parentUsesSize: true);
      return child.size;
    }, (child, _) => child.getDistanceToBaseline(TextBaseline.alphabetic));
    size = placed.size;
    (_hint.parentData! as MultiChildLayoutParentData).offset = placed.hint;
    (_text.parentData! as MultiChildLayoutParentData).offset = placed.text;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _place(
    constraints,
    ChildLayoutHelper.dryLayoutChild,
    (child, constraints) =>
        child.getDryBaseline(constraints, TextBaseline.alphabetic),
  ).size;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _place(
    constraints,
    ChildLayoutHelper.dryLayoutChild,
    (child, constraints) => child.getDryBaseline(constraints, baseline),
  ).baseline;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final data = _text.parentData! as MultiChildLayoutParentData;
    final textBaseline = _text.getDistanceToActualBaseline(baseline);
    return textBaseline == null ? null : data.offset.dy + textBaseline;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _text.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _text.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) {
    final text = _text.getMinIntrinsicHeight(width);
    final hint = _hint.getMinIntrinsicHeight(width);
    return text > hint ? text : hint;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final text = _text.getMaxIntrinsicHeight(width);
    final hint = _hint.getMaxIntrinsicHeight(width);
    return text > hint ? text : hint;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [_hint, _text]) {
      final data = child.parentData! as MultiChildLayoutParentData;
      context.paintChild(child, offset + data.offset);
    }
  }

  // The hint takes no pointer: a tap on it reaches the field round it.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final data = _text.parentData! as MultiChildLayoutParentData;
    return result.addWithPaintOffset(
      offset: data.offset,
      position: position,
      hitTest: (result, transformed) =>
          _text.hitTest(result, position: transformed),
    );
  }
}

/// Lays out a [RawTextField]: its frame, placeholder, prefix and suffix,
/// counter and error, around [RawTextFieldDetails.editableText].
///
/// {@category Forms & fields}
typedef RawTextFieldBuilder = Widget Function(
  BuildContext context,
  RawTextFieldDetails field,
);

/// A text field: Flutter's [EditableText] with the behaviour of Material's
/// `TextField` and no decoration.
///
/// What `TextField` does, it does: the platform's gestures (a tap, a double
/// tap, a long press, a drag, a force press on iOS, a right click),
/// selection with handles, the menu over the selection (iOS's own where
/// `TextField` shows it), the lens over a drag, [maxLength] and its
/// enforcement, the states, autofill, restoration, spell check and the
/// screen reader's node. The design system draws the rest: the frame in
/// [builder], the handles in [selectionControls], the menu in
/// [contextMenuBuilder] and the lens in [magnifierConfiguration], each with a
/// plain default.
///
/// The platform is [RawPlatformScope.of]'s, as `TextField`'s is
/// `ThemeData.platform`: the caret, the handles, the menu, the default
/// [maxLengthEnforcement], the taps, long presses and drags (an iPhone drawn
/// on a Mac puts the caret at a word's edge on a tap, and shows its lens as
/// a finger drags it) and the lens follow it. The editing keys (Flutter's
/// own), spell check and iOS's own menu are the device's
/// ([defaultTargetPlatform]), as `TextField`'s are.
///
/// ```dart
/// RawTextField(
///   controller: controller,
///   hintText: 'Search',
///   builder: (context, field) =>
///       RawTextFieldHint(field: field, hint: Text(field.hintText!)),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawTextField extends StatefulWidget {
  /// A text field laid out by [builder].
  const RawTextField({
    super.key,
    this.builder,
    this.groupId = EditableText,
    this.controller,
    this.focusNode,
    this.undoController,
    this.statesController,
    this.hintText,
    this.errorText,
    this.isError = false,
    TextInputType? keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.strutStyle,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.readOnly = false,
    this.showCursor,
    this.autofocus = false,
    this.obscuringCharacter = '•',
    this.obscureText = false,
    this.autocorrect,
    SmartDashesType? smartDashesType,
    SmartQuotesType? smartQuotesType,
    this.enableSuggestions = true,
    this.maxLines = 1,
    this.minLines,
    this.expands = false,
    this.maxLength,
    this.maxLengthEnforcement,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.onAppPrivateCommand,
    this.inputFormatters,
    this.enabled = true,
    this.ignorePointers,
    this.cursorWidth = 2.0,
    this.cursorHeight,
    this.cursorRadius,
    this.cursorOpacityAnimates,
    this.cursorOffset,
    this.cursorColor,
    this.cursorErrorColor,
    this.selectionColor,
    this.selectionHeightStyle,
    this.selectionWidthStyle,
    this.keyboardAppearance,
    this.scrollPadding = const EdgeInsets.all(20.0),
    this.dragStartBehavior = DragStartBehavior.start,
    bool? enableInteractiveSelection,
    this.selectAllOnFocus,
    this.selectionControls,
    this.onTap,
    this.onTapAlwaysCalled = false,
    this.onTapOutside,
    this.onTapUpOutside,
    this.mouseCursor,
    this.scrollController,
    this.scrollPhysics,
    this.autofillHints = const <String>[],
    this.contentInsertionConfiguration,
    this.clipBehavior = Clip.hardEdge,
    this.restorationId,
    this.stylusHandwritingEnabled =
        EditableText.defaultStylusHandwritingEnabled,
    this.enableIMEPersonalizedLearning = true,
    this.enableInlinePrediction,
    this.contextMenuBuilder = RawTextField.defaultContextMenuBuilder,
    this.canRequestFocus = true,
    this.spellCheckConfiguration,
    this.magnifierConfiguration,
    this.hintLocales,
  }) : assert(obscuringCharacter.length == 1),
       smartDashesType =
           smartDashesType ??
           (obscureText ? SmartDashesType.disabled : SmartDashesType.enabled),
       smartQuotesType =
           smartQuotesType ??
           (obscureText ? SmartQuotesType.disabled : SmartQuotesType.enabled),
       assert(maxLines == null || maxLines > 0),
       assert(minLines == null || minLines > 0),
       assert(
         (maxLines == null) || (minLines == null) || (maxLines >= minLines),
         "minLines can't be greater than maxLines",
       ),
       assert(
         !expands || (maxLines == null && minLines == null),
         'minLines and maxLines must be null when expands is true.',
       ),
       assert(
         !obscureText || maxLines == 1,
         'Obscured fields cannot be multiline.',
       ),
       assert(maxLength == null || maxLength == noMaxLength || maxLength > 0),
       assert(
         textInputAction != TextInputAction.newline ||
             maxLines == 1 ||
             keyboardType != TextInputType.text,
         'Use keyboardType TextInputType.multiline when using '
         'TextInputAction.newline on a multiline field.',
       ),
       keyboardType =
           keyboardType ??
           (maxLines == 1 ? TextInputType.text : TextInputType.multiline),
       enableInteractiveSelection =
           enableInteractiveSelection ?? (!readOnly || !obscureText);

  /// Lays out the field around its editable text; null: the editable text
  /// alone, as a `TextField` whose decoration is null.
  final RawTextFieldBuilder? builder;

  /// The tap region group this field belongs to, as `TextField.groupId`: a tap
  /// in a region of the same group is not a tap outside.
  final Object groupId;

  /// The text being edited. Null: the field makes its own and restores it with
  /// [restorationId]. Yours to dispose.
  final TextEditingController? controller;

  /// The field's focus. Null: the field makes its own. Yours to dispose.
  final FocusNode? focusNode;

  /// Undo and redo for the field, as `TextField.undoController`. Null: the
  /// field keeps its own history.
  final UndoHistoryController? undoController;

  /// The field's states (focused, hovered, disabled, error), kept up to date by
  /// the field; null: the field keeps its own. Yours to dispose.
  final WidgetStatesController? statesController;

  /// Words for an empty field: a screen reader hears them as the field's name
  /// while it is empty, as it hears `InputDecoration.hintText`, and autofill
  /// reads them. [builder] draws them (see [RawTextFieldDetails.hintText]).
  final String? hintText;

  /// What is wrong with the text, or null. Puts the field in its error state
  /// ([WidgetState.error]) and reaches [builder]; a `RawInputDecorator` around
  /// the field says it to a screen reader.
  ///
  /// A field in its error state says it is invalid on its own node
  /// ([SemanticsValidationResult.invalid]; on the web, `aria-invalid` on its
  /// input). A `RawInputDecorator` round it in error puts it in its error
  /// state too (`RawInputDecorator.isErrorOf`), so a form field's error
  /// reaches the text field it wraps.
  final String? errorText;

  /// Whether the field is in its error state with no [errorText], as
  /// `RawInputDecorator.isError`.
  final bool isError;

  /// The keyboard to show. Null: text for one line, multiline for more, as
  /// `TextField.keyboardType`.
  final TextInputType keyboardType;

  /// The keyboard's action button, as `TextField.textInputAction`.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalizes, as `TextField.textCapitalization`.
  final TextCapitalization textCapitalization;

  /// The typed text's style, merged over the nearest [DefaultTextStyle]. A
  /// [WidgetStateTextStyle] resolves on the field's states.
  final TextStyle? style;

  /// The strut of the typed text, as `TextField.strutStyle`.
  final StrutStyle? strutStyle;

  /// How the text lines up across the field.
  final TextAlign textAlign;

  /// The text's direction. Null: the ambient [Directionality].
  final TextDirection? textDirection;

  /// Whether the text can be selected and copied but not changed.
  final bool readOnly;

  /// Whether the caret shows. Null: while the field can be edited.
  final bool? showCursor;

  /// Whether the field takes focus when it is first built.
  final bool autofocus;

  /// The character shown for each one of an obscured text.
  final String obscuringCharacter;

  /// Whether the text is hidden, as a password's is.
  final bool obscureText;

  /// Whether the platform corrects the words. Null: the platform's default.
  final bool? autocorrect;

  /// Whether the keyboard turns two hyphens into a dash. Null: enabled,
  /// disabled when [obscureText].
  final SmartDashesType smartDashesType;

  /// Whether the keyboard curls quotes. Null: enabled, disabled when
  /// [obscureText].
  final SmartQuotesType smartQuotesType;

  /// Whether the keyboard offers words as they are typed.
  final bool enableSuggestions;

  /// The most lines shown at once; null for no limit. The field scrolls past
  /// it.
  final int? maxLines;

  /// The fewest lines the field takes, however short the text.
  final int? minLines;

  /// Whether the field fills the height its parent gives it. [maxLines] and
  /// [minLines] must be null.
  final bool expands;

  /// The most characters the field takes, counted as a reader sees them;
  /// [RawTextField.noMaxLength] counts with no limit. Past it the field is in
  /// its error state.
  final int? maxLength;

  /// How [maxLength] stops the text. Null: the platform's, as `TextField`'s.
  final MaxLengthEnforcement? maxLengthEnforcement;

  /// Called with the text whenever the user changes it.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the text, before [onSubmitted]; as
  /// `TextField.onEditingComplete`.
  final VoidCallback? onEditingComplete;

  /// Called with the text when the user is done (the keyboard's action button).
  final ValueChanged<String>? onSubmitted;

  /// Called with an Android input method's private command.
  final AppPrivateCommandCallback? onAppPrivateCommand;

  /// Formatters run on each change, before [maxLength]'s.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the field takes input. A disabled field takes no focus or pointer,
  /// and its states hold [WidgetState.disabled].
  final bool enabled;

  /// Whether the field ignores the pointer. Null: while it is disabled.
  final bool? ignorePointers;

  /// The caret's width.
  final double cursorWidth;

  /// The caret's height. Null: the line's.
  final double? cursorHeight;

  /// The caret's corners. Null: square, rounded by 2 on iOS and macOS.
  final Radius? cursorRadius;

  /// Whether the caret fades as it blinks. Null: on iOS.
  final bool? cursorOpacityAnimates;

  /// How far the caret is drawn from where the text puts it. Null: two
  /// device pixels to the left on iOS and macOS (`-2 / devicePixelRatio`
  /// across), where Apple's caret sits, and none elsewhere, as Material's
  /// and Cupertino's fields have it. A design system that keeps its caret on
  /// whole pixels of its own grid gives [Offset.zero], or its own.
  final Offset? cursorOffset;

  /// The caret's colour. Null: [DefaultSelectionStyle.cursorColor], else the
  /// text's colour.
  final Color? cursorColor;

  /// The caret's colour in the error state. Null: [cursorColor].
  final Color? cursorErrorColor;

  /// The colour behind selected text while the field has focus. Null:
  /// [DefaultSelectionStyle.selectionColor], else the caret's colour at 40%
  /// opacity.
  final Color? selectionColor;

  /// How tall the selection's boxes are drawn.
  final ui.BoxHeightStyle? selectionHeightStyle;

  /// How wide the selection's boxes are drawn.
  final ui.BoxWidthStyle? selectionWidthStyle;

  /// The keyboard's brightness on iOS. Null: the platform's brightness.
  final Brightness? keyboardAppearance;

  /// The room kept round the field when it scrolls into view.
  final EdgeInsets scrollPadding;

  /// When a drag starts, as `TextField.dragStartBehavior`.
  final DragStartBehavior dragStartBehavior;

  /// Whether the user can select, and see the menu. Null: unless the field is
  /// both [readOnly] and [obscureText].
  final bool enableInteractiveSelection;

  /// Whether the text is selected when the field takes focus. Null: the
  /// platform's.
  final bool? selectAllOnFocus;

  /// Draws the selection's handles. Null: [RawTextSelectionControls.platform]
  /// for the platform.
  final TextSelectionControls? selectionControls;

  /// Called for each tap that is not part of a double tap. On a [readOnly]
  /// field that is enabled, a screen reader's tap on it calls it too, the
  /// field taking the focus first, as a tap does.
  final GestureTapCallback? onTap;

  /// Whether [onTap] is called for every tap, the ones of a double or triple
  /// tap too.
  final bool onTapAlwaysCalled;

  /// Called for a tap down outside the field while it has focus. Null: a mouse
  /// tap outside leaves the focus, a touch one on the web too.
  final TapRegionCallback? onTapOutside;

  /// Called for a tap up outside the field while it has focus.
  final TapRegionUpCallback? onTapUpOutside;

  /// The mouse cursor over the field. A [WidgetStateMouseCursor] resolves on
  /// its states. Null: [WidgetStateMouseCursor.textable].
  final MouseCursor? mouseCursor;

  /// Scrolls the text. Yours to dispose.
  final ScrollController? scrollController;

  /// How the text scrolls.
  final ScrollPhysics? scrollPhysics;

  /// What autofill may offer for the field ([AutofillHints]); null turns
  /// autofill off.
  final Iterable<String>? autofillHints;

  /// Rich content (images, stickers) the keyboard may insert.
  final ContentInsertionConfiguration? contentInsertionConfiguration;

  /// How text past the field's edges is clipped.
  final Clip clipBehavior;

  /// Restores the text of a field that made its own controller, and its scroll.
  final String? restorationId;

  /// Whether a stylus can write into the field.
  final bool stylusHandwritingEnabled;

  /// Whether the keyboard may learn from what is typed.
  final bool enableIMEPersonalizedLearning;

  /// Whether the keyboard may predict the next words inline (iOS).
  final bool? enableInlinePrediction;

  /// Builds the menu over the selection; null shows none.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Whether the field can take focus.
  final bool canRequestFocus;

  /// Spell check, off when null; [RawTextField.inferSpellCheckConfiguration]
  /// fills in what it leaves null.
  final SpellCheckConfiguration? spellCheckConfiguration;

  /// The lens shown over a drag. Null:
  /// [RawTextField.defaultMagnifierConfiguration].
  final TextMagnifierConfiguration? magnifierConfiguration;

  /// The languages the keyboard should offer first.
  final List<Locale>? hintLocales;

  /// A [maxLength] that counts the characters with no limit, as
  /// `TextField.noMaxLength`.
  static const int noMaxLength = -1;

  /// Whether the user can select ([enableInteractiveSelection]).
  bool get selectionEnabled => enableInteractiveSelection;

  /// The menu `TextField` shows by default, without Material: iOS's own edit
  /// menu where the field can show it ([SystemContextMenu], iOS 16 and
  /// later), with Look Up, Search Web and Share in [RawWidgetsLocalizations]'
  /// words; elsewhere [RawTextSelectionMenu.editable] drawn by
  /// [RawTextSelectionMenu.defaultBuilder].
  static Widget defaultContextMenuBuilder(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    if (SystemContextMenu.isSupportedByField(editableTextState)) {
      return SystemContextMenu.editableText(
        editableTextState: editableTextState,
        items: RawTextSelectionMenu.systemItems(context, editableTextState),
      );
    }
    return RawTextSelectionMenu.editable(
      context,
      editableTextState,
      builder: RawTextSelectionMenu.defaultBuilder,
    );
  }

  /// The lens of the platforms that show one, as `TextField`'s: a
  /// [RawTextMagnifier] on Android and iOS, none on macOS, Windows, Linux
  /// and Fuchsia; the platform the field presents ([RawPlatformScope.of]).
  static const TextMagnifierConfiguration defaultMagnifierConfiguration =
      _AdaptiveMagnifierConfiguration();

  /// [configuration] with the platform's misspelled-word style and
  /// suggestions menu filled in where it leaves them null, as `TextField`
  /// fills them: a dotted red underline on iOS and macOS, a wavy red one
  /// elsewhere, and the suggestions in a [RawTextSelectionMenu]. Null, or
  /// disabled, stays disabled.
  static SpellCheckConfiguration inferSpellCheckConfiguration(
    SpellCheckConfiguration? configuration,
  ) {
    if (configuration == null ||
        configuration == const SpellCheckConfiguration.disabled()) {
      return const SpellCheckConfiguration.disabled();
    }
    final apple = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    return configuration.copyWith(
      misspelledTextStyle:
          configuration.misspelledTextStyle ??
          (apple ? cupertinoMisspelledTextStyle : materialMisspelledTextStyle),
      misspelledSelectionColor:
          configuration.misspelledSelectionColor ??
          (apple ? misspelledSelectionColor : null),
      spellCheckSuggestionsToolbarBuilder:
          configuration.spellCheckSuggestionsToolbarBuilder ??
          RawTextSelectionMenu.defaultSpellCheckMenuBuilder,
    );
  }

  /// A misspelled word's style on Android, Windows, Linux and Fuchsia, as
  /// `TextField.materialMisspelledTextStyle`: a wavy red underline.
  static const TextStyle materialMisspelledTextStyle = TextStyle(
    decoration: TextDecoration.underline,
    decorationColor: Color(0xFFF44336),
    decorationStyle: TextDecorationStyle.wavy,
  );

  /// A misspelled word's style on iOS and macOS, as
  /// `CupertinoTextField.cupertinoMisspelledTextStyle`: a dotted red
  /// underline.
  static const TextStyle cupertinoMisspelledTextStyle = TextStyle(
    decoration: TextDecoration.underline,
    decorationColor: Color(0xFFFF3B30),
    decorationStyle: TextDecorationStyle.dotted,
  );

  /// The colour behind a selected misspelled word on iOS and macOS, as
  /// `CupertinoTextField.kMisspelledSelectionColor`.
  static const Color misspelledSelectionColor = Color(0x62FF9699);

  @override
  State<RawTextField> createState() => _RawTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<RawTextFieldBuilder>.has('builder', builder))
      ..add(
        DiagnosticsProperty<Object>(
          'groupId',
          groupId,
          defaultValue: EditableText,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<UndoHistoryController>(
          'undoController',
          undoController,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('isError', isError, defaultValue: false))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: TextInputType.text,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextCapitalization>(
          'textCapitalization',
          textCapitalization,
          defaultValue: TextCapitalization.none,
        ),
      )
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<StrutStyle>(
          'strutStyle',
          strutStyle,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextAlign>(
          'textAlign',
          textAlign,
          defaultValue: TextAlign.start,
        ),
      )
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('readOnly', readOnly, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<bool>('showCursor', showCursor, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(
        StringProperty(
          'obscuringCharacter',
          obscuringCharacter,
          defaultValue: '•',
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'obscureText',
          obscureText,
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'autocorrect',
          autocorrect,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<SmartDashesType>(
          'smartDashesType',
          smartDashesType,
          defaultValue: obscureText
              ? SmartDashesType.disabled
              : SmartDashesType.enabled,
        ),
      )
      ..add(
        EnumProperty<SmartQuotesType>(
          'smartQuotesType',
          smartQuotesType,
          defaultValue: obscureText
              ? SmartQuotesType.disabled
              : SmartQuotesType.enabled,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'enableSuggestions',
          enableSuggestions,
          defaultValue: true,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(IntProperty('minLines', minLines, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expands', expands, defaultValue: false))
      ..add(IntProperty('maxLength', maxLength, defaultValue: null))
      ..add(
        EnumProperty<MaxLengthEnforcement>(
          'maxLengthEnforcement',
          maxLengthEnforcement,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<AppPrivateCommandCallback>.has(
          'onAppPrivateCommand',
          onAppPrivateCommand,
        ),
      )
      ..add(
        DiagnosticsProperty<List<TextInputFormatter>>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<bool>(
          'ignorePointers',
          ignorePointers,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('cursorWidth', cursorWidth, defaultValue: 2.0))
      ..add(DoubleProperty('cursorHeight', cursorHeight, defaultValue: null))
      ..add(
        DiagnosticsProperty<Radius>(
          'cursorRadius',
          cursorRadius,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'cursorOpacityAnimates',
          cursorOpacityAnimates,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Offset>(
          'cursorOffset',
          cursorOffset,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('cursorColor', cursorColor, defaultValue: null))
      ..add(
        ColorProperty('cursorErrorColor', cursorErrorColor, defaultValue: null),
      )
      ..add(ColorProperty('selectionColor', selectionColor, defaultValue: null))
      ..add(
        EnumProperty<ui.BoxHeightStyle>(
          'selectionHeightStyle',
          selectionHeightStyle,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ui.BoxWidthStyle>(
          'selectionWidthStyle',
          selectionWidthStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Brightness>(
          'keyboardAppearance',
          keyboardAppearance,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'scrollPadding',
          scrollPadding,
          defaultValue: const EdgeInsets.all(20.0),
        ),
      )
      ..add(
        EnumProperty<DragStartBehavior>(
          'dragStartBehavior',
          dragStartBehavior,
          defaultValue: DragStartBehavior.start,
        ),
      )
      ..add(
        FlagProperty(
          'enableInteractiveSelection',
          value: enableInteractiveSelection,
          defaultValue: true,
          ifFalse: 'selection disabled',
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'selectAllOnFocus',
          selectAllOnFocus,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextSelectionControls>(
          'selectionControls',
          selectionControls,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<GestureTapCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<bool>(
          'onTapAlwaysCalled',
          onTapAlwaysCalled,
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<TapRegionCallback>.has('onTapOutside', onTapOutside),
      )
      ..add(
        ObjectFlagProperty<TapRegionUpCallback>.has(
          'onTapUpOutside',
          onTapUpOutside,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'scrollController',
          scrollController,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollPhysics>(
          'scrollPhysics',
          scrollPhysics,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Iterable<String>>(
          'autofillHints',
          autofillHints,
          defaultValue: const <String>[],
        ),
      )
      ..add(
        DiagnosticsProperty<ContentInsertionConfiguration>(
          'contentInsertionConfiguration',
          contentInsertionConfiguration,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Clip>(
          'clipBehavior',
          clipBehavior,
          defaultValue: Clip.hardEdge,
        ),
      )
      ..add(StringProperty('restorationId', restorationId, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'stylusHandwritingEnabled',
          stylusHandwritingEnabled,
          defaultValue: EditableText.defaultStylusHandwritingEnabled,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'enableIMEPersonalizedLearning',
          enableIMEPersonalizedLearning,
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'enableInlinePrediction',
          enableInlinePrediction,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<EditableTextContextMenuBuilder>(
          'contextMenuBuilder',
          contextMenuBuilder,
          ifPresent: 'has contextMenuBuilder',
          level: contextMenuBuilder == defaultContextMenuBuilder
              ? DiagnosticLevel.fine
              : DiagnosticLevel.info,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'canRequestFocus',
          canRequestFocus,
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<SpellCheckConfiguration>(
          'spellCheckConfiguration',
          spellCheckConfiguration,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextMagnifierConfiguration>(
          'magnifierConfiguration',
          magnifierConfiguration,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<List<Locale>>(
          'hintLocales',
          hintLocales,
          defaultValue: null,
        ),
      );
  }
}

// The lens of TextField's platforms: a RawTextMagnifier on Android and iOS,
// with the handles drawn in it on iOS; none elsewhere. The platform the
// field presents ([RawPlatformScope.of] at its context), read as the lens
// opens; the handles in it by [platform], the field's as it built, or the
// device's for the shared default.
class _AdaptiveMagnifierConfiguration extends TextMagnifierConfiguration {
  const _AdaptiveMagnifierConfiguration([this.platform])
    : super(magnifierBuilder: _build);

  final TargetPlatform? platform;

  static Widget? _build(
    BuildContext context,
    MagnifierController controller,
    ValueNotifier<MagnifierInfo> magnifierInfo,
  ) => switch (RawPlatformScope.of(context)) {
    TargetPlatform.iOS => RawTextMagnifier(
      controller: controller,
      magnifierInfo: magnifierInfo,
    ),
    TargetPlatform.android => RawTextMagnifier(magnifierInfo: magnifierInfo),
    TargetPlatform.fuchsia ||
    TargetPlatform.linux ||
    TargetPlatform.macOS ||
    TargetPlatform.windows => null,
  };

  @override
  bool get shouldDisplayHandlesInMagnifier =>
      (platform ?? defaultTargetPlatform) == TargetPlatform.iOS;

  @override
  bool operator ==(Object other) =>
      other is _AdaptiveMagnifierConfiguration && other.platform == platform;

  @override
  int get hashCode => platform.hashCode;
}

// The field's taps, long presses and drags, as the platform it presents
// ([RawPlatformScope.of]) has them, read as each gesture comes.
class _RawTextFieldSelectionGestureDetectorBuilder
    extends SelectionGestureBuilder {
  _RawTextFieldSelectionGestureDetectorBuilder({
    required _RawTextFieldState state,
  }) : _state = state,
       super(delegate: state, platform: () => state._platform);

  final _RawTextFieldState _state;

  @override
  bool get onUserTapAlwaysCalled => _state.widget.onTapAlwaysCalled;

  @override
  void onUserTap() {
    _state.widget.onTap?.call();
  }
}

// The caret's shift on iOS and macOS, in physical pixels, as Material's
// iOSHorizontalOffset.
const int _iOSHorizontalOffset = -2;

// The caret's colour while the field has no focus, as Material's
// (CupertinoColors.inactiveGray).
const Color _backgroundCursorColor = Color(0xFF999999);

class _RawTextFieldState extends State<RawTextField>
    with RestorationMixin
    implements TextSelectionGestureDetectorBuilderDelegate, AutofillClient {
  RestorableTextEditingController? _controller;
  TextEditingController get _effectiveController =>
      widget.controller ?? _controller!.value;

  FocusNode? _focusNode;
  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_focusNode ??= FocusNode());

  MaxLengthEnforcement get _effectiveMaxLengthEnforcement =>
      widget.maxLengthEnforcement ??
      LengthLimitingTextInputFormatter.getDefaultMaxLengthEnforcement(
        RawPlatformScope.of(context),
      );

  bool _isHovering = false;

  bool _showSelectionHandles = false;

  late _RawTextFieldSelectionGestureDetectorBuilder
  _selectionGestureDetectorBuilder;

  // The platform the field presents, as it last built: its gestures'.
  TargetPlatform _platform = defaultTargetPlatform;

  // What a builder's frame follows: the focus and the text. Made again only
  // when the focus node or the controller is another one, not at each build:
  // a listenable made at each build listens again each time, and a field
  // built once more as its route leaves, its controller already disposed by
  // the code that awaited the route, would fail.
  Listenable? _frameListenable;
  FocusNode? _frameFocusNode;
  TextEditingController? _frameController;

  Listenable _frameListenableOf(
    FocusNode focusNode,
    TextEditingController controller,
  ) {
    if (_frameListenable == null ||
        !identical(focusNode, _frameFocusNode) ||
        !identical(controller, _frameController)) {
      _frameFocusNode = focusNode;
      _frameController = controller;
      _frameListenable = Listenable.merge(<Listenable>[focusNode, controller]);
    }
    return _frameListenable!;
  }

  @override
  late bool forcePressEnabled;

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get selectionEnabled => widget.selectionEnabled && widget.enabled;

  bool get _isEnabled => widget.enabled;

  int get _currentLength => _effectiveController.value.text.characters.length;

  bool get _hasIntrinsicError {
    final max = widget.maxLength;
    if (max == null || max <= 0) return false;
    if (widget.controller == null && restorePending) return false;
    return _currentLength > max;
  }

  // Whether a field round it is in error (a form field round the design
  // system's text field): read as the dependencies change.
  bool _fieldError = false;

  bool get _hasError =>
      widget.errorText != null ||
      widget.isError ||
      _fieldError ||
      _hasIntrinsicError;

  @override
  void initState() {
    super.initState();
    _selectionGestureDetectorBuilder =
        _RawTextFieldSelectionGestureDetectorBuilder(state: this);
    if (widget.controller == null) _createLocalController();
    _effectiveFocusNode.canRequestFocus = widget.canRequestFocus && _isEnabled;
    _effectiveFocusNode.addListener(_handleFocusChanged);
    _initStatesController();
  }

  bool get _canRequestFocus {
    final mode =
        MediaQuery.maybeNavigationModeOf(context) ?? NavigationMode.traditional;
    return switch (mode) {
      NavigationMode.traditional => widget.canRequestFocus && _isEnabled,
      NavigationMode.directional => true,
    };
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _effectiveFocusNode.canRequestFocus = _canRequestFocus;
    final fieldError = RawInputDecorator.isErrorOf(context);
    if (fieldError != _fieldError) {
      _fieldError = fieldError;
      _statesController.update(WidgetState.error, _hasError);
    }
  }

  @override
  void didUpdateWidget(RawTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == null && oldWidget.controller != null) {
      _createLocalController(oldWidget.controller!.value);
    } else if (widget.controller != null && oldWidget.controller == null) {
      unregisterFromRestoration(_controller!);
      _controller!.dispose();
      _controller = null;
    }

    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _focusNode)?.removeListener(_handleFocusChanged);
      (widget.focusNode ?? _focusNode)?.addListener(_handleFocusChanged);
    }

    _effectiveFocusNode.canRequestFocus = _canRequestFocus;

    if (_effectiveFocusNode.hasFocus &&
        widget.readOnly != oldWidget.readOnly &&
        _isEnabled) {
      if (_effectiveController.selection.isCollapsed) {
        _showSelectionHandles = !widget.readOnly;
      }
    }

    if (widget.statesController == oldWidget.statesController) {
      _statesController
        ..update(WidgetState.disabled, !_isEnabled)
        ..update(WidgetState.hovered, _isHovering)
        ..update(WidgetState.focused, _effectiveFocusNode.hasFocus)
        ..update(WidgetState.error, _hasError);
    } else {
      oldWidget.statesController?.removeListener(_handleStatesControllerChange);
      if (widget.statesController != null) {
        _internalStatesController?.dispose();
        _internalStatesController = null;
      }
      _initStatesController();
    }
  }

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    if (_controller != null) _registerController();
  }

  void _registerController() {
    assert(_controller != null);
    registerForRestoration(_controller!, 'controller');
  }

  void _createLocalController([TextEditingValue? value]) {
    assert(_controller == null);
    _controller = value == null
        ? RestorableTextEditingController()
        : RestorableTextEditingController.fromValue(value);
    if (!restorePending) _registerController();
  }

  @override
  String? get restorationId => widget.restorationId;

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _focusNode?.dispose();
    _controller?.dispose();
    _statesController.removeListener(_handleStatesControllerChange);
    _internalStatesController?.dispose();
    super.dispose();
  }

  EditableTextState? get _editableText => editableTextKey.currentState;

  void _requestKeyboard() {
    _editableText?.requestKeyboard();
  }

  void _readOnlyTap() {
    if (_effectiveFocusNode.canRequestFocus && !_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.requestFocus();
    }
    widget.onTap?.call();
  }

  bool _shouldShowSelectionHandles(SelectionChangedCause? cause) {
    // When the text field is activated by something that doesn't trigger the
    // selection toolbar, we shouldn't show the handles either.
    if (!_selectionGestureDetectorBuilder.shouldShowSelectionToolbar ||
        !_selectionGestureDetectorBuilder.shouldShowSelectionHandles) {
      return false;
    }
    if (cause == SelectionChangedCause.keyboard) return false;
    if (widget.readOnly && _effectiveController.selection.isCollapsed) {
      return false;
    }
    if (!_isEnabled) return false;
    if (cause == SelectionChangedCause.longPress ||
        cause == SelectionChangedCause.stylusHandwriting) {
      return true;
    }
    return _effectiveController.text.isNotEmpty;
  }

  void _handleFocusChanged() {
    setState(() {
      // Rebuild the widget on focus change to show/hide the text selection
      // highlight.
    });
    _statesController.update(WidgetState.focused, _effectiveFocusNode.hasFocus);
  }

  void _handleSelectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    final willShowSelectionHandles = _shouldShowSelectionHandles(cause);
    if (willShowSelectionHandles != _showSelectionHandles) {
      setState(() => _showSelectionHandles = willShowSelectionHandles);
    }
    if (cause == SelectionChangedCause.longPress) {
      _editableText?.bringIntoView(selection.extent);
    }
    switch (RawPlatformScope.of(context)) {
      case TargetPlatform.iOS:
      case TargetPlatform.fuchsia:
      case TargetPlatform.android:
        break;
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        if (cause == SelectionChangedCause.drag) _editableText?.hideToolbar();
    }
  }

  /// Toggle the toolbar when a selection handle is tapped.
  void _handleSelectionHandleTapped() {
    if (_effectiveController.selection.isCollapsed) {
      _editableText!.toggleToolbar();
    }
  }

  void _handleHover(bool hovering) {
    if (hovering != _isHovering) {
      setState(() => _isHovering = hovering);
      _statesController.update(WidgetState.hovered, _isHovering);
    }
  }

  // The states controller is the source of truth for the states; the field
  // rebuilds when it changes.
  WidgetStatesController? _internalStatesController;

  void _handleStatesControllerChange() {
    setState(() {});
  }

  WidgetStatesController get _statesController =>
      widget.statesController ?? _internalStatesController!;

  void _initStatesController() {
    if (widget.statesController == null) {
      _internalStatesController = WidgetStatesController();
    }
    _statesController
      ..update(WidgetState.disabled, !_isEnabled)
      ..update(WidgetState.hovered, _isHovering)
      ..update(WidgetState.focused, _effectiveFocusNode.hasFocus)
      ..update(WidgetState.error, _hasError)
      ..addListener(_handleStatesControllerChange);
  }

  // The states as they stand now: the error of a text past maxLength comes
  // and goes with the typing, between rebuilds of the field.
  Set<WidgetState> get _states {
    final states = {..._statesController.value};
    if (_hasError) {
      states.add(WidgetState.error);
    } else {
      states.remove(WidgetState.error);
    }
    return states;
  }

  // AutofillClient implementation start.
  @override
  String get autofillId => _editableText!.autofillId;

  @override
  void autofill(TextEditingValue newEditingValue) =>
      _editableText!.autofill(newEditingValue);

  @override
  TextInputConfiguration get textInputConfiguration {
    final autofillHints = widget.autofillHints?.toList(growable: false);
    final autofillConfiguration = autofillHints != null
        ? AutofillConfiguration(
            uniqueIdentifier: autofillId,
            autofillHints: autofillHints,
            currentEditingValue: _effectiveController.value,
            hintText: widget.hintText,
          )
        : AutofillConfiguration.disabled;

    return _editableText!.textInputConfiguration.copyWith(
      autofillConfiguration: autofillConfiguration,
    );
  }
  // AutofillClient implementation end.

  String? get _semanticCounterText {
    final max = widget.maxLength;
    if (max == null || max <= 0) return null;
    final remaining = (max - _currentLength).clamp(0, max);
    return RawWidgetsLocalizations.of(context)
        .remainingTextFieldCharacterCount(remaining);
  }

  // The selection menu, drawn in the root overlay outside a popover the
  // field is in, in that popover's tap region group: a press on it (Copy,
  // Paste) leaves the popover open.
  EditableTextContextMenuBuilder? get _contextMenuBuilder {
    final builder = widget.contextMenuBuilder;
    if (builder == null) return null;
    return (context, editableTextState) {
      final menu = builder(context, editableTextState);
      final group = RawPopoverTapRegion.groupIdOf(this.context);
      return group == null ? menu : TapRegion(groupId: group, child: menu);
    };
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasDirectionality(context));
    assert(
      !(widget.style != null &&
          !widget.style!.inherit &&
          (widget.style!.fontSize == null ||
              widget.style!.textBaseline == null)),
      'inherit false style must supply fontSize and textBaseline',
    );

    final platform = _platform = RawPlatformScope.of(context);
    final states = _states;
    final selectionStyle = DefaultSelectionStyle.of(context);
    final providedStyle = WidgetStateProperty.resolveAs<TextStyle?>(
      widget.style,
      states,
    );
    final style = DefaultTextStyle.of(context).style.merge(providedStyle);
    final keyboardAppearance =
        widget.keyboardAppearance ?? MediaQuery.platformBrightnessOf(context);
    final controller = _effectiveController;
    final focusNode = _effectiveFocusNode;
    final formatters = <TextInputFormatter>[
      ...?widget.inputFormatters,
      if (widget.maxLength != null)
        LengthLimitingTextInputFormatter(
          widget.maxLength,
          maxLengthEnforcement: _effectiveMaxLengthEnforcement,
        ),
    ];

    final spellCheckConfiguration = RawTextField.inferSpellCheckConfiguration(
      widget.spellCheckConfiguration,
    );

    final baseCursorColor =
        widget.cursorColor ??
        selectionStyle.cursorColor ??
        style.color ??
        const Color(0xFF000000);
    final cursorColor = _hasError
        ? widget.cursorErrorColor ?? baseCursorColor
        : baseCursorColor;
    final selectionColor =
        widget.selectionColor ??
        selectionStyle.selectionColor ??
        baseCursorColor.withValues(alpha: 0.40);

    var textSelectionControls = widget.selectionControls;
    final bool paintCursorAboveText;
    var cursorOpacityAnimates = widget.cursorOpacityAnimates;
    var cursorOffset = widget.cursorOffset;
    Color? autocorrectionTextRectColor;
    var cursorRadius = widget.cursorRadius;
    VoidCallback? handleDidGainAccessibilityFocus;
    VoidCallback? handleDidLoseAccessibilityFocus;
    void followScreenReaderFocus() {
      handleDidGainAccessibilityFocus = () {
        // Automatically activate the field on a screen reader's focus, as a
        // native text field does on these platforms.
        if (!_effectiveFocusNode.hasFocus &&
            _effectiveFocusNode.canRequestFocus) {
          _effectiveFocusNode.requestFocus();
        }
      };
      handleDidLoseAccessibilityFocus = _effectiveFocusNode.unfocus;
    }

    switch (platform) {
      case TargetPlatform.iOS:
        forcePressEnabled = true;
        paintCursorAboveText = true;
        cursorOpacityAnimates ??= true;
        cursorRadius ??= const Radius.circular(2.0);
        cursorOffset ??= Offset(
          _iOSHorizontalOffset / MediaQuery.devicePixelRatioOf(context),
          0,
        );
        autocorrectionTextRectColor = selectionColor;
      case TargetPlatform.macOS:
        forcePressEnabled = false;
        paintCursorAboveText = true;
        cursorOpacityAnimates ??= false;
        cursorRadius ??= const Radius.circular(2.0);
        cursorOffset ??= Offset(
          _iOSHorizontalOffset / MediaQuery.devicePixelRatioOf(context),
          0,
        );
        followScreenReaderFocus();
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
        forcePressEnabled = false;
        paintCursorAboveText = false;
        cursorOpacityAnimates ??= false;
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        forcePressEnabled = false;
        paintCursorAboveText = false;
        cursorOpacityAnimates ??= false;
        followScreenReaderFocus();
    }
    textSelectionControls ??= RawTextSelectionControls.platform(platform);

    Widget child = RepaintBoundary(
      child: UnmanagedRestorationScope(
        bucket: bucket,
        // The handles, the menu and the lens are built in the overlay from
        // the field's context: they read the caret and selection colours
        // here.
        child: DefaultSelectionStyle.merge(
          cursorColor: baseCursorColor,
          selectionColor: selectionColor,
          child: EditableText(
            key: editableTextKey,
            readOnly: widget.readOnly || !_isEnabled,
            showCursor: widget.showCursor,
            showSelectionHandles: _showSelectionHandles,
            controller: controller,
            focusNode: focusNode,
            undoController: widget.undoController,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            style: style,
            strutStyle: widget.strutStyle,
            textAlign: widget.textAlign,
            textDirection: widget.textDirection,
            autofocus: widget.autofocus,
            obscuringCharacter: widget.obscuringCharacter,
            obscureText: widget.obscureText,
            autocorrect: widget.autocorrect,
            smartDashesType: widget.smartDashesType,
            smartQuotesType: widget.smartQuotesType,
            enableSuggestions: widget.enableSuggestions,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            expands: widget.expands,
            // Only show the selection highlight when the text field is
            // focused.
            selectionColor: focusNode.hasFocus ? selectionColor : null,
            selectionControls: widget.selectionEnabled
                ? textSelectionControls
                : null,
            onChanged: widget.onChanged,
            onSelectionChanged: _handleSelectionChanged,
            onEditingComplete: widget.onEditingComplete,
            onSubmitted: widget.onSubmitted,
            onAppPrivateCommand: widget.onAppPrivateCommand,
            groupId: widget.groupId,
            onSelectionHandleTapped: _handleSelectionHandleTapped,
            onTapOutside: widget.onTapOutside,
            onTapUpOutside: widget.onTapUpOutside,
            inputFormatters: formatters,
            rendererIgnoresPointer: true,
            // The field shows the cursor.
            mouseCursor: MouseCursor.defer,
            cursorWidth: widget.cursorWidth,
            cursorHeight: widget.cursorHeight,
            cursorRadius: cursorRadius,
            cursorColor: cursorColor,
            selectionHeightStyle: widget.selectionHeightStyle,
            selectionWidthStyle: widget.selectionWidthStyle,
            cursorOpacityAnimates: cursorOpacityAnimates,
            cursorOffset: cursorOffset,
            paintCursorAboveText: paintCursorAboveText,
            backgroundCursorColor: _backgroundCursorColor,
            scrollPadding: widget.scrollPadding,
            keyboardAppearance: keyboardAppearance,
            enableInteractiveSelection: widget.enableInteractiveSelection,
            selectAllOnFocus: widget.selectAllOnFocus,
            dragStartBehavior: widget.dragStartBehavior,
            scrollController: widget.scrollController,
            scrollPhysics: widget.scrollPhysics,
            autofillHints: widget.autofillHints,
            autofillClient: this,
            autocorrectionTextRectColor: autocorrectionTextRectColor,
            clipBehavior: widget.clipBehavior,
            restorationId: 'editable',
            stylusHandwritingEnabled: widget.stylusHandwritingEnabled,
            enableIMEPersonalizedLearning: widget.enableIMEPersonalizedLearning,
            enableInlinePrediction: widget.enableInlinePrediction,
            contentInsertionConfiguration: widget.contentInsertionConfiguration,
            contextMenuBuilder: _contextMenuBuilder,
            spellCheckConfiguration: spellCheckConfiguration,
            magnifierConfiguration:
                widget.magnifierConfiguration ??
                (platform == defaultTargetPlatform
                    ? RawTextField.defaultMagnifierConfiguration
                    : _AdaptiveMagnifierConfiguration(platform)),
            hintLocales: widget.hintLocales,
          ),
        ),
      ),
    );

    final int? semanticsMaxValueLength;
    if (_effectiveMaxLengthEnforcement != MaxLengthEnforcement.none &&
        widget.maxLength != null &&
        widget.maxLength! > 0) {
      semanticsMaxValueLength = widget.maxLength;
    } else {
      semanticsMaxValueLength = null;
    }

    // The field's node: what it holds and the actions a screen reader (or a
    // click on the web with semantics on) takes. With a builder it is the
    // editable's, inside the frame the builder lays out, so a frame that names
    // the field (a [RawInputDecorator] round the editable) names this node
    // rather than making a second one round it.
    Widget announced(Widget child) => AnimatedBuilder(
      // Changes the current length, and whether the hint shows.
      animation: controller,
      builder: (context, child) => Semantics(
        enabled: _isEnabled,
        // Said as the field's name while the field is empty, as a
        // TextField's hint is.
        label: controller.value.text.isEmpty ? widget.hintText : null,
        maxValueLength: semanticsMaxValueLength,
        currentValueLength: _currentLength,
        // A field in error says so on its own node, which on the web is
        // the input: aria-invalid.
        validationResult: _hasError
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        // A read-only field that reports its taps (a select's value, a
        // date's, which opens a list) takes a screen reader's tap as one on
        // it: it takes the focus and reports the tap.
        onTap: widget.readOnly
            ? (widget.onTap == null || !_isEnabled ? null : _readOnlyTap)
            : () {
                if (!_effectiveController.selection.isValid) {
                  _effectiveController.selection = TextSelection.collapsed(
                    offset: _effectiveController.text.length,
                  );
                }
                _requestKeyboard();
              },
        onDidGainAccessibilityFocus: handleDidGainAccessibilityFocus,
        onDidLoseAccessibilityFocus: handleDidLoseAccessibilityFocus,
        onFocus: _isEnabled
            ? () {
                assert(
                  _effectiveFocusNode.canRequestFocus,
                  'Received SemanticsAction.focus from the engine. '
                  'However, the FocusNode of this text field cannot '
                  'gain focus. This likely indicates a bug. If this '
                  'text field cannot be focused (e.g. because it is '
                  'not enabled), then its corresponding semantics node '
                  'must be configured such that the assistive '
                  'technology cannot request focus on it.',
                );
                if (_effectiveFocusNode.canRequestFocus &&
                    !_effectiveFocusNode.hasFocus) {
                  _effectiveFocusNode.requestFocus();
                } else if (!widget.readOnly) {
                  // If the platform requested focus, that means that
                  // previously the platform believed that the text
                  // field did not have focus (even though Flutter's
                  // widget system believed otherwise). This likely
                  // means that the on-screen keyboard is hidden, or
                  // more generally, there is no current editing
                  // session in this field. To correct that, keyboard
                  // must be requested.
                  //
                  // A concrete scenario where this can happen is when
                  // the user dismisses the keyboard on the web. The
                  // editing session is closed by the engine, but the
                  // text field widget stays focused in the framework.
                  _requestKeyboard();
                }
              }
            : null,
        child: child,
      ),
      child: child,
    );

    final builder = widget.builder;
    if (builder != null) {
      child = AnimatedBuilder(
        animation: _frameListenableOf(focusNode, controller),
        builder: (context, child) => TextFieldDecorationScope(
          child: builder(
            context,
            RawTextFieldDetails(
              editableText: child!,
              states: _states,
              isEmpty: controller.value.text.isEmpty,
              currentLength: _currentLength,
              maxLength: widget.maxLength,
              maxLines: widget.maxLines,
              expands: widget.expands,
              style: style,
              hintText: widget.hintText,
              errorText: widget.errorText,
              semanticCounterText: _semanticCounterText,
              obscureText: widget.obscureText,
            ),
          ),
        ),
        child: announced(child),
      );
    }
    final effectiveMouseCursor = WidgetStateProperty.resolveAs<MouseCursor>(
      widget.mouseCursor ?? WidgetStateMouseCursor.textable,
      states,
    );

    final gestures = _selectionGestureDetectorBuilder.buildGestureDetector(
      behavior: HitTestBehavior.translucent,
      child: child,
    );

    return MouseRegion(
      cursor: effectiveMouseCursor,
      onEnter: (event) => _handleHover(true),
      onExit: (event) => _handleHover(false),
      child: TextFieldTapRegion(
        child: IgnorePointer(
          ignoring: widget.ignorePointers ?? !_isEnabled,
          // A tap anywhere in what the builder lays out reaches the field,
          // as a tap on a TextField's decoration does.
          child: builder == null ? announced(gestures) : gestures,
        ),
      ),
    );
  }
}

/// A [RawTextField] in a form: a [RawFormField] of [String], so a
/// [RawForm] focuses it on a failed submit, as Material's `TextFormField` is
/// a [FormField] of [String].
///
/// The form's error reaches the builder as [RawTextFieldDetails.errorText]
/// and puts the field in its error state. Every other parameter is
/// [RawTextField]'s, under the same name and default; `onFieldSubmitted` is
/// its `onSubmitted`.
///
/// ```dart
/// RawTextFormField(
///   validator: (value) => (value ?? '').isEmpty ? 'Required' : null,
///   builder: (context, field) => Column(
///     crossAxisAlignment: CrossAxisAlignment.start,
///     children: [
///       field.editableText,
///       if (field.errorText != null) Text(field.errorText!),
///     ],
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawTextFormField extends RawFormField<String> {
  /// A text field validated by [validator].
  RawTextFormField({
    super.key,
    this.controller,
    String? initialValue,
    super.focusNode,
    super.validator,
    super.onSaved,
    super.forceErrorText,
    AutovalidateMode? autovalidateMode,
    super.enabled,
    super.restorationId,
    this.onChanged,
    ValueChanged<String>? onFieldSubmitted,
    RawTextFieldBuilder? builder,
    Object groupId = EditableText,
    UndoHistoryController? undoController,
    WidgetStatesController? statesController,
    String? hintText,
    bool isError = false,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextStyle? style,
    StrutStyle? strutStyle,
    TextAlign textAlign = TextAlign.start,
    TextDirection? textDirection,
    bool readOnly = false,
    bool? showCursor,
    bool autofocus = false,
    String obscuringCharacter = '•',
    bool obscureText = false,
    bool? autocorrect,
    SmartDashesType? smartDashesType,
    SmartQuotesType? smartQuotesType,
    bool enableSuggestions = true,
    int? maxLines = 1,
    int? minLines,
    bool expands = false,
    int? maxLength,
    MaxLengthEnforcement? maxLengthEnforcement,
    VoidCallback? onEditingComplete,
    AppPrivateCommandCallback? onAppPrivateCommand,
    List<TextInputFormatter>? inputFormatters,
    bool? ignorePointers,
    double cursorWidth = 2.0,
    double? cursorHeight,
    Radius? cursorRadius,
    bool? cursorOpacityAnimates,
    Offset? cursorOffset,
    Color? cursorColor,
    Color? cursorErrorColor,
    Color? selectionColor,
    ui.BoxHeightStyle? selectionHeightStyle,
    ui.BoxWidthStyle? selectionWidthStyle,
    Brightness? keyboardAppearance,
    EdgeInsets scrollPadding = const EdgeInsets.all(20.0),
    DragStartBehavior dragStartBehavior = DragStartBehavior.start,
    bool? enableInteractiveSelection,
    bool? selectAllOnFocus,
    TextSelectionControls? selectionControls,
    GestureTapCallback? onTap,
    bool onTapAlwaysCalled = false,
    TapRegionCallback? onTapOutside,
    TapRegionUpCallback? onTapUpOutside,
    MouseCursor? mouseCursor,
    ScrollController? scrollController,
    ScrollPhysics? scrollPhysics,
    Iterable<String>? autofillHints = const <String>[],
    ContentInsertionConfiguration? contentInsertionConfiguration,
    Clip clipBehavior = Clip.hardEdge,
    bool stylusHandwritingEnabled =
        EditableText.defaultStylusHandwritingEnabled,
    bool enableIMEPersonalizedLearning = true,
    bool? enableInlinePrediction,
    EditableTextContextMenuBuilder? contextMenuBuilder =
        RawTextField.defaultContextMenuBuilder,
    bool canRequestFocus = true,
    SpellCheckConfiguration? spellCheckConfiguration,
    TextMagnifierConfiguration? magnifierConfiguration,
    List<Locale>? hintLocales,
  }) : assert(initialValue == null || controller == null),
       super(
         initialValue: controller != null
             ? controller.text
             : (initialValue ?? ''),
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (field) {
           final state = field as _RawTextFormFieldState;
           void onChangedHandler(String value) {
             field.didChange(value);
             onChanged?.call(value);
           }

           return UnmanagedRestorationScope(
             bucket: field.bucket,
             child: RawTextField(
               restorationId: restorationId,
               controller: state._effectiveController,
               focusNode: focusNode,
               errorText: field.errorText,
               onChanged: onChangedHandler,
               onSubmitted: onFieldSubmitted,
               enabled: enabled,
               builder: builder,
               groupId: groupId,
               undoController: undoController,
               statesController: statesController,
               hintText: hintText,
               isError: isError,
               keyboardType: keyboardType,
               textInputAction: textInputAction,
               textCapitalization: textCapitalization,
               style: style,
               strutStyle: strutStyle,
               textAlign: textAlign,
               textDirection: textDirection,
               readOnly: readOnly,
               showCursor: showCursor,
               autofocus: autofocus,
               obscuringCharacter: obscuringCharacter,
               obscureText: obscureText,
               autocorrect: autocorrect,
               smartDashesType: smartDashesType,
               smartQuotesType: smartQuotesType,
               enableSuggestions: enableSuggestions,
               maxLines: maxLines,
               minLines: minLines,
               expands: expands,
               maxLength: maxLength,
               maxLengthEnforcement: maxLengthEnforcement,
               onEditingComplete: onEditingComplete,
               onAppPrivateCommand: onAppPrivateCommand,
               inputFormatters: inputFormatters,
               ignorePointers: ignorePointers,
               cursorWidth: cursorWidth,
               cursorHeight: cursorHeight,
               cursorRadius: cursorRadius,
               cursorOpacityAnimates: cursorOpacityAnimates,
               cursorOffset: cursorOffset,
               cursorColor: cursorColor,
               cursorErrorColor: cursorErrorColor,
               selectionColor: selectionColor,
               selectionHeightStyle: selectionHeightStyle,
               selectionWidthStyle: selectionWidthStyle,
               keyboardAppearance: keyboardAppearance,
               scrollPadding: scrollPadding,
               dragStartBehavior: dragStartBehavior,
               enableInteractiveSelection: enableInteractiveSelection,
               selectAllOnFocus: selectAllOnFocus,
               selectionControls: selectionControls,
               onTap: onTap,
               onTapAlwaysCalled: onTapAlwaysCalled,
               onTapOutside: onTapOutside,
               onTapUpOutside: onTapUpOutside,
               mouseCursor: mouseCursor,
               scrollController: scrollController,
               scrollPhysics: scrollPhysics,
               autofillHints: autofillHints,
               contentInsertionConfiguration: contentInsertionConfiguration,
               clipBehavior: clipBehavior,
               stylusHandwritingEnabled: stylusHandwritingEnabled,
               enableIMEPersonalizedLearning: enableIMEPersonalizedLearning,
               enableInlinePrediction: enableInlinePrediction,
               contextMenuBuilder: contextMenuBuilder,
               canRequestFocus: canRequestFocus,
               spellCheckConfiguration: spellCheckConfiguration,
               magnifierConfiguration: magnifierConfiguration,
               hintLocales: hintLocales,
             ),
           );
         },
       );

  /// The text being edited, as `TextFormField.controller`. Null: the field
  /// makes its own, starting from the initial value, and restores it. Yours
  /// to dispose.
  final TextEditingController? controller;

  /// Called with the text whenever the user changes it, and when the form
  /// resets it.
  final ValueChanged<String>? onChanged;

  @override
  FormFieldState<String> createState() => _RawTextFormFieldState();
}

class _RawTextFormFieldState extends FormFieldState<String> {
  RestorableTextEditingController? _controller;
  late final String? _initialValue;

  TextEditingController get _effectiveController =>
      _textFormField.controller ?? _controller!.value;

  RawTextFormField get _textFormField => super.widget as RawTextFormField;

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    super.restoreState(oldBucket, initialRestore);
    if (_controller != null) _registerController();
    // Make sure to update the internal [FormFieldState] value to sync up with
    // text editing controller value.
    setValue(_effectiveController.text);
  }

  void _registerController() {
    assert(_controller != null);
    registerForRestoration(_controller!, 'controller');
  }

  void _createLocalController([TextEditingValue? value]) {
    assert(_controller == null);
    _controller = value == null
        ? RestorableTextEditingController()
        : RestorableTextEditingController.fromValue(value);
    if (!restorePending) _registerController();
  }

  @override
  void initState() {
    super.initState();
    if (_textFormField.controller == null) {
      _createLocalController(
        widget.initialValue != null
            ? TextEditingValue(text: widget.initialValue!)
            : null,
      );
    } else {
      _textFormField.controller!.addListener(_handleControllerChanged);
    }
    _initialValue =
        _textFormField.initialValue ?? _textFormField.controller?.text;
  }

  @override
  void didUpdateWidget(RawTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_textFormField.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      _textFormField.controller?.addListener(_handleControllerChanged);

      if (oldWidget.controller != null && _textFormField.controller == null) {
        _createLocalController(oldWidget.controller!.value);
      }

      if (_textFormField.controller != null) {
        setValue(_textFormField.controller!.text);
        if (oldWidget.controller == null) {
          unregisterFromRestoration(_controller!);
          _controller!.dispose();
          _controller = null;
        }
      }
    }
  }

  @override
  void dispose() {
    _textFormField.controller?.removeListener(_handleControllerChanged);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_effectiveController.text != value) {
      _effectiveController.value = TextEditingValue(text: value ?? '');
    }
  }

  @override
  void reset() {
    // Set the controller value before calling super.reset() to let
    // _handleControllerChanged suppress the change.
    _effectiveController.value = TextEditingValue(text: _initialValue ?? '');
    super.reset();
    _textFormField.onChanged?.call(_effectiveController.text);
  }

  void _handleControllerChanged() {
    // Suppress changes that originated from within this class.
    //
    // In the case where a controller has been passed in to this widget, we
    // register this change listener. In these cases, we'll also receive change
    // notifications for changes originating from within this class -- for
    // example, the reset() method. In such cases, the FormField value will
    // already have been set.
    if (_effectiveController.text != value) {
      didChange(_effectiveController.text);
    }
  }
}
