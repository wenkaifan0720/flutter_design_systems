import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui show BoxHeightStyle, BoxWidthStyle;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart' show RawPopoverTapRegion;
import 'backdrop_blur.dart';
import 'form_field.dart';
import 'internal/announce.dart';
import 'internal/browser_menu.dart';
import 'internal/caret_fade.dart';
import 'internal/field_menu_keys.dart';
import 'internal/key_owner.dart';
import 'internal/list_open.dart';
import 'internal/mentions_scope.dart';
import 'internal/one_line_keys.dart';
import 'internal/page_scrolls.dart';
import 'internal/text_field_scope.dart';
import 'internal/text_selection_gestures.dart';
import 'internal/text_suggestion.dart';
import 'localizations.dart';
import 'platform.dart';
import 'text_selection.dart';

/// What a [RawTextField]'s builder gets: the text to lay out and the state of
/// the field.
///
/// {@category Forms & fields}
@immutable
class RawTextFieldDetails {
  /// Made by [RawTextField].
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
    this.suggested,
  });

  /// The text with its caret and selection. Put it where the typed text goes. A
  /// tap anywhere in what the builder returns reaches it too.
  final Widget editableText;

  /// The field's states: [WidgetState.focused], [WidgetState.hovered],
  /// [WidgetState.disabled] and [WidgetState.error].
  final Set<WidgetState> states;

  /// Whether the field has the focus.
  bool get focused => states.contains(WidgetState.focused);

  /// Whether a mouse is over the field.
  bool get hovered => states.contains(WidgetState.hovered);

  /// Whether the field can be used.
  bool get enabled => !states.contains(WidgetState.disabled);

  /// Whether the field has an error: an [errorText], [RawTextField.isError],
  /// more than [maxLength] characters, or a `RawInputDecorator` round it with
  /// an error.
  bool get isError => states.contains(WidgetState.error);

  /// Whether to show [hintText]: there is no text and no suggestion. Put the
  /// hint in an [ExcludeSemantics], because the field reads it itself.
  final bool isEmpty;

  /// [RawTextField.hintText].
  final String? hintText;

  /// [RawTextField.errorText], or the form's error in a [RawTextFormField].
  final String? errorText;

  /// The number of characters typed. An emoji counts as one.
  final int currentLength;

  /// [RawTextField.maxLength].
  final int? maxLength;

  /// The most lines the text shows ([RawTextField.maxLines]); null for no
  /// limit.
  final int? maxLines;

  /// Whether the field fills the height it is given ([RawTextField.expands]).
  final bool expands;

  /// The style of the typed text in the current states.
  final TextStyle? style;

  /// What a screen reader says for a character counter, such as "7 characters
  /// remaining"; null without a [maxLength]. Give it to your counter.
  final String? semanticCounterText;

  /// Whether the text is hidden, as a password.
  final bool obscureText;

  /// The suggested text after the typed one ([RawTextField.suggestion]); null
  /// for none. Only a caret that covers a character needs it, to draw that
  /// character again.
  final String? suggested;
}

/// Shows a [hint] while the field is empty. Use it in a [RawTextFieldBuilder]
/// in place of [RawTextFieldDetails.editableText].
///
/// It has the style of the text and at most as many lines. A screen reader
/// doesn't read it: give the same text to [RawTextField.hintText].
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
  /// The text of [field], with [hint] while it is empty.
  const RawTextFieldHint({
    super.key,
    required this.field,
    required this.hint,
    this.fadeDuration = const Duration(milliseconds: 20),
  });

  /// The field, from the builder.
  final RawTextFieldDetails field;

  /// Shown while the field is empty, often a [Text].
  final Widget hint;

  /// How long the hint takes to fade in and out.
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
    // An empty hint takes no room: its line is not shared like one with words,
    // and made the field higher.
    final hintHeight = hintSize.width == 0 ? 0.0 : hintSize.height;
    final hintBaseline = hintSize.width == 0
        ? 0.0
        : baselineOf(_hint, hintConstraints) ?? hintSize.height;
    final baseline = textBaseline > hintBaseline ? textBaseline : hintBaseline;
    final textTop = baseline - textBaseline;
    final hintTop = baseline - hintBaseline;
    final height = _expands && constraints.hasBoundedHeight
        ? constraints.maxHeight
        : constraints.constrainHeight(
            textTop + textSize.height > hintTop + hintHeight
                ? textTop + textSize.height
                : hintTop + hintHeight,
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
    final hint = _hintIsEmpty ? 0.0 : _hint.getMinIntrinsicHeight(width);
    return text > hint ? text : hint;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final text = _text.getMaxIntrinsicHeight(width);
    final hint = _hintIsEmpty ? 0.0 : _hint.getMaxIntrinsicHeight(width);
    return text > hint ? text : hint;
  }

  bool get _hintIsEmpty => _hint.getMaxIntrinsicWidth(double.infinity) == 0;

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

// [EditableText] keeps the caret's width and a pixel free at its right edge.
// Left to right that is past the end of a full line. Right to left it is where
// the words begin: they stood that far in from a hint and a label, and the caret
// of an empty field stood in the hint's first letter. The editable is [room]
// wider than the box then, so that its words begin at the box's edge, and the
// caret before the first of them stands past it.
class _CaretPastEdge extends SingleChildRenderObjectWidget {
  const _CaretPastEdge({required this.room, required super.child});

  final double room;

  @override
  _RenderCaretPastEdge createRenderObject(BuildContext context) =>
      _RenderCaretPastEdge(room);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCaretPastEdge renderObject,
  ) => renderObject.room = room;
}

class _RenderCaretPastEdge extends RenderProxyBox implements RawPaintsNothing {
  _RenderCaretPastEdge(this._room);

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  BoxConstraints _wider(BoxConstraints constraints) => constraints.copyWith(
    minWidth: constraints.minWidth + _room,
    maxWidth: constraints.maxWidth + _room,
  );

  Size _narrower(Size editable) =>
      Size(math.max(0, editable.width - _room), editable.height);

  @override
  void performLayout() {
    child!.layout(_wider(constraints), parentUsesSize: true);
    size = constraints.constrain(_narrower(child!.size));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _narrower(child!.getDryLayout(_wider(constraints))),
  );

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child!.getDryBaseline(_wider(constraints), baseline);

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, super.computeMinIntrinsicWidth(height) - _room);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, super.computeMaxIntrinsicWidth(height) - _room);

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width + _room);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width + _room);
}

/// Lays out a [RawTextField] round [RawTextFieldDetails.editableText]: its
/// border, hint, icons, counter and error.
///
/// {@category Forms & fields}
typedef RawTextFieldBuilder = Widget Function(
  BuildContext context,
  RawTextFieldDetails field,
);

/// Builds a button that accepts a [RawTextField.suggestion] by calling `take`.
///
/// {@category Forms & fields}
typedef RawSuggestionButtonBuilder = Widget Function(
  BuildContext context,
  VoidCallback take,
);

/// A text field that works like Material's `TextField` and leaves the drawing
/// to you: the border and everything round the text in [builder].
///
/// It behaves as on the platform of [RawPlatformScope]. Only the keyboard
/// shortcuts, the spell check and iOS's own menu follow the device.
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
/// ## Suggested text
///
/// With a [suggestion], the field shows how the text could go on. Tab accepts
/// all of it, Ctrl (Option on a Mac) with the arrow key accepts one word, and
/// Escape hides it.
///
/// ```dart
/// RawTextField(
///   controller: controller,
///   maxLines: null,
///   suggestion: guess, // 'See you on Monday' for a text of 'See you'
///   suggestionButtonBuilder: (context, take) =>
///       GestureDetector(onTap: take, child: const Text('Use')),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawTextField extends StatefulWidget {
  /// A text field that [builder] lays out.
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
    this.suggestion,
    this.suggestionStyle,
    this.suggestionButtonBuilder,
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

  /// Builds the field round its text; null shows only the text.
  final RawTextFieldBuilder? builder;

  /// The group of the field's [TapRegion]. A tap in another region of the same
  /// group isn't a tap outside.
  final Object groupId;

  /// The controller, which you dispose; null creates one.
  final TextEditingController? controller;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Undoes and redoes changes from outside the field; null when you don't need
  /// that.
  final UndoHistoryController? undoController;

  /// Holds the field's states, for you to listen to. You dispose the one you
  /// give; null creates one.
  final WidgetStatesController? statesController;

  /// The hint for an empty field, which a screen reader and autofill read. It
  /// isn't drawn: do that in [builder], such as with a [RawTextFieldHint].
  final String? hintText;

  /// What is wrong with the text; null for no error.
  ///
  /// It sets [WidgetState.error], and [builder] has to draw it. A screen reader
  /// hears only that the text is invalid, unless a `RawInputDecorator` round
  /// the field has the error too.
  final String? errorText;

  /// Whether the text is wrong, when there is no [errorText].
  final bool isError;

  /// The type of keyboard; null uses text for one line and multiline for more.
  final TextInputType keyboardType;

  /// The keyboard's action button; null uses Done, or a new line with a
  /// multiline keyboard.
  final TextInputAction? textInputAction;

  /// Which letters the keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// The style of the text, merged over the [DefaultTextStyle]. A
  /// [WidgetStateTextStyle] can differ by state.
  final TextStyle? style;

  /// The strut style of the text.
  final StrutStyle? strutStyle;

  /// How the text is aligned.
  final TextAlign textAlign;

  /// The text direction; null uses the [Directionality].
  final TextDirection? textDirection;

  /// Whether the text can be selected and copied but not changed.
  final bool readOnly;

  /// Whether the caret shows; null shows it while the text can be changed.
  final bool? showCursor;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The character shown for each hidden one.
  final String obscuringCharacter;

  /// Whether the text is hidden, as a password.
  final bool obscureText;

  /// Whether the platform corrects words; null uses its default.
  final bool? autocorrect;

  /// Whether the keyboard turns two hyphens into a dash. Null does, except with
  /// [obscureText].
  final SmartDashesType smartDashesType;

  /// Whether the keyboard makes quotes curly. Null does, except with
  /// [obscureText].
  final SmartQuotesType smartQuotesType;

  /// Whether the keyboard suggests words.
  final bool enableSuggestions;

  /// The most lines shown; longer text scrolls. Null has no limit.
  final int? maxLines;

  /// The fewest lines shown. Null uses [maxLines], so that the field doesn't
  /// grow.
  final int? minLines;

  /// Whether the field fills the height it is given. [maxLines] and [minLines]
  /// must then be null.
  final bool expands;

  /// The most characters; null for no limit. [RawTextField.noMaxLength] counts
  /// them without a limit.
  ///
  /// Where [maxLengthEnforcement] lets the text get longer, the field has an
  /// error.
  final int? maxLength;

  /// How [maxLength] stops the text; null does as the platform does.
  final MaxLengthEnforcement? maxLengthEnforcement;

  /// Called with the text when the user changes it.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the text, before [onSubmitted]. Null also
  /// moves the focus: to the next field for Next, and out of the field for
  /// Done.
  final VoidCallback? onEditingComplete;

  /// Called with the text when the user submits it.
  final ValueChanged<String>? onSubmitted;

  /// Called with a private command of an Android keyboard.
  final AppPrivateCommandCallback? onAppPrivateCommand;

  /// Change what is typed, before [maxLength] does.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it ignores the pointer; null does while it is disabled.
  final bool? ignorePointers;

  /// The width of the caret.
  final double cursorWidth;

  /// The height of the caret; null uses the line's.
  final double? cursorHeight;

  /// The radius of the caret's corners; null is 2 on iOS and macOS and square
  /// elsewhere.
  final Radius? cursorRadius;

  /// Whether the caret fades when it blinks; null does on iOS, except in a
  /// browser: the fade draws the page 60 times a second there while the field
  /// has the focus.
  final bool? cursorOpacityAnimates;

  /// Moves the caret; null is two device pixels to the left on iOS and macOS, at
  /// most one logical pixel, and nothing elsewhere.
  final Offset? cursorOffset;

  /// The colour of the caret; null uses [DefaultSelectionStyle.cursorColor], or
  /// the text's colour.
  final Color? cursorColor;

  /// The colour of the caret when there is an error; null uses [cursorColor].
  final Color? cursorErrorColor;

  /// The colour behind selected text; null uses
  /// [DefaultSelectionStyle.selectionColor], or the caret's colour at 40%
  /// opacity.
  final Color? selectionColor;

  /// How high the selection is drawn.
  final ui.BoxHeightStyle? selectionHeightStyle;

  /// How wide the selection is drawn.
  final ui.BoxWidthStyle? selectionWidthStyle;

  /// The brightness of the keyboard on iOS; null uses the platform's.
  final Brightness? keyboardAppearance;

  /// The space kept round the field when it scrolls into view.
  final EdgeInsets scrollPadding;

  /// When a drag starts.
  final DragStartBehavior dragStartBehavior;

  /// Whether the text can be selected. Null allows it, unless the field is both
  /// [readOnly] and [obscureText].
  final bool enableInteractiveSelection;

  /// Whether all the text is selected when the field gets the focus; null does
  /// as the platform does.
  final bool? selectAllOnFocus;

  /// Draws the selection handles; null uses
  /// [RawTextSelectionControls.platform].
  final TextSelectionControls? selectionControls;

  /// Called for the first of several quick taps; see [onTapAlwaysCalled]. For a
  /// [readOnly] field also when a screen reader taps it.
  final GestureTapCallback? onTap;

  /// Whether [onTap] is called for every tap, also the second one of a double
  /// tap.
  final bool onTapAlwaysCalled;

  /// Called when a tap starts outside the field while it has the focus. Null
  /// takes the focus away, except after a touch in an Android or iOS app.
  final TapRegionCallback? onTapOutside;

  /// Called when a tap ends outside the field while it has the focus.
  final TapRegionUpCallback? onTapUpOutside;

  /// The mouse cursor; a [WidgetStateMouseCursor] can differ by state. Null
  /// uses the text cursor.
  final MouseCursor? mouseCursor;

  /// Scrolls the text. You dispose the one you give; null creates one.
  final ScrollController? scrollController;

  /// How the text scrolls.
  final ScrollPhysics? scrollPhysics;

  /// What the platform may fill in, such as [AutofillHints.email]; null turns
  /// autofill off.
  final Iterable<String>? autofillHints;

  /// Lets the keyboard insert images and stickers; null doesn't.
  final ContentInsertionConfiguration? contentInsertionConfiguration;

  /// How the text is clipped at the edges of the field.
  final Clip clipBehavior;

  /// The restoration ID, for the scroll position and, without a [controller],
  /// the text. Null restores nothing.
  final String? restorationId;

  /// Whether the user can write into it with a stylus.
  final bool stylusHandwritingEnabled;

  /// Whether the keyboard may learn from the text (Android only).
  final bool enableIMEPersonalizedLearning;

  /// Whether iOS may show predictions in the text. Not used with a
  /// [suggestion].
  final bool? enableInlinePrediction;

  /// Builds the menu for selected text; null shows none.
  ///
  /// The Menu key, or Shift with F10, opens it at the caret, except on macOS
  /// and iOS. The arrow keys then highlight the `RawButton`s in it, and Enter
  /// presses one. The focus stays in the field.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Whether it can take the focus.
  final bool canRequestFocus;

  /// Checks the spelling; null doesn't. What it leaves null is filled in by
  /// [RawTextField.inferSpellCheckConfiguration].
  final SpellCheckConfiguration? spellCheckConfiguration;

  /// The magnifier shown during a drag; null uses
  /// [RawTextField.defaultMagnifierConfiguration].
  final TextMagnifierConfiguration? magnifierConfiguration;

  /// The languages the keyboard offers first.
  final List<Locale>? hintLocales;

  /// A longer text that the user can accept, which must start with the typed
  /// text. The field shows only what is new in it, and nothing when it starts
  /// differently.
  ///
  /// Not used in a read-only or hidden text.
  final String? suggestion;

  /// The style of the suggested text, merged over the text's style at half
  /// opacity.
  final TextStyle? suggestionStyle;

  /// Builds a button after the suggested text that accepts it; null for none.
  /// Make it no taller than a line. A screen reader gets an action instead.
  final RawSuggestionButtonBuilder? suggestionButtonBuilder;

  /// A [maxLength] that counts the characters without a limit.
  static const int noMaxLength = -1;

  /// Whether the text can be selected ([enableInteractiveSelection]).
  bool get selectionEnabled => enableInteractiveSelection;

  /// The default menu for selected text: iOS's own where it is available (iOS
  /// 16 and later), elsewhere a [RawTextSelectionMenu].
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

  /// The default magnifier: a [RawTextMagnifier] on Android and iOS, and none
  /// elsewhere.
  static const TextMagnifierConfiguration defaultMagnifierConfiguration =
      _AdaptiveMagnifierConfiguration();

  /// Fills in what [configuration] leaves null: a red line under misspelled
  /// words, as on the device, and a menu with corrections. Null stays off.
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

  /// The style of a misspelled word on Android, Windows, Linux and Fuchsia: a
  /// wavy red line.
  static const TextStyle materialMisspelledTextStyle = TextStyle(
    decoration: TextDecoration.underline,
    decorationColor: Color(0xFFF44336),
    decorationStyle: TextDecorationStyle.wavy,
  );

  /// The style of a misspelled word on iOS and macOS: a dotted red line.
  static const TextStyle cupertinoMisspelledTextStyle = TextStyle(
    decoration: TextDecoration.underline,
    decorationColor: Color(0xFFFF3B30),
    decorationStyle: TextDecorationStyle.dotted,
  );

  /// The colour behind a selected misspelled word on iOS and macOS.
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
      )
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'suggestionStyle',
          suggestionStyle,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<RawSuggestionButtonBuilder>.has(
          'suggestionButtonBuilder',
          suggestionButtonBuilder,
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
       super(
         delegate: state,
         platform: () => state._platform,
         isMenuShown: () => state._menuKeys.isShown,
       );

  final _RawTextFieldState _state;

  @override
  bool get onUserTapAlwaysCalled => _state.widget.onTapAlwaysCalled;

  @override
  void onUserTap() {
    _state.widget.onTap?.call();
  }
}

// The caret's shift on iOS and macOS: two physical pixels to the left, as
// Material's iOSHorizontalOffset. Where a pixel is as large as a logical one,
// those two would put it on the last letter.
Offset _appleCursorOffset(BuildContext context) =>
    Offset(-2 / math.max(2, MediaQuery.devicePixelRatioOf(context)), 0);

// The caret's colour while the field has no focus, as Material's
// (CupertinoColors.inactiveGray).
const Color _backgroundCursorColor = Color(0xFF999999);

class _RawTextFieldState extends State<RawTextField>
    with RestorationMixin
    implements
        TextSelectionGestureDetectorBuilderDelegate,
        AutofillClient,
        MentionsField {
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

  // The mentions round the field, if any: their list has the keys while it is
  // open, and they paint their pieces of the text.
  MentionsScope? _mentions;

  @override
  TextEditingController get controller => _effectiveController;

  @override
  FocusNode get focusNode => _effectiveFocusNode;

  @override
  EditableTextState? get editableText => _editableText;

  @override
  bool get isEditable => _isEnabled && !widget.readOnly;

  void _syncMentions(MentionsScope? scope) {
    if (!identical(scope?.host, _mentions?.host)) _mentions?.host.detach(this);
    _mentions = scope;
    if (scope != null && (widget.controller != null || !restorePending)) {
      scope.host.attach(this);
    }
  }

  // Draws the suggested words after the text; made with the first suggestion.
  SuggestingController? _suggesting;

  // The text Escape hid the suggestion for.
  String? _hiddenFor;

  // The suggestion a screen reader has heard, and the wait before one is said.
  String? _heard;
  Timer? _sayLater;

  // What the text is edited with: the controller, or the one that draws the
  // suggested words after its text.
  TextEditingController get _editedWith {
    final controller = _effectiveController;
    final suggesting = _suggesting;
    if (suggesting == null && widget.suggestion == null) return controller;
    if (suggesting != null && identical(suggesting.inner, controller)) {
      return suggesting;
    }
    suggesting?.dispose();
    return _suggesting = SuggestingController(controller, _afterText);
  }

  // What the suggestion adds to the text; null while it shows nothing.
  String? get _suggested {
    final suggestion = widget.suggestion;
    if (suggestion == null ||
        !isEditable ||
        (_mentions?.host.isOpen ?? false) ||
        widget.obscureText ||
        !_effectiveFocusNode.hasFocus ||
        _isFull) {
      return null;
    }
    final value = _effectiveController.value;
    final text = value.text;
    if (!value.selection.isCollapsed ||
        value.selection.extentOffset != text.length ||
        text == _hiddenFor ||
        suggestion.length <= text.length ||
        !suggestion.startsWith(text)) {
      return null;
    }
    // A phone's keyboard composes every word; on a computer the keys belong to
    // the input method until it is done.
    final composing =
        value.isComposingRangeValid && !value.composing.isCollapsed;
    return composing && !_isTouch(_platform)
        ? null
        : suggestion.substring(text.length);
  }

  // Whether [RawTextField.maxLength] lets nothing more in.
  bool get _isFull {
    final max = widget.maxLength;
    return max != null &&
        max > 0 &&
        _effectiveMaxLengthEnforcement != MaxLengthEnforcement.none &&
        _currentLength >= max;
  }

  static bool _isTouch(TargetPlatform platform) => switch (platform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => true,
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => false,
  };

  // Puts the first [length] characters of the suggested words into the text,
  // as typing them would. False if the field's formatters let none in.
  bool _takeSuggestion([int? length]) {
    final words = _suggested;
    if (words == null) return false;
    final before = _effectiveController.text;
    final text = before + words.substring(0, length ?? words.length);
    _editableText?.userUpdateTextEditingValue(
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
      SelectionChangedCause.keyboard,
    );
    return _effectiveController.text != before;
  }

  // A mentions list's keys, then those that take a suggestion.
  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final taken = _mentions?.host.onKeyEvent(event);
    if (taken == KeyEventResult.handled) return KeyEventResult.handled;
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final words = _suggested;
    if (words == null) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    final plain =
        !keyboard.isShiftPressed &&
        !keyboard.isMetaPressed &&
        !keyboard.isControlPressed &&
        !keyboard.isAltPressed;
    final byWord =
        !keyboard.isShiftPressed &&
        !keyboard.isMetaPressed &&
        keyboard.isAltPressed == apple &&
        keyboard.isControlPressed != apple;
    final rtl =
        (widget.textDirection ?? Directionality.of(context)) ==
        TextDirection.rtl;
    final onwards = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.tab && plain) {
      if (!_takeSuggestion()) return KeyEventResult.ignored;
    } else if (key == LogicalKeyboardKey.escape &&
        plain &&
        event is KeyDownEvent) {
      setState(() => _hiddenFor = _effectiveController.text);
    } else if (key == onwards && byWord) {
      // Where the same keys would put the caret, were the words typed.
      final at = _effectiveController.text.length;
      final end = _editableText
          ?.renderEditable
          .wordBoundaries
          .moveByWordBoundary
          .getTrailingTextBoundaryAt(at);
      final length = end == null ? null : (end - at).clamp(1, words.length);
      if (!_takeSuggestion(length)) return KeyEventResult.ignored;
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  late final FieldMenuKeys _menuKeys = FieldMenuKeys(
    isEmpty: () => _editableText?.contextMenuButtonItems.isEmpty ?? true,
    close: () => _editableText?.hideToolbar(false),
  );

  // Control Y does again what was undone on Windows and Linux. Flutter has only
  // Control Shift Z for it there. A browser does both by itself.
  static const SingleActivator _redo = SingleActivator(
    LogicalKeyboardKey.keyY,
    control: true,
  );

  bool _redoes(KeyEvent event) =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux) &&
      _redo.accepts(event, HardwareKeyboard.instance);

  // The Menu key, or Shift with F10, opens the menu, whose keys come before the
  // field's own. Apple's systems have no such key.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (_menuKeys.isOpen) return _menuKeys.onKeyEvent(event);
    if (_redoes(event)) {
      Actions.maybeInvoke(
        FocusManager.instance.primaryFocus?.context ?? context,
        const RedoTextIntent(SelectionChangedCause.keyboard),
      );
      return KeyEventResult.handled;
    }
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    return !apple && opensContextMenu(event) && _openMenu()
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  // Whether it opened. In a browser that shows its own menu it leaves the key
  // to it.
  bool _openMenu() {
    final editable = _editableText;
    if (editable == null ||
        !selectionEnabled ||
        widget.contextMenuBuilder == null ||
        !_effectiveController.selection.isValid ||
        RawBrowserMenu.isShown) {
      return false;
    }
    final render = editable.renderEditable;
    editable.hideToolbar(false);
    // On a computer the menu opens where the right click was, so it hears of
    // one under the caret, or under the selected text.
    if (!_isTouch(_platform) || render.lastSecondaryTapDownPosition != null) {
      render.handleSecondaryTapDown(
        TapDownDetails(globalPosition: _menuPoint(render)),
      );
    }
    editable.toggleToolbar(false);
    _menuKeys.opened();
    return true;
  }

  Offset _menuPoint(RenderEditable render) {
    final ends = render.getEndpointsForSelection(
      _effectiveController.selection,
    );
    final (first, last) = (ends.first.point, ends.last.point);
    final point = Offset(first.dy == last.dy ? first.dx : last.dx, last.dy);
    return render.localToGlobal(
      Offset(
        clampDouble(point.dx, 0, render.size.width),
        clampDouble(point.dy, 0, render.size.height),
      ),
    );
  }

  // Says a suggestion once, when the typing has rested on it.
  void _sayWhenResting() {
    _sayLater?.cancel();
    final suggestion = widget.suggestion;
    if (suggestion == null ||
        suggestion == _heard ||
        !SemanticsBinding.instance.semanticsEnabled) {
      return;
    }
    _sayLater = Timer(const Duration(milliseconds: 700), () {
      final words = _suggested;
      if (!mounted || words == null) return;
      setState(() => _heard = suggestion);
      rawAnnounce(
        context,
        RawWidgetsLocalizations.of(context).suggestionLabel(words.trim()),
      );
    });
  }

  // What stands after the text: the suggested words and, in a field of several
  // lines, their button, which wraps with them.
  List<InlineSpan> _afterText(TextStyle? style) {
    final words = _suggested;
    if (words == null) return const [];
    final color = style?.color;
    return [
      TextSpan(
        text: words,
        // No part of what the field holds.
        semanticsLabel: '',
        style: TextStyle(color: color?.withValues(alpha: color.a * 0.5))
            .merge(widget.suggestionStyle),
      ),
      if (widget.maxLines != 1)
        if (_suggestionButton(context) case final button?)
          UnreadWidgetSpan(child: button),
    ];
  }

  Widget? _suggestionButton(BuildContext context) {
    final builder = widget.suggestionButtonBuilder;
    if (builder == null || _suggested == null) return null;
    return ExcludeSemantics(
      child: ExcludeFocus(child: builder(context, _takeSuggestion)),
    );
  }

  // The button has made a one-line field's text narrower: the end of the text,
  // with the caret, comes back into view.
  void _showTextEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final editable = _editableText?.renderEditable;
    if (!mounted || editable == null || !editable.hasSize) return;
    final caret = editable.getLocalRectForCaret(
      TextPosition(offset: _effectiveController.text.length),
    );
    final past = math.max(0.0, caret.right - editable.size.width);
    final by = past > 0 ? past : math.min(0.0, caret.left);
    if (by != 0) editable.offset.jumpTo(editable.offset.pixels + by);
  });

  // The end of the drawn words in a one-line field's box.
  double? _wordsEnd() {
    final editable = _editableText?.renderEditable;
    if (editable == null || !editable.hasSize) return null;
    // Not the caret's place, which asks where the field is on the screen: it is
    // asked for as the page is laid out.
    final boxes = editable.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: editable.plainText.length),
    );
    if (boxes.isEmpty) return null;
    return editable.textDirection == TextDirection.rtl
        ? boxes.map((box) => box.left).reduce(math.min)
        : boxes.map((box) => box.right).reduce(math.max);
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
    _syncMentions(MentionsScope.maybeOf(context));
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
    if (widget.suggestion != oldWidget.suggestion) {
      _hiddenFor = null;
      _sayWhenResting();
    }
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
    _syncMentions(_mentions);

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
    _sayLater?.cancel();
    _suggesting?.dispose();
    _menuKeys.dispose();
    _mentions?.host.detach(this);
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
      // Flutter's field asks for the focus and opens the menu in one go. If the
      // focus went elsewhere in the same moment, nothing would close the menu.
      final focus = _effectiveFocusNode;
      if (!focus.hasFocus && focus.canRequestFocus) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (editableTextState.mounted && !focus.hasFocus) {
            editableTextState.hideToolbar();
          }
        });
        return const SizedBox.shrink();
      }
      final menu = FieldMenu(
        keys: _menuKeys,
        child: builder(context, editableTextState),
      );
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
    final editedWith = _editedWith;
    final suggesting = editedWith is SuggestingController;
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
        cursorOpacityAnimates ??= RawCaretFade.iOS;
        cursorRadius ??= const Radius.circular(2.0);
        cursorOffset ??= _appleCursorOffset(context);
        autocorrectionTextRectColor = selectionColor;
      case TargetPlatform.macOS:
        forcePressEnabled = false;
        paintCursorAboveText = true;
        cursorOpacityAnimates ??= false;
        cursorRadius ??= const Radius.circular(2.0);
        cursorOffset ??= _appleCursorOffset(context);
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

    Widget oneLine(Widget editable) => OneLineKeys(
      enabled: widget.maxLines == 1,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _onKey,
        child: editable,
      ),
    );

    // A mentions list's keys, and those that take a suggestion, come before
    // the field's own.
    Widget withKeys(Widget editable) => suggesting || _mentions != null
        ? Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: _onKeyEvent,
            child: Actions(
              actions: {
                DeleteToNextWordBoundaryIntent:
                    _StopAtTextEnd<DeleteToNextWordBoundaryIntent>(this),
                DeleteToLineBreakIntent:
                    _StopAtTextEnd<DeleteToLineBreakIntent>(this),
                ExtendSelectionToNextWordBoundaryIntent:
                    _StopAtTextEnd<ExtendSelectionToNextWordBoundaryIntent>(
                      this,
                    ),
                ExtendSelectionToNextWordBoundaryOrCaretLocationIntent:
                    _StopAtTextEnd<
                      ExtendSelectionToNextWordBoundaryOrCaretLocationIntent
                    >(this),
                ExtendSelectionToLineBreakIntent:
                    _StopAtTextEnd<ExtendSelectionToLineBreakIntent>(this),
                ExpandSelectionToLineBreakIntent:
                    _StopAtTextEnd<ExpandSelectionToLineBreakIntent>(this),
                // Flutter's field has one action for both, of their shared kind.
                ExtendSelectionVerticallyToAdjacentLineIntent:
                    _StopAtTextEnd<DirectionalCaretMovementIntent>(this),
                ExtendSelectionVerticallyToAdjacentPageIntent:
                    _StopAtTextEnd<DirectionalCaretMovementIntent>(this),
              },
              child: oneLine(editable),
            ),
          )
        : oneLine(editable);

    Widget child = RepaintBoundary(
      child: UnmanagedRestorationScope(
        bucket: bucket,
        // The handles, the menu and the lens are built in the overlay from
        // the field's context: they read the caret and selection colours
        // here.
        child: DefaultSelectionStyle.merge(
          cursorColor: baseCursorColor,
          selectionColor: selectionColor,
          child: withKeys(
            _CaretPastEdge(
              room:
                  (widget.textDirection ?? Directionality.of(context)) ==
                      TextDirection.rtl
                  ? widget.cursorWidth + 1
                  : 0,
              child: PageScrolls(
                hideMenu: () => _editableText?.hideToolbar(false),
                child: EditableText(
                  key: editableTextKey,
                  readOnly: widget.readOnly || !_isEnabled,
                  showCursor: widget.showCursor,
                  showSelectionHandles: _showSelectionHandles,
                  controller: editedWith,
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
                  onChanged: suggesting
                      ? (value) {
                          _sayWhenResting();
                          widget.onChanged?.call(value);
                        }
                      : widget.onChanged,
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
                  enableIMEPersonalizedLearning:
                      widget.enableIMEPersonalizedLearning,
                  enableInlinePrediction: suggesting
                      ? false
                      : widget.enableInlinePrediction,
                  contentInsertionConfiguration:
                      widget.contentInsertionConfiguration,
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
          ),
        ),
      ),
    );

    child = _mentions?.host.behind(this, child) ?? child;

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
        // Whether the list of a combobox or a tag input round it is open. Asked
        // from in here: a frame from the builder may say it already.
        expanded: _isEnabled ? ListOpen.unsaid(context) : null,
        // Said as the field's name while the field is empty, as a
        // TextField's hint is.
        label: controller.value.text.isEmpty ? widget.hintText : null,
        hint: switch (_suggested) {
          null => null,
          final words => RawWidgetsLocalizations.of(
            context,
          ).suggestionLabel(words.trim()),
        },
        customSemanticsActions: _suggested == null
            ? null
            : {
                CustomSemanticsAction(
                  label: RawWidgetsLocalizations.of(context).useSuggestionLabel,
                ): _takeSuggestion,
              },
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

    // In a one-line field the button keeps to the field, however long the
    // words are.
    Widget suggestionLine(Widget text) =>
        suggesting &&
            widget.maxLines == 1 &&
            widget.suggestionButtonBuilder != null
        ? SuggestionLine(
            wordsEnd: _wordsEnd,
            onNarrower: _showTextEnd,
            text: text,
            button: AnimatedBuilder(
              animation: _frameListenableOf(focusNode, controller),
              builder: (context, _) =>
                  _suggestionButton(context) ?? const SizedBox.shrink(),
            ),
          )
        : text;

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
              isEmpty: controller.value.text.isEmpty && _suggested == null,
              currentLength: _currentLength,
              maxLength: widget.maxLength,
              maxLines: widget.maxLines,
              expands: widget.expands,
              style: style,
              hintText: widget.hintText,
              errorText: widget.errorText,
              semanticCounterText: _semanticCounterText,
              obscureText: widget.obscureText,
              suggested: _suggested,
            ),
          ),
        ),
        child: suggestionLine(announced(child)),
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
          child: Listener(
            onPointerDown: (_) => _mentions?.host.pressed(),
            // A tap anywhere in what the builder lays out reaches the field,
            // as a tap on a TextField's decoration does.
            child: builder == null
                ? suggestionLine(announced(gestures))
                : gestures,
          ),
        ),
      ),
    );
  }
}

// Keeps a key that moves the caret or deletes on from it out of the suggested
// words: while they show, the caret is at the text's end already.
class _StopAtTextEnd<T extends DirectionalTextEditingIntent> extends Action<T> {
  _StopAtTextEnd(this.field);

  final _RawTextFieldState field;

  @override
  bool get isActionEnabled => callingAction?.isActionEnabled ?? false;

  @override
  Object? invoke(T intent) => intent.forward && field._suggested != null
      ? null
      : callingAction?.invoke(intent);
}

/// A [RawTextField] for a [RawForm], with a `validator`.
///
/// The parameters are those of [RawTextField], except that `onSubmitted` is
/// `onFieldSubmitted` here. The builder gets the form's error as
/// [RawTextFieldDetails.errorText].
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
  /// A text field that [validator] checks.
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
    String? suggestion,
    TextStyle? suggestionStyle,
    RawSuggestionButtonBuilder? suggestionButtonBuilder,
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
               suggestion: suggestion,
               suggestionStyle: suggestionStyle,
               suggestionButtonBuilder: suggestionButtonBuilder,
             ),
           );
         },
       );

  /// The controller, which you dispose; null creates one with the initial
  /// value.
  final TextEditingController? controller;

  /// Called with the text when the user changes it or the form resets it.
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
