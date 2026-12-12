/// Clay's text field: a well pressed into the background, the text on its base,
/// the label above it and help or an error under it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/corners.dart';
import 'shared/error_rims.dart';
import 'shared/pointed_well.dart';
import 'shared/entry_parts.dart' show ClayFieldDecorator;
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';
import 'shared/field_text.dart';
import 'text_selection.dart';

/// A field's label: [label] in the label style, 8 px above its field, its
/// words over the field's own ([ClayMetrics.fieldInset] in). Over parts
/// that start at their own edge (a row of swatches, chips, a slider), set
/// [inset] false and it starts there too.
///
/// ```dart
/// const ClayFieldLabel(Text('Habit name'))
/// ```
class ClayFieldLabel extends StatelessWidget {
  /// The label [label].
  const ClayFieldLabel(
    this.label, {
    super.key,
    this.enabled = true,
    this.inset = true,
    this.style,
  });

  /// The text.
  final Widget label;

  /// Whether its text starts where a field's do; false starts them at the
  /// edge.
  final bool inset;

  /// Whether its field is on; off greys the text.
  final bool enabled;

  /// Its own style, over [ClayThemeData.fieldLabelStyle]: `foreground` the
  /// words, `textStyle` their surface.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final layered = RawStyleOf(
      [style, theme.fieldLabelStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final side = inset ? ClayMetrics.fieldInset : 0.0;
    return Padding(
      padding:
          layered.padding(Directionality.of(context)) ??
          EdgeInsetsDirectional.only(
            start: side,
            end: side,
            bottom: ClaySpacing.small,
          ),
      child: claySlot(
        label,
        theme.textTheme.label
            .copyWith(fontSize: 14, height: 20 / 14)
            .merge(layered.textStyle)
            .copyWith(
              color: enabled
                  ? layered.foregroundColor ?? theme.colors.text
                  : theme.colors.textDisabled,
            ),
        (w, s) => Text(w, style: s),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('inset', value: inset, ifFalse: 'at the edge'));
  }
}

/// What stands under a field: its [errorText] in the danger text colour (said as it
/// appears), or else its [helperText], its text under the field's own
/// ([ClayMetrics.fieldInset] in); [inset] false starts them at the edge,
/// under parts that start there.
///
/// ```dart
/// const ClayFieldMessage(helperText: 'Shown on Today')
/// ```
class ClayFieldMessage extends StatelessWidget {
  /// The [helperText] or the [errorText] under a field.
  const ClayFieldMessage({
    super.key,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.inset = true,
    this.style,
  });

  /// Whether its text starts where a field's do; false starts them at the
  /// edge.
  final bool inset;

  /// Help under the field.
  final String? helperText;

  /// Help under the field, as a widget. Used over [helperText].
  final Widget? helper;

  /// What is wrong; it replaces [helperText].
  final String? errorText;

  /// What is wrong, as a widget, in the danger text colour; it replaces the help. Used over [errorText].
  final Widget? error;

  /// Its own style, over [ClayThemeData.fieldMessageStyle]: `foreground`
  /// the help (an error keeps the danger text colour), `textStyle` the text's surface.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [this.style, theme.fieldMessageStyle],
      {if (errorText != null || error != null) WidgetState.error},
    );
    final style = theme.textTheme.secondary.merge(layered.textStyle);
    final side = inset ? ClayMetrics.fieldInset : 0.0;
    final pad =
        layered.padding(Directionality.of(context)) ??
        EdgeInsetsDirectional.only(
          top: ClaySpacing.small,
          start: side,
          end: side,
        );
    if (error ?? (errorText == null ? null : Text(errorText!))
        case final shown?) {
      return Padding(
        padding: pad,
        child: Semantics(
          liveRegion: true,
          child: claySlot(
            shown,
            style.copyWith(color: c.dangerText),
            (w, s) => Text(w, style: s),
          ),
        ),
      );
    }
    if (helper ?? (helperText == null ? null : Text(helperText!))
        case final shown?) {
      return Padding(
        padding: pad,
        child: claySlot(
          shown,
          layered.foregroundColor == null
              ? style
              : style.copyWith(color: layered.foregroundColor),
          (w, s) => Text(w, style: s),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(FlagProperty('inset', value: inset, ifFalse: 'at the edge'));
  }
}

/// A Clay text field: a well pressed into the background at the control step, the
/// words on its base. Focus lights the well from inside its recess in the
/// focus colour's glow; an [errorText] presses it deeper, tints its clay toward
/// the danger colour and says itself
/// under it.
///
/// The caller owns a [controller] or [focusNode] it passes; without one the
/// field makes its own and disposes it.
///
/// A form checks it as Material's `TextFormField` is checked: put it in a
/// [RawFormField] under a [ClayForm], hand it the field's error, and give
/// both one [focusNode], so a failed submit moves the focus to it.
///
/// With a controller, the form field's initial value is its `initialValue`;
/// reset() restores that value and takes the error away, and leaves the
/// controller's text as it is. To empty a form, call reset() and then clear
/// the controllers.
///
/// ```dart
/// RawFormField<String>(
///   validator: (value) =>
///       (value ?? '').trim().isEmpty ? 'Add a title' : null,
///   builder: (field) => ClayTextField(
///     labelText: 'Title',
///     errorText: field.errorText,
///     onChanged: field.didChange,
///   ),
/// )
/// ```
///
/// ```dart
/// ClayTextField(labelText: 'Habit name', hintText: 'Drink water', onChanged: (value) {})
/// ```
class ClayTextField extends StatefulWidget {
  /// A field, [labelText] above it.
  const ClayTextField({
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
    this.maxLength,
    this.semanticLabel,
    this.style,
  });

  /// The text; the field makes its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above the field.
  final String? labelText;

  /// The label above the field, as a widget: a [Text] takes Clay lettering. Used over [labelText].
  final Widget? label;

  /// A format or an example in the empty field; never the label.
  final String? hintText;

  /// The hint in the empty field, as a widget. Used over [hintText].
  final Widget? hint;

  /// Help under the field.
  final String? helperText;

  /// Help under the field, as a widget. Used over [helperText].
  final Widget? helper;

  /// What is wrong with the text, under the field in the danger text colour.
  final String? errorText;

  /// What is wrong, as a widget, in the danger text colour; it replaces the help. Used over [errorText].
  final Widget? error;

  /// A glyph at the field's start (a search's lens).
  final Widget? prefixIcon;

  /// Something at the field's end, a unit most often: it ends
  /// [ClayMetrics.fieldInset] in, where the field's words would.
  final Widget? suffix;

  /// Whether the text is hidden (a password).
  final bool obscureText;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the text is capitalised as they are typed.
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

  /// The most characters it takes; its count stands under it, on free text
  /// only (a number field takes its limit without a count).
  final int? maxLength;

  /// What a screen reader calls the field, when not its [labelText].
  final String? semanticLabel;

  /// This field's own style, over [ClayThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final ClayStyle? style;

  @override
  State<ClayTextField> createState() => _ClayTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(IntProperty('maxLength', maxLength, defaultValue: null));
  }
}

class _ClayTextFieldState extends State<ClayTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  bool _hovered = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
    if (widget.maxLength != null) _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(ClayTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _focus.addListener(_changed);
    }
    if (old.controller != widget.controller) {
      (old.controller ?? _ownController)?.removeListener(_changed);
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      if (widget.maxLength != null) _controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _controller.removeListener(_changed);
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final focused = _focus.hasFocus;
    final errorText =
        (widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context));
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (_hovered && widget.enabled) WidgetState.hovered,
      if (errorText) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(color: widget.enabled ? c.text : c.textDisabled);
    final oneLine = widget.maxLines == 1;
    final radius = clayCornerRadius(theme, layered, RawCorner.medium);
    var face = ClaySurfaceDecoration.well(
      c,
      color: layered.backgroundColor,
      radius: radius,
    );
    face = clayErrorFace(
      // Off, the well fills nearly level with the ground.
      face.copyWith(
        shadeOpacity: widget.enabled ? null : face.shadeOpacity * 0.4,
      ),
      c,
      error: errorText,
      focused: focused,
      focusColor: layered.sideColor ?? c.focus,
    );
    face = clayStyledDecoration(face, theme, layered, RawCorner.medium);
    // The field's box: the control height, or the style's sizes.
    final sized = layered.boxOf(
      BoxConstraints(minHeight: clayGrownHeight(context, theme.controlHeight)),
    );
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      style: clayFieldBaseStyle(theme).merge(words),
      cursorColor: c.accentText,
      cursorWidth: 2,
      cursorRadius: const Radius.circular(1),
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: [
        ...?widget.inputFormatters,
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      selectionColor: c.accent.withValues(alpha: 0.32),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: ClayTextSelectionMenu.editable,
      selectionControls: ClayTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: ClayTextMagnifier.configuration,
      builder: (context, details) {
        final entry = RawTextEntryBox(
          minHeight: sized.minHeight,
          controller: _controller,
          maxLines: widget.maxLines,
          hint: switch (widget.hint ??
              (widget.hintText == null ? null : Text(widget.hintText!))) {
            final shown? => claySlot(
              shown,
              words.copyWith(
                color: widget.enabled ? c.textSecondary : c.textDisabled,
              ),
              (w, s) => Text(
                w,
                maxLines: oneLine ? 1 : null,
                overflow: oneLine ? TextOverflow.ellipsis : null,
                style: s,
              ),
              maxLines: oneLine ? 1 : null,
              overflow: oneLine ? TextOverflow.ellipsis : null,
            ),
            null => null,
          },
          // One node, the field's own size: its name and its text together,
          // never spread onto what holds it.
          child: MergeSemantics(
            child: Semantics(
              label:
                  widget.semanticLabel ??
                  widget.labelText ??
                  clayTextOf(widget.label),
              hint: widget.hintText ?? clayTextOf(widget.hint),
              child: details.editableText,
            ),
          ),
        );
        final field = MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: clayTapTarget(
            context,
            layered,
            child: ConstrainedBox(
              constraints: sized,
              child: AnimatedClaySurface(
                decoration: _hovered && widget.enabled
                    ? clayPointedWell(c, face)
                    : face,
                child: Row(
                  crossAxisAlignment: oneLine
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    if (widget.prefixIcon != null)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: ClaySpacing.regular,
                          top: oneLine ? 0 : ClaySpacing.medium,
                        ),
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 20,
                            color: widget.enabled
                                ? c.textSecondary
                                : c.textDisabled,
                          ),
                          child: widget.prefixIcon!,
                        ),
                      ),
                    Expanded(
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            EdgeInsetsDirectional.only(
                              start: widget.prefixIcon != null
                                  ? ClaySpacing.medium
                                  : ClaySpacing.regular,
                              end: widget.suffix != null
                                  ? ClaySpacing.small
                                  : ClaySpacing.regular,
                            ),
                        child: oneLine
                            ? RawCapCenter(
                                capHeightFactor: ClayTheme.of(context)
                                    .capHeightFactor,
                                child: entry,
                              )
                            : entry,
                      ),
                    ),
                    // The suffix's words end where the field's words would: its
                    // inset from the edge matches theirs from the start.
                    if (widget.suffix != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: ClayMetrics.fieldInset,
                        ),
                        child: DefaultTextStyle(
                          style: theme.textTheme.secondary,
                          child: widget.suffix!,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        // A width the style sets stands at the start, not stretched.
        final sizes =
            layered.fixedSize != null ||
            layered.minimumSize != null ||
            layered.maximumSize != null;
        final box = sizes
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: field,
              )
            : field;
        // A count belongs to free text with a limit: under a number '1/2'
        // reads as a half, so a number field keeps its limit and shows none.
        final number = widget.keyboardType?.index == TextInputType.number.index;
        final count = widget.maxLength == null || number
            ? null
            : '${_controller.text.characters.length}/${widget.maxLength}';
        return ClayFieldDecorator(
          labelText: widget.labelText,
          label: widget.label,
          helperText: widget.helperText,
          helper: widget.helper,
          errorText: widget.errorText,
          error: widget.error,
          enabled: widget.enabled,
          focusNode: _focus,
          end: count == null
              ? null
              : Padding(
                  // The count ends where the field's words do.
                  padding: const EdgeInsetsDirectional.only(
                    top: ClaySpacing.small,
                    end: ClayMetrics.fieldInset,
                  ),
                  child: Text(count, style: theme.textTheme.secondary),
                ),
          child: box,
        );
      },
    );
  }
}
