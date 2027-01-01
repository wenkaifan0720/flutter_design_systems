import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'focus_line.dart';
import 'ground.dart';
import 'row_place.dart';
import 'well.dart' show WeFieldButton, weKeySide;

/// A text field, with its label before the text.
///
/// With an [errorText], or an error from its [validator], it is red and shows
/// the error below it.
///
/// Several fields can be the rows of a [WeListGroup].
///
/// ```dart
/// WeTextField(
///   labelText: 'Email',
///   keyboardType: TextInputType.emailAddress,
///   errorText: missing ? 'Add the part after the dot' : null,
///   onChanged: check,
/// )
/// ```
///
/// {@category Inputs}
class WeTextField extends StatefulWidget {
  /// A text field. Set [maxLines] for more than one line.
  const WeTextField({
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

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// An icon before the text.
  final Widget? leading;

  /// An icon or a [WeFieldButton] after the text.
  final Widget? trailing;

  /// A text before the user's text, such as a currency.
  final String? prefixText;

  /// A text after the user's text, such as a unit.
  final String? suffixText;

  /// Called with the text when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user presses Enter, or the button for done on an on-screen
  /// keyboard. The field then keeps the focus.
  final VoidCallback? onEditingComplete;

  /// The type of the on-screen keyboard, such as one for numbers.
  final TextInputType? keyboardType;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Which letters the on-screen keyboard writes as capitals.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden, for a password.
  final bool obscureText;

  /// What the device can fill in, such as an e-mail address.
  final Iterable<String>? autofillHints;

  /// Change or limit the text while it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can only be read and copied.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The most lines it shows before it scrolls; null grows with the text.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// The most characters; null for no limit.
  final int? maxLength;

  /// A whole text that starts with what the user typed. The rest is shown after
  /// the cursor, and the Tab key, or a button on a phone, takes it. Null for
  /// none.
  final String? suggestion;

  /// Builds the menu for selected text, with actions such as copy and paste.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  /// Checks the text in a Flutter [Form] and returns the error, or null when it
  /// is good.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] checks the text without being asked.
  final AutovalidateMode? autovalidateMode;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  @override
  State<WeTextField> createState() => _WeTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeTextFieldState extends State<WeTextField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'WeTextField'));

  @override
  void didUpdateWidget(WeTextField old) {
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
    final theme = WeTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final steady = WePart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    });
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final words = steady.text(
      theme.textTheme.body,
      steady.look.foregroundColor ??
          (!widget.enabled || widget.readOnly
              ? c.inkMuted
              : wrong
              ? c.danger
              : c.ink),
    );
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
      suggestionStyle: TextStyle(color: c.inkFaint),
      suggestionButtonBuilder: (context, take) => _TakeButton(take: take),
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      contextMenuBuilder: widget.contextMenuBuilder,
      style: words,
      cursorColor: c.accent,
      builder: (context, details) => _well(context, details, layers, words),
    );
    return weField(
      // One node for the name and the entry: it stays the same node as a
      // button comes and goes at the end of the field.
      labelText: widget.labelText ?? widget.semanticLabel,
      showsLabel: widget.labelText != null,
      inside: true,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: widget.enabled,
      focusNode: _focus,
      child: raw,
    );
  }

  // Several lines with a limit say under them how much of it is used.
  Widget _counted(
    BuildContext context,
    RawTextFieldDetails details,
    WePart part,
    Widget entry,
  ) {
    final most = widget.maxLength;
    if (widget.maxLines == 1 || most == null || most < 0) return entry;
    final words = RawWidgetsLocalizations.of(context);
    final c = part.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        entry,
        const SizedBox(height: 8),
        Text(
          '${words.formatDecimal(details.currentLength)}'
          '/${words.formatDecimal(most)}',
          semanticsLabel: details.semanticCounterText,
          textAlign: TextAlign.end,
          style: part.type.secondary.copyWith(
            color: part.isError ? c.danger : c.inkFaint,
          ),
        ),
      ],
    );
  }

  Widget _well(
    BuildContext context,
    RawTextFieldDetails details,
    List<WeStyle?> layers,
    TextStyle words,
  ) {
    final states = {
      ...details.states,
      if (details.hovered) WidgetState.hovered,
      if (details.isError) WidgetState.error,
    };
    final part = WePart(context, layers, states);
    final c = part.colors;
    final oneLine = widget.maxLines == 1;
    final quiet = words.copyWith(
      color: part.isDisabled ? c.inkFaint : c.inkMuted,
    );
    final glyphs = IconThemeData(
      color: part.iconInk(c.inkMuted),
      size: part.iconSize,
    );
    final least = part.look.minimumSize;
    final button = widget.trailing is WeFieldButton;
    final room = part.padding(
      EdgeInsetsDirectional.fromSTEB(
        weSide,
        part.fieldRoom,
        button ? weKeySide(context) : weSide,
        part.fieldRoom,
      ),
    );
    // Under its own name the text begins close to it.
    final under = weNameIsOver(context, over: !oneLine);
    final tall = EdgeInsets.only(
      top: under ? 4 : room.top,
      bottom: room.bottom,
    );
    // The room over a line and under it differs under a name: what is centred
    // beside it moves with the line.
    Widget level(Widget child) => Transform.translate(
      offset: Offset(0, (tall.top - tall.bottom) / 2),
      child: child,
    );
    // Beside a line: in its middle. Beside several: at the first.
    Widget beside(Widget child) =>
        oneLine ? level(child) : Padding(padding: tall, child: child);
    final text = Row(
      crossAxisAlignment: oneLine
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (widget.leading case final lead?) ...[
          beside(IconTheme.merge(data: glyphs, child: lead)),
          const SizedBox(width: weSide),
        ],
        if (widget.prefixText case final before?) ...[
          beside(Text(_apart(before), style: quiet)),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: Padding(
            padding: tall,
            child: _counted(
              context,
              details,
              part,
              weEntry(
                details,
                part,
                words,
                hintText: widget.hintText,
                oneLine: oneLine,
              ),
            ),
          ),
        ),
        if (widget.suffixText case final after?) ...[
          const SizedBox(width: 4),
          beside(Text(_apart(after), style: quiet)),
        ],
        if (part.isError && widget.trailing == null) ...[
          const SizedBox(width: 8),
          beside(WeIcon(WeIcons.errorFilled, size: 24, color: c.danger)),
        ],
      ],
    );
    // What stands at the end keeps to the last of several lines, where the text
    // goes on.
    final line =
        MediaQuery.textScalerOf(context).scale(words.fontSize!) *
            words.height! +
        tall.vertical;
    final row = Padding(
      padding: EdgeInsets.only(left: room.left, right: room.right),
      child: weNamed(
        context,
        over: !oneLine,
        top: room.top,
        child: widget.trailing != null
            ? Row(
                crossAxisAlignment: oneLine
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.end,
                children: [
                  Expanded(child: text),
                  SizedBox(width: button ? 4 : 8),
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: line),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: level(
                        button
                            ? widget.trailing!
                            : IconTheme.merge(
                                data: glyphs,
                                child: widget.trailing!,
                              ),
                      ),
                    ),
                  ),
                ],
              )
            : text,
      ),
    );
    final size = BoxConstraints(
      minWidth: least?.width ?? 0,
      minHeight: least?.height ?? part.rowHeight,
    );
    return WeFocusLine(
      focused: part.isFocused,
      builder: (context, line) => WeSurface(
        face: weWellFace(context, part, line: line),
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
    final part = WePart(context, const [], {if (_over) WidgetState.hovered});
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
            WeFace(fill: part.over(c.fill), radius: part.corners.tag),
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

/// The text of a field, or [hintText] while it is empty.
Widget weEntry(
  RawTextFieldDetails details,
  WePart part,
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
            style: words.copyWith(color: part.colors.inkFaint),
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

/// How the box of a field looks. With [line] it has the focus ring.
WeFace weWellFace(
  BuildContext context,
  WePart part, {
  Color? veil,
  bool line = false,
}) {
  final c = part.colors;
  final place = WeRowPlace.maybeOf(context)?.resolve(part.direction);
  return part
      .face(
        WeFace(
          fill: place != null
              ? const Color(0x00000000)
              : WeGround.isCard(context)
              ? c.fill
              : c.card,
          veil: veil,
          radius: part.corners.control,
          corners: place,
          focusGap: place != null ? -2 : 2,
        ),
        rim: place == null,
      )
      .copyWith(focus: line && !part.isDisabled);
}
