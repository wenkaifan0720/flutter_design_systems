/// Keycap's text field: a small well cut into the case, the text sets on its
/// background. Focus lights a band inside the well's edge; the well stays a well.
library;

import 'editing.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'fields.dart' show KeycapField;
import 'parts/small_key.dart';
import 'theme.dart';

/// The text over a field, printed on the case.
///
/// ```dart
/// const KeycapFieldLabel(Text('Title'))
/// ```
class KeycapFieldLabel extends StatelessWidget {
  /// A label reading [label].
  const KeycapFieldLabel(this.label, {super.key, this.enabled = true});

  /// The label's text: a [Text], or any widget laid out as given.
  final Widget label;

  /// Whether the field it names is on.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: KeycapSpacing.small),
      child: keycapText(
        label,
        style: theme.textTheme.secondary.copyWith(
          color: enabled ? theme.colors.text : theme.colors.textDisabled,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// The line under a field: what is wrong ([errorText], announced as it
/// appears), else a [helperText].
///
/// ```dart
/// const KeycapFieldMessage(errorText: 'Give the folder a name.')
/// ```
class KeycapFieldMessage extends StatelessWidget {
  /// A message under a field.
  const KeycapFieldMessage({
    super.key,
    this.helperText,
    this.errorText,
    this.helper,
    this.error,
  });

  /// Help with the field.
  final String? helperText;

  /// What is wrong with what was entered; an empty string marks the field
  /// wrong without text.
  final String? errorText;

  /// Help as a widget, in place of [helperText].
  final Widget? helper;

  /// What is wrong as a widget, in place of [errorText].
  final Widget? error;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final style = theme.textTheme.secondary;
    final errorText = this.errorText;
    final error =
        this.error ??
        (errorText == null || errorText.isEmpty ? null : Text(errorText));
    if (error != null || errorText != null) {
      if (error == null) return const SizedBox.shrink();
      final line = (style.fontSize ?? 14) * (style.height ?? 1);
      return Padding(
        padding: const EdgeInsets.only(top: KeycapSpacing.small),
        child: Semantics(
          liveRegion: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: line,
                // The fault lamp: the glyph lit in the danger colour, its
                // light on the plate round it.
                child: Center(
                  child: CustomPaint(
                    painter: _FaultLamp(theme.colors.dangerText),
                    child: keycapGlyph(
                      context,
                      RawGlyph.error,
                      size: 16,
                      color: theme.colors.dangerText,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: KeycapSpacing.small),
              Expanded(
                child: keycapText(
                  error,
                  style: style.copyWith(color: theme.colors.dangerText),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final helper =
        this.helper ?? (helperText == null ? null : Text(helperText!));
    if (helper != null) {
      return Padding(
        padding: const EdgeInsets.only(top: KeycapSpacing.small),
        child: keycapText(helper, style: style),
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

// The light of a field's fault lamp: a soft glow in [color] under the error
// glyph.
class _FaultLamp extends CustomPainter {
  const _FaultLamp(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    size.center(Offset.zero),
    size.shortestSide / 2 + 1,
    Paint()
      ..color = color.withValues(alpha: color.a * 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );

  @override
  bool shouldRepaint(_FaultLamp old) => old.color != color;
}

/// A text field: a well cut into the case, as tall as a key, with a
/// [labelText] over it and a [helperText] or an [errorText] under it. Its
/// text is centred on their capitals; focus lights a band inside the
/// well's edge (the danger colour while [errorText] is set). With a
/// [validator] it checks itself in a `RawForm`, as `TextFormField` does.
///
/// reset() clears the errors and the field's saved value. With a
/// controller the text stays the controller's; to empty the field, clear
/// the controller.
///
/// ```dart
/// KeycapTextField(labelText: 'Title', controller: title, onChanged: rename)
/// ```
class KeycapTextField extends StatefulWidget {
  /// A text field.
  const KeycapTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.hintText,
    this.hint,
    this.helperText,
    this.errorText,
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
  });

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// The field's focus node.
  final FocusNode? focusNode;

  /// The text over the field.
  final String? labelText;

  /// The label as a widget, in place of [labelText]'s text.
  final Widget? label;

  /// Help as a widget, in place of [helperText]'s.
  final Widget? helper;

  /// What is wrong as a widget, in place of [errorText]'s.
  final Widget? error;

  /// The text in an empty field.
  final String? hintText;

  /// The hint as a widget, in place of [hintText]'s text.
  final Widget? hint;

  /// Help under the field.
  final String? helperText;

  /// What is wrong, under the field.
  final String? errorText;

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

  /// Called when the reader finishes editing.
  final VoidCallback? onEditingComplete;

  /// Checks the text in a `RawForm`, as `TextFormField`'s does: the
  /// error it returns shows under the field, and the form's submit puts the
  /// focus on the first wrong field. Null: no check.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form saves.
  final FormFieldSetter<String>? onSaved;

  /// When the [validator] runs by itself: on the form's submit only when
  /// null.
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

  /// Overrides for the well, over [KeycapThemeData.textFieldStyle]:
  /// [RawStyle.backgroundColor] its background, [RawStyle.foregroundColor] its text,
  /// [RawStyle.textStyle] their style; [RawStyle.fixedSize], else
  /// [RawStyle.minimumSize] (its height the theme's control height) under
  /// [RawStyle.maximumSize], its size, a well drawn under 40 keeping a
  /// target of 40 round it.
  ///
  /// Reads only `fill`, `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final KeycapStyle? style;

  @override
  State<KeycapTextField> createState() => _KeycapTextFieldState();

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

class _KeycapTextFieldState extends State<KeycapTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'KeycapTextField'));

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(KeycapTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      _focus.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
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
    // In a RawForm: the form's submit checks it, shows its error under it
    // and puts the focus on the first wrong field; a given errorText wins.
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
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final focused = _focus.hasFocus;
    // Its own error, or the error of a field round it.
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (wrong) WidgetState.error,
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
    // The entry's height: the style's fixedSize, else its minimumSize (else
    // the theme's control height), taller as its words grow, under its
    // maximumSize.
    final fixed = layered.fixedSize?.height;
    final least = KeycapMetrics.grown(
      context,
      layered.minimumSize?.height ?? theme.controlHeight,
      theme.textTheme.body,
    );
    final most = layered.maximumSize?.height;
    final height = fixed != null && fixed.isFinite
        ? fixed
        : (most == null ? least : math.min(least, most));
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      // What Material's field laid under the look's words, the words winning.
      style: _materialBody.merge(words),
      cursorColor: c.accent.top,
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
      keyboardAppearance: c.brightness,
      contextMenuBuilder: KeycapTextContextMenu.editable,
      selectionControls: KeycapTextSelectionControls.of(defaultTargetPlatform),
      magnifierConfiguration: KeycapTextMagnifier.configuration,
      builder: (context, field) {
        final Widget editable = RawTextEntryBox(
          minHeight: height,
          controller: _controller,
          maxLines: widget.maxLines,
          hint: widget.hint == null && widget.hintText == null
              ? null
              : keycapText(
                  widget.hint ?? Text(widget.hintText!),
                  // A text area's hint wraps over its lines, as its words do.
                  maxLines: oneLine ? 1 : widget.maxLines,
                  overflow: widget.maxLines == null
                      ? null
                      : TextOverflow.ellipsis,
                  style: words.copyWith(
                    color: widget.enabled ? c.textMuted : c.textDisabled,
                  ),
                ),
          child: field.editableText,
        );
        // The entry is the field's node: its KeycapField names it and gives it
        // its help, beside the keys at its ends (a password's eye).
        final named = Semantics(
          label:
              widget.semanticLabel ??
              widget.labelText ??
              keycapTextOf(widget.label),
          hint: widget.hintText ?? keycapTextOf(widget.hint),
          child: editable,
        );
        final pad = KeycapSpacing.medium + theme.density.paddingDelta / 2;
        final Widget well = MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          child: KeycapWell(
            outlineStyle: widget.error == null
                ? layered
                : layered.at({...states, WidgetState.error}),
            radius: BorderRadius.circular(theme.radius(RawCorner.small)),
            backgroundColor:
                layered.backgroundColor ??
                (widget.enabled ? null : Color.lerp(c.well, c.background, 0.6)),
            borderColor: focused ? keycapFocusLight(c) : null,
            clip: false,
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
                        color: widget.enabled ? c.textMuted : c.textDisabled,
                      ),
                      child: widget.leading!,
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        EdgeInsets.symmetric(horizontal: pad),
                    child: oneLine ? RawCapCenter(child: named) : named,
                  ),
                ),
                if (widget.trailing != null)
                  Padding(
                    // A small key at the end sits in the well with equal room
                    // round it, its corners concentric with the well's.
                    padding: EdgeInsetsDirectional.only(
                      end: switch (widget.trailing) {
                        final KeycapSmallKey key when oneLine =>
                          (height - key.side) / 2,
                        _ => pad,
                      },
                    ),
                    child: DefaultTextStyle(
                      style: theme.textTheme.secondary,
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 20,
                          color: c.textMuted,
                        ),
                        child: widget.trailing!,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
        return KeycapField(
          labelText: widget.labelText,
          helperText: widget.helperText,
          errorText: errorText,
          label: widget.label,
          helper: widget.helper,
          error: widget.error,
          enabled: widget.enabled,
          focusNode: _focus,
          // A well the style sizes takes that box, and keeps the touch floor
          // round it when it is drawn under it.
          child:
              layered.fixedSize == null &&
                  layered.minimumSize == null &&
                  layered.maximumSize == null
              ? well
              : RawTapTargetPadding(
                  // Start-aligned, so a width the style gives holds in a form
                  // that stretches its fields.
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    heightFactor: 1,
                    child: keycapSized(layered, well),
                  ),
                ),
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
