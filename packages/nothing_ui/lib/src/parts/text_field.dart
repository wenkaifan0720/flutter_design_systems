import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'ground.dart';
import 'well.dart' show NothingFieldButton, nothingFieldKeyTarget;

/// A text field. In a [Form] it can have a [validator]; elsewhere, give it an
/// [errorText].
///
/// ```dart
/// NothingTextField(
///   labelText: 'Email',
///   keyboardType: TextInputType.emailAddress,
///   errorText: missing ? 'Add the part after the dot' : null,
///   onChanged: check,
/// )
/// ```
///
/// {@category Inputs}
class NothingTextField extends StatefulWidget {
  /// A field for one line, or for several with [maxLines].
  const NothingTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.prefixText,
    this.suffixText,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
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
    this.suggestion,
    this.contextMenuBuilder = RawTextField.defaultContextMenuBuilder,
    this.statesController,
    this.style,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.required = false,
  });

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// What is before the text, such as an icon.
  final Widget? leading;

  /// What is after the text, such as an icon or a [NothingFieldButton]. In a
  /// field with several lines it is beside the last one.
  final Widget? trailing;

  /// Text before the value that isn't part of it, such as a currency.
  final String? prefixText;

  /// Text after the value that isn't part of it, such as a unit.
  final String? suffixText;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Called before [onSubmitted]. With it, the focus doesn't move on.
  final VoidCallback? onEditingComplete;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// Which letters the keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// Whether dots replace the characters, as in a password.
  final bool obscureText;

  /// What the device can fill in.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be read and copied, but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The greatest number of lines; null grows with the text.
  final int? maxLines;

  /// The smallest number of lines.
  final int? minLines;

  /// The greatest number of characters.
  final int? maxLength;

  /// A suggestion for the whole text, from its first letter. What it adds is
  /// shown in grey after the caret; null for none.
  ///
  /// Tab accepts all of it, Alt or, on Windows, Ctrl with an arrow key one
  /// word, and Escape hides it. A phone has a button for it.
  final String? suggestion;

  /// Builds the menu of selected text.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [NothingThemeData.textFieldStyle]: the background, the
  /// outline, the text, the icons, the corners, the space inside and the
  /// smallest size.
  ///
  /// For a field without a frame, set [NothingStyle.side] to [BorderSide.none]
  /// and give it a transparent [NothingStyle.backgroundColor].
  final NothingStyle? style;

  /// Checks the text in a [Form], and returns what is wrong, or null.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] is called without submitting the [Form].
  final AutovalidateMode? autovalidateMode;

  /// Whether it has to be filled in.
  final bool required;

  @override
  State<NothingTextField> createState() => _NothingTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _NothingTextFieldState extends State<NothingTextField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'NothingTextField'));

  @override
  void didUpdateWidget(NothingTextField old) {
    super.didUpdateWidget(old);
    if (widget.controller != null) {
      _ownText?.dispose();
      _ownText = null;
    }
    if (widget.focusNode != null) {
      _ownFocus?.dispose();
      _ownFocus = null;
    }
  }

  @override
  void dispose() {
    _ownText?.dispose();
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
      initialValue: _text.text,
      validator: validator == null ? null : (_) => validator(_text.text),
      onSaved: saved == null ? null : (_) => saved(_text.text),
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
    final theme = NothingTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final steady = NothingPart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    });
    final words = steady.text(theme.textTheme.body, steady.ink(c.ink));
    final raw = RawTextField(
      controller: _text,
      focusNode: _focus,
      statesController: widget.statesController,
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
      suggestionStyle: TextStyle(color: c.inkMuted),
      suggestionButtonBuilder: (context, take) => _TakeButton(take: take),
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      contextMenuBuilder: widget.contextMenuBuilder,
      style: words,
      cursorColor: c.ink,
      cursorWidth: 1.5,
      builder: (context, details) => _well(context, details, layers, words),
    );
    return nothingField(
      // One node for the name and the entry: it stays the same node as a
      // button comes and goes at the end of the field.
      labelText: widget.labelText ?? widget.semanticLabel,
      showsLabel: widget.labelText != null,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: widget.enabled,
      focusNode: _focus,
      child: raw,
    );
  }

  Widget _well(
    BuildContext context,
    RawTextFieldDetails details,
    List<NothingStyle?> layers,
    TextStyle words,
  ) {
    final states = {
      ...details.states,
      if (details.hovered) WidgetState.hovered,
      if (details.isError) WidgetState.error,
    };
    final part = NothingPart(context, layers, states);
    final c = part.colors;
    final oneLine = widget.maxLines == 1;
    final quiet = words.copyWith(
      color: part.isDisabled ? c.inkMuted.withValues(alpha: 0.38) : c.inkMuted,
    );
    final glyphs = IconThemeData(
      color: part.iconInk(c.inkMuted),
      size: part.iconSize,
    );
    final least = part.look.minimumSize;
    final button = widget.trailing is NothingFieldButton;
    final side = part.isCompact ? 14.0 : 16.0;
    final given = part.padding(
      nothingWellRoom(
        context,
        part,
        EdgeInsetsDirectional.fromSTEB(side, 8, button ? 8 : side, 8),
      ),
    );
    final end = widget.trailing;
    // Each of several lines has the room that a button beside the last one needs:
    // a higher button would push the words out of the middle.
    final oneHigh =
        MediaQuery.textScalerOf(context).scale(words.fontSize!) * words.height!;
    final more = end != null && !oneLine
        ? math.max(
            0.0,
            ((button
                            ? nothingFieldKeyTarget(context)
                            : nothingWellHeight(context, part)) -
                        oneHigh) /
                    2 -
                given.bottom,
          )
        : 0.0;
    final room = given + EdgeInsets.symmetric(vertical: more);
    final tall = EdgeInsets.only(top: room.top, bottom: room.bottom);
    // Beside a line: in its middle. Beside several: at the first. Over a
    // dialog's line the words are not in the middle of the field.
    Widget beside(Widget child) => oneLine && !nothingIsLine(context, part)
        ? child
        : Padding(padding: tall, child: child);
    final text = Row(
      crossAxisAlignment: oneLine
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (widget.leading case final lead?) ...[
          beside(IconTheme.merge(data: glyphs, child: lead)),
          const SizedBox(width: 13),
        ],
        if (widget.prefixText case final before?) ...[
          beside(Text(_apart(before), style: quiet)),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Padding(
            padding: tall,
            child: nothingEntry(
              details,
              part,
              words,
              hintText: widget.hintText,
              oneLine: oneLine,
            ),
          ),
        ),
        if (widget.suffixText case final after?) ...[
          const SizedBox(width: 6),
          beside(Text(_apart(after), style: quiet)),
        ],
      ],
    );
    // What is at the end stands on the last line of several, where the text goes
    // on.
    final line = oneHigh + room.vertical;
    final row = Padding(
      padding: EdgeInsets.only(left: room.left, right: room.right),
      child: end == null
          ? text
          : Row(
              crossAxisAlignment: oneLine
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.end,
              children: [
                Expanded(child: text),
                SizedBox(width: button ? 4 : 10),
                if (!button && oneLine)
                  beside(IconTheme.merge(data: glyphs, child: end))
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: line),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: button
                          ? end
                          : IconTheme.merge(data: glyphs, child: end),
                    ),
                  ),
              ],
            ),
    );
    final size = BoxConstraints(
      minWidth: least?.width ?? 0,
      minHeight: least?.height ?? nothingWellHeight(context, part),
    );
    return NothingSurface(
      face: nothingWellFace(context, part),
      // Several lines begin at the top of a field an app makes taller; a first
      // line alone stands in the middle, as in a field for one line.
      child: oneLine
          ? ConstrainedBox(constraints: size, child: row)
          : Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: size,
                child: Align(heightFactor: 1, child: row),
              ),
            ),
    );
  }
}

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small button with an arrow.
class _TakeButton extends StatefulWidget {
  const _TakeButton({required this.take});

  final VoidCallback take;

  @override
  State<_TakeButton> createState() => _TakeButtonState();
}

class _TakeButtonState extends State<_TakeButton> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, const [], {
      if (_over) WidgetState.hovered,
    });
    final c = part.colors;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: part.surface(
            NothingFace(
              fill: part.over(c.disc),
              radius: math.min(6, part.corners.control),
            ),
            child: SizedBox(
              // No taller than a line of the text.
              height: 21,
              width: touch ? 38 : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 8),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? IconTheme.merge(
                          data: IconThemeData(
                            color: c.ink,
                            size: 16,
                            applyTextScaling: false,
                          ),
                          child: part.theme.glyphs.build(
                            context,
                            RawGlyph.forward,
                          ),
                        )
                      : MediaQuery.withNoTextScaling(
                          child: Text(
                            'Tab',
                            style: part.theme.textTheme.caption.copyWith(
                              color: c.ink,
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

/// The text of a field, and the hint while it is empty.
Widget nothingEntry(
  RawTextFieldDetails details,
  NothingPart part,
  TextStyle words, {
  required String? hintText,
  required bool oneLine,
}) => Stack(
  children: [
    // Suggested words stand where the hint would.
    if (details.isEmpty && details.suggested == null && hintText != null)
      Positioned.fill(
        child: ExcludeSemantics(
          child: Text(
            hintText,
            style: words.copyWith(
              color: part.isDisabled
                  ? part.colors.inkMuted.withValues(alpha: 0.38)
                  : part.colors.inkMuted,
            ),
            maxLines: oneLine ? 1 : null,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    details.editableText,
  ],
);

// [words] in the direction of their own first letter, whatever the field's:
// "https://" stays as written from right to left.
String _apart(String words) => '${Unicode.FSI}$words${Unicode.PDI}';

/// The surface of a field: a box with an outline, or in a dialog a line below
/// the text.
NothingFace nothingWellFace(BuildContext context, NothingPart part) {
  final c = part.colors;
  final line = part.isDisabled
      ? c.rim
      : part.isError
      ? part.danger
      : part.isFocused
      ? c.main
      : part.isHovered
      ? c.inkMuted
      : c.rim;
  if (nothingIsLine(context, part)) {
    return NothingFace(
      fill: c.card.withValues(alpha: 0),
      underline: part.look.sideColor ?? line,
      radius: 0,
    );
  }
  // Without a line and without a ground of its own it is part of what stands
  // round it, which has the frame: in no state does it draw one more.
  final isBare =
      part.look.side?.style == BorderStyle.none &&
      part.look.backgroundColor?.a == 0;
  return part.rimmedField(
    part
        .face(
          NothingFace(fill: c.card, line: line, radius: part.corners.field),
          rim: false,
        )
        .copyWith(focus: 0),
    says: !isBare && !part.isDisabled && (part.isError || part.isFocused)
        ? line
        : null,
    width: 1,
  );
}

/// Whether a field is only a line here, as in a dialog. It isn't if its style
/// has a background, corners, a border or shadows.
bool nothingIsLine(BuildContext context, NothingPart part) =>
    NothingGround.isDialog(context) &&
    part.look.backgroundColor == null &&
    part.look.borderRadius == null &&
    part.look.side == null &&
    part.look.shadows == null;

/// The space in a field, which is less in a dialog, where it isn't [boxed].
EdgeInsetsGeometry nothingWellRoom(
  BuildContext context,
  NothingPart part,
  EdgeInsetsGeometry boxed,
) => nothingIsLine(context, part)
    ? const EdgeInsets.only(top: 10, bottom: 4)
    : boxed;

/// The smallest height of a field here.
double nothingWellHeight(BuildContext context, NothingPart part) {
  if (nothingIsLine(context, part)) return 42;
  final words = part.theme.textTheme.body;
  final scaler = MediaQuery.textScalerOf(context);
  // As high as its line, or as the icon that a select or a date has beside it.
  final inside = math.max(
    scaler.scale(words.fontSize!) * words.height!,
    scaler.scale(part.isCompact ? 20 : 22),
  );
  return math.max(part.fieldHeight, inside + 16);
}
