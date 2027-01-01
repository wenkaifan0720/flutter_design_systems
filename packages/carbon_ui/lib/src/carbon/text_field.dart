/// A text field, and the label and texts around any field.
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

/// A label above any control, with a help or error text under it, as a
/// [CarbonTextField] has them. A screen reader reads them with the control.
///
/// ```dart
/// CarbonField(labelText: 'Shelf', child: CarbonSelect(items: shelves, value: shelf, onChanged: setShelf))
/// ```
///
/// {@category Forms}
class CarbonField extends StatelessWidget {
  /// [child] with its label and texts.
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

  /// A text at the end of the label's line, such as "12/100". A screen reader
  /// doesn't read it.
  final Widget? counter;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText]. A screen reader reads
  /// [labelText], or the text in it when that is null.
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it. An empty one marks the control as wrong without a
  /// text.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// Whether an answer is needed: it shows an asterisk after the label. Your
  /// app checks the answer.
  final bool required;

  /// Whether the label and texts look enabled. Disable the control itself too.
  /// When false, no error shows.
  final bool enabled;

  /// The focus node of the control, so that pressing the label moves the focus
  /// there.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label and the control as one. Set it to
  /// false for a control with several elements, such as a date field.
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
                // The field says its words; an error without any is read
                // itself.
                child: ExcludeSemantics(
                  excluding: parts.errorText != null,
                  child: shownError,
                ),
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

/// A text field with a label above it and a help or error text under it.
///
/// In a `RawForm` give it a [validator]. For a longer text set [maxLines]; for
/// passwords, search and numbers there are fields of their own.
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
    this.suggestion,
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

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// How the text could go on, given whole, from its first letter. What it adds
  /// shows paler after the cursor; Tab takes it, Escape hides it, and on a
  /// phone there is a button. Null for none.
  final String? suggestion;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Something at the start, such as an icon.
  final Widget? leading;

  /// Something at the end: an icon, a short text or a [CarbonIconButton].
  final Widget? trailing;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a `RawForm`: it returns the error text, or null when
  /// all is well.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// When the [validator] runs by itself; null leaves it to the form.
  final AutovalidateMode? autovalidateMode;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// How text is capitalised while typing.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The most lines it grows to before it scrolls; null for no limit.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// The most characters it takes; the label's line then shows a count, such as
  /// "12/100". Null for no limit.
  final int? maxLength;

  /// Its style, over [CarbonThemeData.textFieldStyle]. `side` and `sideColor`
  /// are its border, `iconColor` and `iconSize` are for [leading] and
  /// [trailing]. A field with an error keeps its red border unless the style
  /// has one for [WidgetState.error].
  ///
  /// Also uses `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  @override
  State<CarbonTextField> createState() => _CarbonTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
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
    // The lines an empty field shows: a hint of more would run out of its box.
    final shown = widget.minLines ?? widget.maxLines ?? 1;
    final height = carbonGrownHeight(
      context,
      layered.minimumSize?.height ?? theme.fieldHeight,
    );
    // What stands beside the words is as high as one line of the field, so the field is
    // no higher with it; a key is a square of that height, whatever its size elsewhere.
    Widget beside(Widget child) => SizedBox(
      height: height,
      child: Center(
        widthFactor: 1,
        child: child is CarbonIconButton
            ? ConstrainedBox(
                constraints: BoxConstraints(maxWidth: height),
                child: child,
              )
            : child,
      ),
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
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.textPlaceholder),
      suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
      selectionColor: c.interactive.withValues(alpha: 0.26),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: CarbonTextSelectionMenu.editable,
      selectionControls: CarbonTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: CarbonTextMagnifier.configuration,
      builder: (context, field) {
        final editable = RawTextEntryBox(
          minHeight: height,
          controller: _controller,
          maxLines: widget.maxLines,
          // Suggested words stand where the hint would.
          hint: field.suggested != null
              ? null
              : widget.hint != null
              ? carbonText(
                  widget.hint!,
                  maxLines: shown,
                  overflow: TextOverflow.ellipsis,
                  style: words.copyWith(color: placeholder),
                )
              : widget.hintText == null
              ? null
              : Text(
                  widget.hintText!,
                  maxLines: shown,
                  overflow: TextOverflow.ellipsis,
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
                  // In a field of several lines, what stands beside them is on the
                  // first, as the send button of IBM's chat field is.
                  child: Row(
                    crossAxisAlignment: oneLine
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      if (widget.leading != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: CarbonSpacing.spacing04,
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
                            child: beside(widget.leading!),
                          ),
                        ),
                      Expanded(
                        child: Padding(
                          padding:
                              room ??
                              EdgeInsets.symmetric(
                                horizontal: widget.leading == null
                                    ? pad
                                    : CarbonSpacing.spacing03 + 4,
                              ),
                          child: RawCapCenter(
                            capHeightFactor:
                                theme.textTheme.textCapHeightFactor,
                            child: named,
                          ),
                        ),
                      ),
                      if (wrong)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: widget.trailing == null
                                ? pad
                                : CarbonSpacing.spacing03,
                          ),
                          child: beside(
                            CarbonIcon(
                              CarbonIcons.warningFilled,
                              size: 16,
                              color: c.supportError,
                            ),
                          ),
                        ),
                      if (widget.trailing != null)
                        Padding(
                          // Known by it, it stays what it is as the warning
                          // comes before it.
                          key: const ValueKey('trailing'),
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
                              child: beside(widget.trailing!),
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
              builder: (context, value, _) {
                final words = RawWidgetsLocalizations.of(context);
                final typed = value.text.characters.length;
                return Text(
                  '${words.formatDecimal(typed)}/${words.formatDecimal(most)}',
                );
              },
            ),
            null => null,
          },
          child: CarbonOwnFocus(child: box),
        );
      },
    );
  }
}

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small button with an arrow.
class _TakeKey extends StatelessWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: CarbonSpacing.spacing03,
          ),
          child: Container(
            // No taller than a line of the text.
            height: 18,
            width: touch ? 32 : null,
            padding: EdgeInsets.symmetric(
              horizontal: touch ? 0 : CarbonSpacing.spacing02,
            ),
            color: c.layerAccentAt(CarbonLayer.levelOf(context) + 1),
            child: Center(
              widthFactor: touch ? null : 1,
              child: touch
                  ? carbonGlyph(
                      context,
                      RawGlyph.forward,
                      size: 14,
                      color: c.iconPrimary,
                    )
                  : Text(
                      'Tab',
                      textScaler: TextScaler.noScaling,
                      style: theme.textTheme.label01.copyWith(
                        height: 1,
                        color: c.textSecondary,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
