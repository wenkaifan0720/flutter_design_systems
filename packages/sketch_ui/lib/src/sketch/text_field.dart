/// Sketch's fields: a box drawn round the text on paper pressed in, its
/// handwritten label over it, help or an error under it. A field with focus
/// draws its box in the accent, twice after a key; an error draws it in the
/// danger colour, twice.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'editing.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/field_box.dart' show SketchOwnFocus;
import 'pencil.dart';
import 'parts/styled.dart';
import 'theme.dart';

/// Any control with its handwritten label over it and its help or error
/// under it, as [SketchTextField] stands: a select, a switch, a row of
/// radios. When the control inside has the focus from a key, the field
/// scribbles the zigzag under its label: it follows the focus of whatever
/// stands in it, so a control that takes no focus node (a
/// [SketchSegmentedButton]) gets it too. Sketch's own fields, whose box is
/// drawn twice after a key, draw none. [focused] scribbles it as well,
/// whatever the focus. Built on ui_core's `RawInputDecorator`: one
/// control takes the label as its name and the error and help as its hint.
///
/// ```dart
/// SketchField(labelText: 'Shelf', child: SketchSelect(items: shelves, value: shelf, onChanged: setShelf))
/// ```
///
/// {@category Forms}
class SketchField extends StatelessWidget {
  /// [child] with its label, help and error.
  const SketchField({
    super.key,
    required this.child,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.required = false,
    this.enabled = true,
    this.focused = false,
    this.focusNode,
    this.mergeSemantics,
  });

  /// The control.
  final Widget child;

  /// What the control is: drawn in the hand over it, and its name to a
  /// screen reader.
  final String? labelText;

  /// What the control is, drawn over it in place of [labelText] (a [Text]
  /// takes the label hand); a screen reader hears [labelText], else its
  /// text.
  final Widget? label;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it; an empty string marks it wrong without text.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Whether an answer is required: said to a screen reader, and marked.
  final bool required;

  /// Whether the control takes input: its label fades when not.
  final bool enabled;

  /// Whether the scribble stands under the label whatever the focus; the
  /// field draws it by itself while the control inside has the focus from a
  /// key.
  final bool focused;

  /// The control's focus node, so a tap on the label focuses it.
  final FocusNode? focusNode;

  /// Whether the control is one node that takes the label as its name.
  final bool? mergeSemantics;

  // What is wrong in words: [errorText], else [error]'s ('' when it says
  // none).
  String? get _wrong =>
      errorText ?? (error == null ? null : sketchStringOf(error) ?? '');

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: labelText ?? sketchStringOf(label),
    helperText: helperText ?? sketchStringOf(helper),
    errorText: _wrong == '' ? null : _wrong,
    isError: _wrong == '',
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    builder: (context, parts) {
      final theme = SketchTheme.of(context);
      final c = theme.colors;
      final named = parts.labelText;
      final small = theme.textTheme.bodySmall;
      final shownError = error ?? parts.error;
      final shownHelper = helper ?? parts.helper;
      final line = (small.fontSize ?? 14) * (small.height ?? 1);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || named != null)
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: SketchSpacing.small),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _LabelScribble(
                    field: this,
                    focused: parts.focused,
                    forced: focused,
                    seed: sketchSeed(named),
                    child: sketchSlotText(
                      label == null
                          ? Text(parts.required ? '$named *' : named!)
                          : parts.required
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [label!, const Text(' *')],
                            )
                          : label!,
                      style: theme.textTheme.label.copyWith(
                        color: parts.enabled ? c.text : c.disabledText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          parts.control,
          if (shownError != null)
            Padding(
              padding: const EdgeInsets.only(top: SketchSpacing.small),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: line,
                    child: Center(
                      child: sketchGlyph(
                        context,
                        RawGlyph.error,
                        size: 16,
                        color: c.danger,
                      ),
                    ),
                  ),
                  const SizedBox(width: SketchSpacing.small),
                  Expanded(
                    child: DefaultTextStyle(
                      style: small.copyWith(color: c.danger),
                      child: shownError,
                    ),
                  ),
                ],
              ),
            )
          else if (shownHelper != null && !parts.isError)
            Padding(
              padding: const EdgeInsets.only(top: SketchSpacing.small),
              child: DefaultTextStyle(style: small, child: shownHelper),
            ),
        ],
      );
    },
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

// The zigzag under a field's label: [forced], or while the control in the
// field has the focus from a key ([focused] is the decorator's: anything in
// the field has the focus), unless the focus is in a control that shows it
// itself (a [SketchOwnFocus] between it and the field).
class _LabelScribble extends StatefulWidget {
  const _LabelScribble({
    required this.field,
    required this.focused,
    required this.forced,
    required this.seed,
    required this.child,
  });

  final SketchField field;
  final bool focused;
  final bool forced;
  final int seed;
  final Widget child;

  @override
  State<_LabelScribble> createState() => _LabelScribbleState();
}

class _LabelScribbleState extends State<_LabelScribble> {
  bool _shown = false;
  bool _hearing = false;
  late final RawFocusShown _watch = RawFocusShown((shown) {
    if (shown == _shown) return;
    if (_hearing) {
      _shown = shown;
    } else if (mounted) {
      setState(() => _shown = shown);
    }
  });

  // Tells the watch whether the field holds the focus; what it hears back
  // now is read by the build that follows.
  void _hear(bool focused) {
    _hearing = true;
    _watch.onFocusChange(focused);
    _hearing = false;
  }

  @override
  void initState() {
    super.initState();
    _hear(widget.focused);
  }

  @override
  void didUpdateWidget(_LabelScribble old) {
    super.didUpdateWidget(old);
    if (old.focused != widget.focused) _hear(widget.focused);
  }

  @override
  void dispose() {
    _watch.dispose();
    super.dispose();
  }

  // Whether the focus stands in a control that shows it itself, inside this
  // field.
  bool _ownFocus() {
    final focus = FocusManager.instance.primaryFocus?.context;
    if (focus == null || !focus.mounted) return false;
    var own = false;
    focus.visitAncestorElements((element) {
      if (identical(element.widget, widget.field)) return false;
      if (element.widget is SketchOwnFocus) {
        own = true;
        return false;
      }
      return true;
    });
    return own;
  }

  @override
  Widget build(BuildContext context) => SketchScribble(
    shown: widget.forced || (_shown && !_ownFocus()),
    seed: widget.seed,
    child: widget.child,
  );
}

/// A text field: a box drawn round the text on paper pressed in, as tall
/// as a finger's reach (48), its [labelText] over it in the hand and a
/// [helperText] or an [errorText] under it. With focus its box is drawn in
/// the accent, and twice after a key (a click or a tap: once, with the caret).
/// An error draws the box in the danger colour, twice. An empty field's
/// [hintText] reads lighter than text typed; word it as an
/// example ("e.g. The Salt Orchard"). With a [validator] it checks itself in a
/// `RawForm`, as `TextFormField` does.
///
/// ```dart
/// SketchTextField(labelText: 'Title', controller: title, onChanged: rename)
/// ```
///
/// {@category Forms}
class SketchTextField extends StatefulWidget {
  /// A text field.
  const SketchTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.autofillHints,
    this.inputFormatters,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.style,
  });

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// The field's focus node.
  final FocusNode? focusNode;

  /// The text over the field.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// The text in an empty field.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Help under the field.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under the field.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// The field's name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// A glyph at the field's start (a search field's).
  final Widget? leading;

  /// A glyph or a short word at the field's end.
  final Widget? trailing;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the reader submits.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a `RawForm`; the error it returns shows under the
  /// field.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form saves.
  final FormFieldSetter<String>? onSaved;

  /// When the [validator] runs by itself.
  final AutovalidateMode? autovalidateMode;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden (a password).
  final bool obscureText;

  /// What autofill may offer.
  final Iterable<String>? autofillHints;

  /// Rules for what may be entered.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the field is on.
  final bool enabled;

  /// Whether the text can be read and selected but not changed.
  final bool readOnly;

  /// Whether the field takes focus when it first appears.
  final bool autofocus;

  /// The most lines the field grows to; null for no limit.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// Overrides, over [SketchThemeData.textFieldStyle], for its state
  /// (disabled, focused, hovered, error): the paper inside
  /// ([RawStyle.backgroundColor]) and its overlay ([RawStyle.overlayColor]), the line
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius], or [RawStyle.corners], one step per corner),
  /// [RawStyle.shadows], the text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the glyphs at its ends ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the space round the text ([RawStyle.padding]),
  /// its size ([RawStyle.minimumSize] its height), its cursor, the spring
  /// its line moves on and the layers under and over it.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  State<SketchTextField> createState() => _SketchTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _SketchTextFieldState extends State<SketchTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  bool _shown = false;
  bool _hovered = false;
  // Made with the field, not at its first focus: it hears which input came
  // last from then on, the key that brings the focus too.
  late final RawFocusShown _focusShown;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'SketchTextField'));

  @override
  void initState() {
    super.initState();
    _focusShown = RawFocusShown((shown) {
      if (mounted && shown != _shown) setState(() => _shown = shown);
    });
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(SketchTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      _focus.addListener(_changed);
    }
  }

  void _changed() {
    _focusShown.onFocusChange(_focus.hasFocus);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _focusShown.dispose();
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    if (validator == null && widget.onSaved == null) {
      return _field(context, widget.errorText, widget.onChanged);
    }
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: _controller.text,
      validator: validator == null ? null : (_) => validator(_controller.text),
      onSaved: widget.onSaved == null
          ? null
          : (_) => widget.onSaved!(_controller.text),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.enabled,
      builder: (state) =>
          _field(context, widget.errorText ?? state.errorText, (value) {
            state.didChange(value);
            widget.onChanged?.call(value);
          }),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    // Its own error, or the field's round it (a form field's).
    final wrong =
        errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (_focus.hasFocus) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
      if (wrong) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(
          color:
              layered.foregroundColor ??
              (widget.enabled ? c.text : c.disabledText),
        );
    final oneLine = widget.maxLines == 1;
    final height = sketchGrownHeight(
      context,
      layered.minimumSize?.height ?? theme.fieldHeight,
    );
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      // What Material's field laid under Sketch's words, the words
      // winning.
      style: _materialBody.merge(words),
      cursorColor: c.accent,
      cursorWidth: 2,
      keyboardAppearance: c.brightness,
      contextMenuBuilder: SketchTextContextMenu.editable,
      selectionControls: SketchTextSelectionControls.of(defaultTargetPlatform),
      magnifierConfiguration: SketchTextMagnifier.configuration,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      builder: (context, field) {
        final editable = RawTextEntryBox(
          minHeight: oneLine ? height : height - 2 * SketchSpacing.medium,
          controller: _controller,
          maxLines: widget.maxLines,
          hint: widget.hint != null
              ? sketchSlotText(
                  widget.hint!,
                  maxLines: oneLine ? 1 : widget.maxLines,
                  overflow: widget.maxLines == null
                      ? null
                      : TextOverflow.ellipsis,
                  style: words.copyWith(color: c.disabledText),
                )
              : widget.hintText == null
              ? null
              : Text(
                  widget.hintText!,
                  maxLines: oneLine ? 1 : widget.maxLines,
                  overflow: widget.maxLines == null
                      ? null
                      : TextOverflow.ellipsis,
                  // Lighter than typed words: a placeholder.
                  style: words.copyWith(color: c.disabledText),
                ),
          child: field.editableText,
        );
        final named = Semantics(
          label: widget.semanticLabel ?? widget.labelText,
          hint: widget.hintText ?? sketchStringOf(widget.hint),
          child: editable,
        );
        const pad = 14.0;
        final room = layered.padding(Directionality.of(context));
        final box = MouseRegion(
          cursor:
              layered.mouseCursor ??
              (widget.enabled
                  ? SystemMouseCursors.text
                  : SystemMouseCursors.basic),
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: ConstrainedBox(
            constraints: sketchConstraints(layered, minHeight: height),
            child: sketchLayers(
              layered,
              states,
              SketchFrame(
                seed: sketchSeed(
                  widget.labelText ??
                      widget.semanticLabel ??
                      widget.hintText ??
                      sketchStringOf(widget.hint),
                ),
                spring: sketchSpring(layered),
                decoration: sketchDecoration(
                  theme,
                  layered,
                  SketchDecoration(
                    fill: widget.enabled ? c.sunk : c.disabledFill,
                    edge: !widget.enabled
                        ? c.disabledLine
                        : wrong
                        ? c.danger
                        : _focus.hasFocus
                        ? c.accent
                        : c.pencil,
                    stroke: theme.stroke,
                    // The second pass: an error, or the focus after a key; in
                    // error with the focus, the accent's pencil over the
                    // danger line.
                    emphasis: widget.enabled && (wrong || _shown) ? 1 : 0,
                    emphasisColor:
                        widget.enabled && wrong && (_focus.hasFocus || _shown)
                        ? c.accent
                        : null,
                    overlay:
                        layered.overlayColor?.resolve(states) ??
                        (widget.enabled && _hovered && !_focus.hasFocus
                            ? c.hoverOverlay
                            : null),
                    radii: theme.radiiFor(
                      const RawCorners.all(RawCorner.small),
                      Size(64, height),
                    ),
                  ),
                  corners: const RawCorners.all(RawCorner.small),
                  size: Size(64, height),
                ),
                child: Row(
                  crossAxisAlignment: oneLine
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    if (widget.leading != null)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: pad,
                          top: oneLine ? 0 : pad,
                        ),
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 20,
                            color:
                                layered.iconColor ??
                                (widget.enabled ? c.textMuted : c.disabledText),
                          ),
                          child: widget.leading!,
                        ),
                      ),
                    Expanded(
                      child: Padding(
                        padding:
                            room ??
                            EdgeInsets.symmetric(
                              horizontal: widget.leading == null
                                  ? pad
                                  : SketchSpacing.small + 2,
                              vertical: oneLine ? 0 : SketchSpacing.medium,
                            ),
                        child: oneLine
                            ? RawCapCenter(
                                capHeightFactor:
                                    theme.textTheme.textCapHeightFactor,
                                child: named,
                              )
                            : named,
                      ),
                    ),
                    if (widget.trailing != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: pad - 4),
                        child: DefaultTextStyle(
                          style: theme.textTheme.bodySmall,
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 20,
                              color: layered.iconColor ?? c.textMuted,
                            ),
                            child: widget.trailing!,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        return SketchField(
          labelText: widget.labelText,
          label: widget.label,
          helperText: widget.helperText,
          helper: widget.helper,
          errorText: errorText,
          error: widget.error,
          enabled: widget.enabled,
          focusNode: _focus,
          child: SketchOwnFocus(child: box),
        );
      },
    );
  }
}

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);
