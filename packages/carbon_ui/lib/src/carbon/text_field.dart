/// Carbon's text input (`TextInput`, `PasswordInput`, `TextArea`) and its
/// form item: the label over the field in `label-01`, 8 above it; help or
/// an error under it in `helper-text-01`, 4 below it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart' show CarbonIconButton;
import 'icons.dart';
import 'parts/words.dart';
import 'parts/field_box.dart'
    show CarbonOwnFocus, carbonFieldFocus, carbonFieldDecoration;
import 'layer.dart';
import 'parts/styled.dart';
import 'theme.dart';
import 'parts/field_text.dart';
import 'text_selection.dart';

/// Carbon's form item round any control, as [CarbonTextField] stands: the
/// label over it (`label-01` in `text-secondary`, 8 above), help under it
/// (`helper-text-01` in `text-helper`, 4 below) or what is wrong
/// (`helper-text-01` in `text-error`). Each control shows its own focus.
/// Built on ui_core's `RawInputDecorator`: one control takes the label as
/// its name and the error and help as its hint.
///
/// ```dart
/// CarbonField(labelText: 'Shelf', child: CarbonSelect(items: shelves, value: shelf, onChanged: setShelf))
/// ```
///
/// {@category Forms}
class CarbonField extends StatelessWidget {
  /// [child] with its label, help and error.
  const CarbonField({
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
    this.focusNode,
    this.mergeSemantics,
    this.counter,
  });

  /// The control.
  final Widget child;

  /// Words at the end of the label row, in the label's type: Carbon's
  /// character counter (`.cds--text-area__label-counter`, "12/100"). Drawn
  /// only; the control says its own length to a screen reader.
  final Widget? counter;

  /// What the control is: set over it in the small label type, and its
  /// name to a screen reader.
  final String? labelText;

  /// What the control is, drawn over it in place of [labelText] (a [Text]
  /// takes the label hand); a screen reader hears [labelText], else its
  /// words.
  final Widget? label;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it; an empty string marks it wrong without words.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Whether an answer is required: said to a screen reader, and marked.
  final bool required;

  /// Whether the control takes input: its label fades when not.
  final bool enabled;

  /// The control's focus node, so a tap on the label focuses it.
  final FocusNode? focusNode;

  /// Whether the control is one node that takes the label as its name.
  final bool? mergeSemantics;

  // What is wrong in words: [errorText], else [error]'s ('' when it says
  // none). None while it is off: Carbon drops the invalid state from a
  // control that is off (`useNormalizedInputProps`), its help showing.
  String? get _wrong => !enabled
      ? null
      : errorText ?? (error == null ? null : carbonTextOf(error) ?? '');

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: labelText ?? carbonTextOf(label),
    helperText: helperText ?? carbonTextOf(helper),
    errorText: _wrong == '' ? null : _wrong,
    isError: _wrong == '',
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    builder: (context, parts) {
      final theme = CarbonTheme.of(context);
      final c = theme.colors;
      final named = parts.labelText;
      final small = theme.textTheme.helperText01.copyWith(
        color: parts.enabled ? c.textHelper : c.textDisabled,
      );
      final shownError = enabled ? error ?? parts.error : null;
      final shownHelper = helper ?? parts.helper;
      final labelStyle = theme.textTheme.label01.copyWith(
        color: parts.enabled ? c.textSecondary : c.textDisabled,
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || named != null || counter != null)
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: CarbonSpacing.spacing03),
                child: Row(
                  // Carbon's label row: the name at the start, the counter
                  // at the end (`justify-content: space-between`).
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: label == null && named == null
                            ? const SizedBox.shrink()
                            : carbonText(
                                label == null
                                    ? Text(parts.required ? '$named *' : named!)
                                    : parts.required
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [label!, const Text(' *')],
                                      )
                                    : label!,
                                style: labelStyle,
                              ),
                      ),
                    ),
                    if (counter != null) ...[
                      const SizedBox(width: CarbonSpacing.spacing03),
                      carbonText(counter!, maxLines: 1, style: labelStyle),
                    ],
                  ],
                ),
              ),
            ),
          parts.control,
          if (shownError != null)
            Padding(
              padding: const EdgeInsets.only(top: CarbonSpacing.spacing02),
              child: DefaultTextStyle(
                style: small.copyWith(color: c.textError),
                child: shownError,
              ),
            )
          else if (shownHelper != null && !parts.isError)
            Padding(
              padding: const EdgeInsets.only(top: CarbonSpacing.spacing02),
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

/// Carbon's text input: the layer's `field` with a `border-strong` foot,
/// Carbon's `lg` (48) on a phone and `md` (40) at a desk, words in
/// `body-compact-01` 16 in from each side, its [labelText] over it and a
/// [helperText] or an [errorText] under it. Focus draws Carbon's 2 px
/// `focus` border; an error draws it in `support-error` with Carbon's
/// `warning--filled` icon 16 from the end. An empty field's [hintText]
/// shows in `text-placeholder`; word it as an example ("e.g. The Salt
/// Orchard"). Read-only, the field is clear with a `border-subtle` foot. With a [validator] it checks itself in a
/// `RawForm`, as `TextFormField` does.
///
/// ```dart
/// CarbonTextField(labelText: 'Title', controller: title, onChanged: rename)
/// ```
///
/// {@category Forms}
class CarbonTextField extends StatefulWidget {
  /// A text field.
  const CarbonTextField({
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
    this.maxLength,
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

  /// A glyph or a short word at the field's end, 16 in; a
  /// [CarbonIconButton] stands flush at the end, as Carbon's password toggle.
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

  /// The most characters it takes (as [TextField.maxLength]): given, the
  /// field takes no more and Carbon's counter ("12/100") stands at the end
  /// of its label row; a screen reader hears the count from the field.
  final int? maxLength;

  /// Overrides, over [CarbonThemeData.textFieldStyle], for its state
  /// (disabled, focused, hovered, error): the plane inside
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
  final CarbonStyle? style;

  @override
  State<CarbonTextField> createState() => _CarbonTextFieldState();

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

class _CarbonTextFieldState extends State<CarbonTextField> {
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
      (_ownFocus ??= FocusNode(debugLabel: 'CarbonTextField'));

  @override
  void initState() {
    super.initState();
    _focusShown = RawFocusShown((shown) {
      if (mounted && shown != _shown) setState(() => _shown = shown);
    });
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(CarbonTextField old) {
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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    // Off, it shows no error (Carbon's).
    final wrong =
        widget.enabled &&
        (errorText != null ||
            widget.error != null ||
            RawInputDecorator.isErrorOf(context));
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (_focus.hasFocus) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
      if (wrong) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    // Carbon's text input reads `body-compact-01`, its text area `body-01`.
    final words =
        (widget.maxLines == 1
                ? theme.textTheme.bodyCompact01
                : theme.textTheme.body01)
            .merge(layered.textStyle)
            .copyWith(
              color:
                  layered.foregroundColor ??
                  (widget.enabled ? c.textPrimary : c.textDisabled),
            );
    final placeholder = widget.enabled ? c.textPlaceholder : c.textDisabled;
    final oneLine = widget.maxLines == 1;
    final height = carbonGrownHeight(
      context,
      layered.minimumSize?.height ?? theme.fieldHeight,
    );
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      style: carbonFieldBaseStyle(theme).merge(words),
      cursorColor: c.textPrimary,
      cursorWidth: 1,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      // Carbon's not-allowed sign over a field that is off
      // (`.cds--text-input:disabled`); the text cursor otherwise.
      mouseCursor: widget.enabled ? null : SystemMouseCursors.forbidden,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      selectionColor: c.interactive.withValues(alpha: 0.26),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: CarbonTextSelectionMenu.editable,
      selectionControls: CarbonTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: CarbonTextMagnifier.configuration,
      builder: (context, field) {
        final editable = RawTextEntryBox(
          minHeight: oneLine ? height : height - 2 * CarbonSpacing.spacing04,
          controller: _controller,
          maxLines: widget.maxLines,
          hint: widget.hint != null
              ? carbonText(
                  widget.hint!,
                  maxLines: oneLine ? 1 : widget.maxLines,
                  overflow: widget.maxLines == null
                      ? null
                      : TextOverflow.ellipsis,
                  style: words.copyWith(color: placeholder),
                )
              : widget.hintText == null
              ? null
              : Text(
                  widget.hintText!,
                  maxLines: oneLine ? 1 : widget.maxLines,
                  overflow: widget.maxLines == null
                      ? null
                      : TextOverflow.ellipsis,
                  style: words.copyWith(color: placeholder),
                ),
          child: field.editableText,
        );
        final named = Semantics(
          label: widget.semanticLabel ?? widget.labelText,
          hint: widget.hintText ?? carbonTextOf(widget.hint),
          child: editable,
        );
        const pad = 16.0;
        final room = layered.padding(Directionality.of(context));
        final box = MouseRegion(
          cursor:
              layered.mouseCursor ??
              (widget.enabled
                  ? SystemMouseCursors.text
                  : SystemMouseCursors.forbidden),
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: ConstrainedBox(
            constraints: carbonConstraints(layered, minHeight: height),
            child: carbonLayers(
              layered,
              states,
              carbonFieldFocus(
                context,
                states,
                CarbonFrame(
                  spring: carbonSpring(layered),
                  decoration: carbonFieldDecoration(
                    context,
                    layered,
                    states,
                    height: height,
                    readOnly: widget.readOnly,
                  ),
                  child: Row(
                    crossAxisAlignment: oneLine
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      if (widget.leading != null)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: CarbonSpacing.spacing04,
                            top: oneLine ? 0 : pad,
                          ),
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 16,
                              color:
                                  layered.iconColor ??
                                  (widget.enabled
                                      ? c.iconSecondary
                                      : c.iconDisabled),
                            ),
                            child: widget.leading!,
                          ),
                        ),
                      Expanded(
                        child: Padding(
                          padding:
                              room ??
                              // Carbon's text area: 11 over, 8 under.
                              EdgeInsetsDirectional.fromSTEB(
                                widget.leading == null
                                    ? pad
                                    : CarbonSpacing.spacing03 + 4,
                                oneLine ? 0 : 11,
                                widget.leading == null
                                    ? pad
                                    : CarbonSpacing.spacing03 + 4,
                                oneLine ? 0 : 8,
                              ),
                          child: oneLine
                              ? Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: named,
                                )
                              : named,
                        ),
                      ),
                      if (wrong)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: widget.trailing == null
                                ? pad
                                : CarbonSpacing.spacing03,
                            top: oneLine ? 0 : 11,
                          ),
                          child: CarbonIcon(
                            CarbonIcons.warningFilled,
                            size: 16,
                            color: c.supportError,
                          ),
                        ),
                      if (widget.trailing != null)
                        Padding(
                          // A key stands flush at the end (Carbon's password
                          // toggle); a glyph or a word 16 in.
                          padding: EdgeInsetsDirectional.only(
                            end: widget.trailing is CarbonIconButton ? 0 : pad,
                          ),
                          child: DefaultTextStyle(
                            style: theme.textTheme.helperText01,
                            child: IconTheme.merge(
                              data: IconThemeData(
                                size: layered.iconSize ?? 16,
                                color:
                                    layered.iconColor ??
                                    (widget.enabled
                                        ? c.iconPrimary
                                        : c.iconDisabled),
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
          ),
        );
        return CarbonField(
          labelText: widget.labelText,
          label: widget.label,
          helperText: widget.helperText,
          helper: widget.helper,
          errorText: errorText,
          error: widget.error,
          enabled: widget.enabled,
          focusNode: _focus,
          counter: switch (widget.maxLength) {
            final most? => ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) =>
                  Text('${value.text.characters.length}/$most'),
            ),
            null => null,
          },
          child: CarbonOwnFocus(child: box),
        );
      },
    );
  }
}
