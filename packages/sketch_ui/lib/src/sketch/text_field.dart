/// Sketch's text field, and the label, help and error text round a field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'editing.dart';
import 'error_under.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/field_box.dart' show SketchOwnFocus;
import 'pencil.dart';
import 'parts/styled.dart';
import 'theme.dart';

/// Puts a label above any control, and a help or error text below it, as a
/// [SketchTextField] has them.
///
/// A control in it with the keyboard focus gets a line below the label, unless
/// it shows the focus itself, as Sketch's fields do.
///
/// ```dart
/// SketchField(labelText: 'Shelf', child: SketchSelect(items: shelves, value: shelf, onChanged: setShelf))
/// ```
///
/// {@category Forms}
class SketchField extends StatelessWidget {
  /// [child] with a label and a help or error text.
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

  /// The label above it, which is also the name for a screen reader.
  final String? labelText;

  /// A widget in place of [labelText]. A screen reader reads [labelText], or
  /// the text of this if it is null.
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it, in place of [helperText]. An empty string marks
  /// an error without a text.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether an answer is required: the label gets a star, and a screen reader
  /// says so.
  final bool required;

  /// Whether the control can be used. When false, the label is lighter.
  final bool enabled;

  /// Whether the label always has the line for the focus. The field shows it by
  /// itself when the control gets the keyboard focus.
  final bool focused;

  /// The focus node of the control, so that a tap on the label focuses it.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label and the control as one. Null
  /// decides it by the number of controls in [child].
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
            // The field says its words; an error without any is read itself.
            ExcludeSemantics(
              excluding: parts.errorText != null,
              child: sketchErrorLine(context, shownError),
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

/// A text field, with a label above it and a help or error text below. With a
/// [validator], it checks its text in a `RawForm`, as `TextFormField` does.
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
    this.suggestion,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, where there is no [labelText].
  final String? semanticLabel;

  /// A widget before the text, such as an icon.
  final Widget? leading;

  /// A widget after the text, such as an icon or a unit.
  final Widget? trailing;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when it is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a `RawForm`. It returns the error text, or null if
  /// there is no error.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// When the [validator] runs by itself.
  final AutovalidateMode? autovalidateMode;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The action button of the on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Which letters the on-screen keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden, such as a password.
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

  /// The most lines it grows to; null sets no limit.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// The whole text that the user is probably typing, or null. While the cursor
  /// is at the end, the rest of it is shown after the text.
  ///
  /// Tab accepts it, Alt (Ctrl on Windows) with the arrow key one word of it,
  /// and Escape hides it. On a phone, a small button accepts it.
  final String? suggestion;

  /// The style; it overrides [SketchThemeData.textFieldStyle].
  final SketchStyle? style;

  @override
  State<SketchTextField> createState() => _SketchTextFieldState();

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
    // The lines an empty field shows: a hint of more would run out of its box.
    final shown = widget.minLines ?? widget.maxLines ?? 1;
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
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.textMuted),
      suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
      builder: (context, field) {
        final editable = RawTextEntryBox(
          minHeight: height,
          controller: _controller,
          maxLines: widget.maxLines,
          // Suggested words stand where the hint would.
          hint: field.suggested != null
              ? null
              : widget.hint != null
              ? sketchSlotText(
                  widget.hint!,
                  maxLines: shown,
                  overflow: TextOverflow.ellipsis,
                  style: words.copyWith(color: c.disabledText),
                )
              : widget.hintText == null
              ? null
              : Text(
                  widget.hintText!,
                  maxLines: shown,
                  overflow: TextOverflow.ellipsis,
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
        // What stands at the start is on the first line and what stands at the
        // end on the last, each in the middle of its line.
        Widget beside(Widget child) => ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Center(widthFactor: 1, heightFactor: 1, child: child),
        );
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
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.leading != null)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: pad,
                              ),
                              child: IconTheme.merge(
                                data: IconThemeData(
                                  size: layered.iconSize ?? 20,
                                  color:
                                      layered.iconColor ??
                                      (widget.enabled
                                          ? c.textMuted
                                          : c.disabledText),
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
                                        : SketchSpacing.small + 2,
                                  ),
                              child: RawCapCenter(
                                capHeightFactor:
                                    theme.textTheme.textCapHeightFactor,
                                child: named,
                              ),
                            ),
                          ),
                        ],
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
                            child: beside(widget.trailing!),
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

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small key with an arrow.
class _TakeKey extends StatelessWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    // No taller than a line of the text.
    final height = math.min(
      22.0,
      MediaQuery.textScalerOf(context).scale(16) * 1.3,
    );
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: SketchSpacing.small),
          child: SizedBox(
            height: height,
            width: touch ? 36 : null,
            child: SketchFrame(
              seed: 0x74616265,
              decoration: SketchDecoration(
                fill: c.surface,
                edge: c.pencil,
                stroke: 1.2,
                wobbleScale: 0.6,
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.extraSmall),
                  const Size.square(22),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 7),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? sketchGlyph(
                          context,
                          RawGlyph.forward,
                          size: 15,
                          color: c.text,
                        )
                      : Text(
                          'Tab',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.bodySmall.copyWith(
                            color: c.textMuted,
                            fontSize: 12,
                            height: 1,
                          ),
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
