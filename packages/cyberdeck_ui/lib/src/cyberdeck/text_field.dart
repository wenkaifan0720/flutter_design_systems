/// The text field of Cyberpunk, with its label and its message.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'error_cap.dart';
import 'field_inset.dart';
import 'field_label.dart';
import 'field_text.dart';
import 'label.dart';
import 'take_key.dart';
import 'text_selection.dart';
import 'theme.dart';

/// The label above a field.
///
/// ```dart
/// const CyberdeckFieldLabel(Text('Title'))
/// ```
class CyberdeckFieldLabel extends StatelessWidget {
  /// A label called [label].
  const CyberdeckFieldLabel(
    this.label, {
    super.key,
    this.enabled = true,
    this.isError = false,
  });

  /// The label. A [Text] is written in capitals.
  final Widget label;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the field has an error.
  final bool isError;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: CyberdeckSpacing.small),
    child: cyberdeckFieldLabelLine(
      context,
      label,
      enabled: enabled,
      isError: isError,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('label', label));
  }
}

/// The line under a field: an error, or else a help text.
///
/// ```dart
/// const CyberdeckFieldMessage(errorText: 'Give the book a title.')
/// ```
class CyberdeckFieldMessage extends StatelessWidget {
  /// A line with [errorText] or [helperText].
  const CyberdeckFieldMessage({
    super.key,
    this.helperText,
    this.errorText,
    this.helper,
    this.error,
  });

  /// The help text.
  final String? helperText;

  /// The error text; an empty one marks an error without a text.
  final String? errorText;

  /// A widget for help, in place of [helperText].
  final Widget? helper;

  /// A widget for an error, in place of [errorText].
  final Widget? error;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: error != null || (errorText != null && errorText!.isNotEmpty),
    child: cyberdeckMessageLine(
      context,
      helperText: helperText,
      errorText: errorText,
      helper: helper,
      error: error,
    ),
  );
}

/// What a [CyberdeckFieldMessage] draws, for a field that announces its error
/// itself.
Widget cyberdeckMessageLine(
  BuildContext context, {
  String? helperText,
  String? errorText,
  Widget? helper,
  Widget? error,
}) {
  final theme = CyberdeckTheme.of(context);
  final style = theme.textTheme.secondary;
  final wrong =
      error ??
      (errorText == null || errorText.isEmpty ? null : Text(errorText));
  if (wrong != null) {
    return Padding(
      padding: const EdgeInsets.only(top: CyberdeckSpacing.tight),
      child: cyberdeckText(
        context,
        wrong,
        style: style.copyWith(color: theme.colors.danger),
      ),
    );
  }
  if (errorText != null) return const SizedBox.shrink();
  final help = helper ?? (helperText == null ? null : Text(helperText));
  if (help != null) {
    return Padding(
      padding: const EdgeInsets.only(top: CyberdeckSpacing.tight),
      child: cyberdeckText(context, help, style: style),
    );
  }
  return const SizedBox.shrink();
}

/// A text field with a label, a help text and an error. With a [validator] it
/// checks its text in a `RawForm`.
///
/// ```dart
/// CyberdeckTextField(labelText: 'Title', controller: title, onChanged: rename)
/// ```
class CyberdeckTextField extends StatefulWidget {
  /// A text field.
  const CyberdeckTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.suggestion,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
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
    this.statesController,
  }) : assert(
         label == null || labelText == null,
         'Give a label or a labelText, not both.',
       ),
       assert(
         hint == null || hintText == null,
         'Give a hint or a hintText, not both.',
       ),
       assert(
         helper == null || helperText == null,
         'Give a helper or a helperText, not both.',
       ),
       assert(
         error == null || errorText == null,
         'Give an error or an errorText, not both.',
       );

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The whole text it suggests, starting with what was typed. Tab accepts it,
  /// and Escape hides it; on a phone there is a button. Null suggests nothing.
  final String? suggestion;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget that is shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// A widget under it for help, in place of [helperText].
  final Widget? helper;

  /// A widget under it for an error, in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// What is at the start, such as an icon.
  final Widget? leading;

  /// What is at the end, such as an icon or a unit.
  final Widget? trailing;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called on Enter.
  final ValueChanged<String>? onSubmitted;

  /// Called when somebody has finished typing.
  final VoidCallback? onEditingComplete;

  /// Returns an error for a text in a `RawForm`, or null if it is right.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the `RawForm` is saved.
  final FormFieldSetter<String>? onSaved;

  /// When the [validator] runs; null runs it only when the form is sent.
  final AutovalidateMode? autovalidateMode;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// When the keyboard writes capitals.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// What the system can fill in.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it can only be read and selected.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// How many lines it can grow to; null for no limit.
  final int? maxLines;

  /// How many lines it has at least.
  final int? minLines;

  /// Its style, over [CyberdeckThemeData.textFieldStyle]. `iconSize` is for
  /// [leading] and [trailing]. Also uses `overlayColor`, `iconSize`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  @override
  State<CyberdeckTextField> createState() => _CyberdeckTextFieldState();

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

class _CyberdeckTextFieldState extends State<CyberdeckTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  late final RawFocusShown _pipFocus;
  bool _hovered = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'CyberdeckTextField'));

  @override
  void initState() {
    super.initState();
    _pipFocus = RawFocusShown((_) => _changed());
    _focus.addListener(_focusChanged);
    if (_focus.hasFocus) _focusChanged();
    widget.statesController?.addListener(_changed);
  }

  @override
  void didUpdateWidget(CyberdeckTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_focusChanged);
      _focus.addListener(_focusChanged);
      _focusChanged();
    }
    if (old.statesController != widget.statesController) {
      old.statesController?.removeListener(_changed);
      widget.statesController?.addListener(_changed);
    }
  }

  void _focusChanged() => _pipFocus.onFocusChange(_focus.hasFocus);

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _pipFocus.dispose();
    widget.statesController?.removeListener(_changed);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    if (validator == null && widget.onSaved == null) {
      return _field(
        context,
        widget.errorText ?? (widget.error == null ? null : ''),
        widget.onChanged,
      );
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
      builder: (state) => _field(
        context,
        widget.errorText ??
            (widget.error == null ? null : '') ??
            state.errorText,
        (value) {
          state.didChange(value);
          widget.onChanged?.call(value);
        },
      ),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final forced = widget.statesController?.value ?? const <WidgetState>{};
    // Its own error, or that of a field round it.
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (widget.enabled &&
          (_focus.hasFocus || forced.contains(WidgetState.focused)))
        WidgetState.focused,
      if (widget.enabled && (_hovered || forced.contains(WidgetState.hovered)))
        WidgetState.hovered,
      if (wrong) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(
          color:
              layered.foregroundColor ??
              (widget.enabled ? c.text : c.textFaint),
        );
    final oneLine = widget.maxLines == 1;
    final height = cyberdeckGrownHeight(
      context,
      layered.minimumSize?.height ?? theme.controlHeight,
    );
    final dir = Directionality.of(context);
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    // The lines an empty field shows: a hint of more would run out of its box.
    final shown = widget.minLines ?? widget.maxLines ?? 1;
    final hint =
        widget.hint ??
        (widget.hintText == null ? null : Text(widget.hintText!));
    final errorWords = errorText == null || errorText.isNotEmpty
        ? errorText
        : cyberdeckSemanticLabelOf(widget.error);
    return RawErrorAnnouncer(
      errorText: errorWords,
      child: RawTextField(
        controller: _controller,
        focusNode: _focus,
        // The textbox itself says it is invalid.
        isError: wrong,
        style: cyberdeckFieldBaseStyle(theme).merge(words),
        suggestion: widget.suggestion,
        suggestionStyle: TextStyle(color: c.textFaint),
        suggestionButtonBuilder: (context, take) =>
            CyberdeckTakeKey(take: take),
        cursorColor: c.line,
        cursorWidth: 2,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        onChanged: onChanged,
        onSubmitted: widget.onSubmitted,
        onEditingComplete: widget.onEditingComplete,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        selectionColor: c.line.withValues(alpha: 0.32),
        keyboardAppearance: c.brightness,
        contextMenuBuilder: CyberdeckTextSelectionMenu.editable,
        selectionControls: CyberdeckTextSelectionControls.forPlatform(
          defaultTargetPlatform,
        ),
        magnifierConfiguration: CyberdeckTextMagnifier.configuration,
        builder: (context, field) {
          final Widget editable = cyberdeckSized(
            layered,
            RawTextEntryBox(
              minHeight: height,
              controller: _controller,
              maxLines: widget.maxLines,
              hint: hint == null
                  ? null
                  : DefaultTextStyle.merge(
                      maxLines: shown,
                      overflow: TextOverflow.ellipsis,
                      style: words.copyWith(color: c.textFaint),
                      child: hint,
                    ),
              child: field.editableText,
            ),
          );
          // The field is a node of its own wherever it stands, as every control is: a box round it that is a node (a
          // banner, an app bar, a group an app labels) keeps its words, and the field keeps its own name.
          final named = Semantics(
            container: true,
            label:
                widget.semanticLabel ??
                widget.labelText ??
                cyberdeckSemanticLabelOf(widget.label),
            hint:
                errorWords ??
                widget.hintText ??
                cyberdeckSemanticLabelOf(widget.hint),
            child: editable,
          );
          final inset = layered.padding(dir);
          final pad = cyberdeckFieldInset(theme);
          final base =
              layered.backgroundColor ?? (widget.enabled ? c.well : c.disabled);
          final fill = cyberdeckStateFill(
            layered,
            states,
            rest: base,
            stated: states.contains(WidgetState.hovered)
                ? cyberdeckOver(base, c.text, 0.05)
                : base,
          );
          final glyph = layered.iconSize ?? 20;
          const cap = cyberdeckErrorCapWidth;
          // What stands beside the words is as high as one line of the field, a
          // button with its target too, so the field is no higher with it. In a
          // field of several lines, what stands at its start is on the first and
          // what stands at its end on the last.
          Widget beside(Widget child) => SizedBox(
            height: height,
            child: Center(widthFactor: 1, child: child),
          );
          final fieldEdge = cyberdeckStateEdge(
            layered,
            (!widget.enabled
                ? c.background.withValues(alpha: 0)
                // The field being typed in takes the line's ink and a heavier
                // stroke, as a select's field and a number field's do.
                : (wrong
                      ? c.danger
                      : states.contains(WidgetState.focused)
                      ? c.line
                      : c.edge)),
          );
          final well = MouseRegion(
            cursor: widget.enabled
                ? SystemMouseCursors.text
                : SystemMouseCursors.basic,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: CyberdeckPips(
              shown:
                  widget.enabled &&
                  (_pipFocus.value || forced.contains(WidgetState.focused)),
              color: c.focus,
              border: border,
              isField: true,
              isError: wrong,
              spec: CyberdeckPipSpec.cut(defaultCut),
              child: CyberdeckSurface(
                style: layered,
                border: border,
                fill: fill,
                edge: fieldEdge,
                width: !widget.enabled
                    ? 0
                    : layered.side?.width ??
                          (wrong || states.contains(WidgetState.focused)
                              ? theme.stroke * 1.5
                              : theme.stroke),
                foreground: words.color!,
                duration: RawMotion.durationOf(
                  CyberdeckMotion.of(context, own: layered.motion).state,
                ),
                curve: RawMotion.curveOf(
                  CyberdeckMotion.of(context, own: layered.motion).state,
                ),
                builder: (context, fg) => CustomPaint(
                  foregroundPainter: !widget.enabled
                      ? CyberdeckDashedBevelPainter(
                          border: border,
                          color: cyberdeckStateEdge(
                            layered,
                            wrong ? c.danger : c.textFaint,
                          ),
                          strokeWidth: layered.side?.style == BorderStyle.none
                              ? 0
                              : layered.side?.width ?? 1,
                          direction: dir,
                        )
                      : cyberdeckFieldClamps(
                          theme,
                          states,
                          border: border,
                          direction: dir,
                          isError: wrong,
                        ),
                  child: Stack(
                    children: [
                      if (wrong) cyberdeckErrorCap(context, border),
                      Row(
                        crossAxisAlignment: oneLine
                            ? CrossAxisAlignment.center
                            : CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Row(
                              crossAxisAlignment: oneLine
                                  ? CrossAxisAlignment.center
                                  : CrossAxisAlignment.start,
                              children: [
                                if (widget.leading != null)
                                  Padding(
                                    padding: EdgeInsetsDirectional.only(
                                      start: inset?.left ?? pad,
                                    ),
                                    child: IconTheme.merge(
                                      data: IconThemeData(
                                        size: glyph,
                                        color: widget.enabled
                                            ? c.textMuted
                                            : c.textFaint,
                                      ),
                                      child: beside(widget.leading!),
                                    ),
                                  ),
                                Expanded(
                                  child: Padding(
                                    padding:
                                        inset ??
                                        EdgeInsets.symmetric(horizontal: pad),
                                    child: RawCapCenter(
                                      capHeightFactor:
                                          theme.textTheme.typeface.capHeight,
                                      child: named,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.trailing != null)
                            Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: inset?.right ?? pad,
                              ),
                              child: DefaultTextStyle(
                                style: theme.textTheme.mono,
                                child: IconTheme.merge(
                                  data: IconThemeData(
                                    size: glyph,
                                    color: c.textMuted,
                                  ),
                                  child: beside(widget.trailing!),
                                ),
                              ),
                            ),
                          if (wrong) const SizedBox(width: cap),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.label ??
                      (widget.labelText == null
                          ? null
                          : Text(widget.labelText!))
                  case final label?)
                ExcludeSemantics(
                  child: CyberdeckFieldLabel(
                    label,
                    enabled: widget.enabled,
                    isError: wrong,
                  ),
                ),
              well,
              // The field says its error; the drawn line is silent.
              ExcludeSemantics(
                excluding: errorWords != null,
                child: cyberdeckMessageLine(
                  context,
                  helperText: widget.helperText,
                  errorText: errorText,
                  helper: widget.helper,
                  error: widget.error,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
