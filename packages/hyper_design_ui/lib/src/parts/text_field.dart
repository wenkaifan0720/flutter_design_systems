import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'well.dart' show HyperFieldButton, hyperKeySide;

/// A text field. In a [Form] it can have a [validator]; elsewhere, give it an
/// [errorText].
///
/// ```dart
/// HyperTextField(
///   labelText: 'Email',
///   keyboardType: TextInputType.emailAddress,
///   errorText: missing ? 'Add the part after the dot' : null,
///   onChanged: check,
/// )
/// ```
///
/// {@category Inputs}
class HyperTextField extends StatefulWidget {
  /// A field for one line, or for several with [maxLines].
  const HyperTextField({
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

  /// What is after the text, such as an icon or a [HyperFieldButton]. In a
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

  /// Its style, over [HyperThemeData.textFieldStyle]: the background, the
  /// outline, the text, the icons, the corners, the space inside and the
  /// smallest size.
  ///
  /// For a field without a frame, set [HyperStyle.side] to [BorderSide.none]
  /// and give it a transparent [HyperStyle.backgroundColor].
  final HyperStyle? style;

  /// Checks the text in a [Form], and returns what is wrong, or null.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] is called without submitting the [Form].
  final AutovalidateMode? autovalidateMode;

  /// Whether it has to be filled in.
  final bool required;

  @override
  State<HyperTextField> createState() => _HyperTextFieldState();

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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperTextFieldState extends State<HyperTextField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  final ScrollController _scroll = ScrollController();

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'HyperTextField'));

  @override
  void didUpdateWidget(HyperTextField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller ||
        old.focusNode != widget.focusNode) {
      if (widget.controller != null) {
        _ownText?.dispose();
        _ownText = null;
      }
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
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
    final theme = HyperTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final steady = HyperPart(context, layers, {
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
      suggestionStyle: TextStyle(color: c.hint),
      suggestionButtonBuilder: (context, take) => _TakeButton(take: take),
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      contextMenuBuilder: widget.contextMenuBuilder,
      scrollController: _scroll,
      style: words,
      cursorColor: steady.accent,
      cursorWidth: 2,
      builder: (context, details) => _well(context, details, layers, words),
    );
    return hyperField(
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
    List<HyperStyle?> layers,
    TextStyle words,
  ) {
    final states = {
      ...details.states,
      if (details.hovered) WidgetState.hovered,
      if (details.isError) WidgetState.error,
    };
    final part = HyperPart(context, layers, states);
    final c = part.colors;
    final oneLine = widget.maxLines == 1;
    final quiet = words.copyWith(
      color: part.isDisabled ? c.inkOff : c.inkMuted,
    );
    final shape = HyperFieldShape.maybeOf(context);
    final glyphs = IconThemeData(
      color: part.iconInk(shape == null ? c.inkMuted : c.hint),
      size: shape == null ? 20 : 22,
    );
    final least = part.look.minimumSize;
    final size = BoxConstraints(
      minWidth: least?.width ?? 0,
      minHeight: least?.height ?? part.height(shape?.height ?? 54),
    );
    final button = widget.trailing is HyperFieldButton;
    final end = button ? hyperKeySide(context) : null;
    final room = part.padding(
      shape == null
          ? EdgeInsetsDirectional.fromSTEB(
              16,
              part.room(15),
              end ?? 16,
              part.room(15),
            )
          : EdgeInsetsDirectional.fromSTEB(
              14,
              part.room(9),
              end ?? 14,
              part.room(9),
            ),
    );
    final line = hyperLineHeight(context, words);
    // One line fills a field for several as it does a field for one, so that
    // the last of several stands as far from the foot.
    final more = oneLine
        ? 0.0
        : math.max(0.0, size.minHeight - room.vertical - line) / 2;
    final tall = EdgeInsets.only(
      top: room.top + more,
      bottom: room.bottom + more,
    );
    // Beside a line: in its middle. Beside several: in the first one's.
    Widget beside(Widget child) => oneLine
        ? child
        : Padding(
            padding: tall,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: line),
              child: Center(widthFactor: 1, heightFactor: 1, child: child),
            ),
          );
    Widget row = Padding(
      padding: EdgeInsets.only(left: room.left, right: room.right),
      child: Row(
        // What is at the end stands at the last of several lines.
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
                  beside(IconTheme.merge(data: glyphs, child: lead)),
                  SizedBox(width: shape == null ? 10 : 8),
                ],
                if (widget.prefixText case final before?) ...[
                  beside(Text(_apart(before), style: quiet)),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Padding(
                    padding: tall,
                    child: hyperEntry(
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
            ),
          ),
          if (widget.trailing case final last?) ...[
            SizedBox(width: button ? 4 : 10),
            ConstrainedBox(
              constraints: BoxConstraints(
                // In the middle of the last line.
                minHeight: oneLine ? 0 : line + 2 * tall.bottom,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: button
                    ? last
                    : IconTheme.merge(data: glyphs, child: last),
              ),
            ),
          ],
        ],
      ),
    );
    if (HyperFolding.maybeOf(context) case final words?) {
      row = FadeTransition(opacity: words, child: row);
    }
    return HyperSurface(
      states: states,
      feel: part.feel,
      washes: false,
      face: hyperWellFace(part, radius: shape?.radius ?? 16),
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
    final part = HyperPart(context, const [], {if (_over) WidgetState.hovered});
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
            HyperFace(
              fill: c.wash.withValues(alpha: c.isDark ? 0.14 : 0.07),
              radius: 7,
              smooth: HyperFace.soft,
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
    );
  }
}

/// The height and the corners of the text field in [child], for a search field.
class HyperFieldShape extends InheritedWidget {
  /// A field that is [height] high, with corners of [radius].
  const HyperFieldShape({
    super.key,
    required this.height,
    required this.radius,
    required super.child,
  });

  /// The height.
  final double height;

  /// The radius of its corners.
  final double radius;

  /// Those for the field at [context].
  static HyperFieldShape? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperFieldShape>();

  @override
  bool updateShouldNotify(HyperFieldShape old) =>
      height != old.height || radius != old.radius;
}

/// The text of a field, and the hint while it is empty.
Widget hyperEntry(
  RawTextFieldDetails details,
  HyperPart part,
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
            style: hyperFirm(words, part).copyWith(
              color: part.isDisabled ? part.colors.inkOff : part.colors.hint,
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

/// The surface of a field, such as a text field or a select.
HyperFace hyperWellFace(HyperPart part, {double radius = 16}) {
  final c = part.colors;
  final face = part.face(
    HyperFace(
      fill: part.ground.fillColor(c),
      radius: radius,
      smooth: radius > 50 ? 0 : HyperFace.soft,
    ),
    rim: false,
  );
  final edge = part.isError
      ? c.danger
      : part.isFocused
      ? part.ring
      : null;
  // The line inside the box says that it has the caret: no outline round it.
  // A search field shows a finger its caret alone.
  final caretAlone =
      radius > 50 &&
      !part.isError &&
      !part.isStrong &&
      FocusManager.instance.highlightMode == FocusHighlightMode.touch;
  if (edge == null || caretAlone) {
    return part.rimmed(face.copyWith(line: 0));
  }
  // A wrong one is red already: the caret makes its line thicker.
  final width = part.isError && part.isFocused ? 3.0 : 2.0;
  return part.rimmedField(
    face.copyWith(line: 0, edge: edge, edgeWidth: width),
    says: edge,
  );
}
