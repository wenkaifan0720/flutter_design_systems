import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart'
    show
        HologramPointed,
        hologramCorner,
        hologramFieldHeight,
        hologramGlyphSize;
import 'editing.dart';
import 'inputs.dart' show HologramFieldButton;

/// The label, the help text and the error text of a field, for a component of
/// your own.
///
/// [HologramTextField] and [HologramSelect] have them already. A tap on the
/// label focuses the field.
///
/// {@category Parts}
class HologramField extends StatelessWidget {
  /// A label and texts for [child].
  const HologramField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
    this.counter,
  });

  /// The field.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of the help text; '' shows an error
  /// without a text.
  final String? errorText;

  /// Whether it has to be filled in. There is a star after the label.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node of the field, which a tap on the label focuses.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label and [child] as one, as for a
  /// single control. Use false for a field with several controls.
  final bool? mergeSemantics;

  /// What is at the end of the line under it, such as the number of characters.
  final Widget? counter;

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    mergeSemantics: mergeSemantics,
    labelText: labelText,
    helperText: helperText,
    errorText: errorText == '' ? null : errorText,
    isError: errorText == '',
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    builder: (context, parts) {
      final theme = HologramTheme.of(context);
      final c = theme.colors;
      final label = parts.label;
      final error = parts.errorText;
      final helper = parts.helperText;
      final caption = theme.textTheme.caption;
      final count = counter;
      Widget? under;
      if (error != null) {
        under = ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: c.danger,
                    size: hologramGlyphSize(context, 14),
                  ),
                  child: HologramTheme.glyph(context, RawGlyph.error),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(error, style: caption.copyWith(color: c.danger)),
              ),
            ],
          ),
        );
      } else if (helper != null && !parts.isError) {
        under = ExcludeSemantics(
          child: Text(
            helper,
            style: caption.copyWith(
              color: parts.enabled ? c.inkMuted : c.inkFaint,
            ),
          ),
        );
      }
      if (count != null) {
        under = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: under ?? const SizedBox()),
            const SizedBox(width: 12),
            DefaultTextStyle(
              style: caption.copyWith(
                color: parts.enabled ? c.inkMuted : c.inkFaint,
              ),
              child: count,
            ),
          ],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null) ...[
            DefaultTextStyle(
              style: theme.textTheme.label.copyWith(
                color: parts.enabled ? c.inkMuted : c.inkFaint,
              ),
              child: parts.required
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: label),
                        const ExcludeSemantics(child: Text(' *')),
                      ],
                    )
                  : label,
            ),
            const SizedBox(height: 6),
          ],
          parts.control,
          if (under != null) ...[const SizedBox(height: 6), under],
        ],
      );
    },
    child: child,
  );
}

/// A text field, with a label above it and a help or error text below.
///
/// While the user types, a bar lights up at its bottom edge.
///
/// ```dart
/// HologramTextField(labelText: 'Task', hintText: 'What are you working on?', onChanged: (v) => task = v)
/// ```
///
/// {@category Parts}
class HologramTextField extends StatefulWidget {
  /// A text field.
  const HologramTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints = const [],
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.suggestion,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.semanticLabel,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.required = false,
    this.contextMenuBuilder = HologramTextContextMenu.editable,
    this.style,
  });

  /// The controller for the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it; '' shows an error without a text.
  final String? errorText;

  /// An icon at the start.
  final Widget? leading;

  /// An icon or a button at the end.
  final Widget? trailing;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The type of keyboard.
  final TextInputType? keyboardType;

  /// What Enter does on a phone's keyboard, such as "Next" or "Search".
  final TextInputAction? textInputAction;

  /// When the keyboard starts with a capital letter.
  final TextCapitalization textCapitalization;

  /// Change the text while the user types.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill can fill in.
  final Iterable<String> autofillHints;

  /// The most lines to show; null grows with the text.
  final int? maxLines;

  /// The fewest lines to show.
  final int? minLines;

  /// The most characters.
  final int? maxLength;

  /// The whole text as it could go on.
  ///
  /// While the cursor is at the end, the rest of it is shown in a fainter
  /// colour. Tab takes all of it, Alt (Ctrl on Windows) with the arrow key
  /// takes a word, and Escape hides it. On a phone there is a small button for
  /// it. Null suggests nothing.
  final String? suggestion;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user is done.
  final VoidCallback? onEditingComplete;

  /// The name for a screen reader, for a field without a label.
  final String? semanticLabel;

  /// Checks the text in a form.
  final FormFieldValidator<String>? validator;

  /// Saves the text in a form.
  final FormFieldSetter<String>? onSaved;

  /// When a form checks it.
  final AutovalidateMode? autovalidateMode;

  /// Whether it has to be filled in.
  final bool required;

  /// Builds the menu for selected text; null shows none.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its style, over [HologramThemeData.textFieldStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `foregroundColor` and
  /// `textStyle` for the text, `padding` and `minimumSize`.
  final RawStyle? style;

  @override
  State<HologramTextField> createState() => _HologramTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _HologramTextFieldState extends State<HologramTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'HologramTextField'));

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    final saved = widget.onSaved;
    if (validator == null && saved == null) {
      return _field(context, widget.errorText, widget.onChanged);
    }
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: _controller.text,
      validator: validator == null ? null : (_) => validator(_controller.text),
      onSaved: saved == null ? null : (_) => saved(_controller.text),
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
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final disabled = !widget.enabled;
    final steady = RawStyleOf(layers, {if (disabled) WidgetState.disabled});
    final ink = disabled ? c.inkFaint : (steady.foregroundColor ?? c.ink);
    final text = theme.textTheme.body
        .merge(steady.textStyle)
        .copyWith(color: ink);
    final raw = RawTextField(
      controller: _controller,
      focusNode: _focus,
      hintText: widget.hintText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      obscureText: widget.obscureText,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.inkFaint),
      suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
      contextMenuBuilder: widget.contextMenuBuilder,
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      style: text,
      cursorColor: c.light,
      cursorErrorColor: c.danger,
      cursorWidth: 2,
      cursorRadius: const Radius.circular(1),
      builder: (context, details) {
        final states = details.states;
        final look = RawStyleOf(layers, states);
        final glyph = disabled ? c.inkFaint : c.inkMuted;
        final hint = widget.hintText;
        final body = Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            // Suggested words stand where the hint would.
            if (details.isEmpty && details.suggested == null && hint != null)
              Positioned.fill(
                child: IgnorePointer(
                  // The field reads it itself.
                  child: ExcludeSemantics(
                    child: Align(
                      alignment: widget.maxLines == 1
                          ? AlignmentDirectional.centerStart
                          : AlignmentDirectional.topStart,
                      child: Text(
                        hint,
                        style: text.copyWith(color: c.inkFaint),
                        // As many lines as the text may take, as Material's
                        // hintMaxLines: an ellipsis with no limit would cut
                        // the hint to one line in a field with room for more.
                        maxLines: widget.maxLines,
                        overflow: widget.maxLines == null
                            ? TextOverflow.clip
                            : TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
            details.editableText,
          ],
        );
        // A button stays in error, such as the one that shows a password.
        final button = widget.trailing is HologramFieldButton;
        final end = details.isError && !button
            ? HologramTheme.glyph(context, RawGlyph.error)
            : widget.trailing;
        final height = hologramFieldHeight(context, look);
        final padding = look.padding(Directionality.of(context));
        final oneLine = widget.maxLines == 1;
        final air = padding == null ? 9.0 : 0.0;
        // A line is laid out on whole pixels.
        final line =
            (MediaQuery.textScalerOf(context).scale(text.fontSize ?? 15) *
                    (text.height ?? 1.4))
                .roundToDouble();
        // Over several lines what stands at the start is on the first line and what
        // stands at the end on the last: each has the middle of a field of one line.
        final least = math.max(
          height - (padding?.vertical ?? 0),
          line + 2 * air,
        );
        Widget beside(Widget child) => oneLine
            ? child
            : ConstrainedBox(
                constraints: BoxConstraints(minHeight: least),
                child: Center(widthFactor: 1, heightFactor: 1, child: child),
              );
        return HologramSurface(
          kind: HologramSurfaceKind.control,
          states: {
            ...states,
            // Typing in it is its focus, by any means it came.
            if (_focus.hasFocus && !disabled) WidgetState.focused,
          },
          color: look.sideColor,
          effects: look.effects,
          radius: theme.controlRadius,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            // The words keep their padding above and below; a key at either
            // end may reach into it, so its tap target grows without making
            // the field taller.
            child: Padding(
              padding:
                  padding ??
                  EdgeInsetsDirectional.only(
                    start: widget.leading == null ? 14 : 10,
                    end: end == null ? 14 : 10,
                  ),
              child: Row(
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
                        if (widget.leading case final lead?) ...[
                          IconTheme.merge(
                            data: IconThemeData(
                              color: glyph,
                              size: hologramGlyphSize(context, 18),
                            ),
                            child: beside(lead),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: oneLine ? air : (least - line) / 2,
                            ),
                            child: RawCapCenter(child: body),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (end != null) ...[
                    const SizedBox(width: 8),
                    IconTheme.merge(
                      data: IconThemeData(
                        color: details.isError && !button ? c.danger : glyph,
                        size: hologramGlyphSize(context, 18),
                      ),
                      child: beside(end),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
    final name = widget.semanticLabel;
    final max = widget.maxLength;
    return HologramField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: widget.enabled,
      focusNode: _focus,
      // Typed of most, as `TextField`'s counter: heard as what remains.
      counter: max == null || max <= 0
          ? null
          : ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                final typed = _controller.text.characters.length;
                final words = RawWidgetsLocalizations.of(context);
                return Semantics(
                  container: true,
                  liveRegion: _focus.hasFocus,
                  label: words.remainingTextFieldCharacterCount(
                    (max - typed).clamp(0, max),
                  ),
                  child: ExcludeSemantics(
                    child: Text(
                      '${words.formatDecimal(typed)}/'
                      '${words.formatDecimal(max)}',
                    ),
                  ),
                );
              },
            ),
      child: widget.labelText == null && name != null
          // On the field's own node: with one between, the text would move to
          // another as a button comes beside it with the first letter.
          ? Semantics(label: name, child: raw)
          : raw,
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
    final theme = HologramTheme.of(context);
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
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: HologramPointed(
            builder: (context, pointed) => HologramSurface(
              kind: HologramSurfaceKind.control,
              states: {if (pointed) WidgetState.hovered},
              radius: hologramCorner(theme, 5),
              child: SizedBox(
                // No taller than a line of the text.
                height: 20,
                width: touch ? 36 : null,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 7),
                  child: Center(
                    widthFactor: touch ? null : 1,
                    child: touch
                        ? IconTheme.merge(
                            data: IconThemeData(
                              color: c.ink,
                              size: 16,
                              applyTextScaling: false,
                            ),
                            child: HologramTheme.glyph(
                              context,
                              RawGlyph.forward,
                            ),
                          )
                        : MediaQuery.withNoTextScaling(
                            child: Text(
                              'Tab',
                              style: theme.textTheme.caption.copyWith(
                                color: c.inkMuted,
                              ),
                            ),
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
