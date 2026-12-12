/// Gloss's text field: a well pressed into the porcelain, the text on its
/// base, the label above it and help or an error under it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/entry_parts.dart';
import 'parts/field_frame.dart';
import 'parts/field_text.dart';
import 'parts/glaze_state.dart';
import 'parts/part_style.dart';
import 'text_selection.dart';
import 'theme.dart';

/// A field's label: [text] in the label style, 8 px above its field.
///
/// ```dart
/// const GlossFieldLabel('Servings')
/// ```
class GlossFieldLabel extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.fieldLabelStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  /// The label [text].
  const GlossFieldLabel(
    this.text, {
    this.style,
    super.key,
    this.enabled = true,
  });

  /// The text.
  final String text;

  /// Whether its field is on; off greys the text.
  final bool enabled;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).fieldLabelStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: GlossSpacing.small),
      child: Text(text, style: glossFieldLabelStyle(theme, enabled: enabled)),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// What stands under a field: its [errorText] in ruby (said as it appears), or
/// else its [helperText].
///
/// ```dart
/// const GlossFieldMessage(helperText: 'As it shows on the recipe')
/// ```
class GlossFieldMessage extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.fieldMessageStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  /// The [helperText] or the [errorText] under a field.
  const GlossFieldMessage({
    this.style,
    super.key,
    this.helperText,
    this.errorText,
    this.helper,
    this.error,
  });

  /// Help under the field.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong; it replaces [helperText].
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).fieldMessageStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final style = theme.textTheme.secondary;
    if (error != null || errorText != null) {
      return Padding(
        padding: const EdgeInsets.only(top: GlossSpacing.small),
        child: Semantics(
          liveRegion: true,
          child: glossContent(
            error ?? Text(errorText!),
            style: style.copyWith(color: c.danger),
          ),
        ),
      );
    }
    if (helper != null || helperText != null) {
      return Padding(
        padding: const EdgeInsets.only(top: GlossSpacing.small),
        child: glossContent(helper ?? Text(helperText!), style: style),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A Gloss text field: a well pressed into the page, rounded 12, the text
/// on its base. Focus catches the light on its inner bevel. The [errorText]
/// message appears in ruby below the well.
///
/// The caller owns a [controller] or [focusNode] it passes; without one the
/// field makes its own and disposes it.
///
/// ```dart
/// GlossTextField(labelText: 'Name', hintText: 'Your name', onChanged: (value) {})
/// ```
class GlossTextField extends StatefulWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A field, [labelText] above it.
  const GlossTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.prefixIcon,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.semanticLabel,
    this.style,
  });

  /// The text; the field makes its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above the field.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// A format or an example in the empty field; never the label.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// Help under the field.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong with the text, under the field in ruby.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// A glyph at the field's start (a search's lens).
  final Widget? prefixIcon;

  /// Something at the field's end: a unit, a key.
  final Widget? suffix;

  /// Whether the text is hidden (a password).
  final bool obscureText;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the text is capitalised as it is typed.
  final TextCapitalization textCapitalization;

  /// What autofill may put here.
  final Iterable<String>? autofillHints;

  /// Rules on what may be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether the field takes words.
  final bool enabled;

  /// Whether the text can be read and selected but not changed.
  final bool readOnly;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The most lines it grows to; 1 for one line, null for any.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// What a screen reader calls the field, when not its [labelText].
  final String? semanticLabel;

  /// This field's own style, over [GlossThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final GlossStyle? style;

  @override
  State<GlossTextField> createState() => _GlossTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _GlossTextFieldState extends State<GlossTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(GlossTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _focus.addListener(_changed);
    }
    if (old.controller != widget.controller && widget.controller != null) {
      _ownController?.dispose();
      _ownController = null;
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final focused = _focus.hasFocus;
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (widget.error != null ||
          widget.errorText != null ||
          RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(
          color:
              layered.foregroundColor ??
              (widget.enabled ? c.text : c.textDisabled),
        );
    final oneLine = widget.maxLines == 1;
    // The well every Gloss field is typed in: lit jade from inside when
    // focused, the ruby gel under its glaze while its error shows (as the
    // search, password and other fields take it).
    final face =
        glossEntryDecoration(
          theme,
          states,
          fill: layered.backgroundColor,
          edge: layered.sideColor,
          radius: glossCorner(theme, RawCorner.small),
        ).copyWith(
          // An app's corners for the well, else its own small step.
          shape: glossMould(layered, theme),
          side: layered.side,
          depth: layered.depth,
          shadows: layered.shadows,
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.small,
            Directionality.of(context),
          ),
        );
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      style: glossFieldBaseStyle(theme).merge(words),
      cursorColor: c.jadeText,
      cursorWidth: 2,
      cursorRadius: const Radius.circular(1),
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      selectionColor: c.jadeTop.withValues(alpha: 0.32),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: GlossTextSelectionMenu.editable,
      selectionControls: GlossTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: GlossTextMagnifier.configuration,
      builder: (context, details) {
        final entry = RawTextEntryBox(
          minHeight: glossConstraints(
            layered,
            minimum: Size(0, glossGrownHeight(context, theme.controlHeight)),
          ).minHeight,
          controller: _controller,
          maxLines: widget.maxLines,
          hint: widget.hint != null
              ? glossContent(
                  widget.hint!,
                  style: words.copyWith(color: c.textSecondary),
                )
              : widget.hintText == null
              ? null
              : Text(
                  widget.hintText!,
                  // A field of several lines wraps its hint as it wraps words.
                  maxLines: widget.maxLines == 1 ? 1 : null,
                  overflow: widget.maxLines == 1 ? TextOverflow.ellipsis : null,
                  style: words.copyWith(color: c.textSecondary),
                ),
          child: Semantics(
            label: widget.semanticLabel ?? widget.labelText,
            hint: widget.hintText,
            child: details.editableText,
          ),
        );
        final box = MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          child: GlossGlazePointerSurface(
            enabled: widget.enabled,
            decoration: face,
            child: Row(
              crossAxisAlignment: oneLine
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                if (widget.prefixIcon != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: GlossSpacing.medium,
                      top: oneLine ? 0 : GlossSpacing.medium,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 20,
                        color:
                            layered.iconColor ??
                            (widget.enabled ? c.textSecondary : c.textDisabled),
                      ),
                      child: widget.prefixIcon!,
                    ),
                  ),
                Expanded(
                  child: Padding(
                    // After a glyph the words start as close as in the
                    // search field's well.
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        EdgeInsetsDirectional.only(
                          start: widget.prefixIcon == null
                              ? GlossSpacing.regular
                              : GlossSpacing.small,
                          end: GlossSpacing.regular,
                        ),
                    child: oneLine
                        ? RawCapCenter(
                            capHeightFactor: glossCapHeightFactor,
                            child: entry,
                          )
                        : entry,
                  ),
                ),
                if (widget.suffix != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: GlossSpacing.medium,
                    ),
                    child: DefaultTextStyle(
                      style: glossAffixStyle(theme, enabled: widget.enabled),
                      // Its words stand on the value's line, as the value's
                      // capitals stand mid-well.
                      child: oneLine
                          ? RawCapCenter(
                              capHeightFactor: glossCapHeightFactor,
                              child: widget.suffix!,
                            )
                          : widget.suffix!,
                    ),
                  ),
              ],
            ),
          ),
        );
        return GlossFieldFrame(
          label: widget.label,
          helper: widget.helper,
          error: widget.error,
          labelText: widget.labelText,
          helperText: widget.helperText,
          errorText: widget.errorText,
          enabled: widget.enabled,
          child: ConstrainedBox(
            constraints: glossConstraints(layered),
            child: box,
          ),
        );
      },
    );
  }
}

/// A [GlossTextField] in a [Form] (a [GlossForm]), as Material's
/// `TextFormField` is: its [validator] runs when the form validates (or as
/// [autovalidateMode] says) and what it returns stands under the well as the
/// field's error, its well holding the ruby gel; [onSaved] hands the text over when the
/// form saves, and resetting the form brings [initialValue] back. Keep the
/// words in a [controller] or start them at [initialValue], not both.
///
/// With a controller, the field's initial value is the controller's text
/// when it was last built; reset() restores it, writing it back into the
/// controller, as Material's TextFormField does. To empty a form, call
/// reset() and then clear the controllers.
///
/// ```dart
/// GlossTextFormField(labelText: 'Title', validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the title' : null, onSaved: (v) => title = v!)
/// ```
class GlossTextFormField extends FormField<String> {
  /// A text field, [labelText] above it, that takes part in its [Form].
  GlossTextFormField({
    this.controller,
    String? initialValue,
    FocusNode? focusNode,
    Widget? label,
    Widget? hint,
    Widget? helper,
    Widget? error,
    String? labelText,
    String? hintText,
    String? helperText,
    Widget? prefixIcon,
    Widget? suffix,
    bool obscureText = false,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Iterable<String>? autofillHints,
    List<TextInputFormatter>? inputFormatters,
    bool readOnly = false,
    bool autofocus = false,
    int? maxLines = 1,
    int? minLines,
    this.onChanged,
    ValueChanged<String>? onFieldSubmitted,
    GlossStyle? style,
    super.onSaved,
    super.validator,
    super.forceErrorText,
    super.enabled,
    AutovalidateMode? autovalidateMode,
    super.key,
  }) : assert(
         initialValue == null || controller == null,
         'Start the words in the controller or at initialValue, not both.',
       ),
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (field) {
           final state = field as _GlossTextFormFieldState;
           return GlossTextField(
             controller: state._controller,
             focusNode: focusNode,
             label: label,
             hint: hint,
             helper: helper,
             error: error,
             labelText: labelText,
             hintText: hintText,
             helperText: helperText,
             errorText: field.errorText,
             prefixIcon: prefixIcon,
             suffix: suffix,
             obscureText: obscureText,
             keyboardType: keyboardType,
             textInputAction: textInputAction,
             textCapitalization: textCapitalization,
             autofillHints: autofillHints,
             inputFormatters: inputFormatters,
             enabled: field.widget.enabled,
             readOnly: readOnly,
             autofocus: autofocus,
             maxLines: maxLines,
             minLines: minLines,
             style: GlossStyle.layered([
               style,
               GlossTheme.of(field.context).textFormFieldStyle,
             ]),
             onChanged: (text) {
               field.didChange(text);
               onChanged?.call(text);
             },
             onSubmitted: onFieldSubmitted,
           );
         },
       );

  /// The text's controller, when the page keeps one; without it the field
  /// keeps its own, started at the initial value.
  final TextEditingController? controller;

  /// Called as the text changes, and with the initial words when the form
  /// resets.
  final ValueChanged<String>? onChanged;

  @override
  FormFieldState<String> createState() => _GlossTextFormFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      );
  }
}

class _GlossTextFormFieldState extends FormFieldState<String> {
  TextEditingController? _own;

  GlossTextFormField get _field => widget as GlossTextFormField;

  TextEditingController get _controller => _field.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    if (_field.controller == null) {
      _own = TextEditingController(text: widget.initialValue);
    }
    _controller.addListener(_fromController);
  }

  @override
  void didUpdateWidget(covariant GlossTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_field.controller == oldWidget.controller) return;
    (oldWidget.controller ?? _own)?.removeListener(_fromController);
    if (_field.controller == null) {
      _own = TextEditingController.fromValue(oldWidget.controller?.value);
    } else {
      _own?.dispose();
      _own = null;
      setValue(_field.controller!.text);
    }
    _controller.addListener(_fromController);
  }

  @override
  void dispose() {
    _controller.removeListener(_fromController);
    _own?.dispose();
    super.dispose();
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_controller.text != value) _controller.text = value ?? '';
  }

  @override
  void reset() {
    // The words go back first, so the controller's listener finds nothing
    // changed.
    _controller.text = widget.initialValue ?? '';
    super.reset();
    _field.onChanged?.call(_controller.text);
  }

  // Words set on the controller by the page count as the field's value.
  void _fromController() {
    if (_controller.text != value) didChange(_controller.text);
  }
}
