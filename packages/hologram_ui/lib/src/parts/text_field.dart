import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart' show hologramGlyphSize;
import 'editing.dart';

/// A form field's frame: the label over the control, the help or the error
/// under it, and a tap on the label focusing the control (ui_core's
/// `RawInputDecorator`). [HologramTextField] and [HologramSelect] stand in
/// one; any control of an app's own can.
///
/// {@category Parts}
class HologramField extends StatelessWidget {
  /// [child] framed.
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

  /// The control.
  final Widget child;

  /// The label over it.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// The error under it, in place of the help; '' for an error with no
  /// words.
  final String? errorText;

  /// Whether a value is required (a star after the label).
  final bool required;

  /// Whether the control can be used.
  final bool enabled;

  /// The control's focus node, for the label's tap.
  final FocusNode? focusNode;

  /// Whether the label and [child] are one node to a screen reader: by
  /// default when [child] is one control. A field of several controls
  /// (a list of files, each with its key) passes false.
  final bool? mergeSemantics;

  /// What stands at the end of the line under it: a count of characters.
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

/// A text field: a control's plane of light whose bottom edge burns into a
/// bar while it is being typed in, with a label over it and help or an error
/// under it. Words typed stay solid and crisp.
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

  /// The text's controller; the field keeps its own when null.
  final TextEditingController? controller;

  /// The focus node; the field keeps its own when null.
  final FocusNode? focusNode;

  /// The label over it.
  final String? labelText;

  /// Words shown while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// The error under it; '' for an error with no words.
  final String? errorText;

  /// A glyph at its start (a search's lens).
  final Widget? leading;

  /// A glyph or button at its end.
  final Widget? trailing;

  /// Whether it can be used.
  final bool enabled;

  /// Whether its text can be selected but not changed.
  final bool readOnly;

  /// Whether its text is hidden (a password).
  final bool obscureText;

  /// Whether it takes focus first.
  final bool autofocus;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// Formatters run on every change.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill can put in it.
  final Iterable<String> autofillHints;

  /// The most lines it shows; null to grow.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// The most characters it takes.
  final int? maxLength;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing completes.
  final VoidCallback? onEditingComplete;

  /// What a screen reader calls it when there is no [labelText].
  final String? semanticLabel;

  /// Checks its text in a form.
  final FormFieldValidator<String>? validator;

  /// Saves its text in a form.
  final FormFieldSetter<String>? onSaved;

  /// When the form checks it.
  final AutovalidateMode? autovalidateMode;

  /// Whether a value is required.
  final bool required;

  /// The menu over a selection: Hologram's ([HologramTextContextMenu])
  /// unless given; null shows none.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its style over the theme's: `sideColor`, `foregroundColor` (the text),
  /// `textStyle`, `padding`, `minimumSize`.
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
            if (details.isEmpty && hint != null)
              Positioned.fill(
                child: IgnorePointer(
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
            details.editableText,
          ],
        );
        final end = details.isError
            ? HologramTheme.glyph(context, RawGlyph.error)
            : widget.trailing;
        final min = look.minimumSize;
        return HologramSurface(
          kind: HologramSurfaceKind.control,
          states: {
            ...states,
            // Typing in it is its focus, by any means it came.
            if (_focus.hasFocus && !disabled) WidgetState.focused,
          },
          color: look.sideColor,
          radius: theme.controlRadius,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: min?.height ?? theme.controlHeight,
            ),
            // The words keep their padding above and below; a key at either
            // end may reach into it, so its tap target grows without making
            // the field taller.
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  EdgeInsetsDirectional.only(
                    start: widget.leading == null ? 14 : 10,
                    end: end == null ? 14 : 10,
                  ),
              child: Row(
                crossAxisAlignment: widget.maxLines == 1
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  if (widget.leading case final lead?) ...[
                    IconTheme.merge(
                      data: IconThemeData(
                        color: glyph,
                        size: hologramGlyphSize(context, 18),
                      ),
                      child: lead,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: look.padding(Directionality.of(context)) == null
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            child: body,
                          )
                        : body,
                  ),
                  if (end != null) ...[
                    const SizedBox(width: 8),
                    IconTheme.merge(
                      data: IconThemeData(
                        color: details.isError ? c.danger : glyph,
                        size: hologramGlyphSize(context, 18),
                      ),
                      child: end,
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
          ? Semantics(container: true, label: name, child: raw)
          : raw,
    );
  }
}
